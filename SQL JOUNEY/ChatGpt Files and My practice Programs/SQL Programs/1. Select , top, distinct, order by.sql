/*

In Microsoft SQL Server (T-SQL), use DB_ID() to check whether a database exists and OBJECT_ID() to check whether a table exists.



We use `N`;before a string to tell SQL Server that the string is Unicode.**

It helps SQL Server correctly handle characters from different languages, such as Telugu, Hindi, Tamil, Japanese, etc.

**Example:**


SELECT N'నమస్కారం';

**Remember:** `N` is optional for ordinary English text, but important when storing multilingual Unicode text using `NVARCHAR`.


*/


-- 1. Create database if it does not exist:

IF DB_ID(N'SQL_Intensive') IS NULL
BEGIN
    CREATE DATABASE SQL_Intensive; -- or simply use this line 
END;
GO


-- Select the database
USE SQL_Intensive;
GO



-- Create table if not exists 

IF OBJECT_ID(N'dbo.Employees', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Employees -- we can also directly give this also for basic understanding .
    (
        emp_id INT,
        emp_name VARCHAR(50),
        department VARCHAR(30),
        salary DECIMAL(10,2),
        city VARCHAR(30),
        joining_date DATE
    );
END;
GO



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







/*

-- Syntax for Select specific columns 

SELECT column1, column2, column3
FROM table_name;


Retrieve all columns

SELECT *
FROM Employees;


* means all columns.


Important interview point:

Avoid SELECT * in production queries when you know which columns are required.

Why?
- Retrieves unnecessary columns.
- Increases network data transfer.
- Can increase memory and I/O requirements.
- Makes queries less maintainable.
- Can prevent an otherwise useful covering index from satisfying the query without extra lookups.


*/


select * from dbo.Employees;


select emp_id, department, salary from dbo.Employees;




-- SELECT with calculated columns
-- You can perform calculations directly inside SELECT.  Example 1: Annual salary
SELECT
    emp_name,
    salary,
    salary * 12 AS annual_salary
FROM Employees;





-- Example 2: Salary after 10% increment
SELECT
    emp_name,
    salary,
    salary * 1.10 AS revised_salary
FROM Employees;  





-- 3. Salary classification
SELECT
    emp_name,
    salary,
    CASE
        WHEN salary >= 90000 THEN 'High Salary'
        WHEN salary >= 70000 THEN 'Medium Salary'
        ELSE 'Low Salary'
    END AS salary_category
FROM Employees;



--  SELECT with expressions and functions
-- SQL Server allows expressions and built-in functions in SELECT.
SELECT
    emp_name,
    UPPER(emp_name) AS uppercase_name,
    LEN(emp_name) AS name_length,
    YEAR(joining_date) AS joining_year
FROM Employees;


/*
This is useful in:
- Data cleansing.
- Data transformation.
- Creating reporting columns.
- Preparing data for ETL pipelines.

*/




-- SELECT with constants
-- You can retrieve values without querying a table.

SELECT
    'Data Engineering' AS career,
    2026 AS current_year,
    100 AS target_score;


/*
career	          current_year	target_score
Data Engineering	2026	      100
*/







-- DISTINCT 


/*

DISTINCT is used to eliminate duplicate rows from the result set based on the selected columns.

Simple explanation:

It returns unique combinations of the columns you select.


Basic syntax:


SELECT DISTINCT column_name
FROM table_name;




*/


SELECT DISTINCT department from Employees; -- There are 10 employees but only 4 unique departments


-- SELECT DISTINCT on multiple columns

SELECT DISTINCT department, city
FROM Employees;

/*
department      	city
Finance	        Bangalore
Finance     	Chennai
HR          	Hyderabad
IT          	Bangalore
IT          	Chennai
IT          	Pune
Sales       	Mumbai
Sales       	Pune



Important: SQL Server checks uniqueness of the complete combination of department and city.

For example:

department	city
IT	Bangalore
IT	Chennai
IT	Pune
These are three different combinations.


*/



-- DISTINCT with aggregate functions
SELECT COUNT(DISTINCT department) AS unique_departments
FROM Employees;  -- 4



SELECT COUNT(DISTINCT city) AS unique_cities
FROM Employees; -- 5




-- DISTINCT and NULL
-- SQL Server treats multiple NULL values as one distinct value when applying DISTINCT.

-- Let's add a few records:
INSERT INTO Employees
VALUES
(11, 'Suresh', NULL, 60000, 'Delhi', '2024-01-01'),
(12, 'Pooja', NULL, 65000, 'Delhi', '2024-02-01');



SELECT DISTINCT department
FROM Employees;


/*

department

NULL
Finance
HR
IT
Sales

Only one NULL appears.

*/


-- even group by also returns unique values but group by is useful mainly for aggregations .



SELECT department
FROM Employees
GROUP BY department; -- return unique department values.




-- just try to have some small understanding. we will see this topic later much more neatly 


SELECT 
department, 
COUNT(*) AS employee_count, 
AVG(salary) AS average_salary 
FROM Employees 
GROUP BY department; 


/*
department	employee_count	average_salary
NULL	        2	        62500.000000
Finance     	2	        80000.000000
HR	            2	        62500.000000
IT	            4	        85000.000000
Sales       	2	        63500.000000
*/




/*

If you don't want `NULL` department values in the result, use the **WHERE** clause before `GROUP BY`.

```sql

*/



SELECT 
    department,
    COUNT(*) AS employee_count,
    AVG(salary) AS average_salary
FROM Employees
WHERE department IS NOT NULL
GROUP BY department;


/*

/*
department	employee_count	average_salary
Finance     	2	        80000.000000
HR	            2	        62500.000000
IT	            4	        85000.000000
Sales       	2	        63500.000000
*/


### **Explanation**

- `IS NOT NULL` filters out employees whose department is NULL.
- `WHERE` executes before `GROUP BY`.
- Only employees with a department value are included in the aggregation.

**Interview tip:**

If you want to exclude NULL values from a particular column, use:

```sql
WHERE column_name IS NOT NULL
```

If you want to exclude NULL values from multiple columns:

```sql
WHERE department IS NOT NULL
  AND salary IS NOT NULL
```

**Remember:** `COUNT(*)` counts all rows, whereas `COUNT(salary)` counts only rows where salary is NOT NULL.

*/


-- list of unique cities


SELECT DISTINCT city from Employees
where city is NOT NULL ;







-- TOP



/*

TOP is a SQL Server clause used to limit the number or percentage of rows returned by a query.

Simple explanation:

It helps retrieve only the first N rows from a result set.

3.2 Basic syntax:

SELECT TOP (number)
column_name
FROM table_name;


*/



SELECT TOP(5)  * FROM Employees; -- 5 rows will be displayed.


SELECT TOP(5) emp_id, emp_name from Employees;


--  TOP with ORDER BY 
-- Retrieve the five highest-paid employees. 

SELECT TOP (5) 
emp_name, 
department, 
salary 
FROM Employees 
ORDER BY salary DESC;

/*
emp_name	department	salary
Kiran	IT	95000.00
Arjun	IT	95000.00
Vijay	Finance	85000.00
Rahul	IT	80000.00
Sneha	Finance	75000.00


Notice that two employees have the same salary.

*/



SELECT TOP (1) 
emp_name, 
department, 
salary 
FROM Employees 
ORDER BY salary DESC;  -- only 1 row will be returned even there are Ties.


/*
emp_name	department	salary
Kiran	IT	95000.00

*/







-- when there are ties  at the end and u want to treat tied values as one count then 

/*

This is an important SQL Server-specific feature. 
Suppose you want the top five salary positions, including all employees tied at 
the fifth position.



Note:

This may return more than five rows if there are ties at the boundary.  Remember that :
Since we are given 5 at 5th position  only if any ties happens , then it will return all tied values there.



Key rule: WITH TIES considers the complete ORDER BY values when  determining ties. 

*/


SELECT TOP (5) WITH TIES 
emp_name, 
department, 
salary 
FROM Employees 
ORDER BY salary DESC;

/*

emp_name	department	salary
Kiran	IT	95000.00
Arjun	IT	95000.00
Vijay	Finance	85000.00
Rahul	IT	80000.00
Sneha	Finance	75000.00 -- No tie for this . so only 5 rows 

*/




SELECT TOP (1) WITH TIES 
emp_name, 
department, 
salary 
FROM Employees 
ORDER BY salary DESC; 

-- since there is tie happend at the first position , we have received the 2 values.

/*
emp_nae  department  salary
Kiran	IT	95000.00
Arjun	IT	95000.00

*/




/*


TOP PERCENT :



SQL Server also supports TOP PERCENT. 


This returns approximately 20% of the qualifying rows, subject to SQL Server's 
rounding behaviour. 
Useful for: 
• Top-performing employees. 
• Top-performing products. 
• High-value customers. 
• Sales ranking reports.

*/



select count(*) from Employees; -- 12 


SELECT TOP (20) PERCENT * 
FROM Employees 
ORDER BY salary DESC;  -- 3 rows returned here.



/*

 TOP with UPDATE and DELETE :


TOP is also used in data modification. 


Example: Delete the latest 2 employee records by employee ID 

*/


DELETE TOP (2) 
FROM Employees; 



select count(*) from Employees; -- 10

-- Previously we have 12 .. now we have 10




/*

Be careful: this does not guarantee which records are deleted. 
For controlled deletion, use a CTE: 

*/



WITH RecentEmployees AS 
( 
SELECT TOP (2) * 
FROM Employees 
ORDER BY joining_date DESC, emp_id DESC )
DELETE FROM RecentEmployees; 



select count(*) from Employees; -- 8

-- Previously we have 10 .. now we have 8

/*


How it works and affect the original Table :


This query involves **CTEs (Common Table Expressions), TOP, ORDER BY and DELETE** in SQL Server.

First, your query has a syntax issue. Let me explain the correct approach.

## **1. Your query**

```sql
WITH RecentEmployees AS
(
)
SELECT TOP (2) *
FROM Employees
ORDER BY joining_date DESC, emp_id DESC;

DELETE FROM RecentEmployees;
```

There are two problems:

1. The CTE body is empty.
2. A CTE must be followed by a single statement that uses it. You cannot define a CTE with a SELECT and then separately issue a DELETE against it.

## **2. Correct query to delete the two most recent employees**

```sql
WITH RecentEmployees AS
(
    SELECT TOP (2) *
    FROM Employees
    ORDER BY joining_date DESC, emp_id DESC
)
DELETE FROM RecentEmployees;
```

Valid SQL Server syntax

## **3. How does it work?**

Let's assume your Employees table contains:

| emp_id | emp_name | joining_date |
| ------ | -------- | ------------ |
| 101    | Rahul    | 2022-01-10   |
| 102    | Priya    | 2023-05-15   |
| 103    | Amit     | 2024-02-20   |
| 104    | Sneha    | 2025-01-10   |
| 105    | Kiran    | 2026-03-15   |

**Step 1: CTE identifies the latest two employees.**

```sql
WITH RecentEmployees AS
(
    SELECT TOP (2) *
    FROM Employees
    ORDER BY joining_date DESC, emp_id DESC
)
```

The CTE produces:

| emp_id | emp_name | joining_date |
| ------ | -------- | ------------ |
| 105    | Kiran    | 2026-03-15   |
| 104    | Sneha    | 2025-01-10   |

**Step 2: DELETE operates on the CTE.**

```sql
DELETE FROM RecentEmployees;
```

SQL Server deletes the underlying employee records corresponding to those two rows.

**Execution flow**

**Employees table**

Original employee records

**CTE: RecentEmployees**

TOP 2 ordered by joining_date DESC

**DELETE FROM RecentEmployees**

Deletes matching rows from the original Employees table

## **4. Important interview concept**

A CTE is not necessarily a physical or temporary table.

When you perform an UPDATE or DELETE against an updatable CTE, SQL Server can apply that modification to the underlying base table.

## **5. Safer way to practice**

Before deleting anything, execute the SELECT version:

```sql
WITH RecentEmployees AS
(
    SELECT TOP (2) *
    FROM Employees
    ORDER BY joining_date DESC, emp_id DESC
)
SELECT *
FROM RecentEmployees;
```

Check which two employees will be affected.

Then execute the DELETE version inside a transaction if you are practising on important data:

```sql
BEGIN TRANSACTION;

WITH RecentEmployees AS
(
    SELECT TOP (2) *
    FROM Employees
    ORDER BY joining_date DESC, emp_id DESC
)
DELETE FROM RecentEmployees;

-- Verify the result
SELECT * FROM Employees;

-- Choose ONE:
ROLLBACK TRANSACTION;
-- COMMIT TRANSACTION;
```

**One important takeaway:** You can use a CTE with `DELETE`, `UPDATE` and `INSERT` in SQL Server,
provided the CTE and target operation meet the relevant updatability rules.




This is a much safer pattern because the selection is explicitly ordered. 
Production warning: Always validate the selected rows first using SELECT, and  use a transaction when appropriate before executing a destructive operation. 


*/








-- ORDER BY 



/*

 ORDER BY :


4.1 What is ORDER BY? 

Professional definition: 

ORDER BY sorts the result set based on one or more columns or expressions in  ascending or descending order. 

Simple explanation: 
It decides how your output should be arranged. 

4.2 Basic syntax :

SELECT column1, column2 
FROM table_name 
ORDER BY column_name ASC; 


• ASC = ascending order. 
• DESC = descending order. 
• If omitted, SQL Server uses ascending order. 




How SQL Server sorts when multiple columns are used in ORDER BY :

1. First, sort departments alphabetically. 
2. Within each department, sort salary from highest to lowest. 

-- When ordering by non-unique values, add a unique tie-breaker to make the  order deterministic:
*/


-- Ascending order

SELECT emp_name, salary 
FROM Employees 
ORDER BY salary ASC; 


-- Output starts with the lowest salary.





-- Descending order 
SELECT emp_name, salary 
FROM Employees 
ORDER BY salary DESC; 



-- Output starts with the highest salary. 


-- Sorting using multiple columns  : Very important for real-time projects. 


SELECT 
emp_name, 
department, 
salary 
FROM Employees 
ORDER BY department ASC, salary DESC; 


/*

How SQL Server sorts: 
1. First, sort departments alphabetically. 
2. Within each department, sort salary from highest to lowest. 

-- When ordering by non-unique values, add a unique tie-breaker to make the  order deterministic:


emp_name	department	salary
Pooja	NULL	65000.00
Suresh	NULL	60000.00
Vijay	Finance	85000.00
Sneha	Finance	75000.00
Arjun	IT	95000.00
Kiran	IT	95000.00
Divya	Sales	72000.00
Ravi	Sales	55000.00


*/




--  ORDER BY using column position  :  SQL Server permits ordinal positions: 
SELECT emp_name, salary, department 
FROM Employees 
ORDER BY 2 DESC;  -- it means order by salary here.

-- Here, 2 refers to the second selected column: salary. 





-- ORDER BY using aliases : This works because ORDER BY can refer to a SELECT-list alias. 
SELECT 
emp_name, 
salary * 12 AS annual_salary 
FROM Employees 
ORDER BY annual_salary DESC; 

/*

emp_name	annual_salary
Kiran	1140000.00
Arjun	1140000.00
Vijay	1020000.00
Sneha	900000.00
Divya	864000.00
Pooja	780000.00
Suresh	720000.00
Ravi	660000.00

*/




-- ORDER BY with CASE : This is useful when business-defined sorting is required. 
-- Suppose the business wants IT employees first, then Finance, HR and Sales.

SELECT emp_name, department, salary 
FROM Employees 
ORDER BY 
CASE department 
        WHEN 'IT' THEN 1 
        WHEN 'Finance' THEN 2 
        WHEN 'HR' THEN 3 
        WHEN 'Sales' THEN 4 
        ELSE 5 
    END; 

/*

emp_name	department	salary
Arjun	IT	95000.00
Kiran	IT	95000.00
Sneha	Finance	75000.00
Vijay	Finance	85000.00
Ravi	Sales	55000.00
Divya	Sales	72000.00
Suresh	NULL	60000.00
Pooja	NULL	65000.00

*/




-- Sorting NULL values  : SQL Server sorts NULL as the lowest value. 
/*

• ASC: NULL values appear first. 
• DESC: NULL values appear last.


You can explicitly control NULL placement: 

Here, NULL values appear last.
*/


SELECT emp_name, department 
FROM Employees 
ORDER BY 
    CASE WHEN department IS NULL THEN 1 ELSE 0 END, 
    department ASC; 
 

 /*
 emp_name	department
Vijay	Finance
Sneha	Finance
Arjun	IT
Kiran	IT
Ravi	Sales
Divya	Sales
Suresh	NULL
Pooja	NULL
*/






-- Practice Exercises:

--  Scenario 1: Top 3 highest-paid IT employees :


SELECT TOP(3)  emp_id,emp_name , salary 
FROM Employees 
WHERE department='IT'
ORDER BY  salary  DESC, emp_id ASC;


-- Scenario 2: Unique employee departments in alphabetical order 


SELECT  distinct department
FROM Employees 
WHERE department is NOT NULL 
ORDER BY  department ;




-- Scenario 3: Top 2 cities based on employee count 


SELECT  TOP(2) city , count(emp_id)  as total_count
FROM Employees
WHERE city is not null
GROUP BY CITY 
order by total_count desc;



/*

city	total_count
Delhi	2
Chennai	2

*/



-- Scenario 4: Retrieve employees with unique department-city combinations 


SELECT DISTINCT department, city 
FROM Employees
ORDER BY department,city ;



-- Scenario 5: Top 3 salaries, including ties  at the boundary 


SELECT TOP(3) WITH TIES emp_name , salary 
FROM Employees
ORDER BY Salary desc;




-- Scenario 6: Display annual salaries in descending order 



SELECT emp_name , salary as monthly_salary, salary * 12 as annual_sal
FROM Employees
ORDER BY annual_sal DESC;




-- Q6. Count the number of unique cities, excluding NULL.


SELECT COUNT(DISTINCT city )  FROM Employees
WHERE City is NOT NULL; -- 5 


SELECT DISTINCT city   FROM Employees
WHERE City is NOT NULL; -- 5  cities are there 





--  Display all employees, but show NULL departments at the bottom and  sort the remaining departments alphabetically.


SELECT emp_name , department
FROM Employees
order by CASE WHEN department is NULL THEN 1 ELSE 0 END, department ASC ;


/*


Great! This is a very useful SQL Server technique. You are using **CASE WHEN inside ORDER BY to control where NULL values appear.**

Let's understand it step by step.

## **1. Your query**

```sql
SELECT emp_name, department
FROM Employees
ORDER BY
    CASE
        WHEN department IS NULL THEN 1
        ELSE 0
    END,
    department ASC;
```

**Your requirement:** Display employees department-wise in ascending order, but place employees with NULL departments at the bottom.

## **2. How does CASE work here?**

Look at this part:

```sql
CASE
    WHEN department IS NULL THEN 1
    ELSE 0
END
```

It generates a temporary sorting value for every row.

For example:

| emp_name | department | CASE result |
| -------- | ---------- | ----------- |
| Rahul    | HR         | 0           |
| Priya    | IT         | 0           |
| Amit     | NULL       | 1           |
| Sneha    | Finance    | 0           |
| Kiran    | NULL       | 1           |

Here:

- If department is NULL → return 1.
- If department is NOT NULL → return 0.

## **3. How ORDER BY works**

You have two sorting conditions:

```sql
ORDER BY
    CASE WHEN department IS NULL THEN 1 ELSE 0 END,
    department ASC;
```

**First sorting condition:**

```sql
CASE WHEN department IS NULL THEN 1 ELSE 0 END
```

SQL Server sorts 0 first and 1 later.

Therefore:

- Employees with departments (0) come first.
- Employees with NULL departments (1) come last.

**Second sorting condition:**

```sql
department ASC
```

Among employees with non-NULL departments, sort alphabetically.

## **4. Final output**

| emp_name | department |
| -------- | ---------- |
| Sneha    | Finance    |
| Rahul    | HR         |
| Priya    | IT         |
| Amit     | NULL       |
| Kiran    | NULL       |

**Visual understanding**

**Non-NULL departments**

CASE = 0

Finance → HR → IT

**NULL departments**

CASE = 1

NULL → NULL

## **5. Interview takeaway**

Remember this technique:

| Requirement           | CASE condition                      |
| --------------------- | ----------------------------------- |
| NULL values at bottom | `WHEN column IS NULL THEN 1 ELSE 0` |
| NULL values at top    | `WHEN column IS NULL THEN 0 ELSE 1` |

**Important:** CASE inside ORDER BY does not modify your actual table or department values. It only creates temporary sorting logic.

This technique is useful when sorting customer records, employee records, sales data and reporting datasets.

*/











-- Let us understand Pagination Concept : for this we take more values ino the Employees table here .


-- First let us remove all records here : and then insert more values to understand Pagination : OFFSET FETCH Concpet here.


Truncate TABLE  Employees;








INSERT INTO Employees
VALUES
(11, 'Manoj', 'IT', 88000, 'Hyderabad', '2021-03-12'),
(12, 'Pooja', 'HR', 62000, 'Mumbai', '2022-07-19'),
(13, 'Suresh', 'Finance', 92000, 'Bangalore', '2020-02-14'),
(14, 'Lakshmi', 'Sales', 58000, 'Chennai', '2023-11-22'),
(15, 'Rohit', 'IT', 105000, 'Pune', '2024-01-05'),
(16, 'Swathi', 'HR', 68000, 'Bangalore', '2021-09-17'),
(17, 'Naveen', 'Finance', 78000, 'Hyderabad', '2022-12-11'),
(18, 'Kavya', 'Sales', 74000, 'Mumbai', '2020-06-30'),
(19, 'Prakash', 'IT', 91000, 'Chennai', '2023-05-08'),
(20, 'Deepa', 'HR', 59000, 'Pune', '2024-03-21'),
(21, 'Ajay', 'IT', 115000, 'Bangalore', '2020-10-15'),
(22, 'Neha', 'Finance', 83000, 'Mumbai', '2021-12-03'),
(23, 'Vamsi', 'Sales', 67000, 'Hyderabad', '2022-05-25'),
(24, 'Geetha', 'HR', 71000, 'Chennai', '2023-08-14'),
(25, 'Sanjay', 'IT', 98000, 'Pune', '2021-04-09'),
(26, 'Harsha', 'Finance', 89000, 'Bangalore', '2024-05-16'),
(27, 'Ramesh', 'Sales', 61000, 'Chennai', '2020-09-28'),
(28, 'Aishwarya', 'IT', 87000, 'Mumbai', '2022-02-07'),
(29, 'Gopal', 'HR', 64000, 'Hyderabad', '2023-12-19'),
(30, 'Madhavi', 'Finance', 96000, 'Pune', '2021-06-23'),
(31, 'Tarun', 'IT', 102000, 'Chennai', '2024-07-11'),
(32, 'Bhavana', 'Sales', 76000, 'Bangalore', '2022-10-04'),
(33, 'Karthik', 'HR', 69000, 'Mumbai', '2020-04-18'),
(34, 'Sowmya', 'Finance', 81000, 'Hyderabad', '2023-02-26'),
(35, 'Mohan', 'IT', 93000, 'Pune', '2021-11-13'),
(36, 'Divakar', 'Sales', 57000, 'Chennai', '2024-08-20'),
(37, 'Anjali', 'HR', 73000, 'Bangalore', '2022-03-16'),
(38, 'Chandru', 'Finance', 99000, 'Mumbai', '2020-12-09'),
(39, 'Varun', 'IT', 108000, 'Hyderabad', '2023-06-17'),
(40, 'Keerthi', 'Sales', 63000, 'Pune', '2021-08-29'),
(41, 'Aditya', 'IT', 97000, 'Bangalore', '2022-09-12'),
(42, 'Padma', 'HR', 66000, 'Chennai', '2024-04-02'),
(43, 'Surya', 'Finance', 86000, 'Hyderabad', '2021-02-20'),
(44, 'Nithya', 'Sales', 79000, 'Mumbai', '2023-10-08'),
(45, 'Raghu', 'IT', 112000, 'Pune', '2020-07-14'),
(46, 'Teja', 'HR', 61000, 'Bangalore', '2022-06-21'),
(47, 'Krishna', 'Finance', 94000, 'Chennai', '2024-09-05'),
(48, 'Sravani', 'Sales', 70000, 'Hyderabad', '2021-01-30'),
(49, 'Bharath', 'IT', 89000, 'Mumbai', '2023-04-13'),
(50, 'Ramya', 'HR', 75000, 'Pune', '2020-11-26');










SELECT * FROM Employees; -- emp_id starts from 11 to 50 . we have 40 records in total here.












/*


In MS SQL Server, **OFFSET and FETCH** are used for pagination. They help you retrieve records page by page instead of fetching the entire table.

For example, imagine your Employees table has 50 employees, but you want to display only 5 employees per page.

## **1. OFFSET – Skip records**

`OFFSET` specifies how many rows you want to skip.

```sql

*/



SELECT *
FROM Employees
ORDER BY emp_id
OFFSET 5 ROWS; -- From 16 it will give all till 50 . simply first 5 rows are skipped 



-- **Meaning:** Skip the first 5 employees and return all remaining employees.




/*


## **2. FETCH NEXT – Retrieve records**

`FETCH NEXT` specifies how many rows you want to retrieve after skipping.


**Meaning:**

- Skip the first 5 employees.
- Retrieve the next 10 employees.

*/


SELECT *
FROM Employees
ORDER BY emp_id
OFFSET 5 ROWS
FETCH NEXT 10 ROWS ONLY; -- 11 to 15 are skipped and 16 to 25 are returned. - Return only those 10 records.


/*


## **3. Practical pagination example**

Assume you have 100 employee records and want 10 records per page.

| Page   | OFFSET | FETCH NEXT |
| ------ | ------ | ---------- |
| Page 1 | 0      | 10         |
| Page 2 | 10     | 10         |
| Page 3 | 20     | 10         |
| Page 4 | 30     | 10         |
| Page 5 | 40     | 10         |

**Page 1:**

```sql
SELECT *
FROM Employees
ORDER BY emp_id
OFFSET 0 ROWS
FETCH NEXT 10 ROWS ONLY;
```

**Page 2:**

```sql
SELECT *
FROM Employees
ORDER BY emp_id
OFFSET 10 ROWS
FETCH NEXT 10 ROWS ONLY;
```

**Page 3:**

```sql
SELECT *
FROM Employees
ORDER BY emp_id
OFFSET 20 ROWS
FETCH NEXT 10 ROWS ONLY;
```

## **4. Important syntax**

```sql
SELECT column_names
FROM table_name
ORDER BY column_name
OFFSET number_of_rows ROWS
FETCH NEXT number_of_rows ROWS ONLY;
```

**Important rules:**

1. `ORDER BY` is mandatory when using OFFSET/FETCH.
2. OFFSET tells SQL Server how many rows to skip.
3. FETCH NEXT tells SQL Server how many rows to return.
4. FETCH NEXT must be used after OFFSET.
5. You can use `FETCH NEXT` without skipping any rows by specifying `OFFSET 0 ROWS`.

## **5. OFFSET/FETCH vs TOP**

| TOP                                     | OFFSET/FETCH                |
| --------------------------------------- | --------------------------- |
| Retrieves the first N rows              | Retrieves rows page by page |
| Does not support skipping rows directly | Supports skipping rows      |
| Useful for top 10 employees             | Useful for pagination       |

**Remember this simple formula:**

\\[ \text{OFFSET} = (\text{Page Number}-1)\times\text{Page Size} \\]

For example, Page 4 with 10 records per page:

\\[ (4-1)\times10=30 \\]

So:

```sql
OFFSET 30 ROWS
FETCH NEXT 10 ROWS ONLY;
```

Interview takeaway

OFFSET/FETCH is commonly used in real-world applications, APIs, dashboards and reporting systems to retrieve large datasets in smaller pages.

One additional point: Always use a deterministic `ORDER BY`, preferably with a unique key such as `emp_id`, to avoid inconsistent pagination
when multiple records have the same sort value.



One important recommendation: Practise pagination with different ORDER BY columns, not just emp_id.
- ORDER BY emp_id – ID-wise pagination.
- ORDER BY salary DESC, emp_id – Salary-wise pagination.
- ORDER BY joining_date DESC, emp_id – Latest joining employees first
*/









