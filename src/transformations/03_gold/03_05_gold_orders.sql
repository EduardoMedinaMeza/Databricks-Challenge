-- Databricks notebook source
-- Un renglón por ticket (store + date + check_number). gold_ventas tiene un renglón por unidad vendida.
CREATE OR REFRESH MATERIALIZED VIEW gold_orders
COMMENT 'Ticket con venta, venta_neta, descuento y clase de descuento. Base de todo el análisis de promociones.'
AS
WITH cab AS (
    SELECT store, date, check_number,
           ANY_VALUE(pop)                AS pop,
           COUNT(DISTINCT pop)           AS n_pop,
           MIN(begin_time)               AS begin_time,
           MAX(end_time)                 AS end_time,
           COUNT(*)                      AS lineas,
           COUNT_IF(transaction_type = 'Discount') AS lineas_discount,
           SUM(menu_price)               AS precio_lineas,
           COALESCE(SUM(CASE WHEN menu_item LIKE 'Donation%' THEN menu_price END), 0) AS donativos,
           -SUM(CASE WHEN menu_price < 0 THEN menu_price ELSE 0 END)                  AS lineas_promo,
           SUM(item_voided)              AS item_voided,
           MAX(total_discount)           AS total_discount,
           MAX(tax)                      AS tax,
           MAX(total)                    AS total
    FROM workspace.default.gold_ventas
    GROUP BY store, date, check_number
), base AS (
    SELECT c.*,
           COALESCE(c.date >= r.primer_dia_con_tax, FALSE) AS regimen_nuevo,
           CASE WHEN c.date >= r.primer_dia_con_tax THEN c.total - c.tax ELSE c.total END AS total_sin_tax
    FROM cab c
    LEFT JOIN gold_regimen_tienda r ON r.store = c.store
), calc AS (
    SELECT *,
           total_sin_tax - donativos                                   AS venta,
           COALESCE(total_discount, 0) + lineas_promo                  AS descuento,
           -- venta_neta: resta la parte del descuento de ticket que `total` no refleja
           (total_sin_tax - donativos)
             - GREATEST(0, COALESCE(total_discount, 0) - GREATEST(0, precio_lineas - total_sin_tax)) AS venta_neta
    FROM base
), prof AS (
    SELECT *,
           CASE WHEN descuento <= 0 THEN NULL
                WHEN venta_neta + descuento <= 0 THEN 1.0
                ELSE descuento / (venta_neta + descuento) END AS profundidad_descuento
    FROM calc
)
SELECT store, date, check_number, pop, n_pop, begin_time, end_time,
       CASE WHEN pop LIKE 'Online: %'          THEN 'marketplace'
            WHEN pop IN ('Online', 'Mobile')   THEN 'digital_propio'
            ELSE 'tienda' END AS canal_grupo,
       lineas, lineas_discount, precio_lineas, total, tax, total_sin_tax, regimen_nuevo,
       donativos, venta, venta_neta,
       total_discount, lineas_promo, descuento, item_voided,
       profundidad_descuento,
       CASE WHEN descuento <= 0                     THEN 'sin_descuento'
            WHEN profundidad_descuento >= 0.95      THEN 'cortesia'
            WHEN profundidad_descuento >= 0.60      THEN 'otro'
            WHEN profundidad_descuento >= 0.45      THEN 'mitad'
            ELSE 'promocional' END AS clase_descuento
FROM prof
