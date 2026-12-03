SELECT
CAST(Invoice as STRING) as invoice_id,
CAST(StockCode as STRING)as stock_code,
COALESCE(NULLIF(TRIM(Description),''), 'Unknown Product') as description,
SAFE_CAST(Quantity as int64) as quantity,
SAFE.PARSE_TIMESTAMP(
    '%m/%d/%Y %H:%M',
    InvoiceDate
) AS invoice_date,
SAFE_CAST(Price as float64)as price,
SAFE_CAST(Customer_ID as int64)as customer_id,
TRIM(Country) as country,
CASE
WHEN CAST(Invoice as STRING) LIKE 'C%' THEN TRUE
ELSE FALSE 
END as is_cancelled,
CASE 
WHEN SAFE_CAST(Quantity as int64)<0 THEN TRUE
ELSE FALSE 
END as is_return
FROM {{source('bronze', 'extracted_online_retail')}}