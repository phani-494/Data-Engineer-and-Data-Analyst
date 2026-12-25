/*

WHERE clause:

1.1 What is WHERE?

The WHERE clause is used to filter rows from a table based on specified conditions. SQL Server returns only those records for which the
condition evaluates to TRUE.

It is commonly used in SELECT, UPDATE and DELETE statements.


Syntax
SELECT column1, column2
FROM schema_name.table_name
WHERE condition;


Example:


*/


drop table Employees;


-- let us create agin for this chapter:


CREATE TABLE Employees
(
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    department VARCHAR(30),
    salary DECIMAL(10,2),
    city VARCHAR(50),
    joining_date DATE
);



INSERT INTO Employees
VALUES
(1, 'Rahul', 'IT', 80000, 'Bangalore', '2022-01-15'),
(2, 'Priya', 'HR', 60000, 'Hyderabad', '2021-05-10'),
(3, 'Kiran', 'IT', 95000, 'Chennai', '2023-03-20'),
(4, 'Sneha', 'Finance', 75000, 'Bangalore', '2020-08-12'),
(5, 'Arjun', 'IT', 95000, 'Pune', '2022-11-01'),
(6, 'Meena', 'HR', 65000, 'Hyderabad', '2024-02-18'),
(7, 'Vijay', 'Finance', 85000, 'Chennai', '2021-07-25'),
(8, 'Anita', 'IT', 70000, 'Bangalore', '2024-06-10'),
(9, 'Ravi', 'Sales', 55000, 'Mumbai', '2023-09-15'),
(10, 'Divya', 'Sales', 72000, 'Pune', '2022-04-05');


SELECT * FROM Employees;



-- Filter out the IT Employees; This retrieves only employees belonging to the IT department.
--  String filtering 
SELECT *
FROM dbo.Employees
WHERE department = 'IT';


-- Greater than 80000 salary :  Numeric filtering
SELECT emp_id, emp_name, salary 
FROM dbo.Employees 
WHERE salary > 80000; 







-- Example 2: Not equal : This excludes IT employees.  use  <>  /  !=
-- Retrieves Employees who are not from IT.

SELECT * 
FROM dbo.Employees 
WHERE department <> 'IT'; 


SELECT * 
FROM dbo.Employees 
WHERE department != 'IT'; 


-- Returns employees earning 75,000 or more.  Numeric filtering
SELECT * 
FROM dbo.Employees 
WHERE salary >= 75000; 
 



  -- Date filtering 
SELECT * 
FROM dbo.Employees 
WHERE joining_date >= '2024-01-01'; 




/*

. Boolean-like filtering :

SQL Server uses BIT for Boolean-like values. 

SELECT * 
FROM dbo.Employees 
WHERE is_active = 1;


Here: 
• 1 = True 
• 0 = False 
• NULL = Unknown/not specified 

*/





/*


Filtering NULL values :

NULL represents an unknown or missing value. 
You cannot correctly compare NULL using = or <>. 
Incorrect: 
SELECT * 
FROM dbo.Employees 
WHERE manager_id = NULL; 



Correct: 

SELECT * 
FROM dbo.Employees 
WHERE manager_id IS NULL; 


-- To retrieve employees who have a manager: 

SELECT * 
FROM dbo.Employees 
WHERE manager_id IS NOT NULL; 


*/



/*


 WHERE with functions :


Example: 


*/

-- Retrieve the Employees who joined in the year 2024


SELECT * 
FROM dbo.Employees 
WHERE YEAR(joining_date) = 2024; 





-- This works, but applying a function to the filtered column can prevent an  efficient index seek.
-- A more index-friendly alternative: 



SELECT * 
FROM dbo.Employees 
WHERE joining_date >= '20240101' 
AND joining_date < '20260101'; 


