# Inventory, Orders & Fulfillment System - Design Rationale

**COMP 345 Database Management Systems Design - Final Project**

## Table of Contents
1. Requirements Analysis
2. Conceptual Design
3. Functional Dependencies
4. Normalization Process
5. Logical Schema Design
6. Physical Design Decisions
7. Performance Optimization
8. Security & Integrity
9. Trade-offs & Limitations
10. Conclusion

---

# 1. Requirements Analysis

## 1.1 Business Scope

The Inventory, Orders & Fulfillment System supports a retail or wholesale business by storing product and customer information, tracking stock across warehouses, recording purchases from suppliers, managing customer orders, and tracking shipments and returns.

The intended user groups are:

- **Inventory Managers:** Monitor warehouse stock levels and reorder points.
- **Sales Staff:** Maintain customer records and create customer orders.
- **Purchasing Staff:** Create and monitor purchase orders.
- **Warehouse Staff:** Receive products, prepare shipments, and process returns.

This project focuses on database storage, integrity, reporting, and transaction behavior. It does not implement a complete front-end application.

## 1.2 Core Business Rules

The database implements or supports these rules:

1. Product prices and purchase costs cannot be negative.
2. Inventory quantities and reorder points cannot be negative.
3. Order-item, purchase-order-item, shipment, and return quantities must be positive.
4. Each product references a valid category and one designated supplier.
5. Products and warehouses are connected through the Inventory bridge table.
6. Each purchase order references a supplier and a receiving warehouse.
7. A shipment cannot change to Shipped unless sufficient stock is available in a warehouse selected by the shipment trigger.
8. Inventory is deducted when a shipment changes to Shipped.
9. Total returns for an order item cannot exceed the quantity purchased.
10. The return-processing procedure adds approved returned quantities back into inventory.

Primary keys, foreign keys, UNIQUE and CHECK constraints, stored procedures, and triggers enforce these rules.

## 1.3 Main Transactions and Reports

Important operations include creating customer orders and order items, creating purchase orders, receiving purchased products into warehouse inventory, processing shipments, and processing returns. Some operations affect multiple related records, so transaction handling is important.

Views and SQL queries support inventory monitoring, reorder checks, product sales, purchase-order summaries, customer purchase history, and shipment tracking.

---

# 2. Conceptual Design

## 2.1 Entity Identification

The implemented schema contains 12 core entities:

1. **Customers** - customer names, contact information, and addresses.
2. **Categories** - product category names and descriptions.
3. **Suppliers** - supplier contact and business information.
4. **Products** - product descriptions, prices, and category and supplier references.
5. **Warehouses** - warehouse names and location information.
6. **Orders** - customer order dates and statuses.
7. **Order_Items** - products, quantities, and unit prices within customer orders.
8. **Purchase_Orders** - supplier purchases and receiving warehouses.
9. **Purchase_Order_Items** - products, quantities, and unit costs within purchase orders.
10. **Inventory** - stock quantities and reorder points for each warehouse/product combination.
11. **Shipments** - shipment dates, quantities, tracking numbers, and statuses.
12. **Returns** - returned quantities, dates, reasons, and statuses.

## 2.2 Relationships and Cardinality

The schema includes these one-to-many relationships:

- Customers to Orders.
- Categories to Products.
- Suppliers to Products and Purchase_Orders.
- Warehouses to Purchase_Orders.
- Orders to Order_Items.
- Products to Order_Items and Purchase_Order_Items.
- Purchase_Orders to Purchase_Order_Items.
- Order_Items to Shipments and Returns.

The design resolves three many-to-many relationships with bridge tables:

**Products and Warehouses - Inventory:** A product can be stored in multiple warehouses, and a warehouse can store multiple products. Inventory connects the two and stores `quantity_on_hand` and `reorder_point`. Its composite primary key is `(warehouse_id, product_id)`.

**Orders and Products - Order_Items:** An order can contain multiple products, and a product can appear in multiple orders. Order_Items connects Orders and Products and stores the purchased quantity and unit price.

**Purchase_Orders and Products - Purchase_Order_Items:** A purchase order can contain multiple products, and a product can appear in multiple purchase orders. Purchase_Order_Items connects Purchase_Orders and Products and stores the ordered quantity and unit cost.

The ERD documents the implemented tables and foreign-key relationships. These bridge tables store relationship-specific attributes rather than placing multiple product values in one field.

---

# 3. Functional Dependencies

A functional dependency (FD) describes how one attribute or a set of attributes determines other attributes in a relation. The main dependencies in the implemented schema are:

