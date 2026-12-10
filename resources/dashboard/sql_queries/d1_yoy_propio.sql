-- Dashboard dataset: d1_yoy_propio
WITH sm AS (
    SELECT store, date_trunc('month', date) AS mes, COUNT(*) AS dias, SUM(tickets_propios) AS t
    FROM workspace.default.gold_promo_store_day
    GROUP BY store, date_trunc('month', date)
)
SELECT cur.mes,
       SUM(cur.t)  / SUM(cur.dias)                             AS tickets_propios_actual,
       SUM(prev.t) / SUM(prev.dias)                            AS tickets_propios_anio_previo,
       (SUM(cur.t) / SUM(cur.dias)) / (SUM(prev.t) / SUM(prev.dias)) - 1 AS variacion_anual
FROM sm cur
JOIN sm prev ON prev.store = cur.store AND prev.mes = add_months(cur.mes, -12)
GROUP BY cur.mes
HAVING cur.mes >= DATE '2026-03-01'
ORDER BY cur.mes;
