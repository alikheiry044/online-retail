# online-retail
🛒 Online Retail — SQL Analysis Portfolio
A complete SQL analysis of the UCI Online Retail Dataset using SQL Server (T-SQL).
The dataset contains 541,909 transactions from a UK-based online retailer between December 2010 and December 2011.

📁 Dataset Overview
ColumnDescriptionInvoiceNoInvoice number (starts with 'C' = cancelled)StockCodeProduct codeDescriptionProduct nameQuantityNumber of items per transactionInvoiceDateDate and time of transactionUnitPricePrice per unit (GBP £)CustomerIDUnique customer identifierCountryCountry of the customer
Source: UCI Machine Learning Repository

📊 Analysis Sections
Section 1 — Basic Exploration

Total number of transactions
Date range of the dataset
Count of unique customers, products, and countries
Identifying cancelled orders
Detecting missing CustomerID values (~25% of rows)

Section 2 — Revenue Analysis

Total clean revenue
Monthly revenue trend
Top 10 countries by revenue
Average Order Value (AOV) by country

Section 3 — Product Analysis

Top 10 best-selling products by quantity
Top 10 products by revenue
Products with highest return/cancellation rate

Section 4 — Customer Analysis

Top 10 customers by total spend
Purchase frequency distribution
Customer segmentation: One-time / Occasional / Loyal

Section 5 — RFM Analysis
Full Recency · Frequency · Monetary scoring using NTILE(5) window functions.
Customers segmented into: Champions, Loyal, New, At Risk, Lost, Potential Loyalists.
Section 6 — Time Analysis

Sales by hour of day (peak hours)
Sales by day of week
Rolling 30-day revenue using ROWS BETWEEN 29 PRECEDING AND CURRENT ROW

Section 7 — Advanced Window Functions

Product ranking per country using RANK() OVER (PARTITION BY ...)
Month-over-month revenue growth using LAG()
Pareto (80/20) cumulative revenue analysis using SUM() OVER ()

Section 8 — Data Quality Checks

Negative quantities (returns)
Zero or negative unit prices
Duplicate invoice + product combinations


🛠️ SQL Concepts Used
ConceptUsed InGROUP BY + HAVINGSections 1–4TOP NSections 2–4FORMAT() for datesSection 2, 6, 7CASE WHENSections 3, 4NULLIF()Sections 3, 7IS NULL / COUNT() null handlingSection 1CTEs (WITH ...)Sections 5, 7NTILE()Section 5RANK() OVER (PARTITION BY ...)Section 7LAG()Section 7ROWS BETWEEN ... AND ...Section 6, 7CROSS JOINSection 7ROW_NUMBER()Section 7

⚙️ How to Run

Import the dataset into SQL Server:

