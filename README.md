# E-Commerce Sales Analysis Using SQL

## Overview
A company has customers buying a range of products, and management wants to understand its sales performance. This project uses SQL to answer the key business questions.

## Business Questions
1. How much revenue is the company generating?
2. Which products are selling the most?
3. Which city generates the highest sales?
4. Who are the most valuable customers?
5. Which product categories perform best?
6. How are monthly sales changing?
7. How many orders are cancelled or unpaid?

## Database Schema
| Table | Description |
|---|---|
| `customers` | Customer name and city |
| `products` | Product name, category and price |
| `orders` | Order date, order status and payment status |
| `order_items` | Products, quantities and sale prices in each order |

A `sales` view keeps only orders that are paid and not cancelled.

## SQL Concepts Used
Joins, aggregate functions, `GROUP BY`, views, `CASE`, common table expressions and window functions (`DENSE_RANK`, `LAG`, `SUM OVER`).

## Key Findings (sample data)
- Total revenue is ₹1,34,000 from 6 paid orders.
- T-Shirts sell the most units, while Laptops earn the most revenue.
- Chennai is the top city and Arun is the most valuable customer.
- Electronics contributes 86.57% of revenue.
- 1 order is cancelled and 1 is unpaid.

*The data is made up for demonstration, so these findings do not describe a real business.*

## How to Run
1. Install MySQL 8 or later.
2. Run `ecommerce_sales_analysis.sql` in MySQL Workbench or the command line.
3. Review the result of each query.

## Future Improvements
- Use a larger dataset.
- Build a Power BI or Tableau dashboard.
