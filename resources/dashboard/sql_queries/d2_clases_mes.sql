-- Dashboard dataset: d2_clases_mes
SELECT date_trunc('month', date)    AS mes,
       SUM(descuento_promocional)   AS descuento_promocional,
       SUM(descuento_mitad)         AS descuento_mitad,
       SUM(descuento_cortesia)      AS descuento_cortesia,
       SUM(descuento_otro)          AS descuento_otro,
       SUM(tickets_promocional)     AS tickets_promocional,
       SUM(tickets_mitad)           AS tickets_mitad,
       SUM(tickets_cortesia)        AS tickets_cortesia,
       SUM(tickets_otro)            AS tickets_otro,
       SUM(tickets_con_descuento) / SUM(tickets) AS pct_tickets_con_descuento
FROM workspace.default.gold_promo_store_day
WHERE date >= DATE '2025-03-01'
GROUP BY 1
ORDER BY 1;
