/***********************************************************************
 Q1. Explain the fundamental differences between DDL, DML, and DQL
************************************************************************
 ANSWER:

 DDL (Data Definition Language)
 - Used to define and modify database structure.
 - Affects schema and objects like tables, views, indexes.
 Example:
   CREATE TABLE Students (ID INT, Name VARCHAR(50));

 DML (Data Manipulation Language)
 - Used to insert, update, delete data in tables.
 Example:
   INSERT INTO Students VALUES (1, 'Rahul');

 DQL (Data Query Language)
 - Used to retrieve data.
 Example:
   SELECT * FROM Students;
************************************************************************/



/***********************************************************************
 Q2. Purpose of SQL constraints + 3 types explained
************************************************************************
 ANSWER:

 SQL constraints ensure data accuracy, reliability, and integrity.

 1. PRIMARY KEY
    - Ensures uniqueness + NOT NULL
    Scenario: StudentID must be unique.

 2. FOREIGN KEY
    - Maintains relationship between tables
    Scenario: Orders.CustomerID must exist in Customers table.

 3. UNIQUE
    - Ensures no duplicate values
    Scenario: Emails in Customers table must be unique.
************************************************************************/



/***********************************************************************
 Q3. LIMIT vs OFFSET and retrieving page 3 (10 rows each)
************************************************************************
 ANSWER:

 LIMIT → How many rows to fetch
 OFFSET → Starting point (skip rows)

 For page 3:
 Each page = 10 records
 Page 3 means skip 20 records → OFFSET 20

 SQL:
   SELECT * FROM table_name
   LIMIT 10 OFFSET 20;
************************************************************************/



/***********************************************************************
 Q4. What is a CTE? Benefits + Example
************************************************************************
 ANSWER:

 CTE (Common Table Expression):
 - A temporary result set defined using WITH clause.
 - Improves readability, reusability, and supports recursion.

 Example:
   WITH HighPrice AS (
       SELECT ProductName, Price FROM Products WHERE Price > 100
   )
   SELECT * FROM HighPrice;
************************************************************************/



/***********************************************************************
 Q5. SQL Normalization and 1NF, 2NF, 3NF
************************************************************************
 ANSWER:

 Normalization:
 - Process of organizing data to reduce redundancy and anomalies.

 1NF:
   - Atomic values
   - No repeating groups

 2NF:
   - Should be in 1NF
   - No partial dependency (only for composite keys)

 3NF:
   - Should be in 2NF
   - No transitive dependency
************************************************************************/



/***********************************************************************
 Q6. Create Database + Tables + Insert Records
************************************************************************/

-- Create Database
CREATE DATABASE IF NOT EXISTS ECommerceDB;
USE ECommerceDB;

-- Categories Table
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL UNIQUE
);

-- Products Table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL UNIQUE,
    CategoryID INT,
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

-- Customers Table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    JoinDate DATE
);

-- Orders Table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE NOT NULL,
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);


-- Insert Categories
INSERT INTO Categories VALUES
(1, 'Electronics'),
(2, 'Books'),
(3, 'Home Goods'),
(4, 'Apparel');

-- Insert Products
INSERT INTO Products VALUES
(101,'Laptop Pro',1,1200.00,50),
(102,'SQL Handbook',2,45.50,200),
(103,'Smart Speaker',1,99.99,150),
(104,'Coffee Maker',3,75.00,80),
(105,'Novel : The Great SQL',2,25.00,120),
(106,'Wireless Earbuds',1,150.00,100),
(107,'Blender X',3,120.00,60),
(108,'T-Shirt Casual',4,20.00,300);

-- Insert Customers
INSERT INTO Customers VALUES
(1,'Alice Wonderland','alice@example.com','2023-01-10'),
(2,'Bob the Builder','bob@example.com','2022-11-25'),
(3,'Charlie Chaplin','charlie@example.com','2023-03-01'),
(4,'Diana Prince','diana@example.com','2021-04-26');

-- Insert Orders
INSERT INTO Orders VALUES
(1001,1,'2023-04-26',1245.50),
(1002,2,'2023-10-12',99.99),
(1003,1,'2023-07-01',145.00),
(1004,3,'2023-01-14',150.00),
(1005,2,'2023-09-24',120.00),
(1006,1,'2023-06-19',20.00);



/***********************************************************************
 Q7. Report: CustomerName, Email, TotalNumberOfOrders (0 if none)
************************************************************************/

SELECT 
    c.CustomerName,
    c.Email,
    COUNT(o.OrderID) AS TotalNumberOfOrders
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Email
ORDER BY c.CustomerName;



/***********************************************************************
 Q8. Product info with Category
************************************************************************/

SELECT 
    p.ProductName,
    p.Price,
    p.StockQuantity,
    c.CategoryName
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
ORDER BY c.CategoryName, p.ProductName;



/***********************************************************************
 Q9. CTE + Window Function: Top 2 expensive products per category
************************************************************************/

WITH RankedProducts AS (
    SELECT 
        c.CategoryName,
        p.ProductName,
        p.Price,
        ROW_NUMBER() OVER (PARTITION BY c.CategoryName ORDER BY p.Price DESC) AS rn
    FROM Products p
    JOIN Categories c ON p.CategoryID = c.CategoryID
)
SELECT CategoryName, ProductName, Price
FROM RankedProducts
WHERE rn <= 2
ORDER BY CategoryName, Price DESC;



/***********************************************************************
 Q10. Sakila Database – Business Queries
************************************************************************/

-- 1. Top 5 customers by total spent
SELECT 
    c.first_name,
    c.last_name,
    c.email,
    SUM(p.amount) AS total_spent
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 5;

-- 2. Top 3 movie categories by rental count
SELECT 
    ct.name AS category_name,
    COUNT(r.rental_id) AS total_rentals
FROM category ct
JOIN film_category fc ON ct.category_id = fc.category_id
JOIN inventory i ON fc.film_id = i.film_id
LEFT JOIN rental r ON r.inventory_id = i.inventory_id
GROUP BY ct.category_id
ORDER BY total_rentals DESC
LIMIT 3;

-- 3. Films available at each store & films never rented
SELECT 
    s.store_id,
    COUNT(i.inventory_id) AS total_films,
    SUM(CASE WHEN r.rental_id IS NULL THEN 1 ELSE 0 END) AS never_rented
FROM store s
JOIN inventory i ON s.store_id = i.store_id
LEFT JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY s.store_id;

-- 4. Total revenue per month for 2023
SELECT 
    DATE_FORMAT(payment_date, '%Y-%m') AS month,
    SUM(amount) AS revenue
FROM payment
WHERE YEAR(payment_date) = 2023
GROUP BY month
ORDER BY month;

-- 5. Customers who rented more than 10 times in last 6 months
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS total_rentals
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
WHERE r.rental_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
GROUP BY c.customer_id
HAVING total_rentals > 10
ORDER BY total_rentals DESC;
