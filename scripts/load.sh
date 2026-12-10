#!/usr/bin/env bash

# COMP 345 - Inventory, Orders & Fulfillment System
# Rebuilds the database and runs SQL files 01 through 06.
# WARNING: This deletes the existing comp345_inventory database.

set -Eeuo pipefail

DB_NAME="comp345_inventory"
DB_USER="${MYSQL_USER:-root}"
DB_HOST="${MYSQL_HOST:-localhost}"
DB_PORT="${MYSQL_PORT:-3306}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SQL_DIR="$PROJECT_ROOT/sql"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info() { echo -e "${YELLOW}[INFO] $1${NC}"; }
success() { echo -e "${GREEN}[PASS] $1${NC}"; }
fail() { echo -e "${RED}[FAIL] $1${NC}" >&2; }

if ! command -v mysql >/dev/null 2>&1; then
    fail "MySQL command-line client was not found in PATH."
    echo "Check that MySQL Server 8.0/bin is in your PATH, then reopen Git Bash."
    exit 1
fi

for filename in 01_schema.sql 02_seed.sql 03_views.sql 04_functions.sql 05_triggers.sql 06_indexes.sql; do
    if [[ ! -f "$SQL_DIR/$filename" ]]; then
        fail "Missing SQL file: $SQL_DIR/$filename"
        exit 1
    fi
done

if [[ -z "${MYSQL_PASSWORD:-}" ]]; then
    read -r -s -p "MySQL password for ${DB_USER}: " DB_PASSWORD
    echo
else
    DB_PASSWORD="$MYSQL_PASSWORD"
fi

# Store credentials temporarily so the password is not shown in the process list.
MYSQL_CNF="$(mktemp)"
trap 'rm -f "$MYSQL_CNF"' EXIT
chmod 600 "$MYSQL_CNF"
ESCAPED_PASSWORD="${DB_PASSWORD//\\/\\\\}"
ESCAPED_PASSWORD="${ESCAPED_PASSWORD//\"/\\\"}"
printf '[client]\nuser="%s"\npassword="%s"\nhost="%s"\nport=%s\n' \
    "$DB_USER" "$ESCAPED_PASSWORD" "$DB_HOST" "$DB_PORT" > "$MYSQL_CNF"
unset DB_PASSWORD ESCAPED_PASSWORD

mysql_cmd() {
    mysql --defaults-extra-file="$MYSQL_CNF" "$@"
}

echo
echo "Inventory, Orders & Fulfillment - Database Setup"
echo "Database: $DB_NAME"
echo "MySQL:    $DB_HOST:$DB_PORT"
echo "User:     $DB_USER"
echo

info "Checking MySQL connection..."
if ! mysql_cmd --batch --skip-column-names -e "SELECT 1;" >/dev/null; then
    fail "Could not connect to MySQL. Check your credentials and make sure MySQL is running."
    exit 1
fi
success "Connected to MySQL."

echo
echo "Database reset confirmation"
echo "This will permanently delete all existing data in '$DB_NAME'."
read -r -p "Type YES to continue: " CONFIRM
if [[ "$CONFIRM" != "YES" ]]; then
    info "Cancelled. No database changes were made."
    exit 0
fi

info "Dropping and recreating $DB_NAME..."
mysql_cmd -e "DROP DATABASE IF EXISTS \`$DB_NAME\`; CREATE DATABASE \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"
success "Database created."

run_sql_file() {
    local filename="$1"
    local description="$2"
    info "$description"
    mysql_cmd "$DB_NAME" < "$SQL_DIR/$filename"
    success "$filename completed."
}

run_sql_file "01_schema.sql" "Step 1 of 6: Creating tables and constraints..."
run_sql_file "02_seed.sql" "Step 2 of 6: Loading sample data..."
run_sql_file "03_views.sql" "Step 3 of 6: Creating views..."
run_sql_file "04_functions.sql" "Step 4 of 6: Creating functions and procedures..."
run_sql_file "05_triggers.sql" "Step 5 of 6: Creating triggers..."
run_sql_file "06_indexes.sql" "Step 6 of 6: Creating indexes..."

echo
echo "Verifying database objects and sample data..."
mysql_cmd --table "$DB_NAME" <<'SQL'
SELECT 'Base tables' AS object_type, COUNT(*) AS object_count
FROM information_schema.tables
WHERE table_schema = 'comp345_inventory' AND table_type = 'BASE TABLE'
UNION ALL
SELECT 'Views', COUNT(*)
FROM information_schema.views
WHERE table_schema = 'comp345_inventory'
UNION ALL
SELECT 'Procedures', COUNT(*)
FROM information_schema.routines
WHERE routine_schema = 'comp345_inventory' AND routine_type = 'PROCEDURE'
UNION ALL
SELECT 'Functions', COUNT(*)
FROM information_schema.routines
WHERE routine_schema = 'comp345_inventory' AND routine_type = 'FUNCTION'
UNION ALL
SELECT 'Triggers', COUNT(*)
FROM information_schema.triggers
WHERE trigger_schema = 'comp345_inventory';

SELECT 'Customers' AS table_name, COUNT(*) AS row_count FROM Customers
UNION ALL SELECT 'Categories', COUNT(*) FROM Categories
UNION ALL SELECT 'Suppliers', COUNT(*) FROM Suppliers
UNION ALL SELECT 'Products', COUNT(*) FROM Products
UNION ALL SELECT 'Warehouses', COUNT(*) FROM Warehouses
UNION ALL SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL SELECT 'Purchase_Orders', COUNT(*) FROM Purchase_Orders
UNION ALL SELECT 'Order_Items', COUNT(*) FROM Order_Items
UNION ALL SELECT 'Purchase_Order_Items', COUNT(*) FROM Purchase_Order_Items
UNION ALL SELECT 'Inventory', COUNT(*) FROM Inventory
UNION ALL SELECT 'Shipments', COUNT(*) FROM Shipments
UNION ALL SELECT 'Returns', COUNT(*) FROM Returns;
SQL

echo
success "Database '$DB_NAME' has been rebuilt and verified."
echo "You can now use DBeaver or run sql/07_queries.sql and sql/08_transactions.sql."