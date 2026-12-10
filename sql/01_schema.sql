USE comp345_inventory;

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(255),

    PRIMARY KEY (customer_id)
);

CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255),

    PRIMARY KEY (category_id)
);

CREATE TABLE Suppliers (
    supplier_id INT AUTO_INCREMENT,
    supplier_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(255),

    PRIMARY KEY (supplier_id)
);

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    price DECIMAL(10,2) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,

    PRIMARY KEY (product_id),

    CONSTRAINT chk_product_price
        CHECK (price >= 0),

    CONSTRAINT fk_products_categories
        FOREIGN KEY (category_id)
        REFERENCES Categories(category_id),

    CONSTRAINT fk_products_suppliers
        FOREIGN KEY (supplier_id)
        REFERENCES Suppliers(supplier_id)
);

CREATE TABLE Warehouses (
    warehouse_id INT AUTO_INCREMENT,
    warehouse_name VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,

    PRIMARY KEY (warehouse_id)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',

    PRIMARY KEY (order_id),

    CONSTRAINT chk_order_status
        CHECK (status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),

    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id)
);

CREATE TABLE Purchase_Orders (
    purchase_order_id INT AUTO_INCREMENT,
    supplier_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    order_date DATE NOT NULL,
    expected_delivery_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',

    PRIMARY KEY (purchase_order_id),

    CONSTRAINT chk_purchase_order_status
        CHECK (status IN ('Pending', 'Ordered', 'Received', 'Cancelled')),

    CONSTRAINT chk_expected_delivery
        CHECK (
            expected_delivery_date IS NULL
            OR expected_delivery_date >= order_date
        ),

    CONSTRAINT fk_purchase_orders_suppliers
        FOREIGN KEY (supplier_id)
        REFERENCES Suppliers(supplier_id),

    CONSTRAINT fk_purchase_orders_warehouses
        FOREIGN KEY (warehouse_id)
        REFERENCES Warehouses(warehouse_id)
);

CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_item_id),
    CONSTRAINT chk_order_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_item_price CHECK (unit_price >= 0),
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id),
    CONSTRAINT fk_order_items_orders
        FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    CONSTRAINT fk_order_items_products
        FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

CREATE TABLE Purchase_Order_Items (
    purchase_order_item_id INT AUTO_INCREMENT,
    purchase_order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (purchase_order_item_id),
    CONSTRAINT chk_po_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_po_item_cost CHECK (unit_cost >= 0),
    CONSTRAINT uq_purchase_order_product
        UNIQUE (purchase_order_id, product_id),
    CONSTRAINT fk_po_items_purchase_orders
        FOREIGN KEY (purchase_order_id)
        REFERENCES Purchase_Orders(purchase_order_id),
    CONSTRAINT fk_po_items_products
        FOREIGN KEY (product_id)
        REFERENCES Products(product_id)
);

CREATE TABLE Inventory (
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity_on_hand INT NOT NULL DEFAULT 0,
    reorder_point INT NOT NULL DEFAULT 10,
    PRIMARY KEY (warehouse_id, product_id),
    CONSTRAINT chk_inventory_quantity CHECK (quantity_on_hand >= 0),
    CONSTRAINT chk_inventory_reorder CHECK (reorder_point >= 0),
    CONSTRAINT fk_inventory_warehouses
        FOREIGN KEY (warehouse_id)
        REFERENCES Warehouses(warehouse_id),
    CONSTRAINT fk_inventory_products
        FOREIGN KEY (product_id)
        REFERENCES Products(product_id)
);

CREATE TABLE Shipments (
    shipment_id INT AUTO_INCREMENT,
    order_item_id INT NOT NULL,
    shipment_date DATE NOT NULL,
    quantity_shipped INT NOT NULL,
    tracking_number VARCHAR(100) UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'Preparing',
    PRIMARY KEY (shipment_id),
    CONSTRAINT chk_shipment_quantity CHECK (quantity_shipped > 0),
    CONSTRAINT chk_shipment_status
        CHECK (status IN ('Preparing', 'Shipped', 'Delivered')),
    CONSTRAINT fk_shipments_order_items
        FOREIGN KEY (order_item_id)
        REFERENCES Order_Items(order_item_id)
);

CREATE TABLE Returns (
    return_id INT AUTO_INCREMENT,
    order_item_id INT NOT NULL,
    return_date DATE NOT NULL,
    quantity_returned INT NOT NULL,
    reason VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    PRIMARY KEY (return_id),
    CONSTRAINT chk_return_quantity CHECK (quantity_returned > 0),
    CONSTRAINT chk_return_status
        CHECK (status IN ('Pending', 'Approved', 'Rejected', 'Processed')),
    CONSTRAINT fk_returns_order_items
        FOREIGN KEY (order_item_id)
        REFERENCES Order_Items(order_item_id)
);

USE comp345_inventory;

SHOW TABLES;








