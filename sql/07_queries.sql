-- ============================================================================
-- Inventory, Orders & Fulfillment System - Query Workload
-- COMP 345 Final Project
-- ============================================================================

USE comp345_inventory;


-- ============================================================================
-- QUERY 1: Product Sales Report
-- Purpose: Show units sold and revenue for each product
-- Complexity: 5-table JOIN, GROUP BY, aggregation
-- ============================================================================

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    AVG(oi.unit_price) AS average_selling_price
FROM Products p
JOIN Categories c ON p.category_id = c.category_id
JOIN Suppliers s ON p.supplier_id = s.supplier_id
JOIN Order_Items oi ON p.product_id = oi.product_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status <> 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name
ORDER BY total_revenue DESC;


-- ============================================================================
-- QUERY 2: Warehouse Inventory Report
-- Purpose: Show stock levels for products in each warehouse
-- Complexity: 4-table JOIN, CASE expressions
-- ============================================================================

SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.city,
    p.product_id,
    p.product_name,
    c.category_name,
    i.quantity_on_hand,
    i.reorder_point,
    CASE
        WHEN i.quantity_on_hand = 0 THEN 'Out of Stock'
        WHEN i.quantity_on_hand <= i.reorder_point THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM Inventory i
JOIN Warehouses w ON i.warehouse_id = w.warehouse_id
JOIN Products p ON i.product_id = p.product_id
JOIN Categories c ON p.category_id = c.category_id
ORDER BY w.warehouse_name, stock_status, p.product_name;


-- ============================================================================
-- QUERY 3: Customer Order Summary
-- Purpose: Analyze customer purchasing activity
-- Complexity: Multi-table JOIN, aggregation, HAVING
-- ============================================================================

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS total_spent,
    AVG(order_totals.order_total) AS average_order_value,
    MAX(o.order_date) AS most_recent_order
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
JOIN (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS order_total
    FROM Order_Items
    GROUP BY order_id
) order_totals ON o.order_id = order_totals.order_id
WHERE o.status <> 'Cancelled'
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
ORDER BY total_spent DESC;


-- ============================================================================
-- QUERY 4: Order Fulfillment Status
-- Purpose: Compare ordered quantities with shipped quantities
-- Complexity: CTE, JOIN, aggregation
-- ============================================================================

WITH shipment_totals AS (
    SELECT
        order_item_id,
        SUM(
            CASE
                WHEN status IN ('Shipped', 'Delivered')
                THEN quantity_shipped
                ELSE 0
            END
        ) AS quantity_shipped
    FROM Shipments
    GROUP BY order_item_id
)
SELECT
    o.order_id,
    o.order_date,
    o.status AS order_status,
    c.first_name,
    c.last_name,
    p.product_name,
    oi.quantity AS quantity_ordered,
    COALESCE(st.quantity_shipped, 0) AS quantity_shipped,
    oi.quantity - COALESCE(st.quantity_shipped, 0) AS quantity_remaining,
    CASE
        WHEN COALESCE(st.quantity_shipped, 0) = 0
            THEN 'Not Shipped'
        WHEN COALESCE(st.quantity_shipped, 0) < oi.quantity
            THEN 'Partially Shipped'
        ELSE 'Fully Shipped'
    END AS fulfillment_status
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
LEFT JOIN shipment_totals st ON oi.order_item_id = st.order_item_id
WHERE o.status <> 'Cancelled'
ORDER BY o.order_id, p.product_name;


-- ============================================================================
-- QUERY 5: Supplier Purchase Order Report
-- Purpose: Show purchasing activity and spending by supplier
-- Complexity: 4-table JOIN, aggregation
-- ============================================================================

SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(DISTINCT po.purchase_order_id) AS total_purchase_orders,
    COUNT(DISTINCT poi.product_id) AS different_products_ordered,
    SUM(poi.quantity) AS total_units_ordered,
    SUM(poi.quantity * poi.unit_cost) AS total_purchase_cost,
    MAX(po.order_date) AS most_recent_purchase
FROM Suppliers s
JOIN Purchase_Orders po
    ON s.supplier_id = po.supplier_id
JOIN Purchase_Order_Items poi
    ON po.purchase_order_id = poi.purchase_order_id
WHERE po.status <> 'Cancelled'
GROUP BY s.supplier_id, s.supplier_name
ORDER BY total_purchase_cost DESC;