/*

emp_id	emp_name	department	salary	                city	     joining_date
6	    Meena   	  HR       	 65000.00	          Hyderabad	       2024-02-18
8	    Anita	     IT	         70000.00	         Bangalore	       2024-06-10


`'20260101'` works because SQL Server recognizes the **8-digit&#x20;**`YYYYMMDD`**&#x20;format as a valid, unambiguous date format**.

When you compare it with a `DATE` column, SQL Server implicitly converts the string into a DATE value.

For example:

```sql
WHERE joining_date >= '20260101'
```

SQL Server interprets `'20260101'` as `1 January 2026`, not as ordinary text.

**Remember:** SQL Server supports this format regardless of language and date-format settings, making it reliable for date comparisons.




-- Even without Hyphens how this works are:

Good observation! The reason is that SQL Server recognizes certain date formats even when you don't write hyphens.

Let's understand.

1. Why does '20240101' work?
SQL Server supports the format:
'YYYYMMDD'


For example:

Date format 	Example    	Works?
YYYYMMDD	'20240101'   	Yes
YYYY-MM-DD	'2024-01-01'	Yes
YYYY/MM/DD	'2024/01/01'	Depends on date settings
YYYYMMDD with extra digit	'202601010'	No

'20240101' means:

- 2024 = Year
- 01 = Month
- 01 = Day


SQL Server converts this string into a date value when comparing it with a DATE column.
2. Why doesn't '202601010' work?
Because it has 9 digits instead of the expected 8 digits.

Correct:
'20260101'


Incorrect:
'202601010'


3. Try these examples in SSMS
SELECT
    CAST('20240101' AS DATE) AS Date1,
    CAST('2024-01-01' AS DATE) AS Date2;


Both return:
Date1
2024-01-01

Date2
2024-01-01


4. My recommendation for Data Engineering
Prefer the following formats when writing SQL Server date filters:
-- Start date
'20240101'

-- End date (exclusive)
'20260101'


These are unambiguous date literals for SQL Server.

Remember: SQL Server's DATE data type stores dates internally; it does not store them as strings in YYYY-MM-DD format. 
The display format is a separate matter.


*/




/*
Why is the second query generally better? 

• No function applied to the indexed column. 
• SQL Server can potentially use an index seek. 
• It supports efficient range filtering. 
This leads us to an important advanced concept. 

*/







/*


SARGable vs Non-SARGable conditions:

SARGable: Search ARGument ABLE.

A predicate is SARGable when SQL Server can use an index efficiently to locate matching records.

Example:Generally SARGable

SELECT *
FROM dbo.Employees
WHERE salary > 68000;



SELECT *
FROM dbo.Employees
WHERE salary * 12 > 800000;


Better:

SELECT *
FROM dbo.Employees
WHERE salary > 50000;


Another example:

Non-SARGable:


SELECT *
FROM dbo.Employees
WHERE YEAR(joining_date) = 2024;


SARGable alternative:


SELECT *
FROM dbo.Employees
WHERE joining_date >= '20240101'
AND joining_date < '20260101';





Remember: SARGability improves the opportunity for index usage, but an index seek is not guaranteed.

SQL Server's optimizer chooses the execution plan based on statistics, indexes, and estimated costs.



**SARGable (Search ARGument Able):** A condition is SARGable when SQL Server can efficiently use an index to find matching records without performing calculations or functions on every row of the column.

**Non-SARGable:** A condition is Non-SARGable when you apply functions or calculations to an indexed column in the WHERE condition, potentially preventing efficient index usage.

### **Simple example**

**SARGable (Better):**

```sql
SELECT *
FROM Employees
WHERE salary > 50000;
```

**Non-SARGable:**

```sql
SELECT *
FROM Employees
WHERE salary * 12 > 600000;
```

**Another example:**

Non-SARGable:

```sql
WHERE YEAR(joining_date) = 2025;
```

SARGable:

```sql
WHERE joining_date >= '20250101'
AND joining_date < '20260101';
```

**Remember for interviews:**

- SARGable = Makes efficient index usage possible.
- Non-SARGable = Can make SQL Server perform more work, such as scanning rows.
- SARGability improves query performance, but an index seek is not guaranteed. SQL Server's optimizer chooses the execution plan.

**Golden rule:** Whenever possible, avoid applying functions or calculations directly to columns in WHERE conditions.

*/









