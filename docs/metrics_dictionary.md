# Metrics dictionary

Source: `workspace.default.gold_ventas`, one row per unit sold (100,330,857 rows, 119 stores, from 22 January 2025 to 27 September 2026). A ticket is the combination `store + date + check_number`.

Table and column names stay in Spanish, as in the gold tables. Their meaning in English is given in parentheses.

## How to read `total`

`total`, `tax` and `total_discount` are repeated on every row of the ticket, so one value per ticket is taken (`MAX`).

| Period | What `total` is |
|---|---|
| Before the store switches (November 2025 to January 2026, staggered by store) | Sum of the lines, without tax |
| From the store's `primer_dia_con_tax` (first day with tax) | Sum of the lines plus tax |
| Four stores | Never switch |

`total_sin_tax` (total without tax) is `total - tax` from each store's switch date, and `total` before it.

## Metrics

| Metric | Definition | Notes |
|---|---|---|
| `venta` (sales) | `total_sin_tax` minus donations | Donations are the lines whose `menu_item` starts with `Donation`. They are not sales. |
| `descuento` (discount) | `total_discount` plus `lineas_promo` | `lineas_promo` is the absolute value of the lines with a negative price. |
| `venta_neta` (net sales) | `venta` minus the part of `total_discount` that `total` does not reflect | The reflected part is detected from the gap `precio_lineas - total_sin_tax` (line prices minus total without tax). Details below. |
| `profundidad_descuento` (discount depth) | `descuento / (venta_neta + descuento)` | It is 1 when `venta_neta + descuento` is zero or negative. |
| `clase_descuento` (discount class) | `sin_descuento` (no discount), `promocional` (promotional, under 45%), `mitad` (half, 45 to 60%), `otro` (other, 60 to 95%), `cortesia` (complimentary, 95 to 100%) | A classification by the shape of the discount. There is no source label: `cortesia` and `mitad` look like meals that were not charged or employee meals, but we cannot confirm it. |
| `canal_grupo` (channel group) | `marketplace` (`pop` starts with `Online:`), `digital_propio` (own digital: `Online`, `Mobile`), `tienda` (store: Drive Thru, Dine-In, Carry Out) | Marketplaces appear from 30 November 2025. |

## Why `venta_neta` exists

Before 2026, in 84% of the tickets with `Discount` lines, `total` is exactly the sum of the lines: the discount is not subtracted. Until January 2026, `venta` overstates what was charged by 5.5% (January 2025), 5.0%, 3.8%, and about 2.2% from April to November. From February 2026, `total` already reflects the discount, and `venta` and `venta_neta` match. To compare 2025 against 2026, always use `venta_neta`.

`item_discount` is not used in any calculation: it overstates the discount (in some tickets it reaches 90% of the line prices) and does not correspond to money.

## Known limitations

- There are 41 days without data across the whole chain. Averages are per store-day with data, never sums over windows.
- `begin_time` of marketplace orders is the promised time, not the actual one. Do not use it for times of day or service times in those channels.
- `con_void` is not usable after February 2026 (the Void lines disappear).
- `report_group = '(M) LTO/Promo'` includes the product `Donation (NR)`, which is excluded. Also, on 29 and 30 June 2025 it labels regular products as promo (Brisket Quesadilla, Soup, Carne Asada Quesadilla), so June 2025 is not reliable.
- From 3 July 2026, line discounts no longer carry a product name (`(sin nombre)`, no name): $4.12 per line in September vs $1.23 for `Item Promo`. They cannot be attributed to a promotion.
- Confidence intervals computed across stores do not capture shocks common to all stores (calendar, Lent, weather). The noise reference is the placebo with fake dates: about two percentage points in tickets and in sales over 28-day windows.

## Tables

| Table | Grain | Purpose |
|---|---|---|
| `gold_regimen_tienda` | store | Day each store starts reporting `total` with tax |
| `gold_orders` | ticket | All the metrics above |
| `gold_promo_store_day` | store-day | Tickets, net sales and discount, own channels and marketplace, by discount class |
| `gold_promo_item_store_day` | store-day-product | Tickets and units of the products in the LTO/Promo group |
| `gold_lineas_negativas_store_day` | store-day-mechanism | Line discounts, with and without a product name |
| `gold_promo_catalog` | product | Dates, stores, tickets, discount and break-even |
| `gold_promo_item_month` | product-month | Life curve: tickets with the product per 100 tickets |
| `mv_data_health` | check | Data health |

## Break-even of a promotion

With a cost `c` over the list value `G` (`venta_neta + descuento`), a new promotional ticket contributes its net sales minus the cost, `G * (1 - c) - d`, and one that would have happened anyway costs its discount `d`. The promotion breaks even when the share of new tickets `x` satisfies `x * (G * (1 - c) - d) = (1 - x) * d`, that is, `x = d / (G * (1 - c))`. The columns `nuevo_para_empatar_c25`, `c30` and `c35` (new sales needed to break even) of `gold_promo_catalog` compute it with `c` equal to 25, 30 and 35%. If it is above 100%, the promotion loses money no matter how much of its sales is new. The cost of what is sold is not in the data, so `c` is an assumption.
