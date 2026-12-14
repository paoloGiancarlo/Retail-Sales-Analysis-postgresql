/*
=========================================================
DATA ANALYSIS WITH PostgreSQL
---------------------------------------------------------
Student:    Paolo Ignacio
Date:       December 2026
=========================================================
*/

/*====================================================================
                      1. DATA SELECTION
======================================================================
Original dataset  18,045 rows × 36 columns
Dataset: [Retail Sales Dataset by Daniel Sowah on Kaggle]
(https://www.kaggle.com/datasets/danielsowah123/retail-sales-dataset). 

====================================================================*/

/*====================================================================
                       2. DATA ACQUISITION
======================================================================
Steps Performed:
2a. Create a database.
2b. Create the sales_transactions table.
2c. Import the CSV dataset into postgresql Database.
2d. Verify record counts and inspect sample records.
2e. Confirm successful data loading before data cleaning and
   normalization.

====================================================================*/

-- 2a. Create a database.
CREATE DATABASE sales_transactions_db;
-- Then open a new query window connected to sales_transactions_db and run
-- the following queries

-- 2b. Create the sales_transactions table.
CREATE TABLE sales_transactions (
    transaction_id         VARCHAR(20),
    order_id               VARCHAR(20),
    customer_id            VARCHAR(20),
    customer_age           INTEGER,
    customer_gender        VARCHAR(20),
    customer_segment       VARCHAR(50),
    order_date             DATE,
    order_time             TIME,
    sales_channel          VARCHAR(50),
    store_id               VARCHAR(20),
    store_name             VARCHAR(100),
    country                VARCHAR(50),
    region                 VARCHAR(100),
    city                   VARCHAR(100),
    product_id             VARCHAR(20),
    product_name           VARCHAR(150),
    product_category       VARCHAR(100),
    product_subcategory    VARCHAR(100),
    quantity               INTEGER,
    unit_price             NUMERIC(10,2),
    discount_percentage    NUMERIC(5,2),
    sales_amount           NUMERIC(12,2),
    cost_amount            NUMERIC(12,2),
    profit                 NUMERIC(12,2),
    payment_method         VARCHAR(50),
    order_status           VARCHAR(50),
    shipping_method        VARCHAR(50),
    delivery_days          INTEGER,
    return_flag            VARCHAR(5),
    order_year             INTEGER
);

-- 2c. Import the CSV dataset into postgresql Database.
/* NOTE:
After the previous analysis I will drop the following columns, I am not using for my analysis, 
plus the columns that have high volume of missing values:
* Promotion_Code
* Customer_Rating
* Inventory_Level
* Customer_Name
* Return_Reason
* Sales_Representative

the dataset to be imported into Postgresql
Dataset size:  (rows: 18045 , columns: 30)
Sales_transactions_2022_2025_nc.csv
*/

-- NOTE: replace the file path, before RUN it.
--       use the file attached: Sales_transactions_2022_2025_nc.csv
COPY sales_transactions
FROM
'C:\PAOLO_HARD_DISK\Paolo\05 Trios College\01 Courses Trios\08 Data Analysis with SQL\06 Dataset\Sales_transactions_2022_2025_nc.csv'
DELIMITER ','
CSV HEADER;

-- 2d. Verify record counts and inspect sample records.
-- 2e. Confirm successful data loading before data cleaning and
-- normalization.

SELECT * FROM sales_transactions

/*
Data acquisition notes and verification results:

The sales transactions dataset was successfully imported into
PostgreSQL and stored in the sales_transactions table. 
Following the import process, verification queries were executed 
to confirm that all records and columns were loaded correctly. 
Record counts,
structures were reviewed to ensure data
integrity before proceeding with data cleaning,
normalization, and analysis.
Also, before We imported the data, six column were deleted, details above.
======================================================================== END step 2*/

/*====================================================================
                         3. DATA CLEANING
======================================================================
At this stage the original dataset is going to be improved,
to ensure quality of the dataset, to make sure is set to be normalize, to
create tables with for the database. to accomplish this we have
follow the steps below.

Cleaning steps:
3a. Removing leading and trailing spaces. 
3b. Standardize text values.
3c. Verify and convert data to appropriate PostgreSQL data types.
3d. Identify and assess missing or null values.
3e. Detect and remove duplicate records.
3f. Validate the cleaned dataset before normalization.
====================================================================*/

