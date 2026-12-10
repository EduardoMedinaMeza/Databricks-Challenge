-- Databricks notebook source
-- Régimen de `total` por tienda.
-- Antes de noviembre de 2025 `total` = suma de las líneas (sin impuesto). Después, `total` = suma de las líneas + impuesto.
-- El cambio es escalonado por tienda; algunas tiendas nunca cambian (primer_dia_con_tax queda NULL).
CREATE OR REFRESH MATERIALIZED VIEW gold_regimen_tienda
COMMENT 'Día en que cada tienda empieza a reportar total con impuesto. Se usa para calcular total_sin_tax.'
AS
WITH tk AS (
    SELECT store, date, check_number,
           SUM(menu_price) AS precio_lineas,
           MAX(total)      AS total,
           MAX(tax)        AS tax
    FROM workspace.default.gold_ventas
    GROUP BY store, date, check_number
), dia AS (
    SELECT store, date, COUNT(*) AS n,
           AVG(CASE WHEN ABS(total - precio_lineas) < 0.02 THEN 1.0 ELSE 0.0 END) AS igual_precio,
           AVG(CASE WHEN tax > 0 AND ABS(total - (precio_lineas + tax)) < 0.02 THEN 1.0 ELSE 0.0 END) AS igual_precio_mas_tax
    FROM tk
    GROUP BY store, date
)
SELECT store,
       MAX(CASE WHEN n >= 20 AND igual_precio > 0.5          THEN date END) AS ultimo_dia_sin_tax,
       MIN(CASE WHEN n >= 20 AND igual_precio_mas_tax > 0.5  THEN date END) AS primer_dia_con_tax
FROM dia
GROUP BY store
