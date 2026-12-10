# Inventory, Orders & Fulfillment System

**COMP 345 Database Management Systems Design - Final Project**

A relational database system designed to manage products, customers, suppliers, warehouse inventory, customer orders, purchase orders, shipments, and returns. The project demonstrates database design, normalization, data integrity, business logic, transaction management, and query performance optimization using MySQL 8.0.

## Table of Contents

1. Overview
2. System Requirements
3. Quick Start
4. Project Structure
5. Database Schema
6. Features
7. Running the Project
8. Testing & Validation
9. Performance Analysis
10. Documentation
11. AI Assistance

## 1. Overview

The Inventory, Orders & Fulfillment System supports a retail or wholesale business by managing inventory and the process of purchasing, selling, shipping, and returning products.

The system supports the following activities:

- **Customer Management:** Store customer contact information and order history.
- **Product Management:** Organize products by category and supplier.
- **Warehouse Management:** Track inventory quantities across multiple warehouses.
- **Order Management:** Record customer orders and their individual items.
- **Purchase Management:** Manage supplier purchase orders and received products.
- **Shipment Tracking:** Monitor shipment dates, quantities, tracking numbers, and statuses.
- **Returns Management:** Record returns and validate returned quantities.
- **Reporting:** Provide inventory, sales, purchasing, customer, and shipment information.

### Key Statistics

- 12 core tables.
- 166 sample records across all tables.
- 5 views for reporting.
- 2 stored functions.
- 2 stored procedures.
- 3 triggers for business rules.
- 5 manually created indexes.
- 10 representative SQL queries.
- Transaction demonstrations using COMMIT, ROLLBACK, SAVEPOINT, and isolation levels.

## 2. System Requirements

### Required Software

- **MySQL 8.0+** - Relational database management system.
- **Git Bash** - Used to execute the shell scripts on Windows.
- **MySQL Command-Line Client** - Used by the shell scripts.
- **Git** - Version control.

### Optional Tools

- **DBeaver** - Used to connect to MySQL, execute SQL scripts, inspect tables, and create the ERD.
- **Visual Studio Code** - Used to edit and organize project files.

## 3. Quick Start

### Using Shell Scripts

The project includes shell scripts to rebuild the database and analyze query performance.

1. Open Git Bash in the project directory.

2. Make the setup script executable:

```bash
chmod +x scripts/load.sh
chmod +x scripts/explain.sh
```

3. Run the database setup script:

```bash
./scripts/load.sh
```

4. Enter the MySQL root password when prompted.

5. Confirm the database reset by typing `YES`.

**Important:** The setup script drops and recreates the `comp345_inventory` database. Existing data in that database will be permanently erased.

After successful execution, the script creates the database, tables, sample data, views, functions, procedures, triggers, and indexes.

To run the performance analysis:

```bash
./scripts/explain.sh
```

The script runs three performance comparisons using MySQL EXPLAIN ANALYZE.

## 4. Project Structure

```text
comp345-inventory-system/
|
|-- README.md
|
|-- docs/
|   |-- erd.png
|   |-- design_rationale.md
|
|-- sql/
|   |-- 01_schema.sql
|   |-- 02_seed.sql
|   |-- 03_views.sql
|   |-- 04_functions.sql
|   |-- 05_triggers.sql
|   |-- 06_indexes.sql
|   |-- 07_queries.sql
|   |-- 08_transactions.sql
|   |-- 09_performance.sql
|
|-- scripts/
|   |-- load.sh
|   |-- explain.sh
|
|-- data/
```

## 5. Database Schema

### Core Entities (12 Tables)

1. **Customers** - Stores customer names, contact information, and addresses.
2. **Categories** - Stores product categories and descriptions.
3. **Suppliers** - Stores supplier contact and business information.
4. **Products** - Stores product names, descriptions, prices, and supplier/category references.
5. **Warehouses** - Stores warehouse names and location information.
6. **Orders** - Stores customer orders, dates, and statuses.
7. **Order_Items** - Connects customer orders with products and stores quantities and unit prices.
8. **Purchase_Orders** - Stores supplier purchase orders and receiving warehouse information.
9. **Purchase_Order_Items** - Connects purchase orders with products and stores quantities and unit costs.
10. **Inventory** - Tracks product quantities and reorder points at each warehouse.
11. **Shipments** - Stores shipment dates, quantities, tracking numbers, and statuses.
12. **Returns** - Stores returned quantities, dates, reasons, and statuses.

### Key Relationships

- **Customers and Orders:** One customer can have multiple orders.
- **Categories and Products:** One category can contain multiple products.
- **Suppliers and Products:** One supplier can supply multiple products.
- **Orders and Products:** Many-to-many relationship resolved through Order_Items.
- **Purchase_Orders and Products:** Many-to-many relationship resolved through Purchase_Order_Items.
- **Products and Warehouses:** Many-to-many relationship resolved through Inventory.

### Constraints

The database uses:

- Primary keys to uniquely identify records.
- Foreign keys to maintain relationships between tables.
- NOT NULL constraints for required values.
- UNIQUE constraints to prevent duplicate values.
- CHECK constraints to enforce business rules.
- Referential integrity rules to prevent invalid parent-child relationships.

## 6. Features

### Business Logic

- Inventory quantity tracking across warehouses.
- Purchase order receiving and inventory updates.
- Shipment stock validation before shipping.
- Automatic inventory deduction when a shipment changes to Shipped.
- Return quantity validation.
- Inventory restoration when approved returns are processed.

### Views

The database includes five views:

1. `vw_inventory_status`
2. `vw_product_sales_summary`
3. `vw_purchase_order_summary`
4. `vw_customer_purchase_history`
5. `vw_shipment_tracking`

