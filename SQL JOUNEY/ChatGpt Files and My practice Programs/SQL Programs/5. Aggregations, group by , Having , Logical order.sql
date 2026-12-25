 
 /*
 

 Aggregate functions 

What are aggregate functions? 

Aggregate functions perform calculations on a group of rows and return a single result.

For example, imagine a sales table containing 1,000 transactions.
Instead of calculating every transaction manually, aggregate functions can calculate: 

• Total revenue. 
• Average transaction amount. 
• Highest transaction amount. 
• Lowest transaction amount. 
• Number of transactions. 

Important aggregate functions:

Function      Purpose :

COUNT() Counts rows or non-NULL values 
SUM() Calculates the total 
AVG() Calculates the average 
MIN() Returns the minimum value 
MAX() Returns the maximum value 



You will use them regularly to: 
• Calculate total sales, revenue, average salary, and transaction counts. 
• Generate daily, monthly, and yearly reports. 
• Identify customers with high purchase activity. 

*/



CREATE TABLE Sales ( 
SaleID INT PRIMARY KEY, 
CustomerName VARCHAR(50), 
Product VARCHAR(50), 
Category VARCHAR(30), 
Amount DECIMAL(10,2), 
SaleDate DATE, 
Status VARCHAR(20) 
);





-- Insert sample records: 
INSERT INTO Sales 
(SaleID, CustomerName, Product, Category, Amount, SaleDate, Status) 
VALUES 
(1, 'Rahul', 'Laptop', 'Electronics', 60000, '2026-01-05', 'Completed'), 
(2, 'Priya', 'Mobile', 'Electronics', 30000, '2026-01-06', 'Completed'), 
(3, 'Arun', 'Chair', 'Furniture', 5000, '2026-01-07', 'Completed'), 
(4, 'Rahul', 'Table', 'Furniture', 10000, '2026-01-08', 'Cancelled'), 
(5, 'Sneha', 'Laptop', 'Electronics', 70000, '2026-01-09', 'Completed'), 
(6, 'Priya', 'Chair', 'Furniture', 4000, '2026-01-10', 'Completed'), 
(7, 'Arun', 'Mobile', 'Electronics', NULL, '2026-01-11', 'Pending'), 
(8, 'Sneha', 'Table', 'Furniture', 12000, '2026-01-12', 'Completed'); 








INSERT INTO Sales
(SaleID, CustomerName, Product, Category, Amount, SaleDate, Status)
VALUES
-- January transactions
(9,  'Rahul',  'Mobile',  'Electronics', 25000, '2026-01-13', 'Completed'),
(10, 'Priya',  'Laptop',  'Electronics', 55000, '2026-01-14', 'Pending'),
(11, 'Arun',   'Chair',   'Furniture',    6000, '2026-01-15', 'Completed'),
(12, 'Sneha',  'Mobile',  'Electronics', 32000, '2026-01-16', 'Completed'),
(13, 'Rahul',  'Table',   'Furniture',   15000, '2026-01-17', 'Completed'),

-- February transactions
(14, 'Priya',  'Laptop',  'Electronics', 65000, '2026-02-01', 'Completed'),
(15, 'Arun',   'Mobile',  'Electronics', 28000, '2026-02-02', 'Completed'),
(16, 'Sneha',  'Chair',   'Furniture',    4500, '2026-02-03', 'Cancelled'),
(17, 'Rahul',  'Laptop',  'Electronics', 75000, '2026-02-04', 'Completed'),
(18, 'Priya',  'Table',   'Furniture',   11000, '2026-02-05', 'Completed'),
(19, 'Arun',   'Table',   'Furniture',   13000, '2026-02-06', 'Pending'),
(20, 'Sneha',  'Mobile',  'Electronics', 35000, '2026-02-07', 'Completed'),

-- March transactions
(21, 'Rahul',  'Mobile',  'Electronics', 40000, '2026-03-01', 'Completed'),
(22, 'Priya',  'Chair',   'Furniture',    5500, '2026-03-02', 'Completed'),
(23, 'Arun',   'Laptop',  'Electronics', 62000, '2026-03-03', 'Completed'),
(24, 'Sneha',  'Table',   'Furniture',   14000, '2026-03-04', 'Completed'),
(25, 'Rahul',  'Chair',   'Furniture',    NULL, '2026-03-05', 'Pending'),
(26, 'Priya',  'Mobile',  'Electronics', 33000, '2026-03-06', 'Cancelled'),
(27, 'Arun',   'Table',   'Furniture',   16000, '2026-03-07', 'Completed'),
(28, 'Sneha',  'Laptop',  'Electronics', 80000, '2026-03-08', 'Completed');



