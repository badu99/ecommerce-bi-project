import pandas as pd
import sqlite3

# ETL script for the Olist Brazilian E-Commerce dataset (Kaggle)
# Transforms the raw CSVs into a star schema for the SQL Server project

path = "/home/claude/olist_project"

customers = pd.read_csv(path + "/olist_customers_dataset.csv")
orders = pd.read_csv(path + "/olist_orders_dataset.csv")
order_items = pd.read_csv(path + "/olist_order_items_dataset.csv")
products = pd.read_csv(path + "/olist_products_dataset.csv")
reviews = pd.read_csv(path + "/olist_order_reviews_dataset.csv")

# convert date columns - needed as datetime for the delivery calculations below
orders["order_purchase_timestamp"] = pd.to_datetime(orders["order_purchase_timestamp"])
orders["order_delivered_customer_date"] = pd.to_datetime(orders["order_delivered_customer_date"])
orders["order_estimated_delivery_date"] = pd.to_datetime(orders["order_estimated_delivery_date"])

print(customers.shape, orders.shape, order_items.shape)

# ------------------------------------------------------------------
# dim_region
# The dataset only has state codes, not a region field, so states
# are mapped to Brazil's 5 official geographic regions manually.
# ------------------------------------------------------------------

north_states = ["AC", "AP", "AM", "PA", "RO", "RR", "TO"]
northeast_states = ["AL", "BA", "CE", "MA", "PB", "PE", "PI", "RN", "SE"]
centralwest_states = ["DF", "GO", "MT", "MS"]
southeast_states = ["ES", "MG", "RJ", "SP"]
south_states = ["PR", "RS", "SC"]

def get_region(state):
    if state in north_states:
        return "North"
    elif state in northeast_states:
        return "Northeast"
    elif state in centralwest_states:
        return "Central-West"
    elif state in southeast_states:
        return "Southeast"
    elif state in south_states:
        return "South"
    else:
        return "Unknown"

all_states = sorted(customers["customer_state"].unique())
region_rows = []
region_id_counter = 1
for state in all_states:
    region_rows.append([region_id_counter, get_region(state), state])
    region_id_counter += 1

dim_region = pd.DataFrame(region_rows, columns=["region_id", "region_name", "state"])

region_map = {}
for _, row in dim_region.iterrows():
    region_map[row["state"]] = row["region_id"]

# ------------------------------------------------------------------
# dim_customer
# The dataset is anonymized - no customer names or signup dates
# are included, so those fields are left null rather than faked.
# ------------------------------------------------------------------

dim_customer = customers[["customer_id", "customer_city", "customer_state"]].copy()
dim_customer.columns = ["customer_id", "city", "state"]
dim_customer["customer_name"] = None
dim_customer["signup_date"] = None

# ------------------------------------------------------------------
# dim_product
# No real product names in the raw data either - only category,
# and only in Portuguese. Using category as a stand-in product name.
# ------------------------------------------------------------------

dim_product = products[["product_id", "product_category_name"]].copy()
dim_product = dim_product.rename(columns={"product_category_name": "category"})
dim_product["category"] = dim_product["category"].fillna("unknown")
dim_product["product_name"] = dim_product["category"] + " item"

# ------------------------------------------------------------------
# fact_orders
# ------------------------------------------------------------------

fact = order_items.merge(orders, on="order_id", how="inner")

# only delivered orders have a real delivered_customer_date, so
# anything else would break the delivery-time calculation below
fact = fact[fact["order_status"] == "delivered"]
print("rows after filtering to delivered orders:", len(fact))

fact["order_date"] = fact["order_purchase_timestamp"].dt.date
fact["promised_delivery_days"] = (
    fact["order_estimated_delivery_date"] - fact["order_purchase_timestamp"]
).dt.days
fact["actual_delivery_days"] = (
    fact["order_delivered_customer_date"] - fact["order_purchase_timestamp"]
).dt.days