/*


AND, OR, NOT operators:



These are logical operators used to combine or reverse conditions.

2.1 AND operator

Definition: AND returns TRUE only when all specified conditions are TRUE.

Syntax:
SELECT *
FROM dbo.Employees
WHERE condition1
AND condition2;

Both conditions must be satisfied.


Example:


*/


-- Retrieve IT employees earning more than 60,000.

SELECT *
FROM dbo.Employees
WHERE department = 'IT'
AND salary > 60000;



/*

OR operator :

Definition: OR returns TRUE when at least one condition is TRUE. 

Example:

-- Expected result: All IT and HR employees. 

*/



-- Retrieve employees working in IT or HR. 

SELECT * 
FROM dbo.Employees 
WHERE department = 'IT' 
OR department = 'HR'; 






/*

 NOT operator  
Definition: NOT reverses the logical result of a condition. 
Example: 

*/


-- Retrieve employees who are not from IT. 
SELECT * 
FROM dbo.Employees 
WHERE NOT department = 'IT'; 


SELECT * 
FROM dbo.Employees 
WHERE department <> 'IT';



/*


 Combining AND and OR :

This is extremely important for real-world SQL queries and interviews. 
Suppose you need: 
• IT employees earning more than 60,000. 
• HR employees earning more than 40,000.

*/


SELECT * 
FROM dbo.Employees 
WHERE (department = 'IT' AND salary > 60000) 
OR 
(department = 'HR' AND salary > 40000);  -- Parentheses make the intended business conditions explicit.



/*



5 Operator precedence:

SQL Server evaluates logical operators in this order: 
1. NOT 
2. AND 
3. OR 
Consider: 

*/



SELECT * 
FROM dbo.Employees 
WHERE department = 'IT' 
OR department = 'HR' 
AND salary > 50000; 


/*


SQL Server interprets this as: 

WHERE department = 'IT' 
OR (department = 'HR' AND salary > 50000); 


It does NOT interpret it as: 
WHERE (department = 'IT' OR department = 'HR') 
AND salary > 50000; 



If the second interpretation is required, use parentheses. 
Professional practice: Always use parentheses when combining multiple AND/OR conditions, even when you know the precedence. 
 


*/




/*

Very Imp Observation:


 Three-valued logic with AND, OR and NOT :

This is a common source of production bugs. 
Suppose manager_id contains NULL. 

SELECT * 
FROM dbo.Employees 
WHERE NOT manager_id = 10; 


Employees with manager_id = 10 are excluded. 
Employees with another non-NULL manager ID are returned. 
Employees with NULL manager IDs are also excluded because: 

NOT UNKNOWN = UNKNOWN 

If you want to include employees whose manager ID is NULL: 



SELECT * 
FROM dbo.Employees 
WHERE manager_id <> 10 
OR manager_id IS NULL; 


This distinction is important when handling incomplete source data. 


*/












/*




 BETWEEN operator :

3.1 What is BETWEEN? 

Definition: BETWEEN is used to retrieve records whose values fall within a  specified range, including both the starting and ending values. 

Syntax: 
SELECT column_names 
FROM table_name 
WHERE column_name BETWEEN lower_value AND upper_value; 

Important: 
BETWEEN is inclusive. 
That means: 
salary BETWEEN 40000 AND 70000 
is equivalent to: 
salary >= 40000 
AND salary <= 70000; 
3.2 Numeric range examples :

*/


-- Retrieve employees earning between 40,000 and 70,000. 
SELECT emp_id, emp_name,salary 
FROM Employees
WHERE Salary BETWEEN 40000 and 70000;




/*


 Orders within an amount range :

SELECT * 
FROM dbo.Orders 
WHERE order_amount BETWEEN 1000 AND 5000; 


This is useful for sales analysis, transaction filtering and business reporting. 

3.3 BETWEEN with dates 
Suppose you want orders placed during January 2026. 
If order_date is a DATE column: 

*/

-- Just Understand this . currently we don't have orders table.