SELECT * FROM Sales;






/*

--  COUNT(): Counts records or non-NULL values. 
Important difference: 
• COUNT(*) counts every row, including rows containing NULL. 
• COUNT(Amount) counts only rows where Amount is not NULL. 
• COUNT(DISTINCT Category) counts unique, non-NULL categories. 

*/


-- Example 1: Count all sales records 

SELECT COUNT(*) AS TotalRecords 
FROM Sales;  -- 28 

-- Example 2: Count non-NULL Amount values :

SELECT COUNT(Amount) AS AmountCount 
FROM Sales;  --26



SELECT COUNT (DISTINCT Product) as total_prod FROM Sales ;   --4 







 -- SUM() : Calculates the total of a numeric column. 
 -- Notice that SQL Server ignores NULL values while calculating SUM. 


SELECT SUM(Amount) AS TotalSales 
FROM Sales;  -- 8060000




-- AVG() : Calculates the average of non-NULL values. 
SELECT AVG(Amount) AS AverageSales 
FROM Sales; 

-- Conceptually:  AVG = {Sum of non-NULL values}  \  {Count of non-NULL values} 




--  MIN() : Returns the smallest value. 
SELECT MIN(Amount) AS MinimumSale 
FROM Sales; 


--  MAX()  : Returns the largest value. 
SELECT MAX(Amount) AS MaximumSale 
FROM Sales; 


/*

MIN() and MAX() with DATE
- MIN() returns the earliest date.
- MAX() returns the latest date.


Example 1: Find the first and latest sale dates.


*/



SELECT
    MIN(SaleDate) AS FirstSaleDate,
    MAX(SaleDate) AS LatestSaleDate
FROM Sales;



/*


Real-time Data Engineering scenario:

Suppose you are processing transaction data and want to identify the date range available in your source table.

This helps identify the earliest and latest transaction dates available in the dataset.

*/



SELECT
    MIN(SaleDate) AS DataStartDate,
    MAX(SaleDate) AS DataEndDate
FROM Sales;




/*


2. MIN() and MAX() with TEXT (VARCHAR):

When used with text values, SQL Server compares strings based on their sorting order (collation).

Here:
- MIN() returns Arun because it comes first alphabetically.
- MAX() returns Sneha because it comes last alphabetically.



Remember these three things:

1. MIN() and MAX() ignore NULL values.
2. For text, they return values based on the column's collation and sorting rules, not the shortest or longest string.
3. They return actual values from the column, not row numbers.

Interview question: What is the difference between MAX(Amount) and MAX(CustomerName)?

- MAX(Amount) returns the highest numeric amount.
- MAX(CustomerName) returns the alphabetically last customer name according to the applicable collation.
*/




-- Example 2: Find the alphabetically first and last customer names.
SELECT
    MIN(CustomerName) AS FirstCustomer,
    MAX(CustomerName) AS LastCustomer
FROM Sales;


-- Example 3: Find the alphabetically first and last product names.
SELECT
    MIN(Product) AS FirstProduct,
    MAX(Product) AS LastProduct
FROM Sales;







/*


Real-time DE scenario: Data quality validation 

Suppose an ETL pipeline loads transaction data into a staging table. You need to validate the data before loading it into the final table. 


This helps you understand: 

• How many records arrived. 
• How many records have a non-NULL amount. 
• The total transaction value. 
• The minimum and maximum transaction amounts. 
Important: COUNT(Amount) only checks for non-NULL amounts. It does not 
prove that the amounts are valid. You must separately check conditions such as  Amount > 0. 

Important points to remember 
1. Aggregate functions generally ignore NULL values, except COUNT(*), which counts all rows. 
2. SUM() and AVG() work with numeric expressions. 
3. MIN() and MAX() can also work with dates and text values. 
4. Aggregate functions without GROUP BY generally return one result row. 
5. COUNT(DISTINCT column) counts distinct non-NULL values.

*/



