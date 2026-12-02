drop database olist_db;
create database olist_db;
USE olist_db; 
SHOW TABLES;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;



SELECT 'orders' AS tbl, COUNT(*) AS cnt FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews;
select order_id ,count(*) from orders 
group by order_id 
having count(*) > 1;

select count(*) from products where product_category_name is null;

ALTER TABLE orders
  MODIFY order_id VARCHAR(50),
  MODIFY customer_id VARCHAR(50),
  MODIFY order_purchase_timestamp DATETIME,
  MODIFY order_approved_at DATETIME,
  MODIFY order_delivered_carrier_date DATETIME,
  MODIFY order_delivered_customer_date DATETIME,
  MODIFY order_estimated_delivery_date DATETIME;

ALTER TABLE customers MODIFY customer_id VARCHAR(50);
ALTER TABLE products  MODIFY product_id VARCHAR(50);
ALTER TABLE sellers   MODIFY seller_id VARCHAR(50);
ALTER TABLE order_items
  MODIFY order_id VARCHAR(50),
  MODIFY product_id VARCHAR(50),
  MODIFY seller_id VARCHAR(50);
ALTER TABLE payments MODIFY order_id VARCHAR(50);
ALTER TABLE reviews  MODIFY order_id VARCHAR(50);
ALTER TABLE category_translation MODIFY product_category_name VARCHAR(100);

-- Primary keys (a unique ID for each row)
ALTER TABLE customers ADD PRIMARY KEY (customer_id);
ALTER TABLE orders    ADD PRIMARY KEY (order_id);
ALTER TABLE products  ADD PRIMARY KEY (product_id);
ALTER TABLE sellers   ADD PRIMARY KEY (seller_id);
ALTER TABLE order_items ADD PRIMARY KEY (order_id, order_item_id);
ALTER TABLE payments    ADD PRIMARY KEY (order_id, payment_sequential);
ALTER TABLE category_translation ADD PRIMARY KEY (product_category_name);

-- Foreign keys (the relationships)
ALTER TABLE orders ADD FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE order_items ADD FOREIGN KEY (order_id) REFERENCES orders(order_id);
ALTER TABLE order_items ADD FOREIGN KEY (product_id) REFERENCES products(product_id);
ALTER TABLE order_items ADD FOREIGN KEY (seller_id) REFERENCES sellers(seller_id);
ALTER TABLE payments ADD FOREIGN KEY (order_id) REFERENCES orders(order_id);
select * from sellers;
SELECT COUNT(DISTINCT seller_id) FROM order_items;
#1)
SELECT
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(i.price), 2) AS total_revenue,
  ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN order_items i ON o.order_id = i.order_id;

# 2)monthly wise revenue
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
       ROUND(SUM(i.price), 2) AS revenue
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
GROUP BY month
ORDER BY month;

-- 3)top 10 product revenue 

SELECT COALESCE(t.product_category_name_english, 'unknown') AS category,
       ROUND(SUM(i.price), 2) AS revenue
FROM order_items i
JOIN products p ON i.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

# 4)top 10 customers state revenue
SELECT c.customer_state, ROUND(SUM(i.price), 2) AS revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items i ON o.order_id = i.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;


#5)# top 10 sellers with ranking

SELECT seller_id, revenue,
       RANK() OVER (ORDER BY revenue DESC) AS rnk
FROM (
  SELECT seller_id, ROUND(SUM(price), 2) AS revenue
  FROM order_items
  GROUP BY seller_id
) s
ORDER BY rnk
LIMIT 10;

#6.)Running total of revenue (CTE + window function)
WITH monthly AS (
  SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
         SUM(i.price) AS revenue
  FROM orders o
  JOIN order_items i ON o.order_id = i.order_id
  GROUP BY month
)
SELECT month, ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM monthly;

#7)Late delivery and review score

SELECT
  CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
       THEN 'Late' ELSE 'On time' END AS delivery_status,
  COUNT(*) AS reviews,
  ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;

#8)Payment methods
SELECT payment_type, COUNT(*) AS payments,
       ROUND(SUM(payment_value), 2) AS total_value
FROM payments
GROUP BY payment_type
ORDER BY total_value DESC;