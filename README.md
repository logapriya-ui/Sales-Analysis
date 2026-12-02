Olist E-commerce Sales Analysis (Python + MySQL + Power BI)

An end-to-end data analytics project on a sample of the Olist Brazilian e-commerce public dataset. I sampled and cleaned the data in Python, analyzed it in MySQL, and built an interactive Power BI dashboard on a star schema.

All money values are in Brazilian Real (BRL).


Business questions
Which product categories, states and months bring the most revenue?
Who are the top sellers, and how spread out is the seller base?
How does late delivery affect customer review scores?
Which payment methods do customers use most?
Dataset
Source: Brazilian E-Commerce Public Dataset by Olist (Kaggle)
Sample: random sample of 1,000 delivered orders (random_state=42) with all matching rows from the related tables
Tables used: orders, order_items, customers, products, sellers, payments, reviews, category_translation
Tools
Step	Tool
Sampling and cleaning	Python (Pandas)
Database and analysis	MySQL (JOIN, GROUP BY, CTE, window functions)
Dashboard	Power BI (DAX measures, star schema)
Workflow
Python: sampled 1,000 orders, kept only the matching rows in every related table, and saved CSV files (python/olist_sales.py).
MySQL: loaded 8 tables, fixed data types, added primary keys and foreign keys, and wrote 8 analysis queries (sql/sales_analysis_queries.sql).
Power BI: built the data model, a date table, DAX measures and a one-page dashboard (powerbi/olist_sales_dashboard.pbix).
Validation: Power BI totals were checked against the SQL results (1,000 orders, 139,712.70 revenue, 139.71 average order value).
Data model

MySQL ER diagram:

ER diagram

Power BI uses a star-style model: order_items is the fact table, connected to orders, products, sellers, and through them to customers, category_translation and Dim_Date. payments and reviews connect through orders and are analyzed separately, so revenue is never counted twice.

DAX measures
Measure	Purpose
Total Revenue	=SUM(order_items[price])
Total Freight	=SUM(order_items[freight_value])
Total Orders	=DISTINCTCOUNT(order_items[order_id])
Avg Order Value	=Total Revenue divided by Total Orders
Avg Review Score	=Average of review_score
Late Delivery %	Late orders divided by all orders
Key insights
Revenue: 139,712.70 BRL from 1,000 orders, with an average order value of 139.71 BRL.
Geography: São Paulo, Minas Gerais and Rio de Janeiro together give about 64% of revenue (São Paulo alone about 35%).
Delivery and satisfaction: late orders (about 7%) have an average review score of 2.23, while on-time orders have 4.23.
Payments: credit card is about 80% of payment value, followed by boleto (about 17%).
Time trend: revenue rises in Nov and Dec 2017 (possibly Black Friday and Christmas) and peaks in Mar 2018 at 12,669 BRL.
Sellers: 491 sellers in the sample, and the top 10 give only about 16% of revenue, so the seller base is spread out.
Categories: sports_leisure, health_beauty and watches_gifts lead in this sample.
Recommendations
Improve delivery time, especially in the high-revenue states, because late delivery cuts review scores by about 2 points.
Plan stock and offers before Nov and Dec, when demand rises.
Promote card-based offers, since most payment value comes from credit cards.
Limitations
This is a 1,000-order sample, so category rankings and month-wise trends can change on the full dataset.
The last month (Aug 2018) is incomplete, so it should not be read as a sales drop.
The reasons for peaks (such as Black Friday) are possible explanations, not proven by this data.

Folder structure
olist_sales_analysis_project
├── data/        sampled CSV files
├── python/      olist_sales.py, load_to_mysql.py
├── sql/         sales_analysis_queries.sql
├── powerbi/     olist_sales_dashboard.pbix
├── img/      dashboard.png, EER_olist.png
├── README.md
├── requirements.txt
└── .gitignore
How to run
Download the Olist dataset from Kaggle and put the CSV files in data/raw/.
Install the packages: pip install -r requirements.txt
Run python/olist_sales.py to create the 1,000-order sample.
Create a MySQL database named olist_db, put your MySQL password in a .env file as DB_PASSWORD=..., and run python/load_to_mysql.py.
Run the queries in sql/sales_analysis_queries.sql.
Open powerbi/olist_sales_dashboard.pbix in Power BI Desktop.
Author

Logapriya P · Aspiring Data Analyst · MCA, Vellalar College for Women