SELECT 
COUNT(*) AS TotalRecords, 
COUNT(Amount) AS ValidAmountRecords, 
SUM(Amount) AS TotalAmount, 
MIN(Amount) AS MinimumAmount, 
MAX(Amount) AS MaximumAmount 
FROM Sales; 







/*


 GROUP BY 


What is GROUP BY? 

GROUP BY groups rows that have the same value in one or more columns so that aggregate calculations can be performed for each group. 


Simple example: 

Imagine you have 1,000 sales records from different product categories. 

You want to know: 
• Total sales for Electronics. 
• Total sales for Furniture. 
• Number of transactions in each category. 
• Average sales amount for each category. 


Instead of calculating each category separately, GROUP BY does it in one query.

Syntax :


SELECT 
column_name, 
AGGREGATE_FUNCTION(column_name) 
FROM table_name 
GROUP BY column_name; 


For below Query :


What happens internally? 
1. SQL Server identifies distinct category values. 
2. It groups rows belonging to each category. 
3. It calculates SUM(Amount) for every group. 
4. It returns one result row per category. 

*/




-- Example 1: Total sales by category :

SELECT 
Category, 
SUM(Amount) AS TotalSales 
FROM Sales 
GROUP BY Category;




-- Example 2: Count transactions by status  : This is useful for monitoring transaction processing in DE pipelines. 
SELECT 
Status, 
COUNT(*) AS TotalTransactions 
FROM Sales 
GROUP BY Status;





-- : Multiple aggregate functions : You can calculate several metrics for every group in one query.


SELECT 
Category, 
COUNT(*) AS TotalRecords, 
SUM(Amount) AS TotalSales, 
AVG(Amount) AS AverageSales, 
MIN(Amount) AS MinimumSale, 
MAX(Amount) AS MaximumSale 
FROM Sales 
GROUP BY Category; 
 




--  GROUP BY using multiple columns : Suppose you need sales totals for each customer and category. 

SELECT 
    CustomerName, 
    Category, 
    SUM(Amount) AS TotalSales 
FROM Sales 
GROUP BY 
    CustomerName, 
    Category; 


/*


CustomerName	Category	TotalSales
Arun        	Electronics	90000.00
Priya       	Electronics	183000.00
Rahul       	Electronics	200000.00
Sneha	        Electronics	217000.00
Arun	        Furniture	40000.00
Priya	        Furniture	20500.00
Rahul	        Furniture	25000.00
Sneha	        Furniture	30500.00







This creates groups based on the combination of CustomerName and  Category. 

For example, Rahul's Electronics sales and Rahul's Furniture sales are treated as separate groups. 



*/


-- Example 5: Monthly sales report 
-- This is especially important for Data Analysts and Data Engineers. 
SELECT 
    YEAR(SaleDate) AS SalesYear, 
    MONTH(SaleDate) AS SalesMonth, 
    SUM(Amount) AS MonthlyRevenue 
FROM Sales 
GROUP BY 
    YEAR(SaleDate), 
    MONTH(SaleDate) 
ORDER BY 
    SalesYear, 
    SalesMonth; 


