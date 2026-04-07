CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    stock INT
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT
);

INSERT INTO products (name, stock) VALUES ('Laptop Dell', 50), ('Chuột Logitech', 100);

CREATE OR REPLACE FUNCTION fn_update_inventory()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE products 
        SET stock = stock - NEW.quantity 
        WHERE id = NEW.product_id;
		
    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE products 
        SET stock = stock + OLD.quantity - NEW.quantity 
        WHERE id = NEW.product_id;
		
    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE products 
        SET stock = stock + OLD.quantity 
        WHERE id = OLD.product_id;
    END IF;

    RETURN NULL; 
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_manage_inventory
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW
EXECUTE FUNCTION fn_update_inventory();

-- Đặt mua 10 Laptop (Tồn kho 50 -> 40)
INSERT INTO orders (product_id, quantity) VALUES (1, 10);
SELECT * FROM products WHERE id = 1;


-- Sửa đơn hàng từ 10 thành 15 Laptop (Tồn kho 40 -> 35)
UPDATE orders SET quantity = 15 WHERE id = 1;
SELECT * FROM products WHERE id = 1;

-- Sửa đơn hàng từ 15 xuống còn 5 Laptop (Tồn kho 35 -> 45)
UPDATE orders SET quantity = 5 WHERE id = 1;
SELECT * FROM products WHERE id = 1;


-- Hủy đơn hàng (Tồn kho 45 -> 50 như ban đầu)
DELETE FROM orders WHERE id = 1;
SELECT * FROM products WHERE id = 1;