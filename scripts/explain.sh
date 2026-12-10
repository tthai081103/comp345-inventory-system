#!/usr/bin/env bash

# COMP 345 - Inventory, Orders & Fulfillment System
# Runs the three EXPLAIN ANALYZE comparisons in sql/09_performance.sql.
# This script does not delete data or change indexes.

set -Eeuo pipefail

DB_NAME="comp345_inventory"
DB_USER="${MYSQL_USER:-root}"
DB_HOST="${MYSQL_HOST:-localhost}"
DB_PORT="${MYSQL_PORT:-3306}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
PERFORMANCE_FILE="$PROJECT_ROOT/sql/09_performance.sql"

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

if [[ ! -f "$PERFORMANCE_FILE" ]]; then
    fail "Could not find sql/09_performance.sql."
    exit 1
fi

if [[ -z "${MYSQL_PASSWORD:-}" ]]; then
    read -r -s -p "MySQL password for ${DB_USER}: " DB_PASSWORD
    echo
else
    DB_PASSWORD="$MYSQL_PASSWORD"
fi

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
echo "Inventory, Orders & Fulfillment - Query Performance Analysis"
echo "Database: $DB_NAME"
echo "MySQL:    $DB_HOST:$DB_PORT"
echo

info "Checking MySQL connection..."
if ! mysql_cmd --batch --skip-column-names -e "SELECT 1;" >/dev/null; then
    fail "Could not connect to MySQL. Check your credentials and make sure MySQL is running."
    exit 1
fi

info "Checking that the project database exists..."
if ! mysql_cmd --batch --skip-column-names -e "SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = '$DB_NAME';" | grep -qx "$DB_NAME"; then
    fail "Database '$DB_NAME' does not exist. Run ./scripts/load.sh first."
    exit 1
fi
success "Database found."

echo
echo "The performance file runs three comparisons:"
echo "1. Customer orders by date"
echo "2. Purchase orders by supplier and date"
echo "3. Shipments by order item and date"
echo
echo "Each comparison runs EXPLAIN ANALYZE with the selected index ignored,"
echo "then runs the same query with the index available."
echo "The script does not drop or modify any indexes."
echo

info "Running sql/09_performance.sql..."
mysql_cmd "$DB_NAME" < "$PERFORMANCE_FILE"

echo
success "Performance analysis completed."
echo "Review the execution plans and actual times printed above."
echo