SELECT * 
FROM dbo.Orders 
WHERE order_date BETWEEN '20260101' AND '20260131'; 


-- This works because DATE values have no time component. 

/*


Important: DATETIME and DATETIME2 pitfalls 
Suppose order_date is DATETIME and contains: 
order_id order_date 
1          2026-01-01 10:30:00 
2          2026-01-15 14:20:00 
3          2026-01-31 18:45:00 


Consider: 

*/


SELECT * 
FROM dbo.Orders 
WHERE order_date BETWEEN '20260101' AND '20260131'; 

/*
The upper boundary is interpreted as midnight at the start of January 31. 
Therefore, the third record is excluded. 
Recommended production query: 

*/


SELECT * 
FROM dbo.Orders 
WHERE order_date >= '20260101' 
AND order_date < '20260201'; 


/*
This retrieves the entire month, including all times on January 31. 
Important interview concept :

For DATETIME and DATETIME2 columns, prefer a half-open interval: 
• Start date: inclusive. 
• Next period's start date: exclusive. 
This avoids missing records at the end of a date range. 




Simple Explanation :


The problem is that **DATETIME stores both the date and time**, but when you write `'20260131'`, SQL Server treats it as:

`2026-01-31 00:00:00` (midnight).

Therefore, records on January 31 after midnight, such as `18:45:00`, are excluded.

**Why use the recommended query?**

```sql
WHERE order_date >= '20260101'
AND order_date < '20260201';
```

- `>= '20260101'` → Includes January 1 from the beginning of the day.
- `< '20260201'` → Includes everything before February 1, including the entire day of January 31.

**Remember for interviews:**

Always prefer `>= StartDate AND < NextMonthStartDate` when filtering DATETIME or DATETIME2 columns by month.

This is called a **Half-Open Date Range**. It prevents missing records because of time values.


*/







/*

BETWEEN with NOT :

You can also exclude a range.


*/


SELECT * 
FROM dbo.Employees 
WHERE salary NOT BETWEEN 40000 AND 70000; 



-- Equivalent: 
SELECT * 
FROM dbo.Employees 
WHERE salary < 40000 
OR salary > 70000; 

-- Remember that NULL salary values will not be returned by either query. 






--  BETWEEN with text values 
-- SQL Server also supports range comparisons on character data, using the  applicable collation's ordering rules. 
 
SELECT * 
FROM dbo.Employees 
WHERE emp_name BETWEEN 'A' AND 'S'; 






-- Retrieve employees from IT or HR whose salaries are between 40,000 and  80,000. 



SELECT emp_name,department,salary 
FROM Employees
WHERE department in ('IT','HR')
and Salary BETWEEN 40000 AND 80000;








/*

 IN and NOT IN operators 

4.1 What is IN? 

Definition: The IN operator checks whether a specified value matches any  value in a given list or subquery result. 


It is an alternative to multiple OR conditions. 

Syntax: 
SELECT * 
FROM table_name 
WHERE column_name IN (value1, value2, value3); 




IN makes the query shorter and easier to maintain.
*/



-- Example 1: Multiple departments : Find the employees from IT,HR, Finance departments.


SELECT * 
FROM dbo.Employees 
WHERE department IN ('IT', 'HR', 'Finance');



-- Equivalent: 


SELECT * 
FROM dbo.Employees 
WHERE department = 'IT' 
OR department = 'HR' 
OR department = 'Finance'; 


 
-- Example 2: Multiple cities 


SELECT * 
FROM dbo.Employees 
WHERE city IN ('Bangalore', 'Hyderabad');



-- Example 3: Multiple salary values 



SELECT * 
FROM dbo.Employees 
WHERE salary IN (40000, 55000, 75000); 



-- This returns only employees whose salary matches one of those exact values. 
-- Remember: IN is for matching listed values, not for selecting a continuous range.





/*


What is NOT IN? 
Definition: NOT IN retrieves records whose values do not match any value in  the specified list or subquery result. 

*/



-- Example:  This excludes employees from IT and HR.