-- 3a. Removing leading and trailing spaces
UPDATE sales_transactions
SET customer_gender = TRIM(customer_gender),
    customer_segment = TRIM(customer_segment),
    sales_channel = TRIM(sales_channel),
    country = TRIM(country),
    region = TRIM(region),
    city = TRIM(city),
    product_category = TRIM(product_category),
    product_subcategory = TRIM(product_subcategory),
    payment_method = TRIM(payment_method),
    order_status = TRIM(order_status),
    shipping_method = TRIM(shipping_method),
    return_flag = TRIM(return_flag);

-- 3b. Standardize text values.
UPDATE sales_transactions
SET customer_gender = INITCAP(customer_gender),
    customer_segment = INITCAP(customer_segment),
    sales_channel = INITCAP(sales_channel),
    country = INITCAP(country),
    region = INITCAP(region),
    city = INITCAP(city),
    product_category = INITCAP(product_category),
    product_subcategory = INITCAP(product_subcategory),
    payment_method = INITCAP(payment_method),
    order_status = INITCAP(order_status),
    shipping_method = INITCAP(shipping_method);

/*
before proceed to check duplicates, I found that
in customer_gender feature has two different text 
values that represent the same category 
'Non Binary', 'Non-Binary', I will drop the hyphen.
*/
SELECT DISTINCT customer_gender
FROM sales_transactions;

-- update
UPDATE sales_transactions
SET customer_gender = 'Non Binary'
WHERE customer_gender IN ('Non Binary', 'Non-Binary');

-- 3c. Verify and convert data to appropriate PostgreSQL data types.
/* 
columns related to date or time
- order_date DATE,
- order_time TIME,
- order_year INTEGER
*/

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'sales_transactions'
AND column_name IN ('order_date', 'order_time', 'order_year');

/*
since order_date is already a date type, order_year is an integer
we can pull a year from order_date by using, EXTRACT or DATE_PART
at any time I need that. 
order_year column is redundant, I will remove it.
*/

-- delete the column order_year
ALTER TABLE sales_transactions
DROP COLUMN order_year;

-- 3d. Identify and assess missing or null values.
/*
Before analysis, check for records containing missing
values in critical columns.
*/

-- count nulls
SELECT
    COUNT(*) - COUNT(transaction_id) AS missing_transaction_id,
    COUNT(*) - COUNT(order_id) AS missing_order_id,
    COUNT(*) - COUNT(customer_id) AS missing_customer_id,
    COUNT(*) - COUNT(customer_age) AS missing_customer_age,
    COUNT(*) - COUNT(customer_gender) AS missing_customer_gender,
    COUNT(*) - COUNT(customer_segment) AS missing_customer_segment,
    COUNT(*) - COUNT(order_date) AS missing_order_date,
    COUNT(*) - COUNT(order_time) AS missing_order_time,
    COUNT(*) - COUNT(sales_channel) AS missing_sales_channel,
    COUNT(*) - COUNT(store_id) AS missing_store_id,
    COUNT(*) - COUNT(store_name) AS missing_store_name,
    COUNT(*) - COUNT(country) AS missing_country,
    COUNT(*) - COUNT(region) AS missing_region,
    COUNT(*) - COUNT(city) AS missing_city,
    COUNT(*) - COUNT(product_id) AS missing_product_id,
    COUNT(*) - COUNT(product_name) AS missing_product_name,
    COUNT(*) - COUNT(product_category) AS missing_product_category,
    COUNT(*) - COUNT(product_subcategory) AS missing_product_subcategory,
    COUNT(*) - COUNT(quantity) AS missing_quantity,
    COUNT(*) - COUNT(unit_price) AS missing_unit_price,
    COUNT(*) - COUNT(discount_percentage) AS missing_discount_percentage,
    COUNT(*) - COUNT(sales_amount) AS missing_sales_amount,
    COUNT(*) - COUNT(cost_amount) AS missing_cost_amount,
    COUNT(*) - COUNT(profit) AS missing_profit,
    COUNT(*) - COUNT(payment_method) AS missing_payment_method,
    COUNT(*) - COUNT(order_status) AS missing_order_status,
    COUNT(*) - COUNT(shipping_method) AS missing_shipping_method,
    COUNT(*) - COUNT(delivery_days) AS missing_delivery_days,
    COUNT(*) - COUNT(return_flag) AS missing_return_flag
FROM sales_transactions;

