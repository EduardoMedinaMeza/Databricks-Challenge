-- Dashboard dataset: d3_catalog
SELECT menu_item AS item,
       CASE tipo_promo WHEN 'caja_a_precio_fijo' THEN 'Fixed-price box'
                       WHEN 'descuento_por_linea' THEN 'Line discount'
                       ELSE 'New product' END AS promo_type,
       primer_dia AS first_day, ultimo_dia AS last_day, tiendas AS stores, tickets,
       pct_con_descuento AS pct_with_discount,
       venta_neta_prom AS avg_net_sales,
       descuento_prom_por_ticket AS avg_discount_per_ticket,
       nuevo_para_empatar_c25 AS breakeven_new_c25,
       nuevo_para_empatar_c30 AS breakeven_new_c30,
       nuevo_para_empatar_c35 AS breakeven_new_c35
FROM workspace.default.gold_promo_catalog
ORDER BY tickets DESC;
