<img width="1282" height="720" alt="amazon_dashboard" src="https://github.com/user-attachments/assets/4598013e-d472-49d7-85b8-155c3cbc3145" />
<img width="1282" height="720" alt="amazon_dashboard" src="https://github.com/user-attachments/assets/cd4e044f-ff11-4aa8-8743-808d9ed5555e" />
# Amazon E-Commerce Sales ETL Pipeline & Analytics

A Python ETL pipeline that cleans 128,975 rows of Amazon India sales data and loads them into PostgreSQL with a single command, followed by SQL analysis and a Power BI dashboard.

## Tech Stack
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-150458?style=for-the-badge&logo=pandas&logoColor=white)
![SQLAlchemy](https://img.shields.io/badge/SQLAlchemy-D71F00?style=for-the-badge&logo=sqlalchemy&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-F37626?style=for-the-badge&logo=jupyter&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)

## Architecture
<img width="936" height="361" alt="amazon_sales_etl_pipeline drawio" src="https://github.com/user-attachments/assets/23068255-52a6-4a3a-932b-17594367f6e6" />

## Dataset
- **Source:** Amazon E-commerce Sales Dataset ([DATASET LINK HERE](https://www.kaggle.com/datasets/thedevastator/unlock-profits-with-e-commerce-sales-data))
- **Period:** March 2022 - June 2022
- **Size:** 128,975 rows, 24 columns, 120,378 unique orders
- One order can have several rows (one row per item).

<img width="1898" height="943" alt="Screenshot 2026-12-28 222605" src="https://github.com/user-attachments/assets/26191aba-facf-485a-b6b6-da598066d1b7" />

## Pipeline

| Step | File | What it does |
|---|---|---|
| Extract | `etl/extract.py` | Reads the raw CSV with pandas |
| Transform | `etl/transform.py` | Cleans the data |
| Load | `etl/load.py` | Loads the data into the `amazon_sales` table |

### Data cleaning
- Standardised column names and removed unused columns (`index`, `Unnamed: 22`)
- Converted `date` to a date type and postal codes to text
- Trimmed and title-cased city and state names
- Standardised inconsistent state names
- Filled missing text values (for example `Unknown`, `No Promotion`)
- Left missing amounts empty and flagged them in a new `amount_status` column

**Before**

<img width="1800" height="432" alt="Screenshot 2026-12-28 234928" src="https://github.com/user-attachments/assets/553b555a-b77f-41f6-a503-444332c2e24f" />

**After**

<img width="1791" height="427" alt="Screenshot 2026-12-28 235146" src="https://github.com/user-attachments/assets/ea8a907b-f7d4-4b0b-ab31-e78f5b15f0f2" />

### Safe to rerun
The load step empties the table and reloads it inside one transaction. Running the pipeline again does not duplicate rows, and views built on the table keep working.

## SQL Analysis
All queries are in [`sql/amazon_sales_analysis.sql`](sql/amazon_sales_analysis.sql). They cover order status, monthly trend, category ranking (window function), Amazon vs Merchant, cancellation rate, data quality checks and a `monthly_sales` view.

## Key Findings

| Metric | Value |
|---|---|
| Gross sales | ₹78.59M |
| Cancelled sales | ₹6.92M |
| Net sales | ₹71.67M |
| Cancellation rate | 14.28% of orders |

- `Set` is the top category by gross sales (₹39.20M), followed by `kurta` (₹21.30M) and `Western Dress` (₹11.22M).
- Some cancelled rows have no amount, so cancelled and gross sales may be understated.

## Dashboard
A Power BI dashboard shows sales, order and cancellation metrics.

<img width="1282" height="720" alt="amazon_dashboard" src="https://github.com/user-attachments/assets/5d652b93-ee9b-4848-aa5c-45d8e5938963" />


## How to Run
1. Clone the repository and install the libraries:
   ```
   python -m pip install -r requirements.txt
   ```
2. Create a PostgreSQL database named `amazon_sales_db`.
3. Copy `.env.example` to `.env` and set your password.
4. Save the dataset as `data/raw/Amazon Sale Report.csv`.
5. Run the pipeline:
   ```
   python run_pipeline.py
   ```

## Future Improvements
- Split the data into separate tables (orders, items, locations)
- Load only new data instead of reloading everything
- Schedule the pipeline to run automatically