sqlBULK INSERT online_retail
FROM 'C:\path\to\online_retail.csv'
WITH (FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', FIRSTROW = 2);

Open online_retail_sql_queries_sqlserver.sql in SSMS (SQL Server Management Studio)
Run each section individually or all at once


📌 Key Findings

🇬🇧 United Kingdom accounts for the majority of revenue (~85%)
📈 November 2011 was the highest revenue month (pre-Christmas peak)


# 🛒 Online Retail — Python Analysis Portfolio

> **فارسی:** پروژه تحلیل داده فروشگاه آنلاین با استفاده از Python

A complete exploratory data analysis of the **UCI Online Retail Dataset** using Python.  
**تحلیل کامل داده‌های فروش یک فروشگاه آنلاین انگلیسی با استفاده از Python.**

---

## 📁 Dataset | دیتاست

| Column | English | فارسی |
|---|---|---|
| `InvoiceNo` | Invoice number ('C' = cancelled) | شماره فاکتور ('C' = کنسل‌شده) |
| `StockCode` | Product code | کد محصول |
| `Description` | Product name | نام محصول |
| `Quantity` | Items per transaction | تعداد خرید |
| `InvoiceDate` | Date & time | تاریخ و ساعت خرید |
| `UnitPrice` | Price per unit (£) | قیمت واحد (پوند) |
| `CustomerID` | Unique customer ID | شناسه مشتری |
| `Country` | Customer country | کشور مشتری |

- 📦 **541,909 rows** | ردیف
- 🗓️ **Dec 2010 – Dec 2011**
- 🌍 **38 countries** | کشور

**Source:** [UCI Machine Learning Repository](https://archive.ics.uci.edu/ml/datasets/online+retail)

---

## 🔧 Libraries | کتابخانه‌ها

```python
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
```

---

## 📊 Analysis Steps | مراحل تحلیل

---

### 1️⃣ Data Loading | بارگذاری داده

> **EN:** Load the CSV file into a Pandas DataFrame and get a first look at the data.  
> **FA:** فایل CSV رو توی DataFrame بارگذاری می‌کنیم و اطلاعات اولیه می‌گیریم.

```python
df = pd.read_csv("online_retail.csv")

df.shape      # تعداد ردیف و ستون
df.info()     # نوع داده هر ستون
df.columns    # اسم ستون‌ها
df.describe() # آمار توصیفی
```

---

### 2️⃣ Data Cleaning | پاکسازی داده

> **EN:** Handle missing values and remove duplicates to ensure data quality.  
> **FA:** مقادیر گمشده رو بررسی می‌کنیم و داده‌های تکراری رو حذف می‌کنیم.

```python
# بررسی مقادیر گمشده
df.isnull().sum()

# درصد مقادیر گمشده
(df.isnull().sum() / len(df)) * 100

# حذف ردیف‌هایی که CustomerID ندارن (~25% داده)
df = df.dropna(subset=['CustomerID'])

# حذف ردیف‌های تکراری
df = df.drop_duplicates()
```

> ⚠️ **EN:** ~25% of rows had no `CustomerID` (guest checkouts) — these were dropped for customer-level analysis.  
> ⚠️ **FA:** حدود ۲۵٪ ردیف‌ها `CustomerID` نداشتن (خرید بدون ثبت‌نام) — برای آنالیز مشتری حذف شدن.

---

### 3️⃣ Feature Engineering | ساخت ویژگی‌های جدید

> **EN:** Create new columns from existing data to enable richer analysis.  
> **FA:** از ستون‌های موجود، ستون‌های جدید می‌سازیم تا آنالیز بهتری داشته باشیم.

```python
# ستون درآمد = تعداد × قیمت واحد
df['Sales'] = df['Quantity'] * df['UnitPrice']

# تبدیل تاریخ به فرمت datetime
df['InvoiceDate'] = pd.to_datetime(df['InvoiceDate'])

# استخراج اجزای زمانی
df['Year']    = df['InvoiceDate'].dt.year        # سال
df['Month']   = df['InvoiceDate'].dt.month       # ماه
df['DayName'] = df['InvoiceDate'].dt.day_name()  # روز هفته
df['Hour']    = df['InvoiceDate'].dt.hour        # ساعت
```

---

### 4️⃣ Key Metrics | معیارهای کلیدی

> **EN:** Calculate the most important business KPIs.  
> **FA:** مهم‌ترین معیارهای کسب‌وکار رو محاسبه می‌کنیم.

```python
total_sales         = df['Sales'].sum()               # کل درآمد
total_orders        = df['InvoiceNo'].nunique()        # تعداد سفارش‌های یکتا
total_customers     = df['CustomerID'].nunique()       # تعداد مشتریان یکتا
average_order_value = total_sales / total_orders       # میانگین ارزش هر سفارش
```

---

### 5️⃣ Product Analysis | تحلیل محصولات

> **EN:** Find the best-selling products by quantity and by revenue.  
> **FA:** محصولات پرفروش رو هم بر اساس تعداد و هم بر اساس درآمد پیدا می‌کنیم.

```python
# Top 10 محصول بر اساس تعداد فروش
top_products = (
    df.groupby('Description')['Quantity']
      .sum()
      .sort_values(ascending=False)
      .head(10)
)

# Top 10 محصول بر اساس درآمد
top_revenue_products = (
    df.groupby('Description')['Sales']
      .sum()
      .sort_values(ascending=False)
      .head(10)
)

top_revenue_products.plot(kind='bar')
plt.title('Top Revenue Products')
plt.show()
```

---

### 6️⃣ Customer Analysis | تحلیل مشتریان

> **EN:** Identify the highest-value customers by total spend.  
> **FA:** مشتریانی که بیشترین خرید رو داشتن شناسایی می‌کنیم.

```python
top_customers = (
    df.groupby('CustomerID')['Sales']
      .sum()
      .sort_values(ascending=False)
      .head(10)
)
```

---

### 7️⃣ RFM Analysis | تحلیل RFM

> **EN:** Score each customer based on Recency, Frequency, and Monetary value, then segment them.  
> **FA:** هر مشتری رو بر اساس سه معیار امتیازدهی می‌کنیم: تازگی خرید، تعداد خرید، و ارزش خرید.

```python
# ساخت جدول RFM
snapshot_date = df['InvoiceDate'].max() + pd.Timedelta(days=1)

rfm = df.groupby('CustomerID').agg({
    'InvoiceDate': lambda x: (snapshot_date - x.max()).days,  # Recency
    'InvoiceNo'  : 'nunique',                                  # Frequency
    'Sales'      : 'sum'                                       # Monetary
})
rfm.columns = ['Recency', 'Frequency', 'Monetary']

# امتیازدهی با qcut
rfm['R_Score'] = pd.qcut(rfm['Recency'], 4, labels=[4,3,2,1])
rfm['F_Score'] = pd.qcut(rfm['Frequency'].rank(method='first'), 4, labels=[1,2,3,4])
rfm['M_Score'] = pd.qcut(rfm['Monetary'], 4, labels=[1,2,3,4])

# دسته‌بندی مشتریان
def segment_customer(row):
    score = int(row['R_Score']) + int(row['F_Score']) + int(row['M_Score'])
    if score >= 10:
        return 'Champion'
    elif score >= 7:
        return 'Loyal Customer'
    elif score >= 5:
        return 'At Risk'
    else:
        return 'Lost'

rfm['Segment'] = rfm.apply(segment_customer, axis=1)

# نمودار
rfm['Segment'].value_counts().plot(kind='bar', color='steelblue')
plt.title('Customer Segments')
plt.show()
```

---

### 8️⃣ Time Analysis | تحلیل زمانی

> **EN:** Discover sales patterns by month, day of week, and hour of day.  
> **FA:** الگوهای فروش رو بر اساس ماه، روز هفته و ساعت بررسی می‌کنیم.

```python
# روند ماهانه فروش
monthly_sales = (
    df.groupby(df['InvoiceDate'].dt.to_period('M'))['Sales']
      .sum()
)
monthly_sales.plot(figsize=(12,5))
plt.title('Monthly Sales Trend')
plt.show()

# فروش بر اساس روز هفته
day_sales = df.groupby('DayName')['Sales'].sum()
day_order = ['Monday','Tuesday','Wednesday','Thursday','Friday','Sunday']
day_sales = day_sales.reindex(day_order)
day_sales.plot(kind='bar', color='coral')
plt.title('Sales by Day of Week')
plt.show()

# فروش بر اساس ساعت روز
hour_sales = df.groupby('Hour')['Sales'].sum()
hour_sales.plot(kind='line', marker='o', color='green')
plt.title('Sales by Hour')
plt.show()
```

---

### 9️⃣ Country Analysis | تحلیل کشورها

> **EN:** Compare revenue across countries to find top markets.  
> **FA:** درآمد کشورها رو مقایسه می‌کنیم تا بازارهای اصلی رو پیدا کنیم.

```python
country_sales = (
    df.groupby('Country')['Sales']
      .sum()
      .sort_values(ascending=False)
      .head(10)
)
country_sales.plot(kind='bar')
plt.title('Top 10 Countries by Revenue')
plt.show()
```

---

### 🔟 Project Summary | خلاصه پروژه

```python
total_sales     = df['Sales'].sum()
total_orders    = df['InvoiceNo'].nunique()
total_customers = df['CustomerID'].nunique()
avg_order_value = total_sales / total_orders
best_month      = monthly_sales.idxmax()
best_country    = df.groupby('Country')['Sales'].sum().idxmax()
best_product    = df.groupby('Description')['Sales'].sum().idxmax()
top_segment     = rfm['Segment'].value_counts().idxmax()

print("=" * 45)
print("        📊 PROJECT CONCLUSIONS")
print("=" * 45)
print(f"💰 Total Sales        : £{total_sales:>12,.2f}")
print(f"📦 Total Orders       : {total_orders:>12,}")
print(f"👥 Total Customers    : {total_customers:>12,}")
print(f"🧾 Avg Order Value    : £{avg_order_value:>12,.2f}")
print("-" * 45)
print(f"📅 Best Month         : {best_month}")
print(f"🌍 Top Country        : {best_country}")
print(f"🛍️  Best Product       : {best_product[:30]}")
print(f"🏆 Biggest Segment    : {top_segment}")
print("=" * 45)
```

---

## 📌 Key Insights | یافته‌های کلیدی

| # | English | فارسی |
|---|---|---|
| 1 | November is the peak sales month (Christmas season) | نوامبر پرفروش‌ترین ماه است (فصل کریسمس) |
| 2 | UK accounts for over 80% of total revenue | انگلستان بیش از ۸۰٪ فروش کل را دارد |
| 3 | Champion customers are few but most valuable | Champion ها کم اما ارزشمندترین مشتریان هستند |
| 4 | Lost customers need a re-engagement campaign | Lost customers نیاز به کمپین بازگشت دارند |
| 5 | Average order value is around £20 | میانگین ارزش هر سفارش حدود ۲۰ پوند است |

---

## 💡 Recommendations | پیشنهادها

- 🎯 **EN:** Focus retention efforts on Champion and Loyal Customers  
  **FA:** روی Champion و Loyal Customers تمرکز کن
- 📧 **EN:** Send re-engagement email campaigns to At Risk customers  
  **FA:** برای At Risk مشتریان کمپین ایمیلی بفرست
- 🌍 **EN:** Expand marketing to non-UK markets  
  **FA:** بازار خارج از UK را توسعه بده
- 📅 **EN:** Offer discounts during low-sales months  
  **FA:** در ماه‌های کم‌فروش تخفیف و پروموشن بده

---

## ⚙️ How to Run | نحوه اجرا

```bash
# نصب کتابخانه‌ها
pip install pandas numpy matplotlib seaborn jupyter

# اجرای notebook
jupyter notebook OnlineShope.ipynb
```

---










⚠️ ~25% of transactions have no CustomerID (guest checkouts)
🔁 ~17% of orders were cancelled
🏆 Top 20% of products generate ~80% of total revenue (Pa
