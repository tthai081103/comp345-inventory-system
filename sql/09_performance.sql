USE comp345_inventory;


-- ============================================
-- PERFORMANCE TEST 1:
-- Customer Orders by Date
-- Index: idx_orders_customer_date
-- ============================================


-- TEST A: Run WITHOUT our selected index

EXPLAIN ANALYZE
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    o.order_id,
    o.order_date,
    o.status
FROM Customers c
JOIN Orders AS o IGNORE INDEX (idx_orders_customer_date)
    ON c.customer_id = o.customer_id
WHERE c.customer_id = 1
  AND o.order_date >= '2026-01-01'
ORDER BY o.order_date;


-- TEST B: Run WITH the index available

EXPLAIN ANALYZE
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    o.order_id,
    o.order_date,
    o.status
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
WHERE c.customer_id = 1
  AND o.order_date >= '2026-01-01'
ORDER BY o.order_date;

-- ============================================
-- PERFORMANCE TEST 2:
-- Purchase Orders by Supplier and Date
-- Index: idx_purchase_orders_supplier_date
-- ============================================


-- TEST A: Run WITHOUT our selected index

EXPLAIN ANALYZE
SELECT
    s.supplier_id,
    s.supplier_name,
    po.purchase_order_id,
    po.order_date,
    po.expected_delivery_date,
    po.status
FROM Suppliers s
JOIN Purchase_Orders AS po
    IGNORE INDEX (idx_purchase_orders_supplier_date)
    ON s.supplier_id = po.supplier_id
WHERE s.supplier_id = 1
  AND po.order_date >= '2026-01-01'
ORDER BY po.order_date;


-- TEST B: Run WITH the index available

EXPLAIN ANALYZE
SELECT
    s.supplier_id,
    s.supplier_name,
    po.purchase_order_id,
    po.order_date,
    po.expected_delivery_date,
    po.status
FROM Suppliers s
JOIN Purchase_Orders po
    ON s.supplier_id = po.supplier_id
WHERE s.supplier_id = 1
  AND po.order_date >= '2026-01-01'
ORDER BY po.order_date;

-- ============================================
-- PERFORMANCE TEST 3:
-- Shipments by Order Item and Date
-- Index: idx_shipments_order_item_date
-- ============================================


-- TEST A: Run WITHOUT our selected index

EXPLAIN ANALYZE
SELECT
    oi.order_item_id,
    oi.order_id,
    s.shipment_id,
    s.shipment_date,
    s.quantity_shipped,
    s.tracking_number,
    s.status
FROM Order_Items oi
JOIN Shipments AS s
    IGNORE INDEX (idx_shipments_order_item_date)
    ON oi.order_item_id = s.order_item_id
WHERE oi.order_item_id = 1
  AND s.shipment_date >= '2026-01-01'
ORDER BY s.shipment_date;


-- TEST B: Run WITH the index available

EXPLAIN ANALYZE
SELECT
    oi.order_item_id,
    oi.order_id,
    s.shipment_id,
    s.shipment_date,
    s.quantity_shipped,
    s.tracking_number,
    s.status
FROM Order_Items oi
JOIN Shipments s
    ON oi.order_item_id = s.order_item_id
WHERE oi.order_item_id = 1
  AND s.shipment_date >= '2026-01-01'
ORDER BY s.shipment_date;