-- Dashboard dataset: d4_class_by_store
SELECT store,
       SUM(descuento_promocional) AS promocional,
       SUM(descuento_mitad)       AS mitad,
       SUM(descuento_cortesia)    AS cortesia,
       SUM(descuento_otro)        AS otro
FROM workspace.default.gold_promo_store_day
WHERE date >= DATE '2026-04-01'
GROUP BY store
ORDER BY promocional + mitad + cortesia + otro DESC
LIMIT 30;
