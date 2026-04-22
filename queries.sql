
-- 1 Вывести все товары.
SELECT * FROM products;

--2 Вывести названия всех категорий. 

SELECT name FROM categories;

--3 Найти самый дорогой товар.
SELECT name, price FROM products
ORDER BY price DESC LIMIT 1;

--4 Найти самый дешевый товар.
SELECT name, price FROM products
ORDER BY price ASC LIMIT 1;

--5 Вывести товары стоимостью дороже 50 000.
SELECT sale_date, product_id, total_amount FROM sales
WHERE total_amount > 50000.00 ORDER BY sale_date DESC;

--6 Вывести первые 10 продаж (по дате сортировки).
SELECT sale_date, product_id, total_amount, FROM sales
ORDER BY sale_date ASC LIMIT 10;


-- 7 Вывести продажи, где количество купленного товара больше 3.
SELECT sale_date, product_id, total_amount, quantity FROM sales
WHERE quantity > 3

-- 8  Найти все чеки (total_amount) на сумму свыше 100 000.
SELECT sale_date, sale_id, product_id, total_amount FROM sales
WHERE total_amount > 100000.00 ORDER BY sale_date DESC;

-- 9 Вывести товары, в названии которых есть слово "Книга".
SELECT * FROM products 
WHERE name like '%Книга%'

-- 10 Вывести продажи за определенную дату (например, '2023-05-15').
SELECT * FROM sales 
WHERE date(sale_date) = '2023-05-15'

-- Агрегатные функции (SUM, AVG, COUNT, MIN, MAX):
-- 11. Посчитать общее количество категорий.
SELECT COUNT(*) FROM categories;

-- 12. Посчитать общее количество товаров в базе.
SELECT COUNT(category_id) FROM products;

-- 13. Найти среднюю цену всех товаров.
SELECT avg(price) FROM products;

-- 14. Посчитать общую сумму всей выручки (total_amount) за всё время.
SELECT SUM(total_amount) FROM sales;

-- 15. Найти максимальную сумму одного чека.
SELECT MAX(total_amount) FROM sales;

-- 16. Найти минимальную сумму одного чека.
SELECT MIN(total_amount) FROM sales;

-- 17. Посчитать общее количество проданных штук (quantity) за всё время.
SELECT SUM(quantity) FROM sales;

-- Группировка (GROUP BY, HAVING):
-- 18. Вывести ID товара и количество его продаж (в штуках).
SELECT  SUM(quantity), product_id FROM sales 
GROUP BY product_id;

-- 19. Вывести ID товара и общую сумму выручки по нему.
SELECT  SUM(total_amount), product_id FROM sales 
GROUP BY product_id;

-- 20. Вывести ID товаров, общая выручка которых превысила 1 000 000.
SELECT  SUM(total_amount), product_id FROM sales
WHERE total_amount > 1000000
GROUP BY product_id;

-- 21. Посчитать количество продаж по дням.
SELECT  SUM(quantity), sale_date FROM sales 
GROUP BY sale_date;

-- 22. Найти день с максимальной выручкой.
SELECT  SUM(total_amount), sale_date FROM sales 
GROUP BY sale_date 
ORDER BY SUM(total_amount) DESC
LIMIT 1;


-- Объединение таблиц (JOIN):
-- 23. Вывести название товара и название его категории.
SELECT categories.name, products.name, products.price FROM products
JOIN categories ON products.category_id = categories.category_id

-- 24. Вывести список продаж с указанием названия товара, а не его ID.
SELECT sales.sale_id, sales.sale_date, sales.quantity, sales.total_amount,
products.name AS product_name FROM sales
JOIN products ON sales.product_id = products.product_id;

-- 25. Вывести названия категорий и общую сумму выручки по каждой из них.
SELECT categories.name AS category_name,
SUM(sales.total_amount) AS total_revenue FROM sales
JOIN products ON sales.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
GROUP BY categories.name;

-- 26. Вывести название категории, в которой самый дорогой средний чек.
SELECT categories.name AS category_name FROM sales
JOIN products ON sales.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
GROUP BY categories.name
ORDER BY AVG(sales.total_amount) DESC LIMIT 1;

-- 27. Вывести информацию о продажах (Дата, Название товара, Категория, Сумма).
SELECT sales.sale_date, products.name AS product_name, categories.name AS category_name,
sales.total_amount FROM sales
JOIN products ON sales.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id;

-- 28. Найти названия товаров, которые ни разу не продавались (если такие есть, использовать LEFT JOIN).
SELECT products.name AS product_name FROM products
LEFT JOIN sales ON products.product_id = sales.product_id
WHERE sales.sale_id IS NULL;

-- Сложные подзапросы / Вложенные запросы:
-- 29. Вывести товары, цена которых выше средней цены всех товаров.
SELECT products.name AS product_name, products.price FROM products
WHERE products.price > (SELECT AVG(price) FROM products);

-- 30. Найти топ-3 самых продаваемых товара (по выручке) с указанием их названия и названия категории.
SELECT products.name AS product_name, categories.name AS category_name,
SUM(sales.total_amount) AS total_revenue FROM sales
JOIN products ON sales.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
GROUP BY products.name, categories.name
ORDER BY total_revenue DESC
LIMIT 3;

