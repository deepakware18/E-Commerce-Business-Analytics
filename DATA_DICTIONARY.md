# Data Dictionary

## orders_raw.csv
- order_id: unique order-line identifier in this sample
- order_date: order date
- customer_id: customer key
- product_id: product key
- quantity: units purchased
- discount_pct: discount rate (0–0.30)
- shipping_mode: Standard, Express, Same Day
- order_status: Delivered, Returned, Cancelled
- payment_method: payment channel; intentionally missing for a few rows
- shipping_days: simulated delivery duration; intentionally missing for a few rows
- unit_cost: estimated product cost per unit
- list_price: listed selling price per unit
- category: product category
- gross_sales: quantity × list price
- discount_amount: gross_sales × discount_pct
- net_sales: gross_sales − discount_amount
- estimated_cost: quantity × unit_cost
- profit: net_sales − estimated_cost

## customers.csv
customer_id, customer_name, city, state, customer_segment, signup_date

## products.csv
product_id, product_name, category, unit_cost, list_price

## Grain and limitations
Orders are order-line records with one product per row in this simplified sample. Shipping and status fields are simulated. Profit is estimated from unit cost and does not include overhead, tax, refunds or payment fees.