/*
from the count process, I have decided the following:
- customer_age (218 missing), customer_gender (162 missing): --> delete this nulls 
- product_name (144 missing), payment_methods (147 missing), 
  delivery_days (162 missing): --> replace 'null' to 'unknown'
- these columns are assign to unknown, beacuse it will not impact in my analysis.
*/

-- Remove customer_age (218 missing), customer_gender (162 missing)
DELETE FROM sales_transactions
WHERE customer_age IS NULL
   OR customer_gender IS NULL;

-- Replace product_name (144 missing)
UPDATE sales_transactions
SET product_name = 'Unknown'
WHERE product_name IS NULL;

-- Replace payment_methods (147 missing)
UPDATE sales_transactions
SET payment_method = 'Unknown'
WHERE payment_method IS NULL;

-- delivery_days is an INTEGER column, it is replaced by (-1)
UPDATE sales_transactions
SET delivery_days = -1
WHERE delivery_days IS NULL;

-- 3e. Detect and remove duplicate records 

-- check duplicates
SELECT COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicate_rows
FROM sales_transactions;

/*
another way to check duplicates (it was verify, they were true duplicates).
for this quesry I used 'ctid' built-in system column embeded in postgresql
that add a column (block_number, tuple_position) like a tupple 
to help us identify duplicates
*/
SELECT *
FROM (
    SELECT
        ctid,
        *,
        COUNT(*) OVER(
            PARTITION BY transaction_id
        			) AS duplicate_num
    FROM sales_transactions
	) AS duplicates
WHERE duplicate_num > 1;

--delete duplicate
DELETE FROM sales_transactions
WHERE ctid IN (
    		SELECT ctid
    		FROM (
        		SELECT
            		ctid,
            		ROW_NUMBER() OVER(PARTITION BY transaction_id ORDER BY ctid) AS row_num
        		FROM sales_transactions
    			) AS duplicates
   	 		WHERE row_num > 1
			);

-- 3f. Validate the cleaned dataset before normalization.
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT transaction_id) AS unique_transactions
FROM sales_transactions;

/*
Cleaning summary and rationale:

The Sales Transactions Dataset was cleaned for common data quality issues, 
including missing values, duplicate records, inconsistent text formatting,
and inappropriate data types. 

Text standardization was applied to categorical fields to ensure
consistent formatting and grouping. For instance, variations such
as 'Non Binary' and 'Non-Binary' were standardized to a single
representation (I dropped the hyphen). 
Data types were reviewed and verified, and no additional conversions 
were required for columns already stored using appropriate PostgreSQL 
data types.

order_year is an integer, beacuse it can be access from order_date 
by using, EXTRACT or DATE_PART. I dropped order_year.

- customer_age (218 missing), customer_gender (162 missing): --> delete this nulls 
- product_name (144 missing), payment_methods (147 missing), 
- delivery_days (162 missing): --> replace 'null' to 'unknown'
  these columns are assign to unknown, beacuse it will not impact in my analysis.

Dataset size:  (rows: 17,625  , columns: 29)

After the cleaning process data was consistent and suitable for
normalization and analysis. then Normalization will de next step.
======================================================================== END step 3*/

/*====================================================================
                         3.1. NORMALIZATION
======================================================================
After cleaning the dataset, DDL commands are used
to prepare the database for normalization. identify
appropriate entities, relationships, and dependencies.
The objective is to organize the data into related
tables, reduce redundancy, and improve data integrity.

In the other hand, DML is used to transfer the cleaned data
from the original sales_transactions table into the
corresponding normalized tables.

DISTINCT ON (): for example: selects one record per customer
to avoid inserting repeated customer information.

The normalized database can then support further
SQL queries, exploratory data analysis (EDA), and
business insights.

3.1.a Data Definition Language - DDL (create table)
3.1.b Data Manipulation Language - DML (insert field 
	from sales_transactions dataset)

====================================================================*/

-- 3.1.a Data Definition Language - DDL (create table)
CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    customer_age INTEGER,
    customer_gender VARCHAR(20),
    customer_segment VARCHAR(50)
);

CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    product_category VARCHAR(50),
    product_subcategory VARCHAR(50)
);

