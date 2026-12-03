# NovaCart SQL & Power BI Dashboard

An end-to-end data project for a fictional e-commerce store called **NovaCart**: a normalized SQL database built from scratch, populated with sample data, explored with 30+ analysis queries, and turned into an interactive Power BI dashboard.

## Overview

The project covers the full flow from raw data to insight:

1. **Database design** — 7 related tables with primary keys, foreign keys, unique constraints and check constraints.
2. **Sample data** — realistic test data inserted across all tables (customers, products, orders, order items, payments, reviews).
3. **Analysis** — 30+ SQL queries ranging from simple filters and aggregates to joins, subqueries, CTEs, window functions and reusable views.
4. **Dashboard** — a 4-page Power BI report built on top of the same data model.

## Project structure

```
.
├── 01_create_database.sql   # schema: tables, keys, constraints
├── 02_insert_data.sql       # sample data for all 7 tables
├── 03_queries.sql           # analysis queries and views
├── erd.png                  # entity relationship diagram
├── schema.png               # physical table schema
├── novacart_dashboard.pbix  # interactive Power BI dashboard
├── Dashboard/               # one screenshot per dashboard page
├── .gitignore
└── README.md
```

## Database schema

| Table | Description |
|---|---|
| `customers` | Store customers with contact details and join date |
| `categories` | Product categories |
| `products` | Products with price, category and stock quantity |
| `orders` | Orders placed by customers, with status |
| `orderitems` | Line items linking orders to products, with quantity and unit price |
| `payment` | One payment per order, with method and amount |
| `reviews` | Product reviews with a 1–5 rating |

Relationships: a customer places many orders, an order contains many products (through `orderitems`), an order has one payment, a product belongs to one category, and a customer reviews products.

See `erd.png` for the conceptual model and `schema.png` for the physical schema.

## Getting started

Run the scripts in order:

```sql
-- 1. create the database and tables
source 01_create_database.sql

-- 2. load the sample data
source 02_insert_data.sql

-- 3. run the analysis queries
source 03_queries.sql
```

## What the analysis covers

- **Basics** — filters, sorting, aggregates (`COUNT`, `AVG`, `MIN`, `MAX`, `SUM`) and null-safe totals
- **Joins** — customers with their orders, orders with their products, reviews with customer and product names
- **Subqueries** — customers spending above the average, products never ordered, products never reviewed, customers with more orders than average
- **CTEs** — monthly revenue and total spend per customer
- **Window functions** — ranking customers by spending and products by quantity sold, previous payment amount with `LAG`, running revenue total with a windowed `SUM`
- **Views** — reusable reporting views on top of the queries

## Dashboard

The Power BI report has four pages, connected to each other with navigation buttons.

### Home

![Home page](Dashboard/01_home.jpg)

A short intro to the project and the buttons that move between pages.

### Overview

![Overview page](Dashboard/02_overview.jpg)

Headline KPIs (total revenue, orders, units sold, rated products), revenue by month, revenue by category, and orders split by status.

### Products

![Products page](Dashboard/03_products.jpg)

Revenue by product, average rating and review count per product, and a product table you can filter.

### Orders

![Orders page](Dashboard/04_orders.jpg)

Order KPIs (delivered rate, open orders, cancelled orders), orders by status, payment amount by status, and average order value by status.

Open `novacart_dashboard.pbix` in Power BI Desktop to explore the report yourself.

## Data note

All customer names, emails, phone numbers and addresses in this project are **fictional sample data** created for demonstration purposes. No real personal data is included.
