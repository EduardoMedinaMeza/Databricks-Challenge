# Promotions: what pays off and what doesn't

A Databricks project on point-of-sale data from a US quick-service restaurant chain (January 2025 to September 2026). It answers the challenge question: which promotions bring in profitable incremental demand, in which stores, products and conditions, and which ones to keep, remove or bring back to shape the menu strategy.

The repository holds the whole path from the raw extracts to the decision:

- A medallion pipeline (bronze, silver, gold) orchestrated by a Databricks job, with data quality checks.
- A promotions layer of gold materialized views built on top of `gold_ventas`.
- An AI/BI dashboard with the results, in five pages.
- The analysis notebook behind the dashboard.

The source data was provided by the competition organizers and is not included in this repository.

## Architecture

```mermaid
flowchart LR
    A[("Source zip<br/>CSV extracts")] --> B["bronze_ventas"]
    B --> C["silver_ventas"]
    C --> D["gold_ventas"]
    D --> E["mv_ventas_tienda_dia"]
    D --> F["validacion_resultados"]
    D --> G["Promotions layer<br/>gold_orders, gold_promo_*, mv_data_health"]
    G --> H["AI/BI dashboard"]
    D --> I["Analysis notebook"]
```

The pipeline tables live in `workspace.default`. `gold_ventas` has one row per unit sold, and a ticket is identified by `store + date + check_number`.

## Repository structure

```
.
├── analysis/
│   └── promotions_analysis.ipynb      # Analysis behind the dashboard (27 sections), runs on serverless
├── docs/
│   └── metrics_dictionary.md          # Metric definitions, known limitations and the break-even formula
├── resources/
│   ├── dashboards/                    # Dashboard export (.lvdash.json) and the SQL of each dataset
│   ├── jobs/                          # Job definition: tasks, dependencies, retries, schedule
│   └── pipelines/
│       └── README.md                  # Why the transformations are not a declarative pipeline
├── src/
│   ├── transformations/
│   │   ├── 01_bronze/                 # Extraction and bronze table
│   │   ├── 02_silver/                 # Typing, one row per unit, cleaning, OPTIMIZE
│   │   └── 03_gold/                   # gold_ventas, store-day view, parquet export and the promotions layer
│   └── validations/
│       └── 01_01_validation           # Data quality rules
├── .env.example
├── .gitignore
└── README.md
```

## Pipeline

The job runs these tasks in dependency order. Notebook tasks run on serverless compute; the materialized views are created from a SQL warehouse.

| Task | Source | What it does | Writes |
|---|---|---|---|
| `extract_csv` | `01_01_extract_csv` | Extracts the CSV files from the zip in the `raw` volume. Skips the extraction if they are already there. | CSV files |
| `bronze_ventas` | `01_02_st_ventas_bronze` | The extracts come in three header formats. Reads each format with its own schema, all columns as strings, unions them by column name and adds the source file and format of each row. | `bronze_ventas` |
| `silver_ventas` | `02_01_silver_ventas` | Casts dates and timestamps, and adds a day to `end_time` for orders that cross midnight. | `silver_ventas` |
| `silver_unidades` | `02_02_ventas_unidades` | Older extracts store several units in one row. Splits them into one row per unit, so the whole period has the same grain. | `silver_ventas` |
| `silver_limpieza` | `02_03_silver_limpieza` | Casts money columns to `DECIMAL(12,4)`, removes rows missing required columns, unifies the channel names that changed with the POS migration and groups payment methods. Clustered by `store` and `date`. | `silver_ventas` |
| `silver_optimize` | `02_04_optimize` | Compacts the files and keeps the clustering. | `silver_ventas` |
| `gold_ventas` | `03_01_gold_ventas` | Consumption table, clustered by `store` and `date`, with CHECK constraints on the order key, the date range and the channel names. | `gold_ventas` |
| `gold_mv_dia_tienda` | `03_02_MV_Dia_Tienda` | Orders, units, sales and average ticket per store and day, with expectations. | `mv_ventas_tienda_dia` |
| `validacion` | `01_01_validation` | Checks 16 rules across five quality dimensions, appends the results and fails the job if a critical rule fails. | `validacion_resultados` |
| `promo_regimen_tienda` | `03_04_gold_regimen_tienda` | Day each store starts reporting `total` with tax. | `gold_regimen_tienda` |
| `promo_orders` | `03_05_gold_orders` | One row per ticket with sales, net sales, discount, discount depth and discount class. | `gold_orders` |
| `promo_store_day` | `03_06_gold_promo_store_day` | Tickets, net sales and discount per store and day, own channels and marketplaces, by discount class. | `gold_promo_store_day` |
| `promo_item_store_day` | `03_07_gold_promo_item_store_day` | Promotional products per store and day, and negative-price lines by mechanism. | `gold_promo_item_store_day`, `gold_lineas_negativas_store_day` |
| `promo_catalog` | `03_08_gold_promo_catalog` | One row per promotional product: dates, stores, tickets, discount and break-even. | `gold_promo_catalog` |
| `promo_item_month` | `03_09_gold_promo_item_month` | Monthly take rate of each promotional product (its life curve). | `gold_promo_item_month` |
| `promo_data_health` | `03_10_mv_data_health` | Eight data health checks, each with its value, expected value and status. | `mv_data_health` |

