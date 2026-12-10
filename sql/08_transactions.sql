-- ============================================================================
-- Inventory, Orders & Fulfillment System - Transaction Demonstrations
-- COMP 345 Final Project | MySQL 8.0+
-- Demonstrates ACID, COMMIT, ROLLBACK, SAVEPOINT, isolation, constraints,
-- and trigger behavior.
-- ============================================================================

USE comp345_inventory;

-- ============================================================================
-- SETUP: CLEAN UP PREVIOUS TEST DATA (makes the script rerunnable)
-- ============================================================================

SELECT 'Cleaning up previous transaction test data...' AS status;

DELETE s
FROM Shipments s
JOIN Order_Items oi ON s.order_item_id = oi.order_item_id
JOIN Orders o ON oi.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE c.email = 'transaction.test@comp345.example';

DELETE r
FROM Returns r
JOIN Order_Items oi ON r.order_item_id = oi.order_item_id
JOIN Orders o ON oi.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE c.email = 'transaction.test@comp345.example';

DELETE oi
FROM Order_Items oi
JOIN Orders o ON oi.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE c.email = 'transaction.test@comp345.example';

DELETE o
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
WHERE c.email = 'transaction.test@comp345.example';

DELETE FROM Customers
WHERE email = 'transaction.test@comp345.example';

INSERT INTO Customers (first_name, last_name, email, phone, address)
VALUES ('Transaction', 'Test', 'transaction.test@comp345.example',
        '555-0100', '100 Test Street');

SET @test_customer_id = LAST_INSERT_ID();

SELECT MIN(product_id), MAX(product_id)
INTO @test_product_1, @test_product_2
FROM Products;

SELECT price
INTO @test_product_price
FROM Products
WHERE product_id = @test_product_1;

SELECT MIN(category_id), MIN(supplier_id)
INTO @valid_category_id, @valid_supplier_id
FROM Categories
CROSS JOIN Suppliers;

SELECT 'Setup complete' AS status,
       @test_customer_id AS test_customer_id,
       @test_product_1 AS first_product,
       @test_product_2 AS second_product;

-- ============================================================================
-- TRANSACTION 1: COMMIT A CUSTOMER ORDER
-- Expected: The order and its order item are both permanently saved.
-- ============================================================================

SELECT 'TRANSACTION 1: COMMIT TEST' AS test_name;

START TRANSACTION;

INSERT INTO Orders (customer_id, order_date, status)
VALUES (@test_customer_id, CURRENT_DATE, 'Pending');

SET @committed_order_id = LAST_INSERT_ID();

INSERT INTO Order_Items (order_id, product_id, quantity, unit_price)
VALUES (@committed_order_id, @test_product_1, 2, @test_product_price);

SET @committed_order_item_id = LAST_INSERT_ID();

COMMIT;

SELECT o.order_id, o.status, oi.product_id, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS item_total,
       CASE WHEN o.order_id IS NOT NULL AND oi.order_item_id IS NOT NULL
            THEN 'PASS: Order and order item were committed'
            ELSE 'FAIL: Committed order or item was not found'
       END AS result
FROM Orders o
LEFT JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_id = @committed_order_id;

-- ============================================================================
-- TRANSACTION 2: ROLLBACK AN ORDER
-- Expected: Neither the order nor its item remains in the database.
-- ============================================================================

SELECT 'TRANSACTION 2: ROLLBACK TEST' AS test_name;

START TRANSACTION;

INSERT INTO Orders (customer_id, order_date, status)
VALUES (@test_customer_id, CURRENT_DATE, 'Pending');

SET @rollback_order_id = LAST_INSERT_ID();

INSERT INTO Order_Items (order_id, product_id, quantity, unit_price)
VALUES (@rollback_order_id, @test_product_1, 1, @test_product_price);

ROLLBACK;

SELECT COUNT(*) AS remaining_orders,
       CASE WHEN COUNT(*) = 0
            THEN 'PASS: Rollback removed the order'
            ELSE 'FAIL: Order still exists'
       END AS result
