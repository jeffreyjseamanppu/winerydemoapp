-- 1 filtering and sorting
SELECT * FROM wines WHERE price BETWEEN 22 AND 28 ORDER BY price DESC;
-- 2 distinct
SELECT DISTINCT style FROM wines;
-- 3 inner join
SELECT w.name,s.name AS supplier FROM wines w JOIN suppliers s USING(supplier_id);
-- 4 multi-table join
SELECT o.order_id,c.name,w.name AS wine,i.quantity FROM orders o JOIN customers c USING(customer_id) JOIN order_items i USING(order_id) JOIN wines w USING(wine_id);
-- 5 left join (includes customers with no orders)
SELECT c.name,count(o.order_id) AS orders FROM customers c LEFT JOIN orders o USING(customer_id) GROUP BY c.customer_id,c.name;
-- 6 aggregates
SELECT count(*),sum(stock),avg(price),min(price),max(price) FROM wines;
-- 7 group by / having
SELECT w.name,sum(i.quantity) AS bottles,sum(i.quantity*i.unit_price) AS revenue FROM wines w JOIN order_items i USING(wine_id) GROUP BY w.wine_id,w.name HAVING sum(i.quantity)>5 ORDER BY revenue DESC;
-- 8 scalar subquery
SELECT name,price FROM wines WHERE price>(SELECT avg(price) FROM wines);
-- 9 correlated subquery
SELECT name FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id=c.customer_id);
-- 10 view
SELECT * FROM sales_summary ORDER BY total DESC;
-- 11 second view
SELECT * FROM inventory_report ORDER BY stock;
-- 12 function
SELECT order_total(1);