/*

SalesYear	  SalesMonth   MonthlyRevenue
2026	            1	 324000.00
2026	            2	 231500.00
2026	            3	 250500.00


This produces revenue for each year-month combination. 




Production note :

For large transaction tables, date filtering and grouping should be designed carefully.
If you need to filter a date range, use a range predicate on the original  date column rather than applying YEAR() or MONTH() to that column in the 
WHERE clause.

This is a very important concept in SQL Server, especially for **Data Engineering and large transactional databases**. 

It is related to a concept called **SARGability (Search Argument Ability)**.

Let's understand it practically using your `Sales` table.

## **1. The requirement**

Suppose your business team asks:

"Retrieve all sales transactions that happened in January 2026."

There are two ways to write this query.

### **Approach 1: Using YEAR() and MONTH()**

```sql
SELECT *
FROM Sales
WHERE YEAR(SaleDate) = 2026
  AND MONTH(SaleDate) = 1;
```

This query works correctly and returns January 2026 records.

But why is it not preferred for large tables?

**Reason:**

- SQL Server needs to apply `YEAR()` and `MONTH()` to the `SaleDate` values to evaluate the condition.
- This can prevent an efficient index seek on `SaleDate`.
- It may result in an index scan or table scan, depending on the execution plan.

### **Approach 2: Using a date range (Recommended)**

```sql
SELECT *
FROM Sales
WHERE SaleDate >= '2026-01-01'
  AND SaleDate <  '2026-02-01';
```

This is generally the preferred approach.

**Why?**

- No function is applied to the indexed column.
- SQL Server can potentially use an index seek.
- It is more efficient for large transaction tables when a suitable index exists.

## **2. Understand the difference visually**

**Approach 1: Function on the column**

**Potentially less efficient**

`YEAR(SaleDate) = 2026`

SQL Server must evaluate the function against the column values.

**Approach 2: Range predicate**

**Generally preferred**

`SaleDate >= '2026-01-01'`

`AND SaleDate < '2026-02-01'`

Allows SQL Server to use an index seek when a suitable index and execution plan support it.

## **3. Why use less than February 1 instead of less than or equal to January 31?**

This is an especially important interview concept.

Imagine your column is `DATETIME` instead of `DATE`.

It contains these records:

| SaleDate            |
| ------------------- |
| 2026-01-31 09:30:00 |
| 2026-01-31 14:45:00 |
| 2026-01-31 23:59:59 |

If you write:

```sql
WHERE SaleDate BETWEEN '2026-01-01'
                   AND '2026-01-31'
```

SQL Server interprets the ending date as midnight at the beginning of January 31.

Consequently, transactions occurring later on January 31 are excluded.

**Correct approach:**

```sql
WHERE SaleDate >= '2026-01-01'
  AND SaleDate <  '2026-02-01';
```

This includes every transaction in January, including the final day.

## **4. Real-time Data Engineering example**

Imagine you are building an ETL pipeline that extracts monthly sales transactions from a source SQL Server database and loads
them into Azure Data Lake Storage (ADLS).

Your pipeline runs every month.

For January:

```sql
SELECT
    SaleID,
    CustomerName,
    Product,
    Amount,
    SaleDate
FROM Sales
WHERE SaleDate >= '2026-01-01'
  AND SaleDate <  '2026-02-01';
```

For February:

```sql
SELECT
    SaleID,
    CustomerName,
    Product,
    Amount,
    SaleDate
FROM Sales
WHERE SaleDate >= '2026-02-01'
  AND SaleDate <  '2026-03-01';
```

In production, you would normally parameterize the start and end dates rather than hardcode them.

This approach is useful for:

- Incremental data extraction.
- Monthly ETL pipelines.
- Data migration.
- Processing large transaction tables.
- Reducing unnecessary source data reads.

## **5. Important: What if you need monthly GROUP BY?**

There is a difference between filtering and grouping.

For filtering, prefer range predicates.

For grouping, using `YEAR()` and `MONTH()` is perfectly reasonable.

```sql
SELECT
    YEAR(SaleDate) AS SaleYear,
    MONTH(SaleDate) AS SaleMonth,
    SUM(Amount) AS TotalRevenue
FROM Sales
GROUP BY
    YEAR(SaleDate),
    MONTH(SaleDate)
ORDER BY
    SaleYear,
    SaleMonth;
```

This calculates monthly revenue.

You can also filter a specific period using a range predicate before grouping.

```sql
SELECT
    YEAR(SaleDate) AS SaleYear,
    MONTH(SaleDate) AS SaleMonth,
    SUM(Amount) AS TotalRevenue
FROM Sales
WHERE SaleDate >= '2026-01-01'
  AND SaleDate <  '2026-04-01'
GROUP BY
    YEAR(SaleDate),
    MONTH(SaleDate);
```

## **6. Interview-ready summary**

| Question                                           | Answer                                                                        |
| -------------------------------------------------- | ----------------------------------------------------------------------------- |
| What is SARGability?                               | Ability of a query predicate to efficiently use an index.                     |
| Why avoid YEAR() in WHERE?                         | Applying a function to an indexed column can prevent an efficient index seek. |
| What is a SARGable date filter?                    | `SaleDate >= start_date AND SaleDate < end_date`                              |
| Can we use YEAR() in GROUP BY?                     | Yes.                                                                          |
| Does a SARGable predicate guarantee an index seek? | No. The optimizer considers indexes, statistics, selectivity and cost.        |

Remember this rule

**WHERE clause:** Prefer direct date range filtering.

**GROUP BY clause:** Using `YEAR()` and `MONTH()` to aggregate data is fine.

**My recommendation:** Master this concept because date filtering, incremental extraction, and query optimization are common responsibilities 
in real-world Data Engineering projects.


*/







