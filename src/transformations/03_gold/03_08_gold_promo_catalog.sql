-- Databricks notebook source
-- Catálogo de promociones: ventana de vida, volumen, costo por ticket y porcentaje de tickets que tendría que ser venta nueva para empatar.
CREATE OR REFRESH MATERIALIZED VIEW gold_promo_catalog
COMMENT 'Una fila por producto promocional: fechas, tiendas, tickets, descuento y punto de equilibrio con costo de 25, 30 y 35 por ciento.'
AS
WITH vida AS (
    SELECT menu_item,
           MIN(date)                AS primer_dia,
           MAX(date)                AS ultimo_dia,
           COUNT(DISTINCT store)    AS tiendas,
           SUM(unidades)            AS unidades
    FROM gold_promo_item_store_day
    GROUP BY menu_item
), tk AS (
    SELECT DISTINCT store, date, check_number, menu_item
    FROM workspace.default.gold_ventas
    WHERE report_group = '(M) LTO/Promo' AND menu_item NOT LIKE 'Donation%'
), j AS (
    SELECT tk.menu_item, o.venta, o.venta_neta, o.descuento
    FROM tk
    JOIN gold_orders o ON o.store = tk.store AND o.date = tk.date AND o.check_number = tk.check_number
    WHERE o.venta > 0
)
SELECT v.menu_item,
       CASE WHEN v.menu_item LIKE '%Party Box%' THEN 'caja_a_precio_fijo'
            WHEN v.menu_item = 'Item Promo'     THEN 'descuento_por_linea'
            ELSE 'producto_nuevo' END                                           AS tipo_promo,
       v.primer_dia, v.ultimo_dia, v.tiendas, v.unidades,
       COUNT(*)                                                                 AS tickets,
       AVG(CASE WHEN j.descuento > 0 THEN 1.0 ELSE 0.0 END)                     AS pct_con_descuento,
       AVG(j.venta_neta)                                                        AS venta_neta_prom,
       AVG(j.descuento)                                                         AS descuento_prom_por_ticket,
       AVG(j.descuento) / (AVG(j.venta_neta + j.descuento) * 0.75)              AS nuevo_para_empatar_c25,
       AVG(j.descuento) / (AVG(j.venta_neta + j.descuento) * 0.70)              AS nuevo_para_empatar_c30,
       AVG(j.descuento) / (AVG(j.venta_neta + j.descuento) * 0.65)              AS nuevo_para_empatar_c35
FROM vida v
JOIN j ON j.menu_item = v.menu_item
GROUP BY v.menu_item, v.primer_dia, v.ultimo_dia, v.tiendas, v.unidades
