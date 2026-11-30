CREATE VIEW sales_summary AS SELECT o.order_id,o.order_date,c.name AS customer,order_total(o.order_id) AS total FROM orders o JOIN customers c USING(customer_id);
CREATE VIEW inventory_report AS SELECT w.wine_id,w.name,w.style,s.name AS supplier,w.stock,w.price,w.stock*w.price AS retail_value FROM wines w JOIN suppliers s USING(supplier_id);
