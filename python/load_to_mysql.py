import os
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

out = r"C:\Users\ELCOT\Documents\olist _sales_analysis_project\sales analysis\olist_small"
from pathlib import Path
from dotenv import load_dotenv
# print("find path")
env_path = Path(__file__).resolve().parent.parent / ".env"   # .env in the folder above "python"
load_dotenv(env_path)
print("env file found:", env_path.exists(), env_path)
url = URL.create(
    drivername=os.getenv("DB_DRIVER"),
    host=os.getenv("DB_HOST"),
    username=os.getenv("DB_USER"),      # username, not user
    password=os.getenv("DB_PASSWORD"),
    database=os.getenv("DB_NAME")
)

engine = create_engine(url)

files = {
    "orders.csv": "orders",
    "order_items.csv": "order_items",
    "payments.csv": "payments",
    "reviews.csv": "reviews",
    "customers.csv": "customers",
    "products.csv": "products",
    "sellers.csv": "sellers",
    "category_translation.csv": "category_translation",
}

for file, table in files.items():
    df = pd.read_csv(os.path.join(out, file))
    df.to_sql(table, engine, if_exists="replace", index=False)
    print(table, "loaded:", len(df), "rows")