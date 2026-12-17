--Step-2: Business Questions and Queries

--1. Total Revenue (Delivered Orders)
SELECT
	o.order_id, sum(o.amount) as revenue
FROM orders o
where o.status = 'Delivered'
GROUP BY o.order_id 

=====================================================================================================

--2. Top-Performing Products
SELECT 
	p.product_name, p.category, sum(oi.amount) as revenue
FROM order_items oi 
JOIN products p 
ON oi.product_id = p.product_id 
JOIN orders o 
on oi.order_id = o.order_id 
where o.status = 'Delivered'
GROUP BY p.product_name, p.category 
ORDER BY revenue desc
LIMIT 10;

=====================================================================================================

--3. Repeat Order Customer

SELECT 
	o.user_id, u.name, COALESCE(NULLIF(u.city,''),'Unknown') as city, count(o.order_id) as total_orders
FROM orders o 
JOIN users u 
ON o.user_id = u.user_id 
WHERE o.status = 'Delivered'
GROUP BY o.user_id, u.name, u.city  
HAVING count(o.order_id) > 1
ORDER BY total_orders DESC;

=====================================================================================================

--4. Monthly Sales
SELECT 
	STRFTIME('%Y-%m', o.order_date ) as month, sum(o.amount) as sales_revenue
FROM orders o 
WHERE o.status = 'Delivered'
group by 1;

=====================================================================================================

--5. Average Order Value
SELECT 
	Round(AVG(o.amount),2) as avg_order_value
FROM orders o
WHERE o.status = 'Delivered'

=====================================================================================================

--6. Customer Purchase patterns
--a) Payment Method

SELECT 
	p.payment_method, COUNT(*) as transactions, SUM(p.amount) as payment_amount
FROM payments p 
GROUP BY p.payment_method 
ORDER BY payment_amount desc;

=====================================================================================================

--b) Repeat order in how many days - overall
WITH rpt_order AS (
	SELECT 
		o.user_id, o.order_date as order_date,
		Lag(o.order_date) OVER (PARTITION BY o.user_id ORDER BY o.order_date) as prev_date
	FROM orders o 
	WHERE o.status = 'Delivered'
)
SELECT 
	ROUND(AVG(order_date - prev_date),1) as avg_days__between_orders
FROM rpt_order 
WHERE prev_date IS NOT NULL;

=====================================================================================================

--c) Repeat order in how many days - Individual User AVG Days
WITH repeat_order AS (
	SELECT 
		o.user_id, u.name, COALESCE(NULLIF(u.city,''),'Unknown') as city, o.order_date as order_date,
		LAG(o.order_date) OVER(PARTITION BY o.user_id ORDER BY o.order_date) as prev_date
	FROM orders o 
	JOIN users u
	ON o.user_id = u.user_id 
	WHERE o.status = 'Delivered'
)
SELECT 
	user_id, name, city,
	ROUND(AVG(order_date - prev_date),1) as avg_days_between_orders
FROM repeat_order 
WHERE prev_date IS NOT NULL
GROUP BY user_id, name , city 

=====================================================================================================

--7. Category Comparison
WITH cat_compare AS (
	SELECT 
		p.category as category, SUM(oi.amount) as revenue
	FROM order_items oi 
	JOIN products p 
	ON oi.product_id = p.product_id 
	JOIN orders o 
	ON oi.order_id = o.order_id 
	WHERE o.status = 'Delivered'
	GROUP BY p.category 
)
SELECT
	category, revenue ,
	ROUND(100.0 * revenue / SUM(revenue) OVER (),1) as share_pct
FROM cat_compare 
ORDER BY revenue DESC;




























