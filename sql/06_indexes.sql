-- ============================================================================
-- Inventory, Orders & Fulfillment System - Indexes
-- COMP 345 Final Project
-- ============================================================================

USE comp345_inventory;


-- ============================================================================
-- ORDERS INDEXES
-- ============================================================================

-- Helps find a customer's orders by date
CREATE INDEX idx_orders_customer_date
ON Orders(customer_id, order_date);

-- Helps filter orders by status and date
CREATE INDEX idx_orders_status_date
ON Orders(status, order_date);


-- ============================================================================
-- PURCHASE ORDERS INDEXES
-- ============================================================================

-- Helps find purchase orders from a supplier by date
CREATE INDEX idx_purchase_orders_supplier_date
ON Purchase_Orders(supplier_id, order_date);


-- ============================================================================
-- SHIPMENTS INDEXES
-- ============================================================================

-- Helps find shipments belonging to an order item by date
CREATE INDEX idx_shipments_order_item_date
ON Shipments(order_item_id, shipment_date);


-- ============================================================================
-- RETURNS INDEXES
-- ============================================================================

-- Helps find returns for an order item by status
CREATE INDEX idx_returns_order_item_status
ON Returns(order_item_id, status);


-- ============================================================================
-- END OF INDEXES
-- ============================================================================