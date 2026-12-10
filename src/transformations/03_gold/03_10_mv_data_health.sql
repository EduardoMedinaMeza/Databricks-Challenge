-- Databricks notebook source
-- Revisiones de calidad de datos. Cada fila trae el valor, lo esperado y un estado.
CREATE OR REFRESH MATERIALIZED VIEW mv_data_health
COMMENT 'Chequeos de salud de los datos de ventas y de las definiciones de venta neta y descuento.'
AS
WITH o AS (
    SELECT COUNT(*)                                              AS tickets,
           COUNT(DISTINCT date)                                  AS dias_con_datos,
           DATEDIFF(MAX(date), MIN(date)) + 1                    AS dias_calendario,
           AVG(CASE WHEN venta <= 0 THEN 1.0 ELSE 0.0 END)       AS pct_tickets_cero,
           AVG(CASE WHEN n_pop > 1 THEN 1.0 ELSE 0.0 END)        AS pct_tickets_varios_canales,
           AVG(CASE WHEN pop IS NULL THEN 1.0 ELSE 0.0 END)      AS pct_canal_nulo,
           SUM(venta)                                            AS venta,
           SUM(venta_neta)                                       AS venta_neta
    FROM gold_orders
), reg AS (
    SELECT COUNT_IF(primer_dia_con_tax IS NULL) AS tiendas_sin_cambio_de_regimen
    FROM gold_regimen_tienda
), mes AS (
    SELECT MAX(DATE_TRUNC('month', date)) AS ultimo_mes FROM gold_lineas_negativas_store_day
), sn AS (
    SELECT SUM(CASE WHEN l.mecanismo = '(sin nombre)' THEN l.dolares ELSE 0 END) / NULLIF(SUM(l.dolares), 0) AS pct_lineas_sin_nombre
    FROM gold_lineas_negativas_store_day l
    JOIN mes ON DATE_TRUNC('month', l.date) = mes.ultimo_mes
)
SELECT 'tickets_totales' AS chequeo, CAST(o.tickets AS DOUBLE) AS valor, 'más de 13 millones' AS esperado,
       CASE WHEN o.tickets > 13000000 THEN 'ok' ELSE 'revisar' END AS estado FROM o
UNION ALL
SELECT 'dias_sin_datos', CAST(o.dias_calendario - o.dias_con_datos AS DOUBLE), 'unos 41 (huecos conocidos)',
       CASE WHEN o.dias_calendario - o.dias_con_datos <= 45 THEN 'ok' ELSE 'revisar' END FROM o
UNION ALL
SELECT 'pct_tickets_con_venta_cero_o_negativa', o.pct_tickets_cero, 'cerca de 1.6 por ciento',
       CASE WHEN o.pct_tickets_cero BETWEEN 0.005 AND 0.03 THEN 'ok' ELSE 'revisar' END FROM o
UNION ALL
SELECT 'pct_tickets_con_mas_de_un_canal', o.pct_tickets_varios_canales, 'cero',
       CASE WHEN o.pct_tickets_varios_canales = 0 THEN 'ok' ELSE 'revisar' END FROM o
UNION ALL
SELECT 'pct_tickets_sin_canal', o.pct_canal_nulo, 'cero',
       CASE WHEN o.pct_canal_nulo = 0 THEN 'ok' ELSE 'revisar' END FROM o
UNION ALL
SELECT 'pct_venta_ajustada_a_neta', 1 - o.venta_neta / o.venta, 'entre 0.5 y 3 por ciento (casi todo 2025)',
       CASE WHEN 1 - o.venta_neta / o.venta BETWEEN 0.005 AND 0.03 THEN 'ok' ELSE 'revisar' END FROM o
UNION ALL
SELECT 'tiendas_sin_cambio_de_regimen', CAST(reg.tiendas_sin_cambio_de_regimen AS DOUBLE), 'cuatro',
       CASE WHEN reg.tiendas_sin_cambio_de_regimen = 4 THEN 'ok' ELSE 'revisar' END FROM reg
UNION ALL
SELECT 'pct_dolares_de_lineas_negativas_sin_nombre_ultimo_mes', sn.pct_lineas_sin_nombre, 'cerca de cero antes de julio de 2026; alto desde entonces (limitación conocida)',
       CASE WHEN sn.pct_lineas_sin_nombre < 0.10 THEN 'ok' ELSE 'conocido' END FROM sn


-- COMMAND ----------

SELECT * FROM workspace.default.mv_data_health

-- COMMAND ----------

SELECT date_trunc('month', date) AS mes,
       COUNT(*) AS tickets,
       ROUND(SUM(venta)) AS venta,
       ROUND(SUM(venta_neta)) AS venta_neta,
       ROUND(SUM(descuento)) AS descuento
FROM workspace.default.gold_orders
GROUP BY 1 ORDER BY 1;