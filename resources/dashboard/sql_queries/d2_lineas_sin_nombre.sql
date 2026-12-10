-- Dashboard dataset: d2_lineas_sin_nombre
SELECT date_trunc('month', date) AS mes,
       CASE WHEN mecanismo = '(sin nombre)' THEN 'Unnamed' ELSE 'Named product' END AS line_type,
       SUM(lineas)  AS lineas,
       SUM(dolares) AS dolares
FROM workspace.default.gold_lineas_negativas_store_day
WHERE date >= DATE '2025-03-01'
GROUP BY 1, 2
ORDER BY 1, 2;
