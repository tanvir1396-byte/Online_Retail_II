

MERGE INTO `online_retail.country_sales` as t
USING (
  SELECT
  country,
  count(DISTINCT invoice) as total_orders,
  SUM(Quantity)as  total_quantity,
  SUM(Quantity * price )as total_revenue
FROM `Bronze_layer.extracted_online_retail`
WHERE Invoice NOT LIKE 'C%'
GROUP BY country


) as s
on t.country=s.country

WHEN MATCHED THEN 
UPDATE SET 
t.total_orders=s.total_orders,
t.total_quantity=s.total_quantity,
t.total_revenue=s.total_revenue

WHEN NOT MATCHED THEN
INSERT (country,total_orders,total_quantity,total_revenue)
values(s.country, s.total_orders, s.total_quantity, s.total_revenue )