/*

Very Important topic :


Important GROUP BY rule :


Every selected column that is not inside an aggregate function must be  included in the GROUP BY clause. 

Incorrect query: 


SELECT 
Category, 
CustomerName, 
SUM(Amount) 
FROM Sales 
GROUP BY Category; 

-- Column 'Sales.CustomerName' is invalid in the select list because it is not contained in either an aggregate function or the GROUP BY clause.


Why is this incorrect? 

Because SQL Server does not know which CustomerName to display for each category. A category may contain several customers. 
Correct query: 

*/


SELECT 
Category, 
CustomerName, 
SUM(Amount) AS TotalSales 
FROM Sales 
GROUP BY 
Category, 
CustomerName;




/*
Category	CustomerName	TotalSales
Electronics	    Arun	90000.00
Furniture	    Arun	40000.00
Electronics	    Priya	183000.00
Furniture	    Priya	20500.00
Electronics	    Rahul	200000.00
Furniture	    Rahul	25000.00
Electronics	    Sneha	217000.00
Furniture	    Sneha	30500.00

*/





/*

 HAVING :

What is HAVING? 

HAVING filters groups created by GROUP BY based on aggregate conditions. 

Think of it this way: 
• WHERE filters individual rows before grouping. 
• HAVING filters groups after grouping. 


Syntax :

SELECT 
column_name, 
AGGREGATE_FUNCTION(column_name) 
FROM table_name 
WHERE condition 
GROUP BY column_name 
HAVING aggregate_condition; 



*/



-- Example 1: Find product categories with total sales above ₹2,00,000 

SELECT 
Category, 
SUM(Amount) AS TotalSales 
FROM Sales 
GROUP BY Category 
HAVING SUM(Amount) > 200000;


/*
Category	TotalSales
Electronics	690000.00


How does it work? 

1. GROUP BY creates category groups. 
2. SUM calculates the total for each category. 
3. HAVING keeps only groups whose total exceeds 2,00,000. 
Furniture is excluded because its total is only 1,16,000. 

*/



--  Find customers who made more than one transaction :


-- Real-time DA scenario: Identify frequent customers for customer segmentation and loyalty analysis.

SELECT 
CustomerName, 
COUNT(*) AS TotalTransactions 
FROM Sales 
GROUP BY CustomerName 
HAVING COUNT(*) > 1; 


-- Example 3: Find customers whose completed sales exceed ₹50,000  Here we need both WHERE and HAVING. 


SELECT 
CustomerName, 
SUM(Amount) AS TotalSales 
FROM Sales 
WHERE Status = 'Completed' -- First we need to filter the Sales where status is Completed.
GROUP BY CustomerName 
HAVING SUM(Amount) > 50000; 

/*

CustomerName	TotalSales
Arun	117000.00
Priya	115500.00
Rahul	215000.00
Sneha	243000.00



Understand the difference: 
• WHERE Status = 'Completed' removes non-completed records before grouping. 
• GROUP BY CustomerName groups the remaining records by customer. 
• HAVING SUM(Amount) > 50000 keeps customers whose completed sales 
exceed 50,000.



*/





--  Find categories with at least three transactions and average sales  above ₹100,000 


SELECT 
Category, 
COUNT(*) AS TotalTransactions, 
AVG(Amount) AS AverageSales 
FROM Sales 
GROUP BY Category 
HAVING 
COUNT(*) >= 3 
AND AVG(Amount) > 10000; 


/*
Category	TotalTransactions	AverageSales
Electronics    	15	             49285.714285

-- This demonstrates that HAVING can contain multiple aggregate conditions. 

*/





/*


Very IMP CONCEPT



HAVING can also be used without GROUP BY.

In that case, SQL Server treats the entire result as one group.


Example: 


*/

-- This returns one row if the condition is true; otherwise, it returns no rows.



SELECT SUM(Amount) AS TotalSales 
FROM Sales 
HAVING SUM(Amount) > 100000; 










