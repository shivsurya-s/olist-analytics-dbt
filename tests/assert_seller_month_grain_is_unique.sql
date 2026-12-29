SELECT 
    seller_id,
    purchase_month,
    COUNT(*) AS row_count
FROM {{ ref('fct_seller_monthly_performance') }}
GROUP BY 
    seller_id, 
    purchase_month
HAVING COUNT(*) > 1