`03_03_Parquet_Export` is a manual export of `gold_ventas` and is not part of the job. The schedule (daily at 6:00, America/Mexico_City) is defined but paused, because the data is a fixed historical extract. The reasons for using notebook tasks instead of a declarative pipeline are in `resources/pipelines/README.md`.

## Dashboard

The AI/BI dashboard has five pages, built on the promotions layer:

| Page | Question |
|---|---|
| Overview | How sales, discounts and channels evolve, and whether the data can be trusted |
| Cost of discounting | Where the discount money goes: promotional, half-price, complimentary and other |
| Promo catalog | What each promotional product costs, how much of it would have to be new demand to break even, and how its take rate evolves |
| Where it matters | How concentrated the discount is across stores |
| Decision | What to keep, adjust, retire, bring back or audit |

`resources/dashboards/` holds the export and the SQL of every dataset, so the queries can be reviewed without opening the dashboard.

## Analysis

`analysis/promotions_analysis.ipynb` is the analysis behind the dashboard. It starts by working out what the ticket total contains and how it changed over time, defines net sales and the discount classes, and then measures the promotions:

- Effects against the same weeks of the previous year (difference in differences), with placebo tests on fake dates to size the noise.
- A natural price test: the same fixed-price box sold at two prices in different stores.
- Cannibalization of limited-time offers, measured inside the ticket.
- Break-even of each promotional product under product-cost assumptions of 25%, 30% and 35%.
- Comparisons across stores of promotion intensity, complimentary tickets and marketplace growth. These describe, they don't prove cause.

It runs on serverless compute, reads `workspace.default.gold_ventas` and writes its intermediate tables to the `workspace.promo_analysis` schema.

The metric definitions and known data limitations are in `docs/metrics_dictionary.md`.

## How to reproduce

**Requirements**

- A Databricks workspace with Unity Catalog and the `workspace.default` schema. Databricks Free Edition works.
- Serverless compute for notebooks and jobs.
- A Pro or Serverless SQL warehouse for the materialized views. In Free Edition, the Serverless Starter Warehouse.
- A GitHub account linked to Databricks.
- The source data zip from the competition.

**Steps**

1. **Link GitHub and clone.** In Databricks, open your user menu, then Settings → Linked accounts, and add a GitHub credential. Then go to Workspace → Create → Git folder and paste the repository URL.
2. **Upload the data.** In Catalog → `workspace` → `default`, create a managed volume named `raw` and upload the zip to it.
3. **Point the extraction at the zip.** In `01_01_extract_csv`, set `ZIP_PATH` to the name of the uploaded file.
4. **Create the job.** Build it from the definition in `resources/jobs/`, with the same tasks and dependencies, pointing to the notebooks and files of your Git folder. Set your own SQL warehouse ID (SQL Warehouses → your warehouse → Connection details, the last part of the HTTP path) and your own emails for failure notifications. The file follows the bundle format, but the repository has no `databricks.yml`, so create the job in the UI or add one to deploy it as a bundle.
5. **Run the job** with Run now. A correct run ends with every task green, every rule in `validacion_resultados` marked `ok`, and seven checks in `mv_data_health` marked `ok` plus one `conocido` (a known limitation, explained in the metrics dictionary).
6. **Import the dashboard** from `resources/dashboards/` and attach it to your SQL warehouse.
7. **Run the analysis notebook** top to bottom on serverless compute.

Free Edition has a daily compute quota shared by the workspace. The full job and the analysis notebook each read the whole source table several times, so run them one at a time.

## Data and credentials

- The source data is not in the repository, and `.gitignore` keeps data files out of Git.
- `.env.example` lists the local environment variables. Keep the real `.env` and any token out of Git.