/*



SQL logical query processing order :


This is one of the most important SQL concepts for interviews and writing  correct queries. 

What is logical query processing order? 


It is the logical sequence in which SQL Server processes the clauses of a SELECT query to determine the result. 
Important: The order in which you write SQL clauses is not the same as their logical processing order. 


Logical processing order 

SQL logical query processing :

1. FROM 
Identifies the source table or tables. 
2. ON 
Applies join conditions. 
3. JOIN 
Combines matching rows and determines the joined result. 
4. WHERE 
Filters individual rows. 
5. GROUP BY 
Groups rows based on specified columns. 
6. HAVING 
Filters groups using aggregate conditions. 
7. SELECT 
Determines the expressions and columns to return. 
8. DISTINCT 
Removes duplicate result rows. 
9. ORDER BY 
Sorts the final result. 
10. TOP 
Limits the number of rows returned (logically applied after ordering when ORDER BY is present). 



*/







/*


 Understand the complete execution order 

Business requirement: 



Find customers whose completed sales exceed ₹50,000 and display their total  sales in descending order. 


SELECT 
CustomerName, 
SUM(Amount) AS TotalSales 
FROM Sales 
WHERE Status = 'Completed' 
GROUP BY CustomerName 
HAVING SUM(Amount) > 50000 
ORDER BY TotalSales DESC; 





-- Very Imp Note:



Why is logical processing order important? 


Scenario 1: Why can't we use an alias in WHERE? 
Consider: 


SELECT 
Amount * 0.18 AS Tax 
FROM Sales 
WHERE Tax > 10000;   -- Invalid column name 'Tax'.


This gives an error because WHERE is logically processed before SELECT. 
Therefore, the alias Tax has not yet been created. 


Correct approach: 


SELECT 
Amount * 0.18 AS Tax 
FROM Sales 
WHERE Amount * 0.18 > 10000; 



IMP NOTE:



Logical order vs physical execution 

One more important point for Data Engineers:

Logical query processing order describes the meaning of a query.

It does not mean SQL Server must physically execute every operation in exactly that order.

SQL Server's query optimizer can choose a different physical execution plan to improve performance, while preserving the query's logical result. 


For example, it may use indexes, parallel processing, hash aggregation, or stream aggregation depending on the query and available resources. 


Logical processing describes the order used to define query meaning.

Physical processing is the execution strategy selected by the SQL Server optimizer.


*/









/*

Real-time Data Engineering and Data Analytics scenarios:



These are the types of queries you should be comfortable writing in actual projects. 


Scenario 1 – Daily revenue report (DA) :


Business requirement: Calculate daily revenue from completed transactions. 

*/


SELECT 
SaleDate, 
COUNT(*) AS TotalTransactions, 
SUM(Amount) AS DailyRevenue, 
AVG(Amount) AS AverageTransaction 
FROM Sales 
WHERE Status = 'Completed' 
GROUP BY SaleDate 
ORDER BY SaleDate; 


-- Business use: Daily sales dashboards, revenue tracking and business reporting. 





-- Scenario 2 – Identify high-value customers (DA) 
-- Business requirement: Find customers whose total completed purchases exceed ₹50,000. 



SELECT 
CustomerName, 
SUM(Amount) AS TotalPurchase 
FROM Sales 
WHERE Status = 'Completed' 
GROUP BY CustomerName 
HAVING SUM(Amount) > 50000 
ORDER BY TotalPurchase DESC; 



/*

CustomerName	TotalPurchase
Sneha       	243000.00
Rahul       	215000.00
Arun        	117000.00
Priya       	115500.00


Business use: Customer segmentation, loyalty programs and identifying high value customers. 



*/



-- Scenario 3 – Data quality validation (DE) 
-- Business requirement: Identify invalid transactions. 
SELECT 
COUNT(*) AS TotalRecords, 
SUM(CASE WHEN Amount IS NULL THEN 1 ELSE 0 END) AS 
NullAmountRecords, 
SUM(CASE WHEN Amount <= 0 THEN 1 ELSE 0 END) AS 
InvalidAmountRecords 
FROM Sales; 