CREATE TABLE stores (
    store_id VARCHAR(10) PRIMARY KEY,
    store_name VARCHAR(100),
    country VARCHAR(50),
    region VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE orders (
    order_id VARCHAR(15) PRIMARY KEY,
    order_date DATE,
    order_time TIME,
    sales_channel VARCHAR(20),
    payment_method VARCHAR(50),
    order_status VARCHAR(50),
    shipping_method VARCHAR(50),
    delivery_days INTEGER,
    return_flag VARCHAR(10)
);

CREATE TABLE sales (
    transaction_id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(15) NOT NULL,
    customer_id VARCHAR(10) NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    store_id VARCHAR(10) NOT NULL,
    quantity INTEGER,
    unit_price NUMERIC(10,2),
    discount_percentage NUMERIC(5,2),
    sales_amount NUMERIC(12,2),
    cost_amount NUMERIC(12,2),
    profit NUMERIC(12,2),

    CONSTRAINT fk_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    CONSTRAINT fk_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    CONSTRAINT fk_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id),

    CONSTRAINT fk_store
        FOREIGN KEY (store_id)
        REFERENCES stores(store_id)
);

-- 3.1.b Data Manipulation Language - DML (insert)
INSERT INTO customers (
    customer_id,
    customer_age,
    customer_gender,
    customer_segment
)
SELECT DISTINCT ON (customer_id)
    customer_id,
    customer_age,
    customer_gender,
    customer_segment
FROM sales_transactions
ORDER BY customer_id;

-- product
INSERT INTO products (
    product_id,
    product_name,
    product_category,
    product_subcategory
)
SELECT DISTINCT ON (product_id)
    product_id,
    product_name,
    product_category,
    product_subcategory
FROM sales_transactions
ORDER BY product_id;

-- stores
INSERT INTO stores (
    store_id,
    store_name,
    country,
    region,
    city
)
SELECT DISTINCT ON (store_id)
    store_id,
    store_name,
    country,
    region,
    city
FROM sales_transactions
ORDER BY store_id;

-- orders
INSERT INTO orders (
    order_id,
    order_date,
    order_time,
    sales_channel,
    payment_method,
    order_status,
    shipping_method,
    delivery_days,
    return_flag
)
SELECT DISTINCT ON (order_id)
    order_id,
    order_date,
    order_time,
    sales_channel,
    payment_method,
    order_status,
    shipping_method,
    delivery_days,
    return_flag
FROM sales_transactions
ORDER BY order_id;

-- sales
INSERT INTO sales (
    transaction_id,
    order_id,
    customer_id,
    product_id,
    store_id,
    quantity,
    unit_price,
    discount_percentage,
    sales_amount,
    cost_amount,
    profit
)
SELECT
    transaction_id,
    order_id,
    customer_id,
    product_id,
    store_id,
    quantity,
    unit_price,
    discount_percentage,
    sales_amount,
    cost_amount,
    profit
FROM sales_transactions;

/*====================================================================== END 3.1 */

/*====================================================================
                         4. DATA PREPARATION
======================================================================
The database is going to analized to uncover meaningful
patterns, trends and relationships in order to provide and business insights. 
we expect to understand customer behavior, sales performance,
product preferences, revenue trends, and customer retention.

4A. Create a segmentation of the customer by age.
4B. Create a segmentation of the product_category.
4C. Identify 10 customers that generate the highest revenue.
4D. Sales and Profit Comparison.
====================================================================*/

/*
4A. create a segmentation of the customers by age in 5 categories.
To analyze for example this demographic of customers against total sales
*/
WITH customer_age_groups AS (
    SELECT
        customer_id,
        CASE
            WHEN customer_age < 25 THEN 'Under 25'
            WHEN customer_age BETWEEN 25 AND 34 THEN '25-34'
            WHEN customer_age BETWEEN 35 AND 44 THEN '35-44'
            WHEN customer_age BETWEEN 45 AND 54 THEN '45-54'
            ELSE 'Over 55'
        END AS age_group
    FROM customers
)
SELECT * FROM customer_age_groups

/*
4B. Create a segmentation of the product_category.
To analyze for example product category preference by customers
*/
WITH product_category_groups AS (
    SELECT
        product_id,
        CASE
            WHEN product_category = 'Electronics' THEN 'Electronic'
            WHEN product_category = 'Furniture' THEN 'Furniture'
            WHEN product_category = 'Office Supplies' THEN 'Office Supplies'
            WHEN product_category = 'Appliances' THEN 'Appliances'
        END AS product_category_group
    FROM products
)
SELECT * FROM product_category_groups