The customer purchase history view masks portions of customer names and email addresses for reporting.

### Stored Functions and Procedures

**Functions:**

- `fn_get_available_stock` - Retrieves available stock for a product at a warehouse.
- `fn_calculate_order_total` - Calculates an order total from its order items.

**Stored Procedures:**

- `sp_receive_purchase_order` - Receives a purchase order and updates warehouse inventory.
- `sp_process_return` - Processes an approved return and restores returned quantities to inventory.

### Triggers

- `trg_check_shipment_stock` - Checks available inventory before a shipment changes to Shipped.
- `trg_deduct_shipped_inventory` - Deducts inventory after a shipment changes to Shipped.
- `trg_validate_return_quantity` - Prevents returned quantities from exceeding the quantity purchased.

## 7. Running the Project

### 7.1 Database Setup

Run the setup script from the project directory:

```bash
./scripts/load.sh
```

This script recreates the database and executes SQL files `01_schema.sql` through `06_indexes.sql`.

### 7.2 Run Sample Queries

Using the MySQL command-line client:

```bash
mysql -u root -p comp345_inventory < sql/07_queries.sql
```

Alternatively, open `07_queries.sql` in DBeaver, select the `comp345_inventory` connection, and execute the script.

### 7.3 Test Transactions

Using the MySQL command-line client:

```bash
mysql -u root -p comp345_inventory < sql/08_transactions.sql
```

Alternatively, execute `08_transactions.sql` in DBeaver.

The transaction script demonstrates successful and failed operations, COMMIT, ROLLBACK, SAVEPOINT, constraints, triggers, and transaction isolation behavior.

### 7.4 Performance Analysis

Run:

```bash
./scripts/explain.sh
```

This executes the performance tests in `09_performance.sql`.

## 8. Testing & Validation

The project was tested by rebuilding the database and running the performance and transaction scripts.

### Database Setup Results

The `load.sh` script successfully rebuilt the database and verified the following objects:

| Database Object | Count |
|---|---:|
| Base Tables | 12 |
| Views | 5 |
| Stored Procedures | 2 |
| Functions | 2 |
| Triggers | 3 |

### Sample Data Results

| Table | Row Count |
|---|---:|
| Customers | 50 |
| Categories | 10 |
| Suppliers | 5 |
| Products | 12 |
| Warehouses | 3 |
| Orders | 10 |
| Purchase_Orders | 5 |
| Order_Items | 20 |
| Purchase_Order_Items | 12 |
| Inventory | 24 |
| Shipments | 12 |
| Returns | 3 |
| **Total** | **166** |

### Transaction Testing

The `08_transactions.sql` script was executed in DBeaver. The transaction tests reported successful results.

The tests demonstrate:

- Successful transactions using COMMIT.
- Failed operations using ROLLBACK.
- SAVEPOINT and partial rollback.
- Constraint and trigger validation.
- Transaction isolation and row locking.

## 9. Performance Analysis

The project uses five manually created indexes to support common query patterns.

### Index Strategy

| Index | Purpose |
|---|---|
| `idx_orders_customer_date` | Find customer orders within a date range. |
| `idx_orders_status_date` | Filter orders by status and date. |
| `idx_purchase_orders_supplier_date` | Find purchase orders by supplier and date. |
| `idx_shipments_order_item_date` | Find shipments by order item and date. |
| `idx_returns_order_item_status` | Find returns by order item and status. |

### EXPLAIN ANALYZE Testing

Three queries were tested with and without their selected indexes using MySQL EXPLAIN ANALYZE.

The tests compare table scans with index range scans. The latest execution showed that MySQL recognized and used all three selected indexes.

The actual execution times and discussion of the performance results are documented in `docs/design_rationale.md`, Section 7.3.

Indexes improve certain read operations but require additional storage and maintenance during INSERT, UPDATE, and DELETE operations.

## 10. Documentation

### Design Documents

- **`docs/erd.png`** - Entity-Relationship Diagram showing the database tables and relationships.
- **`docs/design_rationale.md`** - Documents requirements, conceptual design, functional dependencies, normalization, schema decisions, performance optimization, security, integrity, and limitations.

### SQL Documentation

The SQL files are organized by implementation stage:

- `01_schema.sql` - Tables and constraints.
- `02_seed.sql` - Sample data.
- `03_views.sql` - Reporting views.
- `04_functions.sql` - Stored functions and procedures.
- `05_triggers.sql` - Business-rule triggers.
- `06_indexes.sql` - Index creation.
- `07_queries.sql` - Representative query workload.
- `08_transactions.sql` - Transaction and ACID demonstrations.
- `09_performance.sql` - Query performance comparisons.

## 11. AI Assistance

ChatGPT by OpenAI was used as an assistance tool during project development.

Assistance included brainstorming database design decisions, explaining SQL concepts, drafting and reviewing SQL scripts, helping troubleshoot MySQL execution issues, and preparing project documentation.

AI-generated suggestions and code were reviewed and tested against the MySQL database. The final implementation and verification were performed using MySQL, DBeaver, Visual Studio Code, and Git.

Representative prompts included requests to:

- Help design a database for an Inventory, Orders & Fulfillment System.
- Explain and review SQL schema, constraints, triggers, functions, and procedures.
- Help create database setup and performance analysis scripts.
- Explain query execution plans and index performance.
- Review project documentation against the COMP 345 final project requirements.

---

**Course:** COMP 345 - Database Management Systems Design  
**Database:** MySQL 8.0  
**Project:** Inventory, Orders & Fulfillment System