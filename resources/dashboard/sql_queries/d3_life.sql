-- Dashboard dataset: d3_life
WITH top AS (
    SELECT menu_item FROM workspace.default.gold_promo_catalog
    WHERE menu_item <> 'Item Promo' AND menu_item NOT LIKE 'Bueno Burger Combo%'
    ORDER BY tickets DESC LIMIT 6
)
SELECT m.menu_item AS item, m.mes AS month, m.por_100_tickets AS per_100_tickets
FROM workspace.default.gold_promo_item_month m
JOIN top t ON t.menu_item = m.menu_item
WHERE m.tickets_con_producto >= 500
ORDER BY m.menu_item, m.mes;