FROM Orders
WHERE order_id = @rollback_order_id;

-- ============================================================================
-- TRANSACTION 3: SAVEPOINT AND PARTIAL ROLLBACK
-- Expected: The order and first item remain; the second item is removed.
-- ============================================================================

SELECT 'TRANSACTION 3: SAVEPOINT TEST' AS test_name;

START TRANSACTION;

INSERT INTO Orders (customer_id, order_date, status)
VALUES (@test_customer_id, CURRENT_DATE, 'Pending');

SET @savepoint_order_id = LAST_INSERT_ID();

INSERT INTO Order_Items (order_id, product_id, quantity, unit_price)
VALUES (@savepoint_order_id, @test_product_1, 1, @test_product_price);

SAVEPOINT after_first_item;

INSERT INTO Order_Items (order_id, product_id, quantity, unit_price)
SELECT @savepoint_order_id, p.product_id, 1, p.price
FROM Products p
WHERE p.product_id = @test_product_2
  AND @test_product_2 <> @test_product_1;

ROLLBACK TO SAVEPOINT after_first_item;
COMMIT;

SELECT order_id, COUNT(*) AS remaining_items,
       CASE WHEN COUNT(*) = 1
            THEN 'PASS: Savepoint kept the first item only'
            ELSE 'FAIL: Unexpected number of items'
       END AS result
FROM Order_Items
WHERE order_id = @savepoint_order_id
GROUP BY order_id;

-- ============================================================================
-- TRANSACTION 4: ISOLATION LEVEL AND ROW LOCKING
-- Demonstrates READ COMMITTED and SELECT ... FOR UPDATE.
-- A second concurrent session is needed to observe blocking directly.
-- ============================================================================

SELECT 'TRANSACTION 4: ISOLATION TEST' AS test_name;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

SELECT warehouse_id, product_id, quantity_on_hand, reorder_point
FROM Inventory
ORDER BY warehouse_id, product_id
LIMIT 1
FOR UPDATE;

SELECT @@transaction_isolation AS current_isolation_level,
       CASE WHEN @@transaction_isolation = 'READ-COMMITTED'
            THEN 'PASS: READ COMMITTED isolation level is active'
            ELSE 'FAIL: Unexpected isolation level'
       END AS result;

COMMIT;

SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;

SELECT @@transaction_isolation AS restored_isolation_level,
       'Session isolation level restored' AS status;

-- ============================================================================
-- TRANSACTION 5: VALID RETURN TRIGGER TEST WITH ROLLBACK
-- Expected: A valid return is accepted, then rolled back to preserve data.
-- ============================================================================

SELECT 'TRANSACTION 5: VALID RETURN TRIGGER TEST' AS test_name;

SET @return_test_order_item_id = NULL;

SELECT candidate.order_item_id
INTO @return_test_order_item_id
FROM (
    SELECT oi.order_item_id,
           oi.quantity - COALESCE(SUM(r.quantity_returned), 0) AS remaining_quantity
    FROM Order_Items oi
    LEFT JOIN Returns r ON oi.order_item_id = r.order_item_id
    GROUP BY oi.order_item_id, oi.quantity
) AS candidate
WHERE candidate.remaining_quantity >= 1
ORDER BY candidate.order_item_id
LIMIT 1;

START TRANSACTION;

INSERT INTO Returns (order_item_id, return_date, quantity_returned, reason, status)
SELECT @return_test_order_item_id, CURRENT_DATE, 1,
       'Transaction trigger test', 'Pending'
WHERE @return_test_order_item_id IS NOT NULL;

SELECT CASE
         WHEN @return_test_order_item_id IS NULL
         THEN 'INFO: No eligible order item was available for valid return testing'
         ELSE 'PASS: Valid return passed the return quantity trigger'
       END AS result;

ROLLBACK;

SELECT 'PASS: Valid return test was rolled back; sample data is unchanged'
AS final_result;

