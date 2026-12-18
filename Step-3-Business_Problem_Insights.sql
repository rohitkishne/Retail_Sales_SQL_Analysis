--1. Funnel Analysis - Business Question - Finding the customer drop off points ?
WITH user_steps AS (
	SELECT 
		MAX(CASE WHEN event_name='login' THEN 1 ELSE 0 END) AS logged,
		MAX(CASE WHEN event_name='view' THEN 1 ELSE 0 END) AS viewed,
		MAX(CASE WHEN event_name='add_to_cart' THEN 1 ELSE 0 END) AS carted,
		MAX(CASE WHEN event_name='purchase' THEN 1 ELSE 0 END) AS purchase		
	FROM events e 
	GROUP BY e.user_id 
)
SELECT 
	SUM(logged) as logged,
	SUM(viewed) as viewed,
	SUM(carted) as carted,
	SUM(purchase) as purchased,
	ROUND(100.0 * SUM(carted ) / SUM(viewed ) ,1) AS view_to_cart_pct,
	ROUND(100.0 * SUM(purchase ) / SUM(carted ) ,1) AS cart_to_purchase_pct,
	ROUND(100.0 * SUM(purchase ) / SUM(viewed ) ,1) AS overall_pct
FROM user_steps;

--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--2. Retention - Business Question - How many user active in particular month have come again in next month or not ?

WITH monthly_users AS (
	SELECT 
		Distinct o.user_id , STRFTIME('%Y-%m', o.order_date ) as month
	FROM orders o 
	WHERE o.status = 'Delivered'
)
SELECT 
	m1."month",
	COUNT(DISTINCT m1.user_id) as active_users,
	COUNT(DISTINCT m2.user_id) as retained_next_month_users,
	ROUND(100.0 * COUNT(DISTINCT m2.user_id ) / COUNT(DISTINCT m1.user_id),1) as retention_pct
FROM monthly_users m1
JOIN monthly_users m2
ON m1.user_id = m2.user_id 
AND m2."month" = STRFTIME('%Y-%m',m1."month" || "-01", "+1 month")
GROUP BY m1.month
ORDER BY m1.month

--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--3. Cohort - Business Question - How is the behaviour of customers in time period of 3 months, are they following the upcoming months as active users or not?


WITH first_order AS (
	SELECT 
		o.user_id, 
		STRFTIME("%Y-%m", MIN(o.order_date)) as cohort_month
	FROM orders o 
	WHERE o.status = 'Delivered'
	GROUP BY o.user_id 
),
activity AS (
	SELECT 
		DISTINCT o.user_id, STRFTIME("%Y-%m", o.order_date ) as active_month 
	FROM orders o 
	WHERE o.status = 'Delivered'
),
cohort_data AS (
	SELECT
		fo.cohort_month, a.user_id,
		(
    (CAST(STRFTIME('%Y', a.active_month || '-01') AS INTEGER) -
     CAST(STRFTIME('%Y', fo.cohort_month || '-01') AS INTEGER)) * 12
    +
    (CAST(STRFTIME('%m', a.active_month || '-01') AS INTEGER) -
     CAST(STRFTIME('%m', fo.cohort_month || '-01') AS INTEGER))
	) AS month_no
	FROM first_order fo
	JOIN activity a
	ON fo.user_id = a.user_id 
)
SELECT 
	cohort_month,
	COUNT(DISTINCT CASE WHEN month_no = 0 THEN user_id END) AS users,
	ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_no = 1 THEN user_id END) / COUNT(DISTINCT CASE WHEN month_no = 0 THEN user_id END),1) as m1_pct,
	ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_no = 2 THEN user_id END) / COUNT(DISTINCT CASE WHEN month_no = 0 THEN user_id END),1) as m2_pct,
	ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_no = 3 THEN user_id END) / COUNT(DISTINCT CASE WHEN month_no = 0 THEN user_id END),1) as m3_pct
FROM cohort_data 
GROUP BY cohort_month 
ORDER BY cohort_month;

--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--4.Growth Analysis - MOM and running Total - Business Question - What is the Growth on Monthly basis and Finding the Running Total' ?

WITH monthly AS (
	SELECT 
		STRFTIME('%Y-%m', o.order_date ) AS month, SUM(o.amount ) AS revenue
	FROM orders o 
	WHERE o.status = 'Delivered'
	Group BY 1
)
SELECT 
	month, revenue,
	LAG(revenue ) OVER (ORDER BY month) as prev_month,
	(ROUND(100.0 * (revenue - LAG(revenue ) OVER (ORDER BY month))/LAG(revenue ) OVER (Order by month),1) || '%') as mom_growth_pct,
	SUM(revenue) OVER (ORDER BY "month" ) as running_total
FROM monthly 

--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--5. New vs Returning Customers - Business Question - From where the growth is favouring to business either from new comers or returnees?

