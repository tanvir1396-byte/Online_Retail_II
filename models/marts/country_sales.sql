
{{
    config(
        materialized='incremental',
        unique_key='country',
        incremental_strategy='merge'

    )
}}


SELECT
country,
COUNT(DISTINCT invoice_id)as total_orders,
SUM(quantity)as total_quantity,
SUM(quantity*price)as total_revenue
FROM {{ref('stg_online_retail')}}
WHERE is_cancelled=FALSE
GROUP BY country