/*
4C. Identify 10 customers that generate the highest revenue,
that will be considere the most valuable customers for the bussiness.
*/
WITH customer_sales AS (
    SELECT
        customer_id,
        SUM(sales_amount) AS total_sales
    FROM sales
    GROUP BY customer_id
	)
SELECT *
FROM customer_sales
ORDER BY total_sales DESC
LIMIT 10;

/*
4D. Sales and Profit Comparison.
combining different metric into single value,
CEO and/or manager always rely in this indicator.
*/

SELECT
	'Sales' AS METRIC,
	SUM(SALES_AMOUNT) AS VALUE
FROM
	SALES
UNION -- to make the result shows in long format
SELECT
	'Profit',
	SUM(PROFIT)
FROM
	SALES;

/*
Data preparation summary:

Several transformations were performed to convert the normalized
database into an data analysis structure. 

Customer age groups and product category segments were created 
using CASE expressions to provide information about demographic 
and product preference analyses. 

CTEs, summary aggregations and pivot tables were also used to 
reshape the data into friendly formats.

The primary assumption made during preparation was that customers
within the same age range shows similar purchasing behaviors,
making age group segmentation suitable for comparative analysis.

Product categories were also assumed to represent meaningful
business segments for evaluating sales performance.
======================================================================== END 4 */

/*====================================================================
                         5. DATA ANALYSIS
======================================================================
Based in the research questions set up at step 1 - Data Selection
Now, Data will be analyzed to explore customer behavior, sales performance, 
product preferences, and business trends.

A. Overview Transaction and Sales.
B. Which age group generates the most sales?
C. Product category preferences analyze per age groups?
D. Which product categories generate the highest sales and profit?
E. How do sales and profit change over time?
====================================================================*/

/*
--------------------------------------------------------------------
5A. Analytical Technique: Profiling Analysis 
--------------------------------------------------------------------
Profiling an overview of transaction volume, sales distribution
*/
SELECT
    -- Transaction volume --
    COUNT(*) AS total_records,
    COUNT(DISTINCT transaction_id) AS unique_transactions,
    -- Sales distribution --
    ROUND(SUM(sales_amount), 2) AS total_sales, --total sales
    ROUND(AVG(sales_amount), 2) AS average_sales, -- average sales
    ROUND(STDDEV(sales_amount), 2) AS sales_std_dev, --standard deviation
    MIN(sales_amount) AS minimum_sales, -- minimum sale amount
    MAX(sales_amount) AS maximum_sales, -- maximum sales amount
    ROUND(
        PERCENTILE_CONT(0.25)
        WITHIN GROUP (ORDER BY sales_amount)::NUMERIC, 2
    ) AS sales_q1,
    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY sales_amount)::NUMERIC, 2
    ) AS median_sales,
    ROUND(
        PERCENTILE_CONT(0.75)
        WITHIN GROUP (ORDER BY sales_amount)::NUMERIC, 2
    ) AS sales_q3

FROM sales;

/* -----------------------------
Interpretation of results 5A:
--------------------------------
From the table Figure 2: the database contains same number of records and unique transactions 
equal to 17,625, indicating no duplicate transaction. 
Other findings are: 
- Average Sales: $457.93
- Median Sales: $168.93
- Standard Deviation: $854.53
The standard deviation ($854.53) is almost twice as large as the average sales value ($457.93). 
this magnitude indicates: High variability between transaction, also there are unusual large 
purchase that originate why the standard deviation is much larger than the average.
Another metric that supports the previous statements are:
- Minimum Sales: $16.68
- Maximum Sales: $14,303.07
The range between minimum and maximum is very wide.
Also, the quartile is:
- 25% of transactions are below $78.35.
- 50% of transactions are below $168.93.
- 75% of transactions are below $473.14.
As we can see the upper quartile is closer to the average.

====================================== end  5A*/

/*
--------------------------------------------------------------------
5B. Analytical Technique: Profiling Analysis - Distribution focus
--------------------------------------------------------------------
Calculate total sales by customer age group based on section 4A.
The customer_age_groups is a CTE created in section 4A.
*/

WITH customer_age_groups AS (
    SELECT
        customer_id,
        CASE
            WHEN customer_age < 25 THEN 'Under 25'
            WHEN customer_age BETWEEN 25 AND 34 THEN '25-34'
            WHEN customer_age BETWEEN 35 AND 44 THEN '35-44'
            WHEN customer_age BETWEEN 45 AND 54 THEN '45-54'
            ELSE 'Over 55'
        END AS age_group
    FROM customers
)
SELECT
    age_group,
    SUM(s.sales_amount) AS total_sales
