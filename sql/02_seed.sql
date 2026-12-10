USE comp345_inventory;
-- ============================================================================
-- CUSTOMERS (50 customers)
-- ============================================================================

INSERT INTO Customers (first_name, last_name, email, phone, address) VALUES
('John', 'Smith', 'john.smith@email.com', '555-0101', '123 Main St, San Diego, CA'),
('Sarah', 'Johnson', 'sarah.johnson@email.com', '555-0102', '456 Oak Ave, Los Angeles, CA'),
('Michael', 'Williams', 'michael.williams@email.com', '555-0103', '789 Pine Rd, San Diego, CA'),
('Emily', 'Brown', 'emily.brown@email.com', '555-0104', '321 Elm St, Irvine, CA'),
('David', 'Jones', 'david.jones@email.com', '555-0105', '654 Maple Dr, Anaheim, CA'),
('Jessica', 'Garcia', 'jessica.garcia@email.com', '555-0106', '987 Cedar Ln, Chula Vista, CA'),
('James', 'Martinez', 'james.martinez@email.com', '555-0107', '147 Birch Ct, San Diego, CA'),
('Jennifer', 'Rodriguez', 'jennifer.rodriguez@email.com', '555-0108', '258 Spruce Way, Oceanside, CA'),
('Robert', 'Hernandez', 'robert.hernandez@email.com', '555-0109', '369 Willow Pl, El Cajon, CA'),
('Linda', 'Lopez', 'linda.lopez@email.com', '555-0110', '741 Ash Blvd, San Diego, CA'),
('William', 'Gonzalez', 'william.gonzalez@email.com', '555-0111', '852 Poplar Ave, Austin, TX'),
('Mary', 'Wilson', 'mary.wilson@email.com', '555-0112', '963 Hickory St, Phoenix, AZ'),
('Richard', 'Anderson', 'richard.anderson@email.com', '555-0113', '159 Walnut Dr, Dallas, TX'),
('Patricia', 'Thomas', 'patricia.thomas@email.com', '555-0114', '357 Chestnut Rd, Seattle, WA'),
('Charles', 'Taylor', 'charles.taylor@email.com', '555-0115', '486 Sycamore Ln, Denver, CO'),
('Barbara', 'Moore', 'barbara.moore@email.com', '555-0116', '624 Magnolia Ct, San Francisco, CA'),
('Joseph', 'Jackson', 'joseph.jackson@email.com', '555-0117', '735 Dogwood Way, Chicago, IL'),
('Susan', 'Martin', 'susan.martin@email.com', '555-0118', '846 Redwood Pl, Portland, OR'),
('Thomas', 'Lee', 'thomas.lee@email.com', '555-0119', '957 Fir Blvd, Denver, CO'),
('Nancy', 'Perez', 'nancy.perez@email.com', '555-0120', '168 Beech Ave, Boston, MA'),
('Daniel', 'White', 'daniel.white@email.com', '555-0121', '279 Cypress St, San Diego, CA'),
('Karen', 'Harris', 'karen.harris@email.com', '555-0122', '381 Palm Dr, Nashville, TN'),
('Matthew', 'Sanchez', 'matthew.sanchez@email.com', '555-0123', '492 Juniper Rd, Detroit, MI'),
('Betty', 'Clark', 'betty.clark@email.com', '555-0124', '513 Laurel Ln, Portland, OR'),
('Anthony', 'Ramirez', 'anthony.ramirez@email.com', '555-0125', '624 Sequoia Ct, Las Vegas, NV'),
('Dorothy', 'Lewis', 'dorothy.lewis@email.com', '555-0126', '735 Acacia Way, Memphis, TN'),
('Mark', 'Robinson', 'mark.robinson@email.com', '555-0127', '846 Mesquite Pl, Louisville, KY'),
('Lisa', 'Walker', 'lisa.walker@email.com', '555-0128', '957 Cottonwood Blvd, Baltimore, MD'),
('Donald', 'Young', 'donald.young@email.com', '555-0129', '168 Ironwood Ave, Milwaukee, WI'),
('Sandra', 'Allen', 'sandra.allen@email.com', '555-0130', '279 Boxwood St, Albuquerque, NM'),
('Paul', 'King', 'paul.king@email.com', '555-0131', '381 Hawthorn Dr, Tucson, AZ'),
('Ashley', 'Wright', 'ashley.wright@email.com', '555-0132', '492 Buckeye Rd, Fresno, CA'),
('Kevin', 'Scott', 'kevin.scott@email.com', '555-0133', '513 Sassafras Ln, Sacramento, CA'),
('Kimberly', 'Torres', 'kimberly.torres@email.com', '555-0134', '624 Mulberry Ct, Mesa, AZ'),
('Brian', 'Nguyen', 'brian.nguyen@email.com', '555-0135', '735 Alder Way, San Diego, CA'),
('Michelle', 'Hill', 'michelle.hill@email.com', '555-0136', '846 Linden Pl, Atlanta, GA'),
('George', 'Flores', 'george.flores@email.com', '555-0137', '957 Hemlock Blvd, Colorado Springs, CO'),
('Amanda', 'Green', 'amanda.green@email.com', '555-0138', '168 Tamarack Ave, Raleigh, NC'),
('Joshua', 'Adams', 'joshua.adams@email.com', '555-0139', '279 Yew St, Omaha, NE'),
('Stephanie', 'Nelson', 'stephanie.nelson@email.com', '555-0140', '381 Locust Dr, Miami, FL'),
('Andrew', 'Baker', 'andrew.baker@email.com', '555-0141', '492 Aspen Rd, Oakland, CA'),
('Rebecca', 'Hall', 'rebecca.hall@email.com', '555-0142', '513 Pecan Ln, Minneapolis, MN'),
('Ryan', 'Rivera', 'ryan.rivera@email.com', '555-0143', '624 Walnut Ct, Tulsa, OK'),
('Laura', 'Campbell', 'laura.campbell@email.com', '555-0144', '735 Butternut Way, Cleveland, OH'),
('Jacob', 'Mitchell', 'jacob.mitchell@email.com', '555-0145', '846 Hornbeam Pl, Wichita, KS'),
('Samantha', 'Roberts', 'samantha.roberts@email.com', '555-0146', '957 Rowan Blvd, Arlington, TX'),
('Nicholas', 'Carter', 'nicholas.carter@email.com', '555-0147', '168 Hazel Ave, New Orleans, LA'),
('Heather', 'Phillips', 'heather.phillips@email.com', '555-0148', '279 Sumac St, Bakersfield, CA'),
('Jonathan', 'Evans', 'jonathan.evans@email.com', '555-0149', '381 Catalpa Dr, Tampa, FL'),
('Melissa', 'Turner', 'melissa.turner@email.com', '555-0150', '492 Persimmon Rd, Honolulu, HI');

