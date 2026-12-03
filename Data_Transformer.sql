-- ============================================================
-- Data Transformer: Corporate Data Analysis System
-- Author: [Your Name]
-- Date: [Current Date]
-- Description: Demonstrates Joins, Subqueries, Date & String
--              Functions, Window Functions, and CASE Expressions.
-- Requires: MySQL 8.0+
-- ============================================================

DROP DATABASE IF EXISTS DataTransformer;
CREATE DATABASE DataTransformer;
USE DataTransformer;

-- ============================================================
-- TABLE 1: Customers
-- ============================================================
CREATE TABLE Customers (
    CustomerID       INT PRIMARY KEY AUTO_INCREMENT,
    FirstName        VARCHAR(50)  NOT NULL,
    LastName         VARCHAR(50)  NOT NULL,
    Email            VARCHAR(150) UNIQUE NOT NULL,
    RegistrationDate DATE         NOT NULL
);

-- ============================================================
-- TABLE 2: Orders
-- CustomerID is NULLABLE to allow guest/orphan orders,
-- which makes RIGHT JOIN and FULL OUTER JOIN meaningful.
-- ============================================================
CREATE TABLE Orders (
    OrderID     INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID  INT NULL,
    OrderDate   DATE NOT NULL,
    TotalAmount DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- ============================================================
-- TABLE 3: Employees
-- ============================================================
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY AUTO_INCREMENT,
    FirstName  VARCHAR(50) NOT NULL,
    LastName   VARCHAR(50) NOT NULL,
    Department VARCHAR(50) NOT NULL,
    HireDate   DATE        NOT NULL,
    Salary     DECIMAL(10, 2) NOT NULL
);
-- ============================================================
-- INSERT: Customers (given sample + extras)
-- Note: Customer 5's email has extra spaces to demo TRIM().
--       Customer 6 (Sarah Connor) has NO orders — needed for
--       LEFT JOIN / FULL OUTER JOIN demonstration.
-- ============================================================
INSERT INTO Customers (CustomerID, FirstName, LastName, Email, RegistrationDate) VALUES
(1, 'John',    'Doe',     'john.doe@email.com',            '2022-03-15'),
(2, 'Jane',    'Smith',   'jane.smith@email.com',          '2021-11-02'),
(3, 'Michael', 'Brown',   'michael.brown@email.com',       '2023-01-10'),
(4, 'Emily',   'Davis',   'emily.davis@email.com',         '2023-05-22'),
(5, 'David',   'Wilson',  '   david.wilson@email.com   ',  '2020-08-30'),
(6, 'Sarah',   'Connor',  'sarah.connor@email.com',        '2024-02-14');

-- ============================================================
-- INSERT: Orders (given sample + extras)
-- Note: Order 111 has NULL CustomerID (guest order) — needed
--       for RIGHT JOIN / FULL OUTER JOIN demonstration.
-- ============================================================
INSERT INTO Orders (OrderID, CustomerID, OrderDate, TotalAmount) VALUES
(101, 1,    '2023-07-01',  150.50),
(102, 2,    '2023-07-03',  200.75),
(103, 1,    '2023-08-15', 1200.00),
(104, 3,    '2023-09-10',  650.25),
(105, 4,    '2023-10-05',  480.00),
(106, 2,    '2023-11-20', 1500.00),
(107, 1,    '2024-01-12',  300.00),
(108, 5,    '2024-02-18',  950.75),
(109, 3,    '2024-03-25', 2200.00),
(110, 4,    '2024-04-30',  175.50),
(111, NULL, '2024-05-15',  500.00);   -- guest order, no customer

-- ============================================================
-- INSERT: Employees (given sample + extras)
-- ============================================================
INSERT INTO Employees (EmployeeID, FirstName, LastName, Department, HireDate, Salary) VALUES
(1, 'Mark',   'Johnson', 'Sales',   '2020-01-15', 50000.00),
(2, 'Susan',  'Lee',     'HR',      '2021-03-20', 55000.00),
(3, 'Robert', 'Chen',    'IT',      '2019-06-01', 72000.00),
(4, 'Linda',  'Park',    'Finance', '2022-09-12', 48000.00),
(5, 'James',  'Miller',  'Sales',   '2023-02-28', 45000.00),
(6, 'Priya',  'Sharma',  'IT',      '2021-11-05', 68000.00);

-- ============================================================
-- SECTION 1: JOINS
-- ============================================================

-- ------------------------------------------------------------
-- Q1. INNER JOIN: All orders with customer details
--     (only rows where a match exists on both sides)
-- ------------------------------------------------------------
SELECT
    o.OrderID,
    o.OrderDate,
    o.TotalAmount,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.Email
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
ORDER BY o.OrderID;