SELECT * 
FROM dbo.Employees 
WHERE department NOT IN ('IT', 'HR'); 



 
-- Equivalent: 
SELECT * 
FROM dbo.Employees 
WHERE department <> 'IT' 
AND department <> 'HR'; 











/*
 IN with subqueries 

This is very important for Data Engineers and Data Analysts. 

Suppose we have two tables. 

Customers 
customer_id customer_name 
1                Rahul
2                Priya
3               Kiran
4               Sneha


Orders :

order_id customer_id amount 
101         1       5000
102         3       3000
103         1       2000



Requirement: Retrieve customers who have placed orders. 



The inner query identifies customer IDs with orders. The outer query retrieves  the corresponding customers.
*/



-- Retrieve Customers who have placed atleast one order:

--  Retrieve customers who have placed orders. 


SELECT * 
FROM dbo.Customers 
WHERE customer_id IN 
( 
SELECT customer_id 
FROM dbo.Orders );

/*
Result passed to the outer query

customer_id
101
102
103
104
105
101
106
102
103
105



The inner query identifies customer IDs with orders. The outer query retrieves the corresponding customers. 


The outer query receives this list of values and checks:
SELECT *
FROM dbo.Customers
WHERE customer_id IN (101,102,103,104,105,101,106,102,103,105);

In simple words: First find all customer IDs that exist in the Orders table, then retrieve those customers from the Customers table.

The Inner query gives list as (101,102,103,104,105,101,106,102,103,105)

The outer query receives this list of values and checks:

SELECT *
FROM dbo.Customers
WHERE customer_id IN (101,102,103,104,105,101,106,102,103,105);


Important:
- The inner query returns 10 rows, including duplicates.
- IN checks whether a customer ID matches any value in that result.
- Duplicates don't affect the final result.
Therefore, the outer query returns 6 unique customer records (101–106).

Remember: The inner query supplies the result set (list of customer IDs) that the outer query uses for filtering.

*/








-- NOT IN with subqueries :

-- Requirement: Retrieve customers who have never placed an order.


SELECT * 
FROM dbo.Customers 
WHERE customer_id NOT IN 
( 
SELECT customer_id 
FROM dbo.Orders 
);


/*

customer_id	customer_name	city
107	Arjun	Delhi
108	Meena	Hyderabad

This query works correctly provided the subquery does not return NULL.

*/









/*


Very Very Imp concept:


 Critical: NOT IN and NULL problem :

This is one of the most important advanced SQL concepts. 


Imagine the Orders table contains:

customer_id 
1 
3 
NULL 


Now execute: 


SELECT * 
FROM dbo.Customers 
WHERE customer_id NOT IN 
( 
SELECT customer_id 
FROM dbo.Orders ); 


The query returns no customers.


Why? 

Conceptually, SQL Server evaluates the condition as: 


customer_id <> 1 
AND customer_id <> 3 
AND customer_id <> NULL 


The final comparison evaluates to UNKNOWN. 
Consequently, the complete condition cannot evaluate to TRUE.

Let's evaluate every customer.

| Customer ID | 
 1 |  3 | 


NULL | Final result |
---:	---	---	---	---
2	TRUE	TRUE	UNKNOWN	UNKNOWN
3	TRUE	FALSE	UNKNOWN	FALSE
4	TRUE	TRUE	UNKNOWN	UNKNOWN
5	TRUE	TRUE	UNKNOWN	UNKNOWN

Why zero records?
- Customer 1 and 3 produce FALSE.
- Customers 2, 4 and 5 produce UNKNOWN.
- The WHERE clause accepts only TRUE.


Therefore, no records are returned.

*/









/*

Solution 1: Exclude NULL in the subquery :

SELECT * 
FROM dbo.Customers 
WHERE customer_id NOT IN 
( 
SELECT customer_id 
FROM dbo.Orders 
WHERE customer_id IS NOT NULL 
);

*/





