-- Dashboard dataset: d1_canal_mensual
SELECT date_trunc('month', date)                               AS mes,
       SUM(tickets_propios)      / COUNT(*)                    AS tickets_propios_por_tienda_dia,
       SUM(tickets_marketplace)  / COUNT(*)                    AS tickets_marketplace_por_tienda_dia,
       SUM(venta_neta_propia)    / COUNT(*)                    AS venta_propia_por_tienda_dia,
       SUM(venta_neta_marketplace) / COUNT(*)                  AS venta_marketplace_por_tienda_dia
FROM workspace.default.gold_promo_store_day
GROUP BY 1
ORDER BY 1;