def get_delivery_status(row):
    if row["order_delivered_customer_date"] <= row["order_estimated_delivery_date"]:
        return "On Time"
    else:
        return "Late"

fact["delivery_status"] = fact.apply(get_delivery_status, axis=1)

# attach region via customer's state
fact = fact.merge(customers[["customer_id", "customer_state"]], on="customer_id", how="left")
fact["region_id"] = fact["customer_state"].map(region_map)

# some orders have more than one review row - keeping the most recent one
reviews_sorted = reviews.sort_values("review_answer_timestamp")
reviews_dedup = reviews_sorted.drop_duplicates(subset="order_id", keep="last")
fact = fact.merge(reviews_dedup[["order_id", "review_score"]], on="order_id", how="left")

fact["quantity"] = 1  # each order_items row already represents one unit
fact["unit_price"] = fact["price"]
fact["total_amount"] = fact["price"] + fact["freight_value"]

fact_final = fact[[
    "order_id", "customer_id", "product_id", "order_date", "region_id",
    "quantity", "unit_price", "total_amount", "promised_delivery_days",
    "actual_delivery_days", "delivery_status", "review_score"
]].copy()

fact_final.columns = [
    "source_order_id", "customer_id", "product_id", "order_date", "region_id",
    "quantity", "unit_price", "total_amount", "promised_delivery_days",
    "actual_delivery_days", "delivery_status", "customer_rating"
]

# original order_id is a text/UUID field, not usable as an integer
# primary key, so a surrogate key is generated for the fact table
fact_final = fact_final.reset_index(drop=True)
fact_final["order_line_id"] = fact_final.index + 1
fact_final = fact_final[["order_line_id"] + [c for c in fact_final.columns if c != "order_line_id"]]

# a small number of rows have a state that didn't map to a region
# (likely inconsistent state codes in the source data) - dropped
rows_before = len(fact_final)
fact_final = fact_final.dropna(subset=["region_id"])
print("dropped", rows_before - len(fact_final), "rows with no region match")

# ------------------------------------------------------------------
# dim_date
# ------------------------------------------------------------------

min_date = fact_final["order_date"].min()
max_date = fact_final["order_date"].max()
print("order date range:", min_date, "to", max_date)

date_range = pd.date_range(min_date, max_date)
dim_date = pd.DataFrame({"date_id": date_range})
dim_date["day"] = dim_date["date_id"].dt.day
dim_date["month"] = dim_date["date_id"].dt.month
dim_date["month_name"] = dim_date["date_id"].dt.strftime("%B")
dim_date["quarter"] = dim_date["date_id"].dt.quarter
dim_date["year"] = dim_date["date_id"].dt.year
dim_date["is_weekend"] = dim_date["date_id"].dt.weekday >= 5
dim_date["date_id"] = dim_date["date_id"].dt.date.astype(str)

print("final row counts -",
      "customers:", len(dim_customer),
      "| products:", len(dim_product),
      "| regions:", len(dim_region),
      "| dates:", len(dim_date),
      "| fact orders:", len(fact_final))

# ------------------------------------------------------------------
# write output
# ------------------------------------------------------------------

dim_customer.to_csv(path + "/dim_customer.csv", index=False)
dim_product.to_csv(path + "/dim_product.csv", index=False)
dim_region.to_csv(path + "/dim_region.csv", index=False)
dim_date.to_csv(path + "/dim_date.csv", index=False)
fact_final.to_csv(path + "/fact_orders.csv", index=False)

# also loading into a local SQLite copy to test the SQL queries
# before running them against SQL Server
conn = sqlite3.connect(path + "/olist.db")
dim_customer.to_sql("dim_customer", conn, if_exists="replace", index=False)
dim_product.to_sql("dim_product", conn, if_exists="replace", index=False)
dim_region.to_sql("dim_region", conn, if_exists="replace", index=False)
dim_date.to_sql("dim_date", conn, if_exists="replace", index=False)
fact_final.to_sql("fact_orders", conn, if_exists="replace", index=False)
conn.close()

print("done")