/*


Solution 2: Use NOT EXISTS 
This is often the preferred approach for finding unmatched records. 


SELECT c.* 
FROM dbo.Customers c 
WHERE NOT EXISTS 
( 
SELECT 1 
FROM dbo.Orders o 
WHERE o.customer_id = c.customer_id ); 



Why use NOT EXISTS? 

• Avoids the NULL poisoning problem caused by NOT IN. 
• Expresses an anti-match requirement clearly. 
• SQL Server can often optimize it into an anti-semi join. 
• Works well for many large relational datasets. 


Note: If the outer customer ID itself is NULL, NOT EXISTS may include that row because no equality match is found. 
Add c.customer_id IS NOT NULL if such rows should be excluded. 


*/


 
 




 /*


 Very Very Important Scenarios:


 Scenario 4: Data quality validation :

Requirement: Identify transactions with missing or invalid information.


SELECT * 
FROM dbo.Transactions 
WHERE transaction_id IS NULL 
OR customer_id IS NULL 
OR transaction_amount <= 0 
OR transaction_status NOT IN 
( 
'Completed', 'Pending', 'Failed' ); 



Note: If transaction_status is NULL, NOT IN evaluates to UNKNOWN.

If NULL statuses must also be flagged, explicitly add: OR transaction_status IS NULL 


Scenario 5: Incremental data extraction :

Suppose your ETL pipeline extracts only records modified within a specified  processing window. 


DECLARE @StartDate DATETIME2 = '20261201'; 
DECLARE @EndDate   DATETIME2 = '20261202'; 
SELECT * 
FROM dbo.SourceTransactions 
WHERE modified_date >= @StartDate 
AND modified_date < @EndDate 
AND transaction_status IN ('Completed', 'Pending'); 


This pattern is widely applicable to incremental data loading using ADF and  other ETL tools. 

*/






-- Practice Exercises:

-- Here we are creating 4 tables and inserting records to learn the queries neatly :






DROP DATABASE DE_SQL_BOOTCAMP;

CREATE DATABASE  DE_SQL_Bootcamp;
USE DE_SQL_Bootcamp;
GO

-- 1. Employees table
CREATE TABLE dbo.Employees
(
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    department VARCHAR(30),
    salary DECIMAL(10,2),
    city VARCHAR(30),
    manager_id INT NULL
);
GO

-- 2. Customers table
CREATE TABLE dbo.Customers
(
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(30)
);
GO

-- 3. Orders table
CREATE TABLE dbo.Orders
(
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME2(0),
    order_status VARCHAR(20),

    FOREIGN KEY (customer_id)
    REFERENCES dbo.Customers(customer_id)
);
GO

-- 4. Transactions table
CREATE TABLE dbo.Transactions
(
    transaction_id INT PRIMARY KEY,
    customer_id INT NULL,
    amount DECIMAL(10,2),
    status VARCHAR(20),
    modified_date DATETIME2(0)
);
GO




INSERT INTO dbo.Employees
(emp_id, emp_name, department, salary, city, manager_id)
VALUES
(1, 'Rahul',   'IT',      75000, 'Bangalore',  NULL),
(2, 'Priya',   'HR',      55000, 'Hyderabad',  1),
(3, 'Amit',    'Finance', 85000, 'Chennai',     1),
(4, 'Sneha',   'IT',      45000, 'Bangalore',  1),
(5, 'Kiran',   'Finance', 40000, 'Mumbai',      3),
(6, 'Arjun',   'HR',      65000, 'Chennai',     2),
(7, 'Divya',   'IT',      90000, 'Hyderabad',   1),
(8, 'Vijay',   'Sales',   35000, 'Bangalore',  1),
(9, 'Meena',   'Finance', 55000, 'Pune',        3),
(10, 'Rohit',  'IT',      60000, 'Chennai',     1),
(11, 'Anjali', 'HR',      30000, 'Mumbai',      2),
(12, 'Suresh', 'Sales',   80000, 'Hyderabad',   NULL),
(13, 'Pooja',  'IT',      40000, 'Pune',        1),
(14, 'Manoj',  'Finance', 75000, 'Bangalore',  NULL),
(15, 'Neha',   'HR',      45000, 'Hyderabad',   2);
GO