-- ------------------------------------------------------------
-- Q2. LEFT JOIN: All customers and their orders (if any)
--     Sarah Connor (CustomerID = 6) appears with NULL order.
-- ------------------------------------------------------------
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
ORDER BY c.CustomerID, o.OrderID;


-- ------------------------------------------------------------
-- Q3. RIGHT JOIN: All orders and their customers (if any)
--     Guest order 111 appears with NULL customer.
-- ------------------------------------------------------------
SELECT
    o.OrderID,
    o.OrderDate,
    o.TotalAmount,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;


-- ------------------------------------------------------------
-- Q4. FULL OUTER JOIN: All customers and all orders
--     MySQL does NOT support FULL OUTER JOIN natively,
--     so it is simulated with LEFT JOIN UNION RIGHT JOIN.
--     Result includes Sarah Connor (no orders) AND
--     Order 111 (no customer).
-- ------------------------------------------------------------
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID

UNION

SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID

ORDER BY CustomerID, OrderID;


-- ============================================================
-- SECTION 2: SUBQUERIES
-- ============================================================

-- ------------------------------------------------------------
-- Q5. Customers who placed orders worth MORE than the
--     average order amount.
-- ------------------------------------------------------------
SELECT DISTINCT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.Email
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE o.TotalAmount > (SELECT AVG(TotalAmount) FROM Orders)
ORDER BY c.CustomerID;

-- Bonus: show the qualifying orders too
SELECT
    o.OrderID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.TotalAmount,
    (SELECT ROUND(AVG(TotalAmount), 2) FROM Orders) AS AverageOrderAmount
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE o.TotalAmount > (SELECT AVG(TotalAmount) FROM Orders)
ORDER BY o.TotalAmount DESC;


-- ------------------------------------------------------------
-- Q6. Employees with salaries ABOVE the average salary.
-- ------------------------------------------------------------
SELECT
    EmployeeID,
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Department,
    Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees)
ORDER BY Salary DESC;

-- Bonus: show how far above average each employee is
SELECT
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Salary,
    ROUND((SELECT AVG(Salary) FROM Employees), 2) AS AverageSalary,
    ROUND(Salary - (SELECT AVG(Salary) FROM Employees), 2) AS AboveAverageBy
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees)
ORDER BY Salary DESC;


-- ============================================================
-- SECTION 3: DATE MANIPULATION FUNCTIONS
-- ============================================================

-- ------------------------------------------------------------
-- Q7. Extract the YEAR and MONTH from OrderDate
-- ------------------------------------------------------------
SELECT
    OrderID,
    OrderDate,
    YEAR(OrderDate)      AS OrderYear,
    MONTH(OrderDate)     AS OrderMonthNumber,
    MONTHNAME(OrderDate) AS OrderMonthName,
    CONCAT(YEAR(OrderDate), '-', LPAD(MONTH(OrderDate), 2, '0')) AS YearMonth
FROM Orders
ORDER BY OrderDate;


-- ------------------------------------------------------------
-- Q8. Difference in days between the order date and today
-- ------------------------------------------------------------
SELECT
    OrderID,
    OrderDate,
    CURDATE()                          AS Today,
    DATEDIFF(CURDATE(), OrderDate)     AS DaysSinceOrder,
    ROUND(DATEDIFF(CURDATE(), OrderDate) / 30, 1) AS ApproxMonthsAgo
FROM Orders
ORDER BY DaysSinceOrder;


-- ------------------------------------------------------------
-- Q9. Format OrderDate as 'DD-MMM-YYYY'
-- ------------------------------------------------------------
SELECT
    OrderID,
    OrderDate                                   AS RawDate,
    DATE_FORMAT(OrderDate, '%d-%b-%Y')          AS FormattedDate,
    DATE_FORMAT(OrderDate, '%W, %d %M %Y')      AS LongFormattedDate
FROM Orders
ORDER BY OrderDate;


-- ============================================================
-- SECTION 4: STRING MANIPULATION FUNCTIONS
-- ============================================================

-- ------------------------------------------------------------
-- Q10. Concatenate FirstName and LastName into a full name
-- ------------------------------------------------------------
SELECT
    CustomerID,
    FirstName,
    LastName,
    CONCAT(FirstName, ' ', LastName)               AS FullName,
    CONCAT_WS(' ', FirstName, LastName)            AS FullNameAlt,
    CONCAT(LastName, ', ', FirstName)              AS NameLastFirst
FROM Customers;


-- ------------------------------------------------------------
-- Q11. Replace part of a string ('John' → 'Jonathan')
-- ------------------------------------------------------------
SELECT
    CustomerID,
    FirstName                                            AS OriginalFirstName,
    REPLACE(FirstName, 'John', 'Jonathan')               AS ReplacedFirstName,
    REPLACE(Email, '@email.com', '@company.org')         AS ReplacedEmail
FROM Customers;