WITH ranked AS (
	SELECT 
		o.user_id , o.order_date, o.order_id,
		ROW_NUMBER() OVER (PARTITION BY o.user_id ORDER BY o.order_date, o.order_id ) AS order_no
	FROM orders o 
	WHERE o.status = 'Delivered'
)
SELECT
	STRFTIME("%Y-%m", order_date ) AS month,
	SUM(CASE WHEN order_no = 1 THEN 1 ELSE 0 END ) as new_customer,
	SUM(CASE WHEN order_no > 1 THEN 1 ELSE 0 END ) as returnee_customer
FROM ranked 
GROUP BY 1
ORDER BY 1;

--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--6. Repeat Rate and Churn - Business Question - How many users purchased again and How many left ? 
-- Note - Definition of churn is based on business, so need to confirm first. Usually it takes as 90 Days. So here I am using 90 Days churn definition.

WITH customer AS (
	SELECT 
		o.user_id, COUNT(*) AS order_cnt, MAX(o.order_date) AS last_date 
	FROM orders o 
	WHERE o.status = 'Delivered'
	GROUP BY 1
)
SELECT 
	COUNT (*) as total_users,
	ROUND(100.0 * SUM(CASE WHEN order_cnt > 1 THEN 1 ELSE 0 END) / COUNT(*),1) AS repeat_rate_pct,
	ROUND(100.0 * SUM(CASE WHEN JULIANDAY('now') - JULIANDAY(last_date) > 90 THEN 1 ELSE 0 END) / COUNT(*),1) AS churn_rate_pct
FROM customer;

--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--7. DAU/MAU (Stickiness) - Business Question - Finding the regular users active on app or website? 

WITH daily AS (
	SELECT 
		STRFTIME("%d", e.event_time ) as day,
		STRFTIME('%m', e.event_time ) as month,
		COUNT(DISTINCT user_id) as dau
	FROM events e 
	GROUP BY 1,2
),
monthly AS (
	SELECT 
		STRFTIME('%m', e.event_time ) as month, 
		COUNT(DISTINCT e.user_id ) as mau
	FROM events e 
	GROUP BY 1	
)
SELECT 
	m."month" , 
	ROUND(AVG(d.dau),1) as avg_dau, m.mau,
	ROUND(100.0 * AVG(d.dau) / m.mau,1) AS stickiness_pct
FROM monthly m
JOIN daily d
on m."month" = d."month" 
GROUP BY m.month, m.mau 


--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--8. ABC Analysis - Business Question - Divide the products as per their revenue for better stocking and focus on main revenue drifting product. 

WITH revenue AS (
	SELECT 
		oi.product_id, SUM(oi.amount ) AS revenue
	FROM order_items oi 
	JOIN orders o 
	ON oi.order_id = o.order_id 
	WHERE o.status = 'Delivered'
	GROUP BY oi.product_id 
),
cummulative AS (
	SELECT 
		product_id, revenue,
		SUM(revenue) OVER (ORDER BY revenue DESC, product_id ) AS running_rev,
		SUM(revenue) OVER () AS total_rev
	FROM revenue 
)
SELECT 
	product_id , revenue ,
	ROUND(100.0 * running_rev / total_rev ,1) AS cumm_pct,
	CASE 
		WHEN running_rev * 1.0 / total_rev <= 0.70 THEN 'A'
		WHEN running_rev * 1.0 / total_rev <= 0.90 THEN 'B'
		ELSE 'C'
	END AS class
FROM cummulative
ORDER BY revenue DESC;


--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--9. RFM Analysis - Business Question - Divide the customers into different category for Marketing Campaign.

WITH base AS (
	SELECT 
		o.user_id,
		MAX(o.order_date ) AS last_order,
		COUNT(*) AS frequency,
		SUM(o.amount) as monetary
	FROM orders o 
	WHERE o.status = 'Delivered'
	GROUP BY o.user_id 
),
scored AS (
	SELECT 
		user_id,
		CAST(JULIANDAY('now') - JULIANDAY(last_order) as INTEGER) AS recency_days,
		frequency , monetary ,
		NTILE(4) OVER (ORDER BY last_order ASC, user_id) as r,
		NTILE(4) OVER (ORDER BY frequency ASC, user_id) as f,
		NTILE(4) OVER (ORDER BY monetary ASC, user_id) as m
	FROM base 
)
SELECT
	user_id, recency_days, frequency , monetary , r, f, m,
	CASE 
		WHEN r >= 3 AND f >= 3 AND m >= 3 THEN 'Champion'
		WHEN r <= 2 AND f >= 3 THEN 'At Risk'
		WHEN r <= 2 AND f <= 2 THEN 'Lost'
		ELSE 'Regular'
	END AS customer_segment
FROM scored
ORDER BY monetary DESC;



--=====================================================================================XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX==============================================================================

--10. Customer Lifetime Value (LTV) - Business Question - How much customers overall avg orders and avg total spending so far?

WITH per_customer AS (
	SELECT 
		o.user_id , COUNT(*) AS orders, SUM(o.amount) as total_spend
	FROM orders o 
	WHERE o.status = 'Delivered'
	GROUP BY o.user_id 
)
SELECT 
	COUNT(*) as customers, 
	ROUND(AVG(total_spend),0) as avg_ltv,
	ROUND(AVG(orders),2) AS avg_orders
FROM per_customer;

















