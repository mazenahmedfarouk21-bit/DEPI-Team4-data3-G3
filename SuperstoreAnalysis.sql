USE superstore;

-- 1- المبيعات والربح في كل سنة ونسبة النمو عن السنة اللي قبلها

CREATE OR ALTER VIEW Total_Sales_Growth_ByYear AS
SELECT d.Order_Year,
       SUM(f.sales)  AS total_sales,
       SUM(f.Profit) AS total_profit,
       ROUND((SUM(f.sales) - LAG(SUM(f.sales)) OVER (ORDER BY d.Order_Year)) * 100.0
             / LAG(SUM(f.sales)) OVER (ORDER BY d.Order_Year), 1) AS growth_pct
FROM star.fact_sales f
JOIN star.dim_date d ON f.Order_Date = d.date
GROUP BY d.Order_Year
ORDER BY d.Order_Year;

-- 2- المبيعات الشهرية

CREATE OR ALTER VIEW Monthly_Sales AS
SELECT d.Order_Year,
       d.order_month_no,
       d.Order_Month,
       SUM(f.sales) AS monthly_sales
FROM star.fact_sales f
JOIN star.dim_date d ON f.Order_Date = d.date
GROUP BY d.Order_Year, d.order_month_no, d.Order_Month
ORDER BY d.Order_Year, d.order_month_no;

-- 3- االمبيعات حسب ايام الاسبوع

CREATE OR ALTER VIEW Sales_By_DayOfWeek AS
SELECT d.Order_DayOfWeek,
       COUNT(DISTINCT f.Order_ID) AS num_orders,
       SUM(f.sales)               AS total_sales
FROM star.fact_sales f
JOIN star.dim_date d ON f.Order_Date = d.date
GROUP BY d.Order_DayOfWeek
ORDER BY num_orders DESC;

-- 4- اعلى 10 منتجات مبيعا

CREATE OR ALTER VIEW Top10_Products_Sold AS
SELECT TOP 10 p.Product_Name,
       SUM(f.sales)    AS total_sales,
       SUM(f.Profit)   AS total_profit,
       SUM(f.Quantity) AS units_sold
FROM star.fact_sales f
JOIN star.dim_prod p ON f.product_key = p.product_key
GROUP BY p.product_key, p.Product_Name
ORDER BY total_sales DESC;


-- 5- مبيعات وربح وهامش ربح كل Category و Sub_Category

CREATE OR ALTER VIEW Sales_By_Category_Sub AS
SELECT p.Category,
       p.Sub_Category,
       SUM(f.sales)  AS total_sales,
       SUM(f.Profit) AS total_profit,
       ROUND(SUM(f.Profit) * 100.0 / SUM(f.sales), 1) AS profit_margin_pct
FROM star.fact_sales f
JOIN star.dim_prod p ON f.product_key = p.product_key
GROUP BY p.Category, p.Sub_Category
ORDER BY total_profit DESC;

-- 6- اعلى 10 عملاء من حيث الانفاق

CREATE OR ALTER VIEW Top10_Customers AS
SELECT TOP 10 c.Customer_Name,
       c.Segment,
       COUNT(DISTINCT f.Order_ID) AS num_orders,
       SUM(f.sales)               AS total_spent
FROM star.fact_sales f
JOIN star.dim_cust c ON f.customer_key = c.customer_key
GROUP BY c.customer_key, c.Customer_Name, c.Segment
ORDER BY total_spent DESC;

-- 7- المبيعات والربح حسب الـ Segment

CREATE OR ALTER VIEW Total_Sales_By_Segment AS
SELECT c.Segment,
       COUNT(DISTINCT c.customer_key) AS num_customers,
       SUM(f.sales)                   AS total_sales,
       SUM(f.Profit)                  AS total_profit
FROM star.fact_sales f
JOIN star.dim_cust c ON f.customer_key = c.customer_key
GROUP BY c.Segment
ORDER BY total_sales DESC;

-- 8- المبيعات والربح حسب الـ Region

CREATE OR ALTER VIEW Total_Sales_By_Region AS
SELECT l.Region,
       SUM(f.sales)  AS total_sales,
       SUM(f.Profit) AS total_profit
FROM star.fact_sales f
JOIN star.dim_loc l ON f.Location_Key = l.Location_Key
GROUP BY l.Region
ORDER BY total_sales DESC;

-- 9- اعلى 10 مدن مبيعا

CREATE OR ALTER VIEW Top10_Cities_Sales AS
SELECT TOP 10 l.City,
       l.State,
       SUM(f.sales)  AS total_sales,
       SUM(f.Profit) AS total_profit
FROM star.fact_sales f
JOIN star.dim_loc l ON f.Location_Key = l.Location_Key
GROUP BY l.City, l.State
ORDER BY total_sales DESC;

-- 10- متوسط مدة الشحن لكل Ship_Mode
CREATE OR ALTER VIEW Avg_Ship_Mode AS
SELECT Ship_Mode,
       COUNT(*) AS num_rows,
       AVG(Shipping_Duration * 1.0) AS avg_shipping_days,
       MAX(Shipping_Duration)       AS max_days
FROM star.fact_sales
GROUP BY Ship_Mode
ORDER BY avg_shipping_days;


--11- هل الخصم بيقلل الربح؟

CREATE OR ALTER VIEW Discount_Level AS
SELECT CASE WHEN Discount = 0    THEN 'no discount'
            WHEN Discount <= 0.2 THEN 'low discount'
            ELSE                      'high discount'
       END         AS discount_level,
       COUNT(*)    AS order_lines,
       SUM(sales)  AS total_sales,
       SUM(Profit) AS total_profit,
       ROUND(SUM(Profit) * 100.0 / SUM(sales), 1) AS profit_margin_pct
FROM star.fact_sales
GROUP BY CASE WHEN Discount = 0    THEN 'no discount'
              WHEN Discount <= 0.2 THEN 'low discount'
              ELSE                      'high discount'
         END
ORDER BY profit_margin_pct DESC;

--12- أنهي منتجات بتخسرنا فلوس؟
CREATE OR ALTER VIEW Top10_Least_Profit_Products AS
SELECT TOP 10 p.Product_Name,
       SUM(f.Profit) AS total_profit
FROM star.fact_sales f
JOIN star.dim_prod p ON f.product_key = p.product_key
GROUP BY p.Product_Name
ORDER BY total_profit ASC;