-- ============================================================================
-- TRANSACTION 6: EXPECTED CONSTRAINT AND TRIGGER FAILURES
-- A helper procedure catches each expected SQL error so the script continues.
-- Expected: Each invalid operation is rejected and reported as PASS.
-- ============================================================================

SELECT 'TRANSACTION 6: CONSTRAINT AND TRIGGER FAILURE TESTS' AS test_name;

DROP PROCEDURE IF EXISTS sp_expect_transaction_failure;

DELIMITER $$

CREATE PROCEDURE sp_expect_transaction_failure(
    IN p_test_name VARCHAR(100),
    IN p_sql TEXT
)
BEGIN
    DECLARE v_failed BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_failed = TRUE;

    SET @transaction_test_sql = p_sql;
    PREPARE transaction_test_stmt FROM @transaction_test_sql;
    EXECUTE transaction_test_stmt;
    DEALLOCATE PREPARE transaction_test_stmt;

    SELECT p_test_name AS test_name,
           CASE WHEN v_failed
                THEN 'PASS: Invalid operation was rejected'
                ELSE 'FAIL: Invalid operation was unexpectedly accepted'
           END AS result;
END$$

DELIMITER ;

-- CHECK violation: product price cannot be negative.
CALL sp_expect_transaction_failure(
    'CHECK: negative product price',
    CONCAT(
        'INSERT INTO Products (product_name, description, price, category_id, supplier_id) VALUES ',
        '(''Invalid Price Test'', ''Should be rejected'', -1, ',
        @valid_category_id, ', ', @valid_supplier_id, ')'
    )
);

-- FOREIGN KEY violation: this customer ID should not exist.
CALL sp_expect_transaction_failure(
    'FOREIGN KEY: nonexistent customer',
    'INSERT INTO Orders (customer_id, order_date, status) VALUES (2147483000, CURRENT_DATE, ''Pending'')'
);

-- UNIQUE violation: the test customer email already exists.
CALL sp_expect_transaction_failure(
    'UNIQUE: duplicate customer email',
    'INSERT INTO Customers (first_name, last_name, email) VALUES (''Duplicate'', ''Email'', ''transaction.test@comp345.example'')'
);

-- NOT NULL violation: first_name is required.
CALL sp_expect_transaction_failure(
    'NOT NULL: missing customer first name',
    'INSERT INTO Customers (first_name, last_name, email) VALUES (NULL, ''Missing First Name'', ''null-name@comp345.example'')'
);

-- Trigger violation: transaction 1 created an order item with quantity 2.
-- Trying to return 3 units must be rejected by trg_validate_return_quantity.
CALL sp_expect_transaction_failure(
    'TRIGGER: return quantity exceeds purchased quantity',
    CONCAT(
        'INSERT INTO Returns (order_item_id, return_date, quantity_returned, reason, status) VALUES (',
        @committed_order_item_id,
        ', CURRENT_DATE, 3, ''Excess return trigger test'', ''Pending'')'
    )
);

DROP PROCEDURE IF EXISTS sp_expect_transaction_failure;

-- ============================================================================
-- FINAL SUMMARY
-- ============================================================================

SELECT '========================================' AS '';
SELECT 'ALL TRANSACTION DEMONSTRATIONS FINISHED' AS summary;
SELECT '========================================' AS '';

SELECT 'Transaction 1' AS test, 'COMMIT and durability' AS concept;
SELECT 'Transaction 2' AS test, 'ROLLBACK and atomicity' AS concept;
SELECT 'Transaction 3' AS test, 'SAVEPOINT and partial rollback' AS concept;
SELECT 'Transaction 4' AS test, 'READ COMMITTED and row locking' AS concept;
SELECT 'Transaction 5' AS test, 'Valid return trigger and rollback' AS concept;
SELECT 'Transaction 6' AS test, 'CHECK, FOREIGN KEY, UNIQUE, NOT NULL, and trigger rejection' AS concept;

-- ============================================================================
-- END OF TRANSACTION DEMONSTRATIONS
-- ============================================================================
