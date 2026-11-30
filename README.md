# Winery Management System — CMPS 160

A PostgreSQL database capstone for managing customers, suppliers, wines, inventory, orders and sales. Fictional sample data demonstrates relational design, SQL reporting and automated business rules. The frontend shown below is a proposed interface, not an implemented connected application.

## Requirements
PostgreSQL 14+ and pgAdmin 4; permission to create a database. No extensions required.

## Installation
1. In pgAdmin, connect to the `postgres` database with Auto-commit enabled. Run `sql/01_create_database.sql` alone to create `winery_demo`. If you already created `winery_final_project`, use that clean database instead and skip this step.
2. Refresh Databases and open a **new Query Tool** on the intended database. Run `SELECT current_database(), current_schema();` and confirm the database and `public` schema.
3. Execute `sql/02_tables.sql` alone. Verify six tables with `SELECT table_name FROM information_schema.tables WHERE table_schema='public';` and verify `SELECT wine_id FROM wines;` succeeds. Do not continue on errors.
4. Execute `sql/03_automation.sql` to install functions, procedures and triggers.
5. Execute `sql/04_seed.sql` once to load sample data. Alternatively import CSV files in order: customers, suppliers, wines, orders, order_items (header yes, comma delimiter, UTF-8); then run `sql/04b_reset_sequences_after_csv.sql`. Do not use both loading methods.
6. Execute `sql/05_views.sql` and then `sql/09_tests.sql`. Expected notice: `All tests passed`.
7. Run `sql/06_queries.sql`, `sql/07_crud_demo.sql` and `sql/08_live_demo.sql` for demonstration. Execute individual statements within the same Query Tool session to see intermediate results; keep BEGIN and ROLLBACK in that session.

### Troubleshooting
- `current transaction is aborted`: execute `ROLLBACK;` in the same session and inspect the first error.
- `wine_id does not exist`: verify the database and `SELECT column_name FROM information_schema.columns WHERE table_schema='public' AND table_name='wines';`. An existing incompatible table is not fixed by CREATE TABLE IF NOT EXISTS. Use a fresh dedicated database rather than deleting unrelated tables.
- Do not rerun seed scripts on populated tables. Use a fresh database for reinstalling. Demo rollbacks restore rows but identity sequences may advance.

## Database design
![ER diagram](diagrams/erd.png)

Customers → orders → order_items ← wines ← suppliers; wines → inventory_audit. The order_items composite primary key resolves the many-to-many relationship. Historical unit price is preserved separately from current price. Constraints enforce positive quantities and prices, nonnegative stock and referential integrity.

## Backend walkthrough
- `02_tables.sql`: six tables, identity keys, foreign keys, constraints and normalization.
- `03_automation.sql`: `adjust_stock`, `sync_inventory`, `audit_stock`, `order_total`, `restock`, `place_order`.
- `05_views.sql`: `sales_summary` and `inventory_report`.
- `06_queries.sql`: SELECT, joins, aggregation, grouping and subqueries.
- `07_crud_demo.sql`: insert, update, delete and rollback.
- `08_live_demo.sql`: stock adjustment and audit demonstration.
- `09_tests.sql`: baseline, trigger behavior, oversell rejection and restock validation.

```sql
SELECT * FROM inventory_report ORDER BY wine_id;
SELECT * FROM sales_summary ORDER BY total DESC;
SELECT order_total(1);
```
Expected baseline: 20 customers, 3 suppliers, 8 wines, 20 orders, 40 order lines, 40 audit rows; order 1 totals $106; wine 1 stock 89.

![Illustrative SQL result](screenshots/backend.png)

```sql
BEGIN;
CALL restock(1,10);
CALL place_order(1,1,3);
SELECT * FROM inventory_audit ORDER BY audit_id DESC LIMIT 5;
ROLLBACK;
```
The order-line trigger updates stock; the stock trigger records the old and new quantities. An oversell raises an exception and the transaction must be rolled back.

![Illustrative audit](screenshots/audit.png)

## Proposed frontend
A future web application could use a React interface and Node.js API with parameterized PostgreSQL queries. The browser should never connect directly to PostgreSQL. The API would validate inputs, authenticate users and call the existing procedures. No frontend server is required for the database demonstration.

| Screen | Proposed API | Database operation |
|---|---|---|
| Dashboard | GET /inventory | SELECT from inventory_report |
| Sales | GET /sales | SELECT from sales_summary |
| Create order | POST /orders | CALL place_order($1,$2,$3) |
| Restock | POST /inventory/restock | CALL restock($1,$2) |
| Audit | GET /inventory/audit | SELECT from inventory_audit |

![Dashboard prototype](screenshots/dashboard.png)

![Order entry prototype](screenshots/order.png)

## Presentation
Open `Winery_Presentation.pptx`. Demonstrate the ERD, schema, data, queries, views, functions, procedures and triggers, then explain the proposed frontend. The screenshots are rendered illustrative mockups based on the seed CSV files, not screenshots of a live pgAdmin session or deployed frontend. PostgreSQL execution has not been verified in this environment; run the supplied tests before class.
