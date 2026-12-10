-- ============================================================================
-- Inventory, Orders & Fulfillment System - Triggers
-- COMP 345 Final Project
-- ============================================================================

USE comp345_inventory;


-- ============================================================================
-- TRIGGER 1: Validate Shipment Stock
-- Purpose: Prevent shipping if no single warehouse has enough inventory.
-- ============================================================================

DROP TRIGGER IF EXISTS trg_check_shipment_stock;

DELIMITER $$

CREATE TRIGGER trg_check_shipment_stock
BEFORE UPDATE ON Shipments
FOR EACH ROW
BEGIN
    DECLARE v_product_id INT;
    DECLARE v_warehouse_id INT DEFAULT NULL;

    IF OLD.status <> 'Shipped' AND NEW.status = 'Shipped' THEN

        SELECT product_id
        INTO v_product_id
        FROM Order_Items
        WHERE order_item_id = NEW.order_item_id;

        SELECT MIN(warehouse_id)
        INTO v_warehouse_id
        FROM Inventory
        WHERE product_id = v_product_id
          AND quantity_on_hand >= NEW.quantity_shipped;

        IF v_warehouse_id IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient inventory to ship this product';
        END IF;

    END IF;
END$$

DELIMITER ;


-- ============================================================================
-- TRIGGER 2: Deduct Inventory After Shipment
-- Purpose: Automatically subtract shipped quantity from inventory.
-- ============================================================================

DROP TRIGGER IF EXISTS trg_deduct_shipped_inventory;

DELIMITER $$

CREATE TRIGGER trg_deduct_shipped_inventory
AFTER UPDATE ON Shipments
FOR EACH ROW
BEGIN
    DECLARE v_product_id INT;
    DECLARE v_warehouse_id INT;

    IF OLD.status <> 'Shipped' AND NEW.status = 'Shipped' THEN

        SELECT product_id
        INTO v_product_id
        FROM Order_Items
        WHERE order_item_id = NEW.order_item_id;

        SELECT MIN(warehouse_id)
        INTO v_warehouse_id
        FROM Inventory
        WHERE product_id = v_product_id
          AND quantity_on_hand >= NEW.quantity_shipped;

        UPDATE Inventory
        SET quantity_on_hand = quantity_on_hand - NEW.quantity_shipped
        WHERE warehouse_id = v_warehouse_id
          AND product_id = v_product_id;

    END IF;
END$$

DELIMITER ;


-- ============================================================================
-- TRIGGER 3: Validate Returned Quantity
-- Purpose: Prevent total returns from exceeding the purchased quantity.
-- ============================================================================

DROP TRIGGER IF EXISTS trg_validate_return_quantity;

DELIMITER $$

CREATE TRIGGER trg_validate_return_quantity
BEFORE INSERT ON Returns
FOR EACH ROW
BEGIN
    DECLARE v_ordered_quantity INT;
    DECLARE v_already_returned INT DEFAULT 0;

    SELECT quantity
    INTO v_ordered_quantity
    FROM Order_Items
    WHERE order_item_id = NEW.order_item_id;

    SELECT COALESCE(SUM(quantity_returned), 0)
    INTO v_already_returned
    FROM Returns
    WHERE order_item_id = NEW.order_item_id;

    IF v_already_returned + NEW.quantity_returned > v_ordered_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Return quantity exceeds purchased quantity';
    END IF;
END$$

DELIMITER ;


-- ============================================================================
-- END OF TRIGGERS
-- ============================================================================