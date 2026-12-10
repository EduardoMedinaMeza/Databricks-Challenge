# AI/BI dashboard: "Promotions: what pays off and what doesn't"

- `promotions_dashboard.lvdash.json`: exported Lakeview dashboard (5 pages: Overview, Cost of discounting, Promo Catalog, Where it matters, Decision). Import it in Databricks with Workspace > Import.
- `sql/`: the query of each dataset, one file per dataset, for review without opening the dashboard. They read the gold tables created by `src/transformations/gold` (`gold_promo_store_day`, `gold_promo_catalog`, `gold_promo_item_month`, `gold_lineas_negativas_store_day`, `mv_data_health`).
- `d5_decision` is a hand-written table (draft) that summarizes the decision per promotion; its figures come from `analysis/analisis_promos.ipynb`.
