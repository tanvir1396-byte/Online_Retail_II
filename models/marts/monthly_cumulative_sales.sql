WITH monthly_sales as(SELECT
DATE_TRUNC(DATE(invoice_date), month)as sales_month,
COUNT(DISTINCT invoice_id)as monthly_orders,
SUM(quantity * price)as monthly_revenue
FROM {{ref ('stg_online_retail')}}
WHERE is_cancelled=False
AND invoice_date IS NOT NULL
GROUP BY sales_month)

SELECT
sales_month,
monthly_orders,
monthly_revenue,
SUM(monthly_orders) OVER (order by sales_month)as cumulative_orders,
SUM(monthly_revenue) OVER(order by sales_month)as cumulative_revenue
FROM monthly_sales