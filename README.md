# Amazon E-Commerce Sales ETL Pipeline & Analytics

## Dataset Overview

<img width="1898" height="943" alt="Screenshot 2026-12-28 222605" src="https://github.com/user-attachments/assets/26191aba-facf-485a-b6b6-da598066d1b7" />

This project uses an Amazon e-commerce transaction dataset containing order-level sales records from March 2022 to June 2022. The dataset includes customer orders, product categories, fulfilment information, shipping status, and transaction values.

Dataset size:
Rows: 128,975
Columns: 24
Period: Mar 2022 - Jun 2022

## Project Objectives
The objective of this project is to build a data pipeline that transforms raw e-commerce transaction data into a structured database for analytics and reporting.

The project aims to:
- Improve raw data quality
- Create a reliable analytical dataset
- Enable sales and operational reporting
- Identify data quality issues

## Tech Stack + Architecture Diagram




## Pipeline Phases
### Pipeline Stages

#### 1) Data Ingestion 
Dataset contains 128,975 rows and 24 columns in CSV format. The dataset was ingested into a Jupyter Notebook using Pandas. Initial data inspection was performed to understand the dataset structure and identify potential data quality issues.

Source:
Amazon E-commerce Sales Dataset

Period:
March 2022 - June 2022

#### 2) Data Cleaning
Initial data inspection identified several data quality issues:

Missing values were found in:
- Courier Status
- Currency
- Amount
- Ship City
- Ship State
- Ship Postal Code
- Ship Country
- Promotion IDs
- Fulfilled By
- Unnamed:22

Duplicate records:
- 8,597 duplicate records were identified based on Order ID.


#### 3) Data Transformation
Data transformation was performed to prepare the cleaned dataset for database loading and analysis.

Activities:
- Converted data types for date and numerical columns

```python
#change data types
df['date'] = pd.to_datetime(df['date'])
```
 ```python
#change data types for ship_postal_code to string
df["ship_postal_code"] = (
    df["ship_postal_code"]
    .astype("Int64")      
    .astype("string")
)
```
- Standardized categorical text fields
```python
# standardize the ship_state column by converting to title case and stripping whitespace
df["ship_state"] = df["ship_state"].str.title()

df["ship_state"] = df["ship_state"].str.strip()

df["ship_state"].nunique()
```
```python
# standardize the ship_city column by converting to title case and stripping whitespace
df["ship_city"] = df["ship_city"].str.title()

df["ship_city"] = df["ship_city"].str.strip()

df["ship_city"].nunique()
```
- Standardized column names
```python
#standardize column names
df.columns = df.columns.str.strip().str.lower().str.replace(' ', '_').str.replace('-', '_')
df.head()
```
- Removed unnecessary columns
```python
#remove unnecessary columns
df=df.drop(columns=["unnamed:_22", "index"])
```
- Filled missing values
```Python
# fill missing values in promotion_ids column with "No Promotion"
df["promotion_ids"] = df["promotion_ids"].fillna("No Promotion")
```
```Python
#fill missing values in fulfilled_by column with "Merchant"
df["fulfilled_by"] = df["fulfilled_by"].fillna("Merchant")
```
```Python
#fill missing values in currency column with "INR"
df["currency"] = df["currency"].fillna("INR")
```
```Python
#fill missing values in ship_state and ship_city columns with "Unknown"
df["ship_state"] = df["ship_state"].fillna("Unknown")
df["ship_city"] = df["ship_city"].fillna("Unknown")
```
```Python
#fill missing values in courier_status column with "No Courier Status"
df["courier_status"] = df["courier_status"].fillna("No Courier Status")
```
- Created data quality flags for missing and zero amount values
```Python
# Categorize the 'amount' column
df["amount_status"] = "Available"

df.loc[df["amount"].isna(), "amount_status"] = "Missing"
df.loc[df["amount"] == 0, "amount_status"] = "Zero Amount"
```
Data Transformation Example