FROM customer_age_groups ag
JOIN sales s
    ON ag.customer_id = s.customer_id
GROUP BY age_group
ORDER BY 2 DESC;

/* -----------------------------
Interpretation of results 5B:
--------------------------------
+-----------+----------------+
| Age Group | Total Sales ($)|
+-----------+----------------+
| 35-44     | 2,907,909.26   |
| 25-34     | 2,075,796.53   |
| 45-54     | 1,721,829.56   |
| Under 25  |   748,405.16   |
| Over 55   |   617,137.05   |
+-----------+----------------+

From the Figure 3: based on the age group segmentation for customers:
- aged 35–44: generate the highest sales, approximately $2.9 millions in total sales.
- aged 25–34: this segment is the second highest sales with just little over $2 millions.
- aged 45–54: the contribution of this segment is approximately $1.7 million.
- Under 25 and Over 55: in contrast these two age segments produce more than $1 million. 
Overall, the segments between 25 to 54 years are the greater contributors to the business. 

====================================== end 5B */

/*
--------------------------------------------------------------------
5C. Analytical Technique: Profiling Analysis - Distribution and Frequency
--------------------------------------------------------------------
Product category preferences analize per age groups, by counting
the purchase across prodcut categories.

Pivot Table (Cross-Tabulation Analysis)
Each CASE expression evaluates whether a record belongs to a
specific product category. When the condition is true = 1,
then it will be counted.
GROUP BY age_group does these counts separately for each
age_group.
*/
WITH customer_age_groups AS (
    SELECT
        customer_id,
        CASE
            WHEN customer_age < 25 THEN 'Under 25'
            WHEN customer_age BETWEEN 25 AND 34 THEN '25-34'
            WHEN customer_age BETWEEN 35 AND 44 THEN '35-44'
            WHEN customer_age BETWEEN 45 AND 54 THEN '45-54'
            ELSE 'Over 55'
        END AS age_group
    FROM customers
)
SELECT
    age_group,
    COUNT(CASE WHEN p.product_category = 'Electronics' THEN 1 END) AS electronic,
    COUNT(CASE WHEN p.product_category = 'Furniture' THEN 1 END) AS furniture,
	COUNT(CASE WHEN p.product_category = 'Office Supplies' THEN 1 END) AS office_supplie,
	COUNT(CASE WHEN p.product_category = 'Appliances' THEN 1 END) AS aplliance

FROM customer_age_groups ag
JOIN sales s
    ON ag.customer_id = s.customer_id
JOIN products p
    ON s.product_id = p.product_id

GROUP BY age_group
ORDER BY age_group;

/* -----------------------------
Interpretation of results 5C:
--------------------------------
+-----------+------------+-----------+-----------------+------------+
| Age Group | Electronic | Furniture | Office Supplies | Appliances |
+-----------+------------+-----------+-----------------+------------+
| 25-34     |    2003    |    825    |      1083       |    508     |
| 35-44     |    2928    |   1137    |      1569       |    710     |
| 45-54     |    1738    |    678    |      1020       |    403     |
| Over 55   |     623    |    278    |       320       |    146     |
| Under 25  |     733    |    319    |       433       |    171     |
+-----------+------------+-----------+-----------------+------------+
In this analysis we are looking for purchases made by product category, as we find 
in the previous analysis Figure 3, the most active group age 35-44, 
that is replicated in Figure 4, as well.

Let’s displays the observation based in the group age:
aged 35–44: electronic(blue) is the dominant purchase category, reaching nearly 2,900 purchases. 
Following by Office supply(green) category slightly over 1,500 purchases.
So, across all age groups electronic is the most popular category, following by Office supplier, 
Furniture and Appliance in that order.

In contrast Appliance category shows the lowest purchases.
To summarize as we observed from Figure 3 and Figure 4. Keeping the pattern the middle 
age range are dominant making a purchase. In the group under 25 and over 55 show 
fewer purchases across all categories.

====================================== end 5C */

/*
--------------------------------------------------------------------
5D. Analytical Technique: Cohort Analysis
--------------------------------------------------------------------

Determine how many customers were acquired in each month.
- MIN(o.order_date) AS first_purchase_date. customers 
  that make the first purchase at certain period.
*/

