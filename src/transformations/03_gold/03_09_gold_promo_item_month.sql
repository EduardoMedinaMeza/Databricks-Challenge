-- Databricks notebook source
-- Curva de vida: tickets con el producto por cada 100 tickets de la tienda, por mes, solo en tiendas y días entre su primer y último día con el producto.
CREATE OR REFRESH MATERIALIZED VIEW gold_promo_item_month
COMMENT 'Tasa mensual de compra por producto promocional. Los meses de arranque y cierre son parciales; junio de 2025 solo trae el 29 y 30.'
AS
WITH v AS (
    SELECT menu_item, store, MIN(date) AS s0, MAX(date) AS s1
    FROM gold_promo_item_store_day
    WHERE menu_item <> 'Item Promo'
    GROUP BY menu_item, store
)
SELECT v.menu_item,
       DATE_TRUNC('month', s.date)                                  AS mes,
       SUM(COALESCE(k.tickets, 0))                                  AS tickets_con_producto,
       SUM(s.tickets)                                               AS tickets_tienda,
       100.0 * SUM(COALESCE(k.tickets, 0)) / SUM(s.tickets)         AS por_100_tickets
FROM v
JOIN gold_promo_store_day s ON s.store = v.store AND s.date BETWEEN v.s0 AND v.s1
LEFT JOIN gold_promo_item_store_day k
       ON k.menu_item = v.menu_item AND k.store = v.store AND k.date = s.date
GROUP BY v.menu_item, DATE_TRUNC('month', s.date)