Before:
Screenshot raw dataframe
<img width="1800" height="432" alt="Screenshot 2026-12-28 234928" src="https://github.com/user-attachments/assets/553b555a-b77f-41f6-a503-444332c2e24f" />

After:
Screenshot cleaned dataframe
<img width="1791" height="427" alt="Screenshot 2026-12-28 235146" src="https://github.com/user-attachments/assets/ea8a907b-f7d4-4b0b-ab31-e78f5b15f0f2" />



#### 4) Data Loading

The cleaned dataset was loaded into PostgreSQL using Python and SQLAlchemy. The loaded table was then verified through pgAdmin.

Database:
- PostgreSQL

Table:
- 

Python loading process
```Python
df.to_sql(
    "amazon_sales",
    engine,
    if_exists="replace",
    index=False
)
```
pgAdmin verification
<img width="347" height="639" alt="image" src="https://github.com/user-attachments/assets/8d3a9a60-e833-4988-bfe2-d4103dd64e1e" />

#### 5) Data Analysis (SQL)

SQL analysis was performed using PostgreSQL to validate the transformed dataset and generate analytical insights. SQL queries were created to calculate key business metrics, analyze sales performance, and prepare structured data for visualization.

The analysis included:

- Dataset validation through total record count and data structure inspection
- Order status and fulfilment distribution analysis
- Calculation of total sales and average order value
- Monthly sales trend analysis to identify revenue patterns over time
- Revenue and order analysis by product category
- Comparison of sales performance between Amazon and Merchant fulfilment
- Cancellation rate analysis across product categories
- Category ranking using SQL window functions
```sql
-- Check total rows
SELECT COUNT(*) AS total_orders
FROM amazon_sales;
```
```sql
--order status distribution
SELECT 
    status,
    COUNT(*) AS total_orders
FROM amazon_sales
GROUP BY status
ORDER BY total_orders DESC;
```
```sql
--monthly sales trend
SELECT 
    DATE_TRUNC('month', date)::DATE AS sales_month,
    SUM(amount) AS total_sales
FROM amazon_sales 
WHERE amount IS NOT NULL
GROUP BY DATE_TRUNC('month', date)::DATE
ORDER BY sales_month;
```
```sql
-- cancellation rate by category
SELECT 
    category,
    SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    COUNT(*) AS total_orders,
    ROUND(
        (SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END)::DECIMAL / COUNT(*)) * 100,2
     ) AS cancellation_rate
FROM amazon_sales
GROUP BY category
ORDER BY cancellation_rate DESC;
```

Data quality checks were also performed to ensure data reliability, including:

- Missing amount validation
```sql
SELECT 
    COUNT(*) AS missing_amount_count
FROM amazon_sales
WHERE amount IS NULL;
```
- Invalid quantity checks
```sql
-- Check invalid quantity
SELECT *
FROM amazon_sales
WHERE qty <= 0;
```

A SQL view was created for monthly sales aggregation to support dashboard development and improve query reusability.
```sql
--create view for monthly sales trend
CREATE VIEW monthly_sales AS
SELECT 
    DATE_TRUNC('month', date)::DATE AS sales_month,
    SUM(amount) AS total_sales
FROM amazon_sales
WHERE amount IS NOT NULL
GROUP BY DATE_TRUNC('month', date)::DATE;

SELECT *
FROM monthly_sales;
```
   
#### 6) Data Visualization

A Power BI dashboard was developed to visualize key business metrics and provide a clear overview of sales performance. The dashboard was built using the analytical results generated from PostgreSQL queries.

The visualization includes:

- Key performance indicators (KPIs) such as total orders, total revenue, average order value, cancelled orders, and cancellation rate
- Monthly sales trend analysis
- Fulfilment performance comparison between Amazon and Merchant
- Sales distribution by product category
- Order status distribution analysis

The dashboard enables users to monitor sales performance, identify trends, and understand operational patterns from the processed dataset.
