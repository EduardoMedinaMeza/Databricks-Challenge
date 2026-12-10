-- Dashboard dataset: d1_mensual
SELECT date_trunc('month', date)                              AS mes,
       COUNT(*)                                               AS tienda_dias,
       SUM(tickets)                                           AS tickets,
       SUM(venta)                                             AS venta,
       SUM(venta_neta)                                        AS venta_neta,
       SUM(descuento)                                         AS descuento,
       SUM(venta_neta) / SUM(tickets)                         AS ticket_promedio,
       SUM(descuento) / (SUM(venta_neta) + SUM(descuento))    AS descuento_sobre_bruto
FROM workspace.default.gold_promo_store_day
WHERE date >= DATE '2025-03-01'
GROUP BY 1
ORDER BY 1;
