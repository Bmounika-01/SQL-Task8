USE ecommerce_db;

--------------------------------------------------------------------------
-- creating a PROCEDURE
--------------------------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE PlaceOrder (
    IN p_user_id INT,
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_order_id INT;

    -- Step 1: Validate product (ignore NULL rows)
    SELECT price, stock INTO v_price, v_stock
    FROM Products
    WHERE product_id = p_product_id
      AND product_id IS NOT NULL
      AND name IS NOT NULL;

    -- Step 2: Handle invalid cases
    IF v_price IS NULL OR v_stock IS NULL THEN
        SELECT '❌ Product not found (or invalid product row)' AS message;

    ELSEIF v_stock < p_quantity THEN
        SELECT '❌ Not enough stock available' AS message;

    ELSE
        -- Step 3: Calculate total
        SET v_total = v_price * p_quantity;

        -- Step 4: Insert into Orders
        INSERT INTO Orders (user_id) VALUES (p_user_id);
        SET v_order_id = LAST_INSERT_ID();

        -- Step 5: Insert into Order_Items
        INSERT INTO Order_Items (order_id, product_id, quantity)
        VALUES (v_order_id, p_product_id, p_quantity);

        -- Step 6: Insert into Payments
        INSERT INTO Payments (order_id, amount)
        VALUES (v_order_id, v_total);

        -- Step 7: Update stock
        UPDATE Products
        SET stock = stock - p_quantity
        WHERE product_id = p_product_id;

        SELECT '✅ Order placed successfully' AS message;
    END IF;
END$$

DELIMITER ;

CALL PlaceOrder(2, 1, 1);
CALL PlaceOrder(2, 2, 2);
CALL PlaceOrder(2, 3, 1);
CALL PlaceOrder(2, 6, 5);
CALL PlaceOrder(2, NULL, 1);
CALL PlaceOrder(2, 1, 100);



-------------------------------------------------------------------------------
-- creating a FUNCTION
-------------------------------------------------------------------------------
DELIMITER $$

CREATE FUNCTION GetProductStockValue(p_product_id INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_total_value DECIMAL(15,2);

    -- Get price and stock
    SELECT price, stock INTO v_price, v_stock
    FROM Products
    WHERE product_id = p_product_id
      AND product_id IS NOT NULL
      AND name IS NOT NULL;

    -- If product not found, return 0
    IF v_price IS NULL OR v_stock IS NULL THEN
        SET v_total_value = 0;
    ELSE
        SET v_total_value = v_price * v_stock;
    END IF;

    RETURN v_total_value;
END$$

DELIMITER ;


SELECT GetProductStockValue(1) AS LaptopStockValue;
SELECT GetProductStockValue(6) AS KeyboardStockValue;
SELECT GetProductStockValue(999) AS InvalidProductValue;