with order_items_enriched AS (
    SELECT * FROM {{ref('int_olist__order_item_enriched')}}
)
SELECT seller_id, seller_state,
date_trunc('month',order_purchase_timestamp) AS purchase_month, 
sum(price) AS revenue,
count(DISTINCT order_id) AS order_count,
round(avg(is_late),4) AS late_rate
FROM order_items_enriched
WHERE order_status NOT IN ('canceled','unavailable')
group by seller_id,seller_state,date_trunc('month',order_purchase_timestamp)