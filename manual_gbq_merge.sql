
-- Purpose:
-- Demonstrates a manual BigQuery MERGE (UPSERT) operation.
--
-- Logic:
-- 1. Aggregate sales data by country from the Bronze table.
-- 2. Update existing country records when a match is found.
-- 3. Insert new country records when no match is found.
--
-- Note:
-- This is a standalone SQL practice.
-- The country_sales dbt model implements incremental MERGE
-- as part of the dbt pipeline.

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