-- ------------------------------------------------------------
-- Q12. FirstName to UPPERCASE, LastName to lowercase
-- ------------------------------------------------------------
SELECT
    CustomerID,
    UPPER(FirstName) AS FirstNameUpper,
    LOWER(LastName)  AS LastNameLower,
    CONCAT(UPPER(FirstName), ' ', LOWER(LastName)) AS StyledFullName
FROM Customers;


-- ------------------------------------------------------------
-- Q13. Trim extra spaces from the Email field
--     Demonstrates LTRIM, RTRIM and TRIM together.
-- ------------------------------------------------------------
SELECT
    CustomerID,
    CONCAT('[', Email, ']')              AS RawEmailWithBrackets,
    CONCAT('[', TRIM(Email), ']')        AS TrimmedEmail,
    LENGTH(Email)                        AS RawLength,
    LENGTH(TRIM(Email))                  AS TrimmedLength,
    LENGTH(Email) - LENGTH(TRIM(Email))  AS SpacesRemoved
FROM Customers
WHERE Email <> TRIM(Email);              -- only rows that needed trimming

-- Full table view
SELECT
    CustomerID,
    TRIM(Email) AS CleanEmail
FROM Customers;


-- ============================================================
-- SECTION 5: WINDOW FUNCTIONS (MySQL 8.0+)
-- ============================================================

-- ------------------------------------------------------------
-- Q14. Running total of TotalAmount for each order
--      (cumulative sum ordered by OrderDate)
-- ------------------------------------------------------------
SELECT
    OrderID,
    OrderDate,
    TotalAmount,
    SUM(TotalAmount) OVER (
        ORDER BY OrderDate, OrderID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal
FROM Orders
ORDER BY OrderDate, OrderID;

-- Bonus: Running total PER CUSTOMER
SELECT
    CustomerID,
    OrderID,
    OrderDate,
    TotalAmount,
    SUM(TotalAmount) OVER (
        PARTITION BY CustomerID
        ORDER BY OrderDate, OrderID
    ) AS RunningTotalPerCustomer
FROM Orders
ORDER BY CustomerID, OrderDate;


-- ------------------------------------------------------------
-- Q15. Rank orders based on TotalAmount using RANK()
-- ------------------------------------------------------------
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    TotalAmount,
    RANK()       OVER (ORDER BY TotalAmount DESC) AS RankWithGaps,
    DENSE_RANK() OVER (ORDER BY TotalAmount DESC) AS DenseRank,
    ROW_NUMBER() OVER (ORDER BY TotalAmount DESC) AS RowNum
FROM Orders
ORDER BY TotalAmount DESC;


-- ============================================================
-- SECTION 6: CASE EXPRESSIONS
-- ============================================================

-- ------------------------------------------------------------
-- Q16. Assign a discount based on TotalAmount
--      > 1000 → 10%,  > 500 → 5%,  otherwise 0%
-- ------------------------------------------------------------
SELECT
    OrderID,
    CustomerID,
    TotalAmount,
    CASE
        WHEN TotalAmount > 1000 THEN '10% Discount'
        WHEN TotalAmount > 500  THEN '5% Discount'
        ELSE                         'No Discount'
    END AS DiscountCategory,
    CASE
        WHEN TotalAmount > 1000 THEN ROUND(TotalAmount * 0.10, 2)
        WHEN TotalAmount > 500  THEN ROUND(TotalAmount * 0.05, 2)
        ELSE                         0.00
    END AS DiscountAmount,
    CASE
        WHEN TotalAmount > 1000 THEN ROUND(TotalAmount * 0.90, 2)
        WHEN TotalAmount > 500  THEN ROUND(TotalAmount * 0.95, 2)
        ELSE                         TotalAmount
    END AS FinalPayableAmount
FROM Orders
ORDER BY TotalAmount DESC;


-- ------------------------------------------------------------
-- Q17. Categorize employees' salaries as High / Medium / Low
-- ------------------------------------------------------------
SELECT
    EmployeeID,
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Department,
    Salary,
    CASE
        WHEN Salary >= 65000 THEN 'High'
        WHEN Salary >= 50000 THEN 'Medium'
        ELSE                      'Low'
    END AS SalaryBand
FROM Employees
ORDER BY Salary DESC;

-- Bonus: count of employees in each band
SELECT
    CASE
        WHEN Salary >= 65000 THEN 'High'
        WHEN Salary >= 50000 THEN 'Medium'
        ELSE                      'Low'
    END AS SalaryBand,
    COUNT(*)          AS EmployeeCount,
    MIN(Salary)       AS MinSalary,
    MAX(Salary)       AS MaxSalary,
    ROUND(AVG(Salary), 2) AS AvgSalary
FROM Employees
GROUP BY SalaryBand
ORDER BY MinSalary DESC;