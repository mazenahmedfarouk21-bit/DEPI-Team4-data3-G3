# 🛒 Superstore End-to-End Data Analytics & Forecasting Project

## 📋 Overview

This repository contains an end-to-end data engineering, business intelligence, and machine learning project for a comprehensive US & Canada retail superstore dataset (covering **Consumer**, **Corporate**, and **Home Office** segments).

The goal of this project is to clean, model, automate, and analyze **10,194 raw order records** (spanning 2023–2026) to uncover actionable business insights regarding profitability, regional performance, discount impact, shipping efficiency, and future monthly sales forecasting.

All data workflows, database architectures, analytical queries, machine learning models, and executive dashboards have been structured across **6 distinct phases**.

---

## 👥 Project Team

* **[Mohanad Wahied Abd Elsalam]**

  GitHub (https://github.com/hondadodo)
  LinkedIn (https://www.linkedin.com/in/mohanad-wahied/)

* **[Salma Dawoud]**
  
  GitHub (https://github.com/hsalmadawoud)
  LinkedIn (https://www.linkedin.com/in/salma-dawoud)

* **[Mazen Ahmed]** - Customer Behavior & Segmentation

  GitHub (https://github.com/mazenahmedfarouk21-bit)
  LinkedIn (https://www.linkedin.com/in/mazen-ahmed-087b65182/?isSelfProfile=true)

* **[Huda Talaat Ebeid]** - Room, Meal & Revenue Operations

  GitHub (https://github.com/Huda-Talaat)
  LinkedIn (https://www.linkedin.com/in/huda-talaat-923922249)
  
* **[Ghada Ibrahim Zaki Ibrahim]** - Power BI & Dashboard Analysis
  
  GitHub (https://github.com/ghadaibrahimzaki)
  LinkedIn (https://www.linkedin.com/in/ghada-ibrahim-6b325b332/?isSelfProfile=true)

---

## 🛠️ Project Phases & Data Workflow

```text
+---------------------------------------------------------------------------------------------------+
|                                       PROJECT ARCHITECTURE                                        |
+----------------+----------------+----------------+----------------+---------------+---------------+
|    PHASE 1     |    PHASE 2     |    PHASE 3     |    PHASE 4     |    PHASE 5    |    PHASE 6    |
| Data Cleaning  | Data Modeling  | Automated ETL  |  SQL Business  |     Sales     | Power BI DAX  |
| & Prep (Python)| (Star Schema)  |   Pipeline     |    Analysis    |  Forecasting  | & Dashboards  |
+----------------+----------------+----------------+----------------+---------------+---------------+
```

### Phase 1: Data Cleaning & Feature Engineering (Python)

* **Dataset Scale:** Processed **10,194 rows & 21 columns** into a clean analytical dataset of **10,194 valid rows & 25 columns** (`Superstore_cleaned.csv`).
* **Data Validation & Integrity Checks:**
  * Verified zero missing/null values and zero duplicate records across all order transactions.
  * Validated numerical boundaries ensuring non-negative `Sales` and valid `Quantity` and `Discount` ranges.
  * Standardized `Profit` values to 2 decimal places (`round(2)`).
* **Date Standardization:**
  * Converted raw Excel serial date integers (`Order_Date` and `Ship_Date`) into standard `datetime64` formats (`YYYY-MM-DD`).
* **Feature Engineering:**
  * `Shipping_Duration` : Calculated as `Ship_Date - Order_Date` (in days) to measure logistics speed.
  * `Order_Year` : Extracted year component (`2023`–`2026`) for annual trend tracking.
  * `Order_Month` : Extracted month component (`1`–`12`) for seasonality analysis.
  * `Order_DayOfWeek` : Extracted day name (`Monday`–`Sunday`) to evaluate daily order volume patterns.

---

### Phase 2: Data Modeling (SQL Server Star Schema)

Designed and implemented a normalized **Star Schema** data warehouse inside Microsoft SQL Server (`superstore` database) optimized for analytical queries and BI reporting:

* `fact_sales` : Central fact table storing transactional metrics (`Sales`, `Quantity`, `Discount`, `Profit`, `Shipping_Duration`), `Order_Date`, `Ship_Date`, `Ship_Mode`, and foreign keys linking to all dimension tables.
* `dim_customer` : Customer dimension storing `Customer_ID`, `Customer_Name`, and `Segment` (`Consumer`, `Corporate`, `Home Office`).
* `dim_product` : Product catalog dimension storing `Product_ID`, `Category`, `Sub_Category`, and `Product_Name`.
* `dim_location` : Geographic hierarchy dimension storing `Country`, `Region`, `State`, `City`, and `Postal_Code`.
* `dim_date` : Calendar lookup table enabling time-intelligence filtering across years, quarters, months, and weekdays.

---

### Phase 3: Automated ETL Pipeline (Python & SQL)

Built an automated Extract, Transform, and Load (ETL) pipeline bridging Python (`Pandas`, `pyodbc`/`SQLAlchemy`) and SQL Server:

* **Automated Extraction & Transformation:** Reads raw/cleaned CSV files, applies data type enforcement, and generates engineered date/shipping columns automatically.
* **Dimension Synchronization:** Performs automated lookups and upserts into `dim_customer`, `dim_product`, `dim_location`, and `dim_date` to ensure referential integrity without duplicate dimension keys.
* **Fact Table Ingestion:** Maps surrogate/business keys and loads clean transactional records into `fact_sales` seamlessly.

---

### Phase 4: SQL Business Analysis

Modular analytical queries executed against the SQL Server Star Schema to uncover core business insights:

* **Executive KPIs & Profitability:** Evaluates total revenue, net profit, overall profit margin (%), total orders, and total units sold across years.
* **Category & Sub-Category Performance:** Ranks product categories (`Technology`, `Furniture`, `Office Supplies`) and identifies top revenue generators vs. loss-making sub-categories (e.g., `Tables`, `Bookcases`).
* **Discount Impact Analysis:** Analyzes how tiered discount rates affect profit margins and identifies the exact discount threshold where transactions turn unprofitable.
* **Regional & Customer Segmentation:** Compares sales volume and profitability across regions (`West`, `East`, `Central`, `South`) and customer segments.
* **Shipping & Logistics Efficiency:** Tracks order volume and average `Shipping_Duration` across shipping tiers (`Standard Class`, `Second Class`, `First Class`, `Same Day`).

---

### Phase 5: Sales Forecasting (Python)

Time-series aggregation and machine learning forecasting pipeline built using `Pandas`, `NumPy`, and `Scikit-Learn`:

* **Time-Series Resampling:** Aggregated historical order data into **48 monthly periods** (`2023-01` to `2026-12`) to capture long-term revenue trajectory and Q4 seasonal spikes.
* **Feature Preparation & Splitting:** Engineered sequential time-index and seasonal features, splitting historical periods into chronological training and testing sets.
* **Predictive Modeling (`LinearRegression`):** Trained regression models to project future monthly revenue trends.
* **Model Evaluation:** Evaluated forecasting accuracy using **MAE** (Mean Absolute Error), **RMSE** (Root Mean Squared Error), and **$R^2$** score, visualizing actual vs. predicted sales trajectories.

---

### Phase 6: Power BI DAX & Interactive Dashboards

Connected Power BI directly to the SQL Server Star Schema to deliver an interactive, multi-page executive dashboard:

* **Custom DAX Measures:** Created dynamic KPIs for `Total Sales`, `Total Profit`, `Profit Margin %`, `YoY Sales Growth %`, `Average Shipping Days`, `Moving Average Sales`, and `Forecast vs. Actual Variance`.
* **Executive Overview Page:** High-level KPI cards, monthly sales & profit trend lines, and regional map visualizations.
* **Product & Discount Deep-Dive:** Category/sub-category drill-down matrices and scatter plots illustrating discount vs. profitability correlations.
* **Customer & Logistics Insights:** Segment breakdown charts, top customer leaderboards, and shipping mode performance slicers.

---

## 📁 File Structure

* `01_Data_Cleaning_Python/` : Jupyter notebooks and scripts used for data inspection, cleaning, and exporting `Superstore_cleaned.csv`.
* `02_Data_Modeling_SQL/` : SQL DDL scripts for creating the Star Schema tables and the SQL Server database backup (`superstore.bak`).
* `03_Automated_Pipeline/` : Python-to-SQL automated ETL pipeline scripts for data ingestion and warehouse updates.
* `04_SQL_Analysis/` : Consolidated SQL scripts containing business intelligence queries and analytical views.
* `05_Forecasting_Python/` : Jupyter notebook for monthly sales aggregation, trend visualization, and Scikit-Learn forecasting.
* `06_PowerBI_Dashboard/` : Power BI report file (`Superstore_Dashboard.pbix`) linked to the SQL Server warehouse.
* `README.md` : Complete project documentation and workflow architecture.

---

## 🚀 How to Run the Project

1. **Clone the Repository:**
   ```bash
   git clone https://github.com/<your-username>/<repo-name>.git
   ```

2. **Install Python Dependencies:**
   ```bash
   pip install pandas numpy matplotlib seaborn scikit-learn pyodbc sqlalchemy
   ```

3. **Initialize the SQL Server Database:**
   * Open **SQL Server Management Studio (SSMS)**.
   * Either restore the provided `superstore.bak` backup file or create the database manually and run the Star Schema scripts:
     ```sql
     CREATE DATABASE superstore;
     USE superstore;
     ```

4. **Execute Pipeline & Forecasting Scripts:**
   * Run the cleaning and automated ETL scripts to populate the SQL Server tables, then run the forecasting notebook to generate sales projections.

5. **Launch Power BI Dashboard:**
   * Open `Superstore_Dashboard.pbix` in **Power BI Desktop**, update the SQL Server connection string to your local server instance, and click **Refresh**.
