
CREATE DATABASE SQL_PROJECT

USE SQL_PROJECT

SELECT * FROM fact_sales
SELECT * FROM dim_customers
SELECT * FROM dim_products

SELECT
YEAR(order_date) AS order_year,
SUM(CAST(sales_amount AS FLOAT)) as total_sales,
COUNT(DISTINCT customer_key) as total_cust,
SUM(CAST(quantity AS INT)) AS total_qty
FROM
fact_sales
WHERE
order_date IS NOT NULL AND YEAR(order_date) != 1900
GROUP BY
YEAR(order_date)
ORDER BY
YEAR(order_date)

SELECT
order_year,
order_month,
total_sales,
SUM(total_sales) OVER (PARTITION BY order_year ORDER BY total_sales) as running_total
FROM
(
SELECT
YEAR(order_date) AS order_year,
MONTH(order_date) AS order_month,
SUM(CAST(sales_amount AS FLOAT)) as total_sales
FROM
fact_sales
WHERE
order_date IS NOT NULL AND YEAR(order_date) != 1900
GROUP BY
YEAR(order_date),MONTH(order_date)
) running_sales
ORDER BY
order_year

WITH product_sales AS 
(
SELECT
YEAR(T1.order_date) AS order_year,
T2.product_name,
SUM(CAST(T1.sales_amount AS FLOAT)) AS current_sales
FROM
fact_sales T1
LEFT JOIN dim_products T2 ON T1.product_key = T2.product_key
WHERE YEAR(T1.order_date) != 1900
GROUP BY
YEAR(order_date), T2.product_name
)
SELECT
order_year,
product_name,
current_sales,
AVG(current_sales) OVER (PARTITION BY product_name) AS avg_sales,
current_sales - AVG(current_sales) OVER (PARTITION BY product_name) AS deviation,
CASE WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'above_avg'
	 WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'below_avg'
	 ELSE 'avg'
END AS category,
current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS previous_year_sales,
CASE WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'
	 WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease'
	 ELSE 'No change'
	 END AS Py_comparison
FROM
product_sales
ORDER BY
product_name, order_year

WITH Category_sales AS (
SELECT
category,
SUM(CAST(sales_amount AS INT)) AS total_sales
FROM
fact_sales T1
LEFT JOIN dim_products T2 ON T1.product_key = T2.product_key
GROUP BY
category)

SELECT
category,
total_sales,
SUM(total_sales) OVER() AS Overall_Sales,
ROUND((CAST(total_sales AS FLOAT) / SUM(total_sales) OVER()) * 100,2) AS Percenatge
FROM
Category_sales
ORDER BY
Percenatge DESC

WITH Range_table AS (
SELECT
product_key,
product_name,
category,
CASE WHEN COST < 100 THEN 'BELOW 100'
	 WHEN COST BETWEEN 100 AND 500 THEN '100 - 500'
	 WHEN COST BETWEEN 501 AND 1000 THEN '501 - 1000'
	 ELSE 'ABOVE 1000'
	 END AS cost_range
FROM
dim_products)

SELECT
cost_range,
COUNT(product_key) AS Total_products
FROM
Range_table
GROUP BY
cost_range
ORDER BY
Total_products DESC

WITH Customer_span AS (
SELECT
T1.customer_key,
SUM(CAST(sales_amount AS INT)) AS total_spending,
MIN(order_date) as first_order,
MAX(order_date) as last_order,
DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS duration
FROM
fact_sales T1
LEFT JOIN dim_customers T2 ON T1.customer_key = T2.customer_key
GROUP BY
T1.customer_key)

SELECT
customer_segment,
COUNT(customer_key) AS total_cust
FROM (
	SELECT
	customer_key,
	total_spending,
	duration,
	CASE WHEN duration >= 12 AND total_spending > 5000 THEN 'vip_customer'
		 WHEN duration >= 12 AND total_spending <= 5000 THEN 'regular_customer'
		 ELSE 'new_customer'
		 END AS customer_segment
	FROM
	Customer_span) T3
GROUP BY
customer_segment
ORDER BY
total_cust DESC


CREATE VIEW Customer_report AS
WITH table1 AS (
SELECT
T1.order_number,
T1.order_date,
T1.quantity,
T1.product_key,
T1.sales_amount,
T2.customer_key,
T2.customer_number,
CONCAT(T2.first_name,' ', T2.last_name) AS customer_name,
DATEDIFF(YEAR,T2.birthdate,GETDATE()) AS age
FROM
fact_sales T1
LEFT JOIN dim_customers T2 ON T1.customer_key = T2.customer_key
WHERE
T1.order_date IS NOT NULL)

SELECT
customer_key,
customer_name,
total_orders,
total_products,
total_qty,
total_spending,
CASE WHEN duration >= 12 AND total_spending > 5000 THEN 'vip_customer'
	 WHEN duration >= 12 AND total_spending <= 5000 THEN 'regular_customer'
	 ELSE 'new_customer'
	 END AS customer_segment,
CASE WHEN age < 20 THEN 'Under 20'
	 WHEN age BETWEEN 20 AND 40 THEN '20-40'
	 WHEN age BETWEEN 41 AND 60  THEN '41-60'
	 ELSE 'ABOVE 60'
	 END AS age_group
FROM (
SELECT
customer_key,
customer_name,
age,
COUNT( DISTINCT order_number) AS total_orders,
COUNT( DISTINCT product_key) AS total_products,
SUM(CAST(sales_amount AS INT)) AS total_spending,
SUM(CAST(quantity AS INT)) AS total_qty,
MIN(order_date) as first_order,
MAX(order_date) as last_order,
DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS duration
FROM
table1
GROUP BY
customer_key, customer_name, age ) T3


WITH table2 AS (
SELECT 
customer_key,
T2.product_key,
product_id,
product_name,
order_date,
order_number,
category,
subcategory,
cost,
sales_amount,
quantity
FROM
dim_products T1
LEFT JOIN fact_sales T2 ON T1.product_key = T2.product_key
WHERE
order_date IS NOT NULL)

SELECT
product_key,
product_name,
category,
subcategory,
COUNT( DISTINCT order_number) AS total_orders,
SUM(CAST(sales_amount AS INT)) AS total_sales,
SUM(CAST(quantity AS INT)) AS total_qty,
MIN(order_date) as first_order,
MAX(order_date) as last_order,
DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
FROM 
table2 
GROUP BY
product_key,
product_name,
category,
subcategory