```text
Customers:
customer_id -> first_name, last_name, email, phone, address
email -> customer_id

Categories:
category_id -> category_name, description
category_name -> category_id

Suppliers:
supplier_id -> supplier_name, email, phone, address

Products:
product_id -> product_name, description, price, category_id, supplier_id

Warehouses:
warehouse_id -> warehouse_name, address, city

Orders:
order_id -> customer_id, order_date, status

Order_Items:
order_item_id -> order_id, product_id, quantity, unit_price
(order_id, product_id) -> quantity, unit_price

Purchase_Orders:
purchase_order_id -> supplier_id, warehouse_id,
                     order_date, expected_delivery_date, status

Purchase_Order_Items:
purchase_order_item_id -> purchase_order_id, product_id,
                          quantity, unit_cost
(purchase_order_id, product_id) -> quantity, unit_cost

Inventory:
(warehouse_id, product_id) -> quantity_on_hand, reorder_point

Shipments:
shipment_id -> order_item_id, shipment_date, quantity_shipped,
               tracking_number, status

Returns:
return_id -> order_item_id, return_date, quantity_returned,
             reason, status
```

UNIQUE constraints enforce customer email, category name, the product/order combinations in the two order-item tables, and other unique values. Supplier email and shipment tracking number are nullable in the implementation; their uniqueness applies when a value is supplied. The corresponding dependencies therefore apply to non-NULL values.

## 3.1 Transitive Dependencies

Customer details are stored in Customers rather than repeated in Orders:

```text
order_id -> customer_id
customer_id -> first_name, last_name, email, phone, address
```

Storing customer details in Orders would repeat information for every order and could cause update anomalies. The design stores customer details once and retrieves them with a JOIN.

---

# 4. Normalization Process

The schema was designed to reach Third Normal Form (3NF). BCNF was also considered when reviewing the functional dependencies.

## 4.1 First Normal Form (1NF)

1NF requires atomic values and no repeating groups. An order should not store a comma-separated product list in one column. Instead, each product is represented by a separate Order_Items row:

```text
order_item_id | order_id | product_id | quantity
--------------|----------|------------|---------
1             | 1        | 1          | 1
2             | 1        | 2          | 2
3             | 1        | 3          | 1
```

Each field contains one value, and each row represents one order item.

## 4.2 Second Normal Form (2NF)

2NF requires 1NF and requires each non-key attribute to depend on the entire candidate key. Inventory has a composite key:

```text
(warehouse_id, product_id) -> quantity_on_hand, reorder_point
```

Product descriptions and prices depend on `product_id`, not on the full warehouse/product key. Those attributes belong in Products, while warehouse-specific stock values belong in Inventory. This avoids partial dependencies.

## 4.3 Third Normal Form (3NF)

3NF requires 2NF and removes transitive dependencies of non-key attributes on candidate keys. Customer information is separated from Orders:

```text
Orders:
order_id -> customer_id, order_date, status

Customers:
customer_id -> first_name, last_name, email, phone, address
```

Customer details are stored in Customers and accessed through the customer foreign key. This reduces duplication and helps prevent insertion, update, and deletion anomalies.

## 4.4 Boyce-Codd Normal Form (BCNF)

BCNF requires every determinant in a non-trivial functional dependency to be a superkey. The schema enforces alternate candidate keys through UNIQUE constraints, including customer email, category name, and the product/order combinations in the order-item tables. Inventory uses its warehouse/product composite primary key.

The design targets 3NF. The listed key dependencies are consistent with BCNF, but this document does not claim a complete formal BCNF proof for every possible dependency in every table.

## 4.5 Denormalization

The project does not intentionally duplicate calculated order totals or product sales totals in the core tables. Those values can be calculated from order items and related records. Views provide reusable reporting queries without storing another copy of calculated values.

`Inventory.quantity_on_hand` is maintained as operational stock state for warehouse operations; it is not a duplicated sales-summary value.

---

# 5. Logical Schema Design

## 5.1 Primary Keys

Most tables use surrogate integer primary keys, such as `customer_id`, `product_id`, `order_id`, `purchase_order_id`, `shipment_id`, and `return_id`. These provide stable identifiers and straightforward foreign-key relationships.

Inventory uses a composite primary key:

```sql
PRIMARY KEY (warehouse_id, product_id)
```

This prevents multiple Inventory records for the same product at the same warehouse.

## 5.2 Foreign Keys and Referential Integrity

Foreign keys connect child records to valid parent records. Examples include:

- `Orders.customer_id` references `Customers.customer_id`.
- `Products.category_id` and `Products.supplier_id` reference Categories and Suppliers.
- `Order_Items` references Orders and Products.
- `Purchase_Order_Items` references Purchase_Orders and Products.
- Inventory references Warehouses and Products.
- Shipments and Returns reference Order_Items.

