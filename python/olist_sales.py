import os
from itertools import product
import pandas as pd
path = r"/sales analysis"
# print(os.listdir(path))

#
orders = pd.read_csv(os.path.join(path, "olist_orders_dataset.csv"))

# Keep only delivered orders, then take a random sample of 1,000
orders_s = (orders[orders["order_status"] == "delivered"]
            .sample(n=1000, random_state=42))

order_ids = orders_s["order_id"]
print(orders_s)


items= pd.read_csv(os.path.join(path, "olist_order_items_dataset.csv"))
payments    = pd.read_csv(os.path.join(path, "olist_order_payments_dataset.csv"))
reviews     = pd.read_csv(os.path.join(path, "olist_order_reviews_dataset.csv"))
customers   = pd.read_csv(os.path.join(path, "olist_customers_dataset.csv"))
products    = pd.read_csv(os.path.join(path, "olist_products_dataset.csv"))
sellers     = pd.read_csv(os.path.join(path, "olist_sellers_dataset.csv"))
translation = pd.read_csv(os.path.join(path, "product_category_name_translation.csv"))

#
items_s=items[items["order_id"].isin(order_ids)]
payments_s=payments[payments["order_id"].isin(order_ids)]
reviews_s=reviews[reviews["order_id"].isin(order_ids)]
customers_s=customers[customers["customer_id"].isin(orders_s["customer_id"])]
products_s=products[products["product_id"].isin(items_s["product_id"])]
# sellers_s=sellers[sellers["seller_id"].isin(items_s["order_id"])]
sellers_s = sellers[sellers["seller_id"].isin(items_s["seller_id"])]
# print(items_s)
# print(payments_s)
# print(reviews_s)
# print(customers_s)

os.makedirs("olist_small", exist_ok=True)
out = r"C:\Users\ELCOT\Documents\olist _sales_analysis_project\olist_small"

orders_s.to_csv("olist_small/orders.csv", index=False)
items_s.to_csv("olist_small/order_items.csv", index=False)
payments_s.to_csv("olist_small/payments.csv", index=False)
reviews_s.to_csv("olist_small/reviews.csv", index=False)
customers_s.to_csv("olist_small/customers.csv", index=False)
products_s.to_csv("olist_small/products.csv", index=False)
sellers_s.to_csv("olist_small/sellers.csv", index=False)
translation.to_csv("olist_small/category_translation.csv", index=False)

print("sellers original:", sellers.shape)
print("items_s:", items_s.shape)
print("sellers_s:", sellers_s.shape)