WITH first_purchase AS (
    SELECT
        s.customer_id,
        MIN(o.order_date) AS first_purchase_date
    FROM sales s
    JOIN orders o
        ON s.order_id = o.order_id
    GROUP BY s.customer_id
     )

SELECT
    DATE_TRUNC('month', first_purchase_date) AS cohort_month,
    COUNT(*) AS cohort_size --count customers at each cohort
FROM first_purchase
GROUP BY cohort_month
ORDER BY cohort_month;

/* -----------------------------
Interpretation of results 5D:
--------------------------------
For Figure 5, we observe three stages in customer acquisition:
Year 2022: The largest cohorts were acquired during this period, especially 
			in the first semester, when cohort sizes ranged approximately 
			between 200 and 275 customers.
Year 2023: During this period, the business experienced a decline in cohort size, 
			reaching a maximum of approximately 200 customers. Customer acquisition 
			remained positive but was lower compared with 2022.
Years 2024–2025: During these two years, customer acquisition became more stable, 
				with cohort sizes ranging approximately between 30 and 60 customers.

====================================== end 5D */

/*
--------------------------------------------------------------------
5E. Analytical Technique: Time Series Analysis
--------------------------------------------------------------------
Calculate cumulative sales over time,
This allows overall sales performance to be tracked
chronologically.
- JOIN: combines sales amount with their corresponding order dates.
- SUM(SUM(s.sales_amount)):  Calculate cumulative_to_day (Running Total)
*/
SELECT
    o.order_date,
    SUM(s.sales_amount) AS daily_sales,
    SUM(SUM(s.sales_amount))
    	OVER (ORDER BY o.order_date) AS cumulative_to_day
FROM sales s
JOIN orders o
    ON s.order_id = o.order_id
GROUP BY o.order_date
ORDER BY o.order_date;

/* -----------------------------
Interpretation of results 5E:
--------------------------------
Daily Sales and Cumulative Sales Analysis
In this section, we present two plots to provide a better understanding of sales 
performance over time: Daily Sales and Cumulative Sales. Let us begin with Daily Sales.

- Daily Sales Figure 6: 
It shows substantial fluctuations in daily sales throughout the four-year period, 
from 2022 to 2025.
As observed in the Figure 6, several sales spikes occur throughout the analysis period. 
These increases may be related with promotional discounts, seasonal purchasing patterns. 
We can also observe that most daily sales values range approximately between $2,000 and $10,000.

- Cumulative Sales Figure 7: 
Figure 7 illustrates a consistently upward trajectory in cumulative sales throughout 
the entire period. By the end of 2025, total cumulative sales exceed approximately $8 million.
This upward trend provides a useful overview of the business's overall sales performance. 
Furthermore, analyzing cumulative sales over time can help identify long-term growth 
patterns and support future sales forecasting and business planning decisions.

====================================== end 5E */

/*====================================================================== END 5 */

/*====================================================================
                          6. INSIGHTS & CONCLUSION
======================================================================
** Summary of key findings:

The analysis of the sales dataset revealed several important patterns related to 
customer behavior, product preferences, and business performance.

Profiling analysis showed that the dataset is clean, complete, and suitable
for analysis, containing 17,625 unique transactions and over $8 million in total sales.

Customer segmentation analysis revealed that customers aged 35-44 generate
the highest sales revenue, followed by customers aged 25-34 and 45-54. 
These customer groups represent the core segments of the business and should
be considered primary targets for marketing and customer retention plan.

The product preference analysis demonstrated that Electronics is the most 
purchased product category across all age groups, while Office Supplies 
consistently ranked second. Appliances generated the lowest purchase 
frequencies across all demographic segments.

Although overall purchase volumes vary considerably between customer segments. 
Time series analysis revealed substantial in sales performance, with daily 
revenue typically ranging between $2,000 and $10,000.

Total cumulative sales exceeded approximately $8 million by the end 2025  
period, Cohort analysis showed that customer acquisition was strongest
During 2022, with larger monthly cohorts entering the business. 
Although cohort sizes gradually decreased in following  years, 
overall sales continued to grow, suggesting  that existing customers 
continue contributing to the revenue of the business.

Overall, the analysis answers the original  questions set in the dataset 
selection stage, by identifying the customer segments and product 
categories that contribute most significantly to revenue.

======================================================================== END 6 */