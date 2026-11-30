BEGIN;
-- Adjust stock atomically; reject overselling. Row locks are acquired by UPDATE.
CREATE FUNCTION adjust_stock(p_wine integer,p_delta integer) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 UPDATE wines SET stock=stock+p_delta WHERE wine_id=p_wine AND stock+p_delta>=0;
 IF NOT FOUND THEN RAISE EXCEPTION 'Insufficient stock or unknown wine: %',p_wine; END IF;
END; $$;
CREATE FUNCTION sync_inventory() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='INSERT' THEN PERFORM adjust_stock(NEW.wine_id,-NEW.quantity); RETURN NEW;
 ELSIF TG_OP='DELETE' THEN PERFORM adjust_stock(OLD.wine_id,OLD.quantity); RETURN OLD;
 ELSIF OLD.wine_id=NEW.wine_id THEN PERFORM adjust_stock(NEW.wine_id,OLD.quantity-NEW.quantity);
 ELSE PERFORM adjust_stock(OLD.wine_id,OLD.quantity); PERFORM adjust_stock(NEW.wine_id,-NEW.quantity); END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER inventory_sync AFTER INSERT OR UPDATE OR DELETE ON order_items FOR EACH ROW EXECUTE FUNCTION sync_inventory();
CREATE FUNCTION audit_stock() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN INSERT INTO inventory_audit(wine_id,old_stock,new_stock) VALUES(NEW.wine_id,OLD.stock,NEW.stock); RETURN NEW; END; $$;
CREATE TRIGGER stock_audit AFTER UPDATE OF stock ON wines FOR EACH ROW WHEN (OLD.stock IS DISTINCT FROM NEW.stock) EXECUTE FUNCTION audit_stock();
CREATE FUNCTION order_total(p_order integer) RETURNS numeric LANGUAGE sql STABLE AS $$ SELECT COALESCE(sum(quantity*unit_price),0) FROM order_items WHERE order_id=p_order $$;
CREATE PROCEDURE restock(p_wine integer,p_quantity integer) LANGUAGE plpgsql AS $$
BEGIN IF p_quantity IS NULL OR p_quantity<=0 THEN RAISE EXCEPTION 'Quantity must be positive'; END IF; PERFORM adjust_stock(p_wine,p_quantity); END; $$;
CREATE PROCEDURE place_order(p_customer integer,p_wine integer,p_quantity integer) LANGUAGE plpgsql AS $$
DECLARE v_order integer; v_price numeric;
BEGIN SELECT price INTO STRICT v_price FROM wines WHERE wine_id=p_wine; INSERT INTO orders(customer_id) VALUES(p_customer) RETURNING order_id INTO v_order; INSERT INTO order_items VALUES(v_order,p_wine,p_quantity,v_price); END; $$;
COMMIT;
