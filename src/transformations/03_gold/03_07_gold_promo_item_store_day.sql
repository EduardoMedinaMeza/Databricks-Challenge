-- Databricks notebook source
-- Productos del grupo '(M) LTO/Promo' por tienda y día, y líneas negativas (descuento por línea) por mecanismo.
CREATE OR REFRESH MATERIALIZED VIEW gold_promo_item_store_day
COMMENT 'Tickets y unidades por producto promocional, tienda y día. Excluye donativos.'
AS
SELECT store, date, menu_item,
       COUNT(DISTINCT check_number) AS tickets,
       COUNT(*)                     AS unidades,
       SUM(menu_price)              AS importe_lista
FROM workspace.default.gold_ventas
WHERE report_group = '(M) LTO/Promo'
  AND menu_item NOT LIKE 'Donation%'
GROUP BY store, date, menu_item;

-- COMMAND ----------

CREATE OR REFRESH MATERIALIZED VIEW gold_lineas_negativas_store_day
COMMENT 'Líneas de precio negativo (descuento por línea). Desde julio de 2026 pierden el nombre de producto.'
AS
SELECT store, date,
       COALESCE(menu_item, '(sin nombre)') AS mecanismo,
       COUNT(*)                            AS lineas,
       -SUM(menu_price)                    AS dolares
FROM workspace.default.gold_ventas
WHERE menu_price < 0
GROUP BY store, date, COALESCE(menu_item, '(sin nombre)')
