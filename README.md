# Data Transformer – Corporate Data Analysis System

## Description
A comprehensive MySQL project demonstrating advanced SQL operations:
Joins, Subqueries, Date & String Manipulation Functions, Window Functions,
and the CASE Expression — applied to a simulated corporate dataset.

## Tables
| Table | Purpose |
|-------|---------|
| Customers | Customer master data |
| Orders | Sales transactions (FK → Customers) |
| Employees | Employee performance data |

## Features
- INNER / LEFT / RIGHT JOIN + simulated FULL OUTER JOIN
- Scalar and correlated subqueries
- Date functions: YEAR, MONTH, DATEDIFF, DATE_FORMAT
- String functions: CONCAT, REPLACE, UPPER, LOWER, TRIM
- Window functions: SUM() OVER, RANK(), DENSE_RANK(), ROW_NUMBER()
- CASE expressions for discount slabs and salary bands

## Assumptions
- MySQL 8.0+ required (Window Functions need 8.0; FULL OUTER JOIN is simulated with UNION)
- `Orders.CustomerID` is NULLABLE to allow guest orders
- `DATEDIFF` results depend on the current system date
- Salary bands: High ≥ 65000, Medium ≥ 50000, Low < 50000
- Discount slabs: > 1000 → 10%, > 500 → 5%, else 0%

## How to Run
1. Install MySQL 8.0 or higher.
2. Open MySQL Workbench or the MySQL command line.
3. Run: `SOURCE schema.sql;`
4. Run: `SOURCE sample_data.sql;`
5. Execute individual queries from `queries.sql`.

## Author
[Chirag Kori]
