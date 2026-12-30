CREATE DATABASE IF NOT EXISTS ecommerce_analysis;
USE ecommerce_analysis;
CREATE TABLE customers (
customer_id INT PRIMARY KEY,
customer_name VARCHAR(100) NOT NULL,
city VARCHAR(50) NOT NULL
);

CREATE TABLE products (
product_id INT PRIMARY KEY,
product_name VARCHAR(100) NOT NULL,
category VARCHAR(50) NOT NULL,
price DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
order_id INT PRIMARY KEY,
customer_id INT NOT NULL,
order_date DATE NOT NULL,
order_status VARCHAR(20) NOT NULL,
payment_status VARCHAR(20) NOT NULL,
FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,   -- price at the time of sale
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers VALUES
(1,'Arun','Chennai'),(2,'Priya','Bengaluru'),(3,'Rahul','Mumbai'),
(4,'Sneha','Chennai'),(5,'Vikram','Delhi');

INSERT INTO products VALUES
(101,'Laptop','Electronics',55000),(102,'Headphones','Electronics',2000),
(103,'Office Chair','Furniture',7000),(104,'T-Shirt','Clothing',500),
(105,'Running Shoes','Footwear',3000);

INSERT INTO orders VALUES
(1001,1,'2026-09-05','Delivered','Paid'),
(1002,2,'2026-09-18','Delivered','Paid'),
(1003,3,'2026-10-02','Cancelled','Refunded'),
(1004,4,'2026-10-21','Delivered','Paid'),
(1005,1,'2026-11-09','Delivered','Paid'),
(1006,5,'2026-11-25','Shipped','Unpaid'),
(1007,2,'2026-12-03','Delivered','Paid'),
(1008,3,'2026-12-15','Delivered','Paid');

INSERT INTO order_items VALUES
(1001,101,1,55000),(1001,102,2,2000),(1002,103,1,7000),(1003,101,1,55000),
(1004,104,4,500),(1004,105,1,3000),(1005,102,1,2000),(1006,103,2,7000),
(1007,105,2,3000),(1008,101,1,55000);

CREATE VIEW sales AS
SELECT o.order_id, o.customer_id, o.order_date, i.product_id,
       i.quantity, i.quantity * i.unit_price AS revenue
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
WHERE o.payment_status = 'Paid' AND o.order_status <> 'Cancelled';

SELECT SUM(revenue) AS total_revenue,
       COUNT(DISTINCT order_id) AS paid_orders,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM sales;

SELECT p.product_name, SUM(s.quantity) AS units_sold, SUM(s.revenue) AS revenue
FROM sales s JOIN products p ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC, revenue DESC
LIMIT 10;

SELECT c.city, SUM(s.revenue) AS revenue
FROM sales s JOIN customers c ON c.customer_id = s.customer_id
GROUP BY c.city
ORDER BY revenue DESC;

SELECT c.customer_id, c.customer_name,
       COUNT(DISTINCT s.order_id) AS orders_count,
       SUM(s.revenue) AS total_spent,
       DENSE_RANK() OVER (ORDER BY SUM(s.revenue) DESC) AS spend_rank
FROM sales s JOIN customers c ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC
LIMIT 10;

SELECT p.category, SUM(s.quantity) AS units_sold, SUM(s.revenue) AS revenue,
       ROUND(100 * SUM(s.revenue) / SUM(SUM(s.revenue)) OVER (), 2) AS revenue_pct
FROM sales s JOIN products p ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY revenue DESC;

WITH monthly AS (
  SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month, SUM(revenue) AS revenue
  FROM sales
  GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT sales_month, revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY sales_month))
             / LAG(revenue) OVER (ORDER BY sales_month), 2) AS mom_change_pct
FROM monthly
ORDER BY sales_month;

SELECT COUNT(*) AS total_orders,
       SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
       SUM(CASE WHEN payment_status = 'Unpaid' THEN 1 ELSE 0 END) AS unpaid,
       SUM(CASE WHEN order_status = 'Cancelled' OR payment_status = 'Unpaid'
                THEN 1 ELSE 0 END) AS cancelled_or_unpaid
FROM orders;
