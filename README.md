# Retail Business Intelligence & Sales Performance Analytics (MySQL)

## Dataset
Synthetic practice dataset covering 2024-2025.
- customers: 500 rows
- products: 20 rows
- stores: 8 rows
- employees: 24 rows
- orders: 2,600 rows
- order_items: multiple line items per order
- payments: 2,600 rows

## Load order
1. Run `schema.sql` in MySQL Workbench.
2. Import CSVs in this order: customers, products, stores, employees, orders, order_items, payments.
3. For each CSV, use MySQL Workbench Table Data Import Wizard and map columns by header.
4. Validate counts with `SELECT COUNT(*) FROM table_name;`.

## Important
This is fictional synthetic data for portfolio practice, not real company data.
For core sales KPIs, generally filter `orders.order_status = 'Completed'`.
Do not count Cancelled orders as sales. Decide and document how returns and refunds are treated in each metric.