INSERT INTO dbo.Customers
(customer_id, customer_name, city)
VALUES
(101, 'Rahul',   'Bangalore'),
(102, 'Priya',   'Hyderabad'),
(103, 'Amit',    'Chennai'),
(104, 'Sneha',   'Mumbai'),
(105, 'Kiran',   'Pune'),
(106, 'Divya',   'Bangalore'),
(107, 'Arjun',   'Delhi'),
(108, 'Meena',   'Hyderabad');
GO






INSERT INTO dbo.Orders
(order_id, customer_id, order_date, order_status)
VALUES
(1, 101, '2026-11-01 10:30:00', 'Completed'),
(2, 102, '2026-11-05 14:20:00', 'Pending'),
(3, 103, '2026-11-10 09:15:00', 'Completed'),
(4, 104, '2026-11-15 18:45:00', 'Cancelled'),
(5, 105, '2026-11-20 12:30:00', 'Completed'),
(6, 101, '2026-11-25 16:45:00', 'Completed'),
(7, 106, '2026-11-30 18:45:00', 'Completed'),
(8, 102, '2026-12-01 08:30:00', 'Completed'),
(9, 103, '2026-10-31 23:59:00', 'Completed'),
(10, 105, '2026-11-30 23:59:59', 'Pending');
GO






INSERT INTO dbo.Transactions
(transaction_id, customer_id, amount, status, modified_date)
VALUES
(1001, 101,  5000, 'Completed', '2026-11-01 10:30:00'),
(1002, 102,  2500, 'Pending',   '2026-11-05 12:00:00'),
(1003, NULL, 3000, 'Completed', '2026-11-08 14:30:00'),
(1004, 103,     0, 'Completed', '2026-11-10 09:00:00'),
(1005, 104,  -500, 'Pending',   '2026-11-12 11:15:00'),
(1006, 105,  4500, 'Failed',    '2026-11-15 16:00:00'),
(1007, 106,  6000, 'Cancelled', '2026-11-20 18:00:00'),
(1008, 101,  7500, 'Completed', '2026-12-01 10:00:00'),
(1009, 102,  3500, 'Unknown',   '2026-12-05 13:30:00'),
(1010, NULL,     0, 'Failed',   '2026-12-10 15:45:00');
GO








-- Retrieve employees who are not from Bangalore.

SELECT * FROM Employees
WHERE city <> 'Bangalore';


-- Retrieve employees from Bangalore or Hyderabad earning more than 70,000. 



SELECT * FROM Employees
WHERE city IN ('Bangalore','Hyderabad') AND salary >70000;




-- Retrieve employees whose salaries are not between 40,000 and 70,000. 


SELECT * FROM Employees
WHERE salary NOT BETWEEN 40000 AND 70000;



--  Retrieve employees who do not belong to IT or HR.

SELECT * FROM Employees
WHERE department NOT IN ('IT','HR');




-- Advanced and Good Questions:



 -- Retrieve employees from IT or HR, but only those earning more than 60,000.
 

SELECT emp_name,department ,salary 
FROM Employees
WHERE department in ('IT','HR') and salary > 60000;


--  Retrieve employees earning between 70,000 and 90,000, excluding employees from Chennai.

SELECT emp_name,salary,city 
FROM Employees
WHERE city<>'Chennai' and salary between 70000 and  90000;


--  Retrieve employees whose salary matches any of these values: 40,000,  65,000 or 75,000. 
SELECT emp_name,salary,city 
FROM Employees
WHERE salary IN (40000,  65000 , 75000);









--  Retrieve employees who belong to neither Bangalore nor Hyderabad and  earn more than 50,000. 


SELECT emp_name,department ,city, salary 
FROM Employees
WHERE city NOT in ('Bangalore','Hyderabad') and salary > 50000;








--  Retrieve completed orders placed during November 2026, including the entire last day if the date column contains time. 

SELECT *
FROM Orders
Where (order_date >= '20261101' and order_date < '20261201')
AND order_status = 'Completed';



