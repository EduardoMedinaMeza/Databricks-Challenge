-- Dashboard dataset: d1_salud
SELECT CASE chequeo
         WHEN 'tickets_totales' THEN 'Total tickets'
         WHEN 'dias_sin_datos' THEN 'Days with no data (chain-wide)'
         WHEN 'pct_tickets_con_venta_cero_o_negativa' THEN 'Tickets with zero or negative sales'
         WHEN 'pct_tickets_con_mas_de_un_canal' THEN 'Tickets with more than one channel'
         WHEN 'pct_tickets_sin_canal' THEN 'Tickets with no channel'
         WHEN 'pct_venta_ajustada_a_neta' THEN 'Sales adjusted to net sales'
         WHEN 'tiendas_sin_cambio_de_regimen' THEN 'Stores with no tax-regime change'
         WHEN 'pct_dolares_de_lineas_negativas_sin_nombre_ultimo_mes' THEN 'Unnamed line-discount dollars, last month'
         ELSE chequeo END AS check_name,
       CASE WHEN chequeo LIKE 'pct%' THEN CONCAT(ROUND(valor * 100, 2), '%')
            ELSE FORMAT_NUMBER(valor, 0) END AS value,
       CASE chequeo
         WHEN 'tickets_totales' THEN 'Over 13 million'
         WHEN 'dias_sin_datos' THEN 'About 41 (known gaps)'
         WHEN 'pct_tickets_con_venta_cero_o_negativa' THEN 'About 1.6%'
         WHEN 'pct_tickets_con_mas_de_un_canal' THEN 'Zero'
         WHEN 'pct_tickets_sin_canal' THEN 'Zero'
         WHEN 'pct_venta_ajustada_a_neta' THEN 'Between 0.5% and 3% (almost all 2025)'
         WHEN 'tiendas_sin_cambio_de_regimen' THEN 'Four'
         WHEN 'pct_dolares_de_lineas_negativas_sin_nombre_ultimo_mes' THEN 'Near zero before July 2026; high since then (known limitation)'
         ELSE esperado END AS expected,
       CASE estado WHEN 'ok' THEN 'pass' WHEN 'conocido' THEN 'known limitation' ELSE 'review' END AS status
FROM workspace.default.mv_data_health;
