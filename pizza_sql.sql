-- orders per day 

USE maven_pizza;

SELECT date, COUNT(order_id) AS q_orders

FROM orders
GROUP BY date
ORDER BY date;

-- orders per month 

SELECT
    DATE_FORMAT(date, '%Y-%m') AS mese,
    COUNT(*) AS orders_number
FROM orders
GROUP BY DATE_FORMAT(date, '%Y-%m')
ORDER BY mese;

-- orders per hour

SELECT
    DATE_FORMAT(time, '%H') AS hour,
    COUNT(*) AS orders_number
   
FROM orders
 
GROUP BY DATE_FORMAT(time, '%H')
ORDER BY hour;

-- pizzas per order

SELECT ROUND(SUM(quantity) / COUNT(DISTINCT order_id), 2) AS avg_pizzas_per_order
FROM order_details;


-- pizza type popular

SELECT 
COUNT(od.order_id) AS orders, pizza_type_id
FROM order_details as od

LEFT JOIN pizzas AS p
ON p.pizza_id = od.pizza_id

GROUP by p.pizza_type_id
ORDER BY orders DESC


-- money made per quarters / year 

SELECT 
YEAR(date) AS order_year,
MONTH(date) AS order_month,
QUARTER(date) AS order_quarter,
SUM(od.quantity * p.price) AS money
FROM orders as o

LEFT JOIN order_details as od
ON o.order_id = od.order_id

LEFT JOIN pizzas AS p
ON p.pizza_id = od.pizza_id

GROUP by order_year, order_quarter,order_month
ORDER BY order_year DESC


-- avg orders per quarter and monthly count 


USE maven_pizza;

SELECT
    MONTH(date) AS month_date,
    QUARTER(date) AS order_quarter,
    COUNT(*) AS q_orders,
    AVG(COUNT(*)) OVER (
        PARTITION BY QUARTER(date)
    ) AS avg_monthly_orders_in_quarter
FROM orders
GROUP BY MONTH(date), QUARTER(date)
ORDER BY month_date;


-- avg money got per order

SELECT
    ROUND(
        SUM(od.quantity * p.price) / COUNT(DISTINCT od.order_id),
        2
    ) AS avg_order_price
FROM order_details AS od
JOIN pizzas AS p
    ON p.pizza_id = od.pizza_id;