The implemented schema contains 13 foreign-key relationships. They use `ON DELETE NO ACTION` and `ON UPDATE NO ACTION`, preventing parent changes or deletions that would invalidate existing child records.

## 5.3 UNIQUE, NOT NULL, and CHECK Constraints

UNIQUE constraints are used for values or combinations that must not be duplicated, including customer email, category name, supplier email when supplied, tracking number when supplied, and product/order combinations in Order_Items and Purchase_Order_Items.

NOT NULL constraints identify required values. The implementation contains 14 CHECK constraints. They enforce rules including nonnegative product prices and purchase costs, nonnegative inventory quantities and reorder points, positive order-item/purchase-order-item/shipment/return quantities, valid status values, and expected purchase delivery dates that are not earlier than order dates.

These constraints protect data even when SQL is executed directly rather than through an application.

## 5.4 Data Types

The implementation uses MySQL types suited to the stored information. Integer types are used for identifiers and quantities. DECIMAL is used for monetary values to preserve exact decimal precision. DATE is used for date-only business events, and character types store names, contact information, descriptions, and statuses.

---

# 6. Physical Design Decisions

## 6.1 DBMS and Development Tool

The project uses MySQL 8.0. DBeaver was used to connect to the database, execute SQL scripts, inspect database objects, and create and export the ERD.

MySQL supports the relational features used in this project, including constraints, views, stored procedures, functions, triggers, transactions, indexes, common table expressions, and window functions.

## 6.2 Database-Level Integrity

Validation is implemented in the database rather than relying only on application-side checks. Primary and foreign keys maintain relationships; UNIQUE and CHECK constraints enforce data rules; and triggers enforce rules that depend on related rows or changes in record status.

---

# 7. Performance Optimization

## 7.1 Indexing Strategy

Five manually created composite indexes support query patterns used by the project:

```sql
CREATE INDEX idx_orders_customer_date
ON Orders(customer_id, order_date);

CREATE INDEX idx_orders_status_date
ON Orders(status, order_date);

CREATE INDEX idx_purchase_orders_supplier_date
ON Purchase_Orders(supplier_id, order_date);

CREATE INDEX idx_shipments_order_item_date
ON Shipments(order_item_id, shipment_date);

CREATE INDEX idx_returns_order_item_status
ON Returns(order_item_id, status);
```

The indexes place commonly filtered columns first, followed by a related date or status column. For example, `idx_orders_customer_date` supports finding a customer's orders over a date range. The purchase-order index supports searches by supplier and date, while the shipment index supports finding shipment records for an order item and date.

## 7.2 Query Workload

The project includes ten representative queries in `sql/07_queries.sql`. They demonstrate multi-table joins (including a join of at least three tables), aggregation and GROUP BY, common table expressions, window functions, subqueries, correlated/existence checks such as EXISTS, and grouped reporting.

The workload covers the implemented inventory, customer order, purchasing, shipment, and return data.

## 7.3 EXPLAIN ANALYZE Testing

Three query patterns were tested using MySQL `EXPLAIN ANALYZE`. For each baseline, `IGNORE INDEX` made the selected composite index unavailable to that query. The comparison query ran with the index available, using the same query conditions.

| Query pattern and index | Without selected index | With index available |
|---|---:|---:|
| Customer orders by date - `idx_orders_customer_date` | 0.0723 s | 0.0230 s |
| Purchase orders by supplier/date - `idx_purchase_orders_supplier_date` | 0.3310 s | 0.0263 s |
| Shipments by order item/date - `idx_shipments_order_item_date` | 5.5100 s | 0.0216 s |

The indexed execution plans used the intended composite indexes, and the recorded times were lower in the indexed runs. These are observed times from individual runs on the local project database, not guaranteed performance for other machines or larger databases. Results can vary with caching, hardware, database size, and system activity. The baseline disables the selected index, not necessarily every index in the database.

## 7.4 Indexing Trade-offs

Indexes can improve reads that match their leading columns, but they require storage and must be maintained when rows are inserted, updated, or deleted. The project uses a limited set of composite indexes aimed at common access patterns rather than indexing every column.

---

# 8. Security & Integrity

## 8.1 Views

The database implements five views:

1. `vw_inventory_status`
2. `vw_product_sales_summary`
3. `vw_purchase_order_summary`
4. `vw_customer_purchase_history`
5. `vw_shipment_tracking`

They provide reusable reporting results for inventory, sales, purchasing, customer history, and shipment tracking.

`vw_customer_purchase_history` masks portions of customer names and email addresses. This demonstrates a way to limit exposure of customer information in a reporting result. It is a view, not a complete authentication or role-based access-control system.

