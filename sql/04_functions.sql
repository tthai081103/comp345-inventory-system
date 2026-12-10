-- ============================================================================
-- Inventory, Orders & Fulfillment System - Stored Functions and Procedures
-- COMP 345 Final Project
-- ============================================================================

USE comp345_inventory;


-- ============================================================================
-- STORED FUNCTIONS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Function 1: Get Available Stock
-- Purpose: Return the current quantity of a product at a specific warehouse.
-- ----------------------------------------------------------------------------

DROP FUNCTION IF EXISTS fn_get_available_stock;

DELIMITER $$

CREATE FUNCTION fn_get_available_stock(
    p_product_id INT,
    p_warehouse_id INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_stock INT DEFAULT 0;

    SELECT COALESCE(quantity_on_hand, 0)
    INTO v_stock
    FROM Inventory
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id;

    RETURN v_stock;
END$$

DELIMITER ;


-- ----------------------------------------------------------------------------
-- Function 2: Calculate Order Total
-- Purpose: Calculate the total price of all items in a customer order.
-- ----------------------------------------------------------------------------

DROP FUNCTION IF EXISTS fn_calculate_order_total;

DELIMITER $$

CREATE FUNCTION fn_calculate_order_total(
    p_order_id INT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(quantity * unit_price), 0)
    INTO v_total
    FROM Order_Items
    WHERE order_id = p_order_id;

    RETURN v_total;
END$$

DELIMITER ;


-- ============================================================================
-- STORED PROCEDURES
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Procedure 1: Receive Purchase Order
-- Purpose: Add received products to warehouse inventory and update the
--          purchase order status to Received.
-- ----------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_receive_purchase_order;

DELIMITER $$

CREATE PROCEDURE sp_receive_purchase_order(
    IN p_purchase_order_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_item_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status
    INTO v_status
    FROM Purchase_Orders
    WHERE purchase_order_id = p_purchase_order_id
    FOR UPDATE;

    IF v_status NOT IN ('Pending', 'Ordered') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Purchase order cannot be received in its current status';
    END IF;

    SELECT COUNT(*)
    INTO v_item_count
    FROM Purchase_Order_Items
    WHERE purchase_order_id = p_purchase_order_id;

    IF v_item_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Purchase order has no products';
    END IF;

    INSERT INTO Inventory (
        warehouse_id,
        product_id,
        quantity_on_hand
    )
    SELECT
        po.warehouse_id,
        poi.product_id,
        poi.quantity
    FROM Purchase_Orders po
    JOIN Purchase_Order_Items poi
        ON po.purchase_order_id = poi.purchase_order_id
    WHERE po.purchase_order_id = p_purchase_order_id
    ON DUPLICATE KEY UPDATE
        quantity_on_hand =
            quantity_on_hand + VALUES(quantity_on_hand);

    UPDATE Purchase_Orders
    SET status = 'Received'
    WHERE purchase_order_id = p_purchase_order_id;

    COMMIT;
END$$

DELIMITER ;


-- ----------------------------------------------------------------------------
-- Procedure 2: Process Return
-- Purpose: Process an approved customer return and add the returned
--          products back into a selected warehouse's inventory.
-- ----------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_process_return;

DELIMITER $$

CREATE PROCEDURE sp_process_return(
    IN p_return_id INT,
    IN p_warehouse_id INT
)
BEGIN
    DECLARE v_return_status VARCHAR(20);
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_item_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT
        r.status,
        oi.product_id,
        r.quantity_returned
    INTO
        v_return_status,
        v_product_id,
        v_quantity
    FROM Returns r
    JOIN Order_Items oi
        ON r.order_item_id = oi.order_item_id
    WHERE r.return_id = p_return_id
    FOR UPDATE;

    IF v_return_status <> 'Approved' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only approved returns can be processed';
    END IF;

    SELECT COUNT(*)
    INTO v_item_count
    FROM Inventory
    WHERE warehouse_id = p_warehouse_id
      AND product_id = v_product_id;

    IF v_item_count = 0 THEN
        INSERT INTO Inventory (
            warehouse_id,
            product_id,
            quantity_on_hand
        )
        VALUES (
            p_warehouse_id,
            v_product_id,
            v_quantity
        );
    ELSE
        UPDATE Inventory
        SET quantity_on_hand = quantity_on_hand + v_quantity
        WHERE warehouse_id = p_warehouse_id
          AND product_id = v_product_id;
    END IF;

    UPDATE Returns
    SET status = 'Processed'
    WHERE return_id = p_return_id;

    COMMIT;
END$$

DELIMITER ;


-- ============================================================================
-- END OF FUNCTIONS AND PROCEDURES
-- ============================================================================