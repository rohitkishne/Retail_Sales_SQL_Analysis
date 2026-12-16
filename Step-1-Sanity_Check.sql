-- Step:1 - Sanity Check

SELECT count(*) FROM orders o;

SELECT count(*) FROM products p ;

SELECT count(*) FROM order_items oi ;

SELECT count(*) FROM users u ;

SELECT count(*) FROM payments p ;


-- Identify order-total mismatch
with mismatch as (
	SELECT 	
		o.order_id 
	FROM orders o 
	join order_items oi 
	on o.order_id = oi.order_id 
	group by o.order_id , o.amount 
	having o.amount<>SUM(oi.amount)
)
select
	order_id as mismatch_order
FROM mismatch 
Union ALL 
select 0 as mismatch_order
where not exists (
	select 1 from mismatch
)