## 8.2 Stored Functions and Procedures

The implementation includes two functions:

- `fn_get_available_stock` retrieves the available quantity of a product at a warehouse.
- `fn_calculate_order_total` calculates an order total from its order items.

It also includes two procedures:

- `sp_receive_purchase_order` receives a purchase order, updates warehouse inventory, and updates the purchase order status.
- `sp_process_return` processes an approved return and adds the returned quantity back into inventory.

These routines centralize reusable database operations and business logic.

## 8.3 Triggers

Three triggers enforce rules involving related records or status changes:

- `trg_check_shipment_stock` checks that sufficient stock is available before a shipment changes to Shipped.
- `trg_deduct_shipped_inventory` deducts the shipped quantity from inventory after the shipment changes to Shipped.
- `trg_validate_return_quantity` checks that total returns for an order item do not exceed the quantity purchased.

The shipment logic selects one warehouse with sufficient stock for the shipment. It does not split one shipment across multiple warehouses.

## 8.4 Transaction Testing and ACID

`sql/08_transactions.sql` demonstrates successful operations, rollback, savepoint behavior, an isolation-level and row-locking example, a valid return-trigger test that is rolled back, and expected constraint/trigger failure tests. A helper procedure catches expected errors so the script can report whether invalid operations were rejected.

The examples demonstrate:

- **Atomicity:** Related statements can be committed together or rolled back.
- **Consistency:** Constraints and triggers reject invalid data or operations.
- **Isolation:** The script sets READ COMMITTED and uses `SELECT ... FOR UPDATE` to lock an inventory row. A second concurrent session is required to observe blocking directly.
- **Durability:** A committed transaction remains stored and can be checked by later queries.

The script also demonstrates SAVEPOINT and partial rollback. The transaction test file was run in DBeaver, and the reported test results were successful. The isolation example demonstrates the selected isolation level and row-locking statement; it is not a full two-session concurrency experiment.

---

# 9. Trade-offs & Limitations

## 9.1 Design Trade-offs

**Surrogate keys:** Integer surrogate keys provide stable identifiers and straightforward foreign-key relationships. UNIQUE constraints preserve uniqueness for important business values.

**Normalized core tables:** Keeping customer, product, and order information in separate related tables reduces duplication. Views and joins provide combined information when needed.

**Composite indexes:** The five composite indexes target common filtering patterns. They improve some reads but add storage and write-maintenance costs.

**Shipment-time inventory deduction:** Inventory is deducted when a shipment changes to Shipped rather than when the customer order is first created. This ties stock deduction to shipment processing.

## 9.2 Current Limitations

1. **One designated supplier per product:** Products reference one supplier. There is no alternative-supplier bridge table.
2. **Warehouse allocation:** The shipment trigger selects one warehouse with enough stock. It does not distribute a shipment across multiple warehouses.
3. **Repeated shipment status changes:** Changing a shipment away from Shipped and then back to Shipped can cause inventory to be deducted again. The implementation does not have a separate one-time deduction flag.
4. **Shipping integration:** Tracking numbers and statuses are stored, but external carrier services are not integrated.
5. **Payment processing:** Orders are recorded, but actual payment processing is not implemented.
6. **Application security:** The customer-history view masks some information, but there is no application login or complete role-based permission system.
7. **Return policy:** Returned quantities are validated, but time-based return eligibility is not enforced.
8. **Isolation demonstration:** The transaction script demonstrates READ COMMITTED and `SELECT FOR UPDATE`; observing lock blocking requires a second concurrent session.

## 9.3 Future Enhancements

Possible improvements include multiple suppliers per product, backorder management, automatic reorder notifications, advanced warehouse allocation, carrier integration, payment processing, application accounts and roles, and inventory forecasting. These are future possibilities, not features claimed as part of the current implementation.

---

# 10. Conclusion

The Inventory, Orders & Fulfillment System demonstrates a relational database for managing customers, products, suppliers, warehouses, inventory, customer orders, purchasing, shipments, and returns.

The implemented schema contains 12 core tables, 13 foreign-key relationships, and 166 sample rows. It includes populated bridge tables, primary and foreign keys, UNIQUE and CHECK constraints, five views, two functions, two stored procedures, three triggers, ten workload queries, and five manually created composite indexes.

The project also demonstrates normalization, reporting, performance testing with `EXPLAIN ANALYZE`, and transaction behavior using COMMIT, ROLLBACK, SAVEPOINT, isolation-level settings, and row locking. The design documents both implemented features and current limitations so that its claims match the database that was built.

---

**Course:** COMP 345 - Database Management Systems Design  
**Database:** MySQL 8.0  
**Project:** Inventory, Orders & Fulfillment System