/*

-- Business use: Validate staging data before loading it into production tables. 
-- Notice that CASE is used inside SUM to count records matching a condition.


 This is a very important SQL pattern used in **Data Engineering data quality checks, data validation, and ETL pipelines**.

Given query performs three different checks on the same table in a single scan (typically).

Let's understand exactly how SQL Server evaluates it internally.

## **1. Your query**

```sql
SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
            WHEN Amount IS NULL THEN 1
            ELSE 0
        END) AS NullAmountRecords,

    SUM(CASE
            WHEN Amount <= 0 THEN 1
            ELSE 0
        END) AS InvalidAmountRecords

FROM Sales;
```

## **2. Understand CASE first**

The most important part of this query is:

```sql
CASE
    WHEN Amount IS NULL THEN 1
    ELSE 0
END
```

Think of `CASE` as a conditional expression.

It checks every record:

- If Amount is NULL → return 1.
- Otherwise → return 0.

Let's take some sample records.

| SaleID | Amount | CASE result |
| ------ | ------ | ----------- |
| 1      | 60000  | 0           |
| 2      | 30000  | 0           |
| 3      | 5000   | 0           |
| 4      | 10000  | 0           |
| 5      | 70000  | 0           |
| 6      | 4000   | 0           |
| 7      | NULL   | 1           |
| 8      | 12000  | 0           |
| 25     | NULL   | 1           |

Notice something important: We are converting a condition into numbers.

- `1` means the condition is true.
- `0` means the condition is false.

## **3. How does SUM() work here?**

Now look at this expression:

```sql
SUM(
    CASE
        WHEN Amount IS NULL THEN 1
        ELSE 0
    END
)
```

SQL Server evaluates the CASE expression for each row and produces 1s and 0s.

Conceptually, the resulting values are:

```plaintext
0 + 0 + 0 + 0 + 0 + 0 + 1 + 0 + ...
```

Then `SUM()` adds all these values.

Therefore:

**SUM(CASE WHEN condition THEN 1 ELSE 0 END) = Number of rows satisfying the condition.**

This is called conditional aggregation.

## **4. Understand your complete query internally**

Imagine your table has 28 records.

SQL Server logically evaluates the expressions for each row.

**Step 1: Total records**

```sql
COUNT(*)
```

# **28**

Counts all rows.

**Step 2: NULL amount records**

```sql
SUM(CASE WHEN Amount IS NULL
         THEN 1 ELSE 0 END)
```

# **2**

Counts rows where Amount is NULL.

**Step 3: Invalid amount records**

```sql
SUM(CASE WHEN Amount <= 0
         THEN 1 ELSE 0 END)
```

# **0**

Counts rows where Amount is zero or negative.

Expected output:

| TotalRecords | NullAmountRecords | InvalidAmountRecords |
| ------------ | ----------------- | -------------------- |
| 28           | 2                 | 0                    |

## **5. How does the second CASE expression work?**

Consider:

```sql
CASE
    WHEN Amount <= 0 THEN 1
    ELSE 0
END
```

For each record:

\| Amount | Amount

Important SQL pattern

**Conditional aggregation**

```sql
SUM(CASE
        WHEN condition THEN 1
        ELSE 0
    END)
```

Counts records satisfying a particular condition.

**Think of it this way:**

`CASE` identifies matching records.

`1` marks a matching record.

`0` marks a non-matching record.

`SUM()` counts the matches by adding the 1s.

**My advice:** Master this pattern. You will use it frequently in SQL-based ETL validation, data profiling,

reconciliation, and production data quality frameworks.

 
 */











-- Scenario 4 – Transaction status monitoring (DE) 

-- Business requirement: Count transactions by processing status. 


SELECT 
Status, 
COUNT(*) AS TotalRecords, 
SUM(Amount) AS TotalAmount 
FROM Sales 
GROUP BY Status 
ORDER BY TotalRecords DESC; 


/*

Status	  TotalRecords	 TotalAmount
Completed	21	        690500.00
Pending	    4	        68000.00
Cancelled	3	        47500.00


-- Business use: Monitor completed, pending and cancelled records after an ETL pipeline execution. 

*/



-- Scenario 5 – Find categories with high revenue (DA) 


SELECT 
Category, 
COUNT(*) AS TotalTransactions, 
SUM(Amount) AS TotalRevenue, 
AVG(Amount) AS AverageRevenue 
FROM Sales 
WHERE Status = 'Completed' 
GROUP BY Category 
HAVING SUM(Amount) > 50000 
ORDER BY TotalRevenue DESC; 


