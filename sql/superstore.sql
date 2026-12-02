SELECT 
    COUNT(*) AS total_rows_after_join
FROM sales s
LEFT JOIN dim_customers c ON s.customer_id = c.customer_id;

SELECT 
    s.order_id,
    s.sales,
    c.customer_name,
    c.segment
FROM sales s
LEFT JOIN dim_customers c ON s.customer_id = c.customer_id
LIMIT 5;

CREATE TABLE dim_products AS
SELECT DISTINCT 
    product_id, 
    category, 
    sub_category
FROM sales;

SELECT COUNT(*) as total_rows, COUNT(DISTINCT product_id) as unique_ids 
FROM dim_products;

-- Шаг 1: Создаем временную таблицу (CTE) с непрерывными датами
WITH date_series AS (
    SELECT generate_series('2014-01-01'::date, '2017-12-31'::date, '1 day'::interval)::date AS date
)

-- Шаг 2: Делаем SELECT из этой временной таблицы
SELECT 
    date,
    EXTRACT(YEAR FROM date) AS year,
    EXTRACT(MONTH FROM date) AS month_num,
    TO_CHAR(date, 'Month') AS month_name,
    EXTRACT(QUARTER FROM date) AS quarter,
    TO_CHAR(date, 'Day') AS day_of_week
FROM date_series;


CREATE TABLE dim_date AS
WITH date_series AS (
    SELECT generate_series('2014-01-01'::date, '2017-12-31'::date, '1 day'::interval)::date AS date
)
SELECT 
    date,
    EXTRACT(YEAR FROM date) AS year,
    EXTRACT(MONTH FROM date) AS month_num,
    TO_CHAR(date, 'Month') AS month_name,
    EXTRACT(QUARTER FROM date) AS quarter,
    TO_CHAR(date, 'Day') AS day_of_week
FROM date_series;

SELECT COUNT(*) FROM dim_date;


select product_id,
	product_name,
	sum(sales) as total_revenue
	from sales
	group by product_id,product_name
	order by total_revenue DESC

with product_abc as (
	select product_id,
	product_name,
	sum(sales) as total_revenue
	from sales
	group by product_id,product_name
	order by total_revenue DESC
)
select product_id,
product_name, 
total_revenue, 
SUM(total_revenue) OVER (ORDER BY total_revenue DESC) as running_total,
round((SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / SUM(total_revenue) OVER ()) * 100,2) as running_share_pct,
case when round((SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / SUM(total_revenue) OVER ()) * 100,2) <= 80 then  'A'
when round((SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / SUM(total_revenue) OVER ()) * 100,2) > 80 AND round((SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / SUM(total_revenue) OVER ()) * 100,2) <= 95 then 'B'
else 'C'
end
from product_abc 

with customer_abc as (
	select customer_id,
	customer_name,
	sum(sales) as total_revenue
	from sales
	group by customer_id,customer_name
	order by total_revenue DESC
),
calc_shares as (
select customer_id,
	customer_name,
	total_revenue,
	SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total,
	ROUND((SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / SUM(total_revenue) OVER ()) * 100, 2) AS running_share_pct
    FROM customer_abc
	
)
select customer_id,
customer_name, 
total_revenue, 
running_total,
running_share_pct,

CASE 
        WHEN running_share_pct <= 80 THEN 'A'
        WHEN running_share_pct > 80 AND running_share_pct <= 95 THEN 'B'
        ELSE 'C'
    END AS abc_category
from calc_shares 


with customer_abc as (
	select customer_id,
	customer_name,
	sum(sales) as total_revenue
	from sales
	group by customer_id,customer_name
	order by total_revenue DESC
),
calc_shares as (
select customer_id,
	customer_name,
	total_revenue,
	SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total,
	ROUND((SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / SUM(total_revenue) OVER ()) * 100, 2) AS running_share_pct
    FROM customer_abc
	
)
select customer_id,
customer_name, 
total_revenue, 
running_total,
running_share_pct
from calc_shares 
where running_share_pct <= 80 


with customer_abc as (
	select customer_id,
	customer_name,
	sum(sales) as total_revenue
	from sales
	group by customer_id,customer_name
	order by total_revenue DESC
),
calc_shares as (
select customer_id,
	customer_name,
	total_revenue,
	SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total,
	ROUND((SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / SUM(total_revenue) OVER ()) * 100, 2) AS running_share_pct
    FROM customer_abc
	
), customer_share as (
select customer_id,
customer_name, 
total_revenue, 
running_total,
running_share_pct
from calc_shares 
where running_share_pct <= 80 
)

select count(*) from customer_share