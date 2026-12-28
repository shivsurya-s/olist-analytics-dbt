with order_items as (
    select * from {{ ref('stg_olist__order_items') }}
),

orders as (
    select * from {{ ref('stg_olist__orders') }}
),

sellers as (
    select * from {{ ref('stg_olist__sellers') }}
)

select
    order_items.order_id,
    order_items.order_item_id,
    order_items.seller_id,
    order_items.price,
    order_items.freight_value,
    orders.order_status,
    orders.order_purchase_timestamp,
    orders.order_delivered_customer_date,
    orders.order_estimated_delivery_date,
    sellers.seller_city,
    sellers.seller_state,
    CASE WHEN orders.order_delivered_customer_date IS NULL THEN NULL
    WHEN date(orders.order_delivered_customer_date) > date(orders.order_estimated_delivery_date) THEN 1
    
    ELSE 0 END AS is_late
from order_items
inner join orders on order_items.order_id = orders.order_id
inner join sellers on order_items.seller_id = sellers.seller_id