/*

 Why these conditions?
1. order_date >= '20261101' – Includes November 1, including all times.
2. order_date < '20261201' – Includes the entire November 30, regardless of time.
3. order_status = 'Completed' – Excludes Pending and Cancelled orders.


Your half-open date range approach (>= StartDate AND < NextPeriodStartDate) is the recommended production practice for filtering 
DATETIME and DATETIME2 columns.
*/





/*


## **Q16. Retrieve customers who have placed at least one order using IN and a subquery.**


SELECT *
FROM dbo.Customers
WHERE customer_id IN
(
    SELECT customer_id
    FROM dbo.Orders
    WHERE customer_id IS NOT NULL
);


**Explanation:**

- Inner query retrieves customer IDs from Orders.
- Outer query checks whether each customer ID exists in that list.
- Only customers who have placed orders are returned.
- `IS NOT NULL` avoids unnecessary NULL values in the subquery.

## **Q17. Retrieve customers who have never placed an order using NOT EXISTS.**

SELECT *
FROM dbo.Customers C
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Orders O
    WHERE O.customer_id = C.customer_id
);




**Explanation:**

- SQL Server checks each customer against the Orders table.
- If a matching order exists, the customer is excluded.
- If no matching order exists, the customer is returned.
- `SELECT 1` is conventionally used because we only need to check whether a matching row exists.



## **Q18. Identify transactions with NULL customer IDs, non-positive amounts or invalid statuses.**




SELECT *
FROM dbo.Transactions
WHERE customer_id IS NULL
   OR amount <= 0
   OR status NOT IN ('Completed', 'Pending', 'Failed', 'Cancelled')
   OR status IS NULL;



**Explanation:**

This query identifies records that violate our data-quality rules.

| Condition             | What it identifies                   |
| --------------------- | ------------------------------------ |
| `customer_id IS NULL` | Missing customer ID                  |
| `amount <= 0`         | Zero or negative transaction amounts |
| `status NOT IN (...)` | Unexpected status values             |
| `status IS NULL`      | Missing transaction status           |




**Real-time DE application:** This type of query is useful for identifying bad records before loading data into production target tables.



## **Q19. Retrieve transactions modified within a specified date range, excluding Failed and Cancelled transactions.**

Let's assume the required date range is November 1–30, 2026.


SELECT *
FROM dbo.Transactions
WHERE modified_date >= '20261101'
  AND modified_date < '20261201'
  AND status NOT IN ('Failed', 'Cancelled');




**Explanation:**

- `modified_date >= '20261101'` includes November 1.
- `modified_date < '20261201'` includes the entire November 30.
- `NOT IN` excludes Failed and Cancelled transactions.

**Important production consideration:** If `status` is NULL, this query also excludes that record because 
`NOT IN` evaluates to UNKNOWN. If NULL statuses should be retained, use:

```sql
AND (status NOT IN ('Failed', 'Cancelled') OR status IS NULL)
```





## **Q20. Find employees whose salary is above 50,000, who belong to IT or Finance, and whose manager_id is not NULL. Use appropriate parentheses.**


SELECT *
FROM dbo.Employees
WHERE salary > 50000
  AND (department = 'IT' OR department = 'Finance')
  AND manager_id IS NOT NULL;



**Explanation:**

- `salary > 50000` filters employees earning above 50,000.
- Parentheses ensure that either IT or Finance is accepted.
- `manager_id IS NOT NULL` excludes employees without an assigned manager.

The parentheses are important because they clearly group the OR conditions.

## **21. Quick revision – Important concepts**

| Question | SQL concept             | Real-world application        |
| -------- | ----------------------- | ----------------------------- |
| Q16      | IN + Subquery           | Find customers with orders    |
| Q17      | NOT EXISTS              | Find unmatched records        |
| Q18      | Data validation         | Identify bad-quality records  |
| Q19      | Date filtering + NOT IN | Filter valid transactions     |
| Q20      | AND + OR + Parentheses  | Apply multiple business rules |


*/










