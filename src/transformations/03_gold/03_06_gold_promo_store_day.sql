-- Databricks notebook source
-- Un renglón por tienda y día. Alimenta las comparaciones contra el año anterior y el dashboard.
CREATE OR REFRESH MATERIALIZED VIEW gold_promo_store_day
COMMENT 'Tickets, venta neta y descuento por tienda-día, separados por canal propio y marketplace y por clase de descuento.'
AS
SELECT store, date,
       COUNT(*)                                                         AS tickets,
       COUNT_IF(canal_grupo <> 'marketplace')                           AS tickets_propios,
       COUNT_IF(canal_grupo = 'marketplace')                            AS tickets_marketplace,
       SUM(venta)                                                       AS venta,
       SUM(venta_neta)                                                  AS venta_neta,
       SUM(CASE WHEN canal_grupo <> 'marketplace' THEN venta_neta ELSE 0 END) AS venta_neta_propia,
       SUM(CASE WHEN canal_grupo =  'marketplace' THEN venta_neta ELSE 0 END) AS venta_neta_marketplace,
       SUM(descuento)                                                   AS descuento,
       SUM(COALESCE(total_discount, 0))                                 AS descuento_ticket,
       SUM(lineas_promo)                                                AS descuento_lineas,
       COUNT_IF(descuento > 0)                                          AS tickets_con_descuento,
       COUNT_IF(clase_descuento = 'promocional')                        AS tickets_promocional,
       COUNT_IF(clase_descuento = 'mitad')                              AS tickets_mitad,
       COUNT_IF(clase_descuento = 'cortesia')                           AS tickets_cortesia,
       COUNT_IF(clase_descuento = 'otro')                               AS tickets_otro,
       SUM(CASE WHEN clase_descuento = 'promocional' THEN descuento ELSE 0 END) AS descuento_promocional,
       SUM(CASE WHEN clase_descuento = 'mitad'       THEN descuento ELSE 0 END) AS descuento_mitad,
       SUM(CASE WHEN clase_descuento = 'cortesia'    THEN descuento ELSE 0 END) AS descuento_cortesia,
       SUM(CASE WHEN clase_descuento = 'otro'        THEN descuento ELSE 0 END) AS descuento_otro,
       COUNT_IF(venta <= 0)                                             AS tickets_cero
FROM gold_orders
GROUP BY store, date