/*

Category	TotalTransactions	TotalRevenue	AverageRevenue
Electronics	    12	              602000.00 	50166.666666
Furniture	    9	              88500.00	    9833.333333

-- Business use: Identify profitable product categories and support business decisions.


*/

SELECT * FROM Sales;

-- Practice Questions :


-- 6. Find customers who have made more than one transaction.

SELECT CustomerName,Count(*) as Cust_Count
FROM Sales
GROUP BY CustomerName
HAVING Count(*)>1;


/*

Why does it work?
1. GROUP BY CustomerName: Groups all transactions belonging to the same customer.
2. COUNT(*): Counts the number of transactions made by each customer.
3. HAVING COUNT(*) > 1: Filters the groups and returns only customers with more than one transaction.

*/

-- Find the average transaction amount for each status, excluding NULL amounts.

SELECT [Status],avg(Amount) as AVg_amount
FROM Sales
WHERE Amount is NOT NULL
GROUP BY [Status];


/*

Why is it correct?

1. WHERE Amount IS NOT NULL: Removes transactions whose Amount is NULL before aggregation.
2. GROUP BY Status: Creates separate groups for Completed, Pending and Cancelled transactions.
3. AVG(Amount): Calculates the average transaction amount within each status group.


Important interview concept
Actually, your WHERE Amount IS NOT NULL condition is optional here because:

SQL Server's AVG() automatically ignores NULL values.

Therefore, this query produces the same result:

SELECT
    [Status],
    AVG(Amount) AS Avg_amount
FROM Sales
GROUP BY [Status];

Keep practising explicit NULL filtering. Although it is unnecessary for AVG(), it becomes important when your
business requirement is to exclude particular records before aggregation.


*/

-- Calculate daily revenue using only Completed transactions. 

SELECT SaleDate, Sum(Amount)  as total_sum
FROM Sales
WHERE Status='Completed'
GROUP BY SaleDate
ORDER BY SaleDate;

/*

```

### **How it works**

1. **WHERE Status = 'Completed'** – Filters the table and keeps only completed transactions.
2. **GROUP BY SaleDate** – Groups the remaining transactions by individual sale dates.
3. **SUM(Amount)** – Calculates the total revenue for each date.

### **Important: Understand the execution order**

**1. FROM Sales**

Reads the Sales table.

**2. WHERE Status = 'Completed'**

Removes Pending and Cancelled transactions.

**3. GROUP BY SaleDate**

Creates one group for each sale date.

**4. SELECT + SUM(Amount)**

Calculates daily revenue.

### **One important interview point**

`SUM(Amount)` automatically ignores NULL values.

If a particular date contains only completed transactions with NULL amounts, its `Total_Revenue` will be NULL, not zero.

### **Small improvement**

Use `ORDER BY` to display dates chronologically:

SELECT
    SaleDate,
    SUM(Amount) AS Total_Revenue
FROM Sales
WHERE Status = 'Completed'
GROUP BY SaleDate
ORDER BY SaleDate;


*/


--  Find customers whose completed purchase value exceeds ₹50,000. 

SELECT
   CustomerName,
    SUM(Amount) AS Total_Revenue
FROM Sales
WHERE Status = 'Completed'
GROUP BY CustomerName
HAVING SUM(Amount)>50000
ORDER BY Total_Revenue;


/*

How SQL processes your query
1. WHERE: Keeps only Completed transactions.
2. GROUP BY: Groups transactions customer-wise.
3. HAVING: Retains customers whose total completed purchase value exceeds ₹50,000.
4. SELECT: Displays customer names and their total purchase values.
5. ORDER BY: Sorts the results by revenue in ascending order (default).


Important interview concept:

Why did you use HAVING instead of WHERE?

Because SUM(Amount) is an aggregate calculation.
- WHERE filters individual transactions before grouping.
- HAVING filters customers after calculating their aggregate purchase values.

Small improvement: If you want the highest-spending customer first:

ORDER BY Total_Revenue DESC;

*/



--Count NULL amounts and non-positive amounts separately. 

SELECT Count(*) AS total_records, 
 SUM(CASE WHEN Amount is NULL THEN 1 ELSE 0 END) as total_null_count,
 SUM(CASE WHEN Amount<0 THEN 1 ELSE 0 END ) as invalid_records
 FROM Sales;


 /*

 total_records	total_null_count	invalid_records
28	                        2	        0

*/









































