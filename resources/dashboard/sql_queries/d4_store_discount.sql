-- Dashboard dataset: d4_store_discount
WITH s AS (
    SELECT store,
           SUM(descuento)  AS descuento,
           SUM(venta_neta) AS venta_neta,
           SUM(tickets)    AS tickets
    FROM workspace.default.gold_promo_store_day
    WHERE date >= DATE '2026-04-01'
    GROUP BY store
)
SELECT store, descuento, venta_neta, tickets,
       descuento / (venta_neta + descuento)                                  AS descuento_sobre_bruto,
       ROW_NUMBER() OVER (ORDER BY descuento DESC)                           AS rango,
       SUM(descuento) OVER (ORDER BY descuento DESC ROWS UNBOUNDED PRECEDING)
         / SUM(descuento) OVER ()                                            AS descuento_acumulado
FROM s
ORDER BY rango;
