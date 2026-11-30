BEGIN;
DO $$ DECLARE before_stock integer; oid integer; BEGIN
 SELECT stock INTO before_stock FROM wines WHERE wine_id=1;
 IF (SELECT count(*) FROM customers)<>20 OR (SELECT count(*) FROM order_items)<>40 THEN RAISE EXCEPTION 'Seed count mismatch'; END IF;
 IF EXISTS (SELECT 1 FROM wines w WHERE stock<>100-COALESCE((SELECT sum(quantity) FROM order_items i WHERE i.wine_id=w.wine_id),0)) THEN RAISE EXCEPTION 'Seed stock mismatch'; END IF;
 CALL place_order(1,1,2); SELECT max(order_id) INTO oid FROM orders;
 IF (SELECT stock FROM wines WHERE wine_id=1)<>before_stock-2 OR order_total(oid)<>56 THEN RAISE EXCEPTION 'Insert test failed'; END IF;
 UPDATE order_items SET quantity=4 WHERE order_id=oid;
 IF (SELECT stock FROM wines WHERE wine_id=1)<>before_stock-4 THEN RAISE EXCEPTION 'Update test failed'; END IF;
 DELETE FROM order_items WHERE order_id=oid;
 IF (SELECT stock FROM wines WHERE wine_id=1)<>before_stock THEN RAISE EXCEPTION 'Delete test failed'; END IF;
 BEGIN CALL place_order(1,1,99999); RAISE EXCEPTION 'Oversell unexpectedly succeeded' USING ERRCODE='XX000'; EXCEPTION WHEN raise_exception THEN IF SQLERRM NOT LIKE 'Insufficient stock%' THEN RAISE; END IF; END;
 CALL restock(1,5);
 IF (SELECT stock FROM wines WHERE wine_id=1)<>before_stock+5 THEN RAISE EXCEPTION 'Restock test failed'; END IF;
 RAISE NOTICE 'All tests passed';
END $$;
ROLLBACK;
