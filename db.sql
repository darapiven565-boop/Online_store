-- product table
CREATE TABLE products1 (
  id SERIAL PRIMARY KEY,
  name TEXT NOT null,
  category TEXT NOT NULL,
  price NUMERIC(10,2) CHECK (price >= 0)
);
-- client table
CREATE TABLE customers1 (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE,
  city TEXT
);
-- order table
CREATE TABLE orders1 (
  id SERIAL PRIMARY KEY,
  customer_id INTEGER 
  REFERENCES customers1(id) ON DELETE CASCADE,
  order_date DATE NOT NULL DEFAULT CURRENT_DATE
);
-- order items
CREATE TABLE orders_items1(
  order_id INTEGER 
  REFERENCES orders1(id) ON DELETE CASCADE,
  product_id INTEGER 
  REFERENCES products1(id) ON DELETE CASCADE,
  quantity INTEGER CHECK (quantity > 0),
  PRIMARY KEY (order_id, product_id)
  );

--   наповнення
INSERT INTO products1 (name, category, price)
VALUES 
  ('Notebook', 'Electronics', 818.99),
('Mouse', 'Electronics', 25.50),
('T-shirt', 'Clothing', 15.30),
('Chair', 'Furniture', 20.35),
('Water', 'Food', 1.35);

INSERT INTO customers1 (name, email, city)
VALUES 
  ('Yulia', 'gggg@gmail.com', 'Kharkiv'),
('Kateryna', 'RBOSHIg@gmail.com', 'Kyiv'),
('iRYNA', 'IRYNA@example.com', 'Lviv');
-- замовлення і товари у замовдення
INSERT INTO orders1 (customer_id) VALUES (1);
INSERT INTO orders1 (customer_id) VALUES (3);
INSERT INTO orders1 (customer_id) VALUES (3);

INSERT INTO order_items1 (order_id, product_id, quantity)
values
(1, 1, 1),
(1, 2, 1),
(2, 3, 1),
(3, 5, 2);
-- CRUD (create, read, update, delete)
-- creat
INSERT INTO products1 (name, category, price) values
  ('Keyboard', 'Electronics', 15);
-- read
SELECT * FROM products1;
-- update
UPDATE products1 SET price = 14.00 WHERE name = 'Keyboard'
-- delete
DELETE FROM products1 WHERE name = 'Keyboard';
-- звіт Кількість замовлень по клієнтах
SELECT c.name, COUNT (o.id) AS orders_count
FROM customers1 c
LEFT JOIN orders1 o ON o.customer_id = c.id
GROUP BY c.id, c.name
ORDER BY orders_count DESC;

-- звіт Сумарна вартість кожного замовлення.
SELECT 
  o.id AS order_id, 
  SUM(oi.quantity * p.price) AS order_total
FROM orders1 o
JOIN order_items1 oi ON oi.order_id = o.id
JOIN products1 p ON p.id = oi.product_id
GROUP BY o.id
ORDER BY order_total DESC;

-- звіт Топ‑3 найдорожчі товари.
SELECT 
  name,
  price
FROM products1  
ORDER BY price DESC
LIMIT 3;
-- топ 3 по категоріях
SELECT 
  category,
  name,
  price
FROM (
  SELECT category, name, price,
  ROW_NUMBER() OVER 
  (PARTITION BY category ORDER BY price DESC)
  AS rank_in_category
  FROM products1
  )  ranked
WHERE rank_in_category <=3
ORDER BY category, price DESC;
-- Використайте транзакцію для створення замовлення з кількома товарами.

BEGIN;
INSERT INTO orders1 (customer_id) VALUES (2);
INSERT INTO order_items1 (order_id, product_id, quantity)
VALUES 
(4, 2, 3),
(4, 5, 2),
(4, 4, 1);
COMMIT;

-- Створіть view, яке показує кількість замовлень і витрати клієнтів.

CREATE VIEW vw_orders_payments AS
SELECT
  COUNT(oi.order_id) AS total_orders,
  SUM(oi.quantity * p.price) AS order_total
FROM
  order_items1 oi
  LEFT JOIN products1 p ON p.id = oi.product_id;


