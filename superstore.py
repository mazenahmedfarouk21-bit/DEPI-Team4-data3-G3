# Superstore Dataset — Final Project
# This notebook covers the full pipeline for a Super-store dataset in the US containing approximately 10,000 order records. The work is organised as follows:

# Importing Libraries
# Loading Data
# Data Inspection
# Data Cleaning
# Feature Engineering
# Cleaned Dataset

import pandas as pd
from urllib.parse import quote_plus
from sqlalchemy import create_engine, text
import numpy as np

pd.set_option("display.float_format", "{:.2f}".format)

SERVER = "MAZEN-AHMED\\MSSQLSERVER22"
DATABASE = "superstore"
USERNAME = "superstoreVS"
PASSWORD = "789bg7@8852"

engine = create_engine(
    f"mssql+pyodbc://{USERNAME}:{quote_plus(PASSWORD)}@{SERVER}/{DATABASE}"
    "?driver=ODBC+Driver+18+for+SQL+Server"
    "&TrustServerCertificate=yes",
    fast_executemany=True
)

# read the file
df_raw= pd.read_excel(r"F:\mazen\DEPI\Final Project\AutoProject\new data\Superstore_raw_3cols_c.xlsx")  

# Data Cleaning
# 1 - Handling Missing Values
#df_raw[df_raw['Postal_Code'].isnull()]

#the postal code of the state Vermont is missing, so we searched the postal code and insert it
#df_raw.fillna({'Postal_Code': '05401'}, inplace=True)

# 2 - Data Types
# Postal Code
#df_raw['Postal_Code'] = df_raw['Postal_Code'].astype(object)

#profit column is rounded to 2 decimal places
df_raw['Profit'] = df_raw['Profit'].round(2)

# 3 - Date Columns
df_raw["Order_Date"] = pd.to_datetime(df_raw["Order_Date"],unit='D', origin='1899-12-30')
df_raw["Ship_Date"]  = pd.to_datetime(df_raw["Ship_Date"],unit='D', origin='1899-12-30')

# Feature Engineering
#Total Sales
#df_raw['Total_Sales'] = df_raw['Price'] * df_raw['Quantity'] * (1-df_raw['Discount'])
#df_raw['Total_Sales'].head()


# Shipping Duration
# for c in ["Order_Date", "Ship_Date"]:
#     df_raw[c] = pd.to_datetime(
#         pd.to_numeric(df_raw[c], errors="coerce", downcast="integer"),
#         unit="D",
#         origin="1899-12-30"
#     )

df_raw["Shipping_Duration"] = (df_raw["Ship_Date"] - df_raw["Order_Date"]).dt.days


# print(df_raw[["Order_Date", "Ship_Date", "Shipping_Duration"]].head())


# Order Year
df_raw['Order_Year'] = df_raw['Order_Date'].dt.year

# Order Month
df_raw['Order_Month'] = df_raw['Order_Date'].dt.month_name()

# Day of the week
df_raw['Order_DayOfWeek'] = df_raw['Order_Date'].dt.day_name()

# ---------- Load only NEW rows into the existing table ----------
ID_COL = "Row_ID"   # change this if your column name is different

# 1) Remove duplicates inside the Excel file itself
df_raw = df_raw.drop_duplicates(subset=ID_COL)

# 2) Fetch the IDs that already exist in SQL (one query)
with engine.connect() as conn:
    existing_ids = set(
        pd.read_sql(text(f"SELECT {ID_COL} FROM dbo.TempData"), conn)[ID_COL]
    )

# 3) Keep only the new rows
new_rows = df_raw[~df_raw[ID_COL].isin(existing_ids)]

if new_rows.empty:
    print("No new data to insert, all rows already exist.")
else:
    new_rows.to_sql("TempData", engine, schema="dbo",
                    if_exists="append", index=False, chunksize=1000)
    print(f"Inserted {len(new_rows)} new rows ({len(df_raw) - len(new_rows)} duplicate rows skipped).")

# check the result
with engine.connect() as conn:
    print(conn.execute(text("SELECT COUNT(*) FROM dbo.TempData")).fetchone())


# # load into the existing table
# df_raw.to_sql("TempData", engine, schema="dbo", if_exists="append", index=False, chunksize=1000)

# # check the result
# with engine.connect() as conn:
#     print(conn.execute(text("SELECT COUNT(*) FROM dbo.TempData")).fetchone())

# print("Data loaded successfully into the database.")

# ---------- Load only NEW rows into the existing table ----------
ID_COL = "Row_ID"

# 1) Remove duplicates inside the Excel file itself
df_raw = df_raw.drop_duplicates(subset=ID_COL)

# 2) Fetch the IDs that already exist in SQL (one query)
with engine.connect() as conn:
    existing_ids = set(
        pd.read_sql(text(f"SELECT {ID_COL} FROM dbo.TempData"), conn)[ID_COL]
    )

# 3) Keep only the new rows
new_rows = df_raw[~df_raw[ID_COL].isin(existing_ids)]

if new_rows.empty:
    print("No new data to insert, all rows already exist.")
else:
    new_rows.to_sql("TempData", engine, schema="dbo",
                    if_exists="append", index=False, chunksize=1000)
    print(f"Inserted {len(new_rows)} new rows ({len(df_raw) - len(new_rows)} duplicate rows skipped).")

# check the result
with engine.connect() as conn:
    print(conn.execute(text("SELECT COUNT(*) FROM dbo.TempData")).fetchone())

# ---------- Run the ETL stored procedure ----------
try:
    with engine.begin() as conn:   # begin() بتعمل commit تلقائي
        conn.execute(text("EXEC dbo.master_etl_proc"))
    print("Stored procedure master_etl_proc executed successfully.")
except Exception as e:
    print(f"Error while running master_etl_proc: {e}")
    raise