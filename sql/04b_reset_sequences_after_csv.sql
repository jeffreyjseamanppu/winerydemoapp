SELECT setval(pg_get_serial_sequence('customers','customer_id'), (SELECT max(customer_id) FROM customers));
SELECT setval(pg_get_serial_sequence('suppliers','supplier_id'), (SELECT max(supplier_id) FROM suppliers));
SELECT setval(pg_get_serial_sequence('wines','wine_id'), (SELECT max(wine_id) FROM wines));
SELECT setval(pg_get_serial_sequence('orders','order_id'), (SELECT max(order_id) FROM orders));
