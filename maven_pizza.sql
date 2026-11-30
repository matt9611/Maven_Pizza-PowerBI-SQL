USE maven_pizza;

-- Crea le tabelle
-- IF NOT EXISTS evita un errore se le hai già create.

CREATE TABLE IF NOT EXISTS pizza_types (
    pizza_type_id VARCHAR(50) PRIMARY KEY,
    name          VARCHAR(100),
    category      VARCHAR(50),
    ingredients   TEXT
);

CREATE TABLE IF NOT EXISTS pizzas (
    pizza_id      VARCHAR(50) PRIMARY KEY,
    pizza_type_id VARCHAR(50),
    size          VARCHAR(10),
    price         DECIMAL(6,2),
    FOREIGN KEY (pizza_type_id)
        REFERENCES pizza_types(pizza_type_id)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    `date`   DATE,
    `time`   TIME
);

CREATE TABLE IF NOT EXISTS order_details (
    order_details_id INT PRIMARY KEY,
    order_id         INT,
    pizza_id         VARCHAR(50),
    quantity         INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (pizza_id) REFERENCES pizzas(pizza_id)
);


-- Importa i CSV
-- L'ordine rispetta i collegamenti tra le tabelle.

USE maven_pizza;

-- pizza_types.csv è in Windows-1252
LOAD DATA LOCAL INFILE 'C:/Users/matt9/Downloads/Pizza+Place+Sales/pizza_sales/pizza_types.csv'
INTO TABLE pizza_types
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(pizza_type_id, name, category, ingredients);

-- pizzas.csv è in UTF-8
LOAD DATA LOCAL INFILE 'C:/Users/matt9/Downloads/Pizza+Place+Sales/pizza_sales/pizzas.csv'
INTO TABLE pizzas
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(pizza_id, pizza_type_id, size, price);

-- orders.csv è in UTF-8; le date sono YYYY-MM-DD
LOAD DATA LOCAL INFILE 'C:/Users/matt9/Downloads/Pizza+Place+Sales/pizza_sales/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(order_id, @order_date, @order_time)
SET
    `date` = STR_TO_DATE(@order_date, '%Y-%m-%d'),
    `time` = STR_TO_DATE(@order_time, '%H:%i:%s');

-- order_details.csv è in UTF-8
LOAD DATA LOCAL INFILE 'C:/Users/matt9/Downloads/Pizza+Place+Sales/pizza_sales/order_details.csv'
INTO TABLE order_details
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(order_details_id, order_id, pizza_id, quantity);


USE maven_pizza;

CREATE TEMPORARY TABLE orders_stage (
    order_id INT,
    order_date_text VARCHAR(20),
    order_time_text VARCHAR(20)
);

LOAD DATA LOCAL INFILE 'C:/Users/matt9/Downloads/Pizza+Place+Sales/pizza_sales/orders.csv'
INTO TABLE orders_stage
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(order_id, order_date_text, order_time_text);

UPDATE orders AS o
JOIN orders_stage AS s
    ON o.order_id = s.order_id
SET
    o.`date` = STR_TO_DATE(TRIM(s.order_date_text), '%Y-%m-%d'),
    o.`time` = STR_TO_DATE(TRIM(s.order_time_text), '%H:%i:%s');

SELECT order_id, `date`, `time`
FROM orders
LIMIT 10;

DROP TEMPORARY TABLE orders_stage;