-- ============================================================================
-- CATEGORIES
-- ============================================================================

INSERT INTO Categories (category_name, description) VALUES
('Electronics', 'Electronic devices and accessories'),
('Computers', 'Desktop computers, laptops, and computer parts'),
('Office Supplies', 'General office and workplace supplies'),
('Furniture', 'Office and home furniture'),
('Clothing', 'Clothing and wearable products'),
('Home Appliances', 'Appliances for household use'),
('Sports', 'Sports and outdoor equipment'),
('Books', 'Books and educational materials'),
('Toys', 'Toys and games'),
('Kitchen', 'Kitchen tools and equipment');

-- ============================================================================
-- SUPPLIERS
-- ============================================================================

INSERT INTO Suppliers (supplier_name, email, phone, address) VALUES
('TechSource Wholesale', 'contact@techsource.com', '555-0201', '100 Tech Blvd, San Diego, CA'),
('OfficePlus Supply', 'sales@officeplus.com', '555-0202', '200 Business Ave, Los Angeles, CA'),
('HomeGoods Distribution', 'info@homegoods.com', '555-0203', '300 Market St, Phoenix, AZ'),
('Global Sports Supply', 'orders@globalsports.com', '555-0204', '400 Sports Way, Denver, CO'),
('Everyday Products Co', 'support@everydayproducts.com', '555-0205', '500 Commerce Rd, Dallas, TX');


-- ============================================================================
-- WAREHOUSES
-- ============================================================================

INSERT INTO Warehouses (warehouse_name, address, city) VALUES
('San Diego Main Warehouse', '100 Distribution Dr', 'San Diego'),
('Los Angeles Warehouse', '200 Logistics Ave', 'Los Angeles'),
('Phoenix Warehouse', '300 Storage Blvd', 'Phoenix');


-- ============================================================================
-- PRODUCTS
-- ============================================================================

INSERT INTO Products
(product_name, description, price, category_id, supplier_id) VALUES
('Wireless Mouse', 'Wireless computer mouse', 24.99, 1, 1),
('Mechanical Keyboard', 'Mechanical USB keyboard', 79.99, 1, 1),
('USB-C Hub', 'Multi-port USB-C adapter', 39.99, 1, 1),
('Laptop Stand', 'Adjustable aluminum laptop stand', 34.99, 2, 1),
('Office Chair', 'Ergonomic adjustable office chair', 189.99, 4, 3),
('Desk Lamp', 'LED adjustable desk lamp', 29.99, 3, 2),
('Notebook Pack', 'Pack of five notebooks', 12.99, 3, 2),
('Water Bottle', 'Reusable stainless steel bottle', 19.99, 5, 5),
('Blender', 'Kitchen countertop blender', 59.99, 6, 3),
('Yoga Mat', 'Non-slip exercise yoga mat', 25.99, 7, 4),
('Programming Book', 'Introduction to programming', 44.99, 8, 5),
('Board Game', 'Family strategy board game', 32.99, 9, 5);


-- ============================================================================
-- ORDERS
-- ============================================================================

INSERT INTO Orders (customer_id, order_date, status) VALUES
(1, '2026-10-01', 'Delivered'),
(2, '2026-10-02', 'Delivered'),
(3, '2026-10-03', 'Shipped'),
(4, '2026-10-04', 'Processing'),
(5, '2026-10-05', 'Delivered'),
(6, '2026-10-06', 'Shipped'),
(7, '2026-10-07', 'Pending'),
(8, '2026-10-08', 'Delivered'),
(9, '2026-10-09', 'Processing'),
(10, '2026-10-10', 'Cancelled');


-- ============================================================================
-- PURCHASE ORDERS
-- ============================================================================

INSERT INTO Purchase_Orders
(supplier_id, warehouse_id, order_date, expected_delivery_date, status) VALUES
(1, 1, '2026-09-20', '2026-09-27', 'Received'),
(2, 1, '2026-09-21', '2026-09-28', 'Received'),
(3, 2, '2026-09-22', '2026-09-29', 'Received'),
(4, 3, '2026-09-23', '2026-09-30', 'Ordered'),
(5, 2, '2026-09-24', '2026-10-01', 'Received');


-- ============================================================================
-- ORDER ITEMS
-- ============================================================================

INSERT INTO Order_Items
(order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 24.99),
(1, 2, 1, 79.99),
(2, 3, 1, 39.99),
(2, 4, 2, 34.99),
(3, 5, 1, 189.99),
(3, 6, 2, 29.99),
(4, 7, 3, 12.99),
(4, 8, 1, 19.99),
(5, 9, 1, 59.99),
(5, 10, 2, 25.99),
(6, 11, 1, 44.99),
(6, 12, 2, 32.99),
(7, 1, 1, 24.99),
(7, 3, 2, 39.99),
(8, 2, 1, 79.99),
(8, 5, 1, 189.99),
(9, 6, 2, 29.99),
(9, 9, 1, 59.99),
(10, 10, 1, 25.99),
(10, 12, 1, 32.99);


-- ============================================================================
-- PURCHASE ORDER ITEMS
-- ============================================================================

INSERT INTO Purchase_Order_Items
(purchase_order_id, product_id, quantity, unit_cost) VALUES
(1, 1, 100, 15.00),
(1, 2, 75, 50.00),
(1, 3, 80, 25.00),
(1, 4, 50, 20.00),
(2, 6, 100, 18.00),
(2, 7, 200, 7.00),
(3, 5, 40, 130.00),
(3, 9, 60, 40.00),
(4, 10, 100, 15.00),
(5, 8, 120, 12.00),
(5, 11, 80, 30.00),
(5, 12, 70, 20.00);


-- ============================================================================
-- INVENTORY
-- ============================================================================

INSERT INTO Inventory
(warehouse_id, product_id, quantity_on_hand, reorder_point) VALUES
(1, 1, 80, 20),
(1, 2, 60, 15),
(1, 3, 50, 15),
(1, 4, 40, 10),
(1, 5, 15, 10),
(1, 6, 75, 20),
(1, 7, 150, 30),
(1, 8, 90, 20),
(2, 1, 30, 10),
(2, 2, 25, 10),
(2, 3, 35, 10),
(2, 4, 20, 10),
(2, 5, 18, 8),
(2, 6, 45, 15),
(2, 7, 80, 20),
(2, 8, 50, 15),
(3, 9, 40, 10),
(3, 10, 70, 20),
(3, 11, 55, 15),
(3, 12, 60, 15),
(1, 9, 25, 10),
(1, 10, 35, 10),
(2, 11, 30, 10),
(2, 12, 40, 10);


-- ============================================================================
-- SHIPMENTS
-- ============================================================================

INSERT INTO Shipments
(order_item_id, shipment_date, quantity_shipped, tracking_number, status) VALUES
(1, '2026-10-02', 2, 'TRK100001', 'Delivered'),
(2, '2026-10-02', 1, 'TRK100002', 'Delivered'),
(3, '2026-10-03', 1, 'TRK100003', 'Delivered'),
(4, '2026-10-03', 2, 'TRK100004', 'Delivered'),
(5, '2026-10-05', 1, 'TRK100005', 'Shipped'),
(6, '2026-10-05', 2, 'TRK100006', 'Shipped'),
(9, '2026-10-07', 1, 'TRK100007', 'Delivered'),
(10, '2026-10-07', 2, 'TRK100008', 'Delivered'),
(11, '2026-10-08', 1, 'TRK100009', 'Shipped'),
(12, '2026-10-08', 2, 'TRK100010', 'Shipped'),
(15, '2026-10-09', 1, 'TRK100011', 'Delivered'),
(16, '2026-10-09', 1, 'TRK100012', 'Delivered');


-- ============================================================================
-- RETURNS
-- ============================================================================

INSERT INTO Returns
(order_item_id, return_date, quantity_returned, reason, status) VALUES
(1, '2026-10-05', 1, 'Customer received an extra item', 'Approved'),
(9, '2026-10-10', 1, 'Product was damaged', 'Pending'),
(15, '2026-10-12', 1, 'Customer changed their mind', 'Processed');


-- ============================================================================
-- END OF SAMPLE DATA
-- ============================================================================











































