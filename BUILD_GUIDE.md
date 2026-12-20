# Power BI build guide

## Import
1. Run `python/clean_data.py` from the project root.
2. In Power BI Desktop, Get Data > Text/CSV > `data/processed/orders_clean.csv`.
3. Import `customers.csv` and `products.csv` as dimensions.
4. Create a Date table and mark it as the Date table.

## Model
Use a star-schema style model:
- Orders (fact): one row per order line in this starter.
- Customers (dimension): one row per customer.
- Products (dimension): one row per product.
- Date (dimension): one row per calendar date.

Relationships:
- Customers[customer_id] 1 -> * Orders[customer_id]
- Products[product_id] 1 -> * Orders[product_id]
- Date[Date] 1 -> * Orders[order_date]

## Pages
1. Executive Overview: Net Sales, Profit, Margin, Orders, AOV; monthly trend; sales by category.
2. Customer Insights: revenue by segment, repeat customers, top customers, city/state map or bar chart.
3. Product & Discount: category/product revenue and profit; discount band analysis.
4. Operations: shipping mode, average shipping days, delivered/returned/cancelled order mix.

## Slicers
Date, state, city, category, customer segment, shipping mode.

## DAX
Copy measures from `measures.dax`. Validate filter behavior and date relationships.
Important: this is a learning dataset with generated sample records; all business insights must be calculated from the data, not invented.