-- ============================================================================
-- QUERY 6: Products Requiring Reordering
-- Purpose: Identify inventory that has reached its reorder point
-- Complexity: Multi-table JOIN, CASE expressions, filtering
-- ============================================================================

SELECT
    w.warehouse_name,
    p.product_id,
    p.product_name,
    s.supplier_name,
    i.quantity_on_hand,
    i.reorder_point,
    i.reorder_point - i.quantity_on_hand AS units_below_reorder_point,
    CASE
        WHEN i.quantity_on_hand = 0 THEN 'Urgent'
        ELSE 'Reorder'
    END AS reorder_priority
FROM Inventory i
JOIN Warehouses w ON i.warehouse_id = w.warehouse_id
JOIN Products p ON i.product_id = p.product_id
JOIN Suppliers s ON p.supplier_id = s.supplier_id
WHERE i.quantity_on_hand <= i.reorder_point
ORDER BY
    reorder_priority,
    units_below_reorder_point DESC;


-- ============================================================================
-- QUERY 7: Product Revenue Ranking
-- Purpose: Rank products by sales revenue
-- Complexity: CTE, aggregation, RANK window function
-- ============================================================================

WITH product_revenue AS (
    SELECT
        p.product_id,
        p.product_name,
        SUM(oi.quantity) AS units_sold,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM Products p
    JOIN Order_Items oi ON p.product_id = oi.product_id
    JOIN Orders o ON oi.order_id = o.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY p.product_id, p.product_name
)
SELECT
    product_id,
    product_name,
    units_sold,
    total_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
    SUM(total_revenue) OVER (
        ORDER BY total_revenue DESC
    ) AS cumulative_revenue
FROM product_revenue
ORDER BY revenue_rank;


-- ============================================================================
-- QUERY 8: Monthly Sales Trend
-- Purpose: Track monthly revenue and cumulative sales
-- Complexity: CTE, date functions, window functions
-- ============================================================================

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.quantity * oi.unit_price) AS monthly_revenue
    FROM Orders o
    JOIN Order_Items oi ON o.order_id = oi.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    sales_month,
    total_orders,
    monthly_revenue,
    SUM(monthly_revenue) OVER (
        ORDER BY sales_month
    ) AS cumulative_revenue,
    LAG(monthly_revenue) OVER (
        ORDER BY sales_month
    ) AS previous_month_revenue
FROM monthly_sales
ORDER BY sales_month;


-- ============================================================================
-- QUERY 9: Product Returns Analysis
-- Purpose: Analyze returned quantities and return reasons
-- Complexity: 5-table JOIN, aggregation
-- ============================================================================

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    r.reason,
    COUNT(r.return_id) AS number_of_returns,
    SUM(r.quantity_returned) AS total_units_returned,
    SUM(r.quantity_returned * oi.unit_price) AS value_of_returned_items,
    SUM(
        CASE
            WHEN r.status = 'Processed'
            THEN r.quantity_returned
            ELSE 0
        END
    ) AS processed_return_quantity
FROM Returns r
JOIN Order_Items oi ON r.order_item_id = oi.order_item_id
JOIN Products p ON oi.product_id = p.product_id
JOIN Categories c ON p.category_id = c.category_id
JOIN Orders o ON oi.order_id = o.order_id
GROUP BY
    p.product_id,
    p.product_name,
    c.category_name,
    r.reason
ORDER BY total_units_returned DESC;


-- ============================================================================
-- QUERY 10: Repeat Customer Analysis
-- Purpose: Identify customers who have placed multiple orders
-- Complexity: Correlated subquery, EXISTS, aggregation
-- ============================================================================

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(order_totals.order_total) AS total_spent,
    MAX(o.order_date) AS most_recent_order,
    (
        SELECT COUNT(*)
        FROM Orders o2
        WHERE o2.customer_id = c.customer_id
          AND o2.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
          AND o2.status <> 'Cancelled'
    ) AS orders_last_30_days
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS order_total
    FROM Order_Items
    GROUP BY order_id
) order_totals ON o.order_id = order_totals.order_id
WHERE o.status <> 'Cancelled'
  AND EXISTS (
      SELECT 1
      FROM Orders o3
      WHERE o3.customer_id = c.customer_id
        AND o3.status <> 'Cancelled'
      GROUP BY o3.customer_id
      HAVING COUNT(*) >= 2
  )
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
ORDER BY total_spent DESC;


-- ============================================================================
-- END OF QUERIES
-- ============================================================================