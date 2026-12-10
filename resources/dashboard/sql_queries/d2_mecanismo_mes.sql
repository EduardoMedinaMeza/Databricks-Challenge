-- Dashboard dataset: d2_mecanismo_mes
SELECT date_trunc('month', date)  AS mes,
       SUM(descuento_ticket)      AS descuento_ticket,
       SUM(descuento_lineas)      AS descuento_lineas
FROM workspace.default.gold_promo_store_day
WHERE date >= DATE '2025-03-01'
GROUP BY 1
ORDER BY 1;
