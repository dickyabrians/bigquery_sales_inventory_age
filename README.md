# bigquery_sales_inventory_age
SQL data analysis project in Google BigQuery to evaluate finished goods inventory aging and prioritize stock for sales clearance.

📄 **Read the full case study explanation on Medium: (https://medium.com/@dickyabrians/leveraging-product-age-data-to-mitigate-deadstock-risk-for-improving-sales-performance-using-sql-10ec5514aa92?sharedUserId=dickyabrians)** 

## 📌 Project Background & Objectives
The accumulation of old stock in the finished goods warehouse risks degrading product quality, consuming storage space, and tying up cash flow. This project aims to:
1. Calculate the age of each batch or product code from the date it entered the warehouse.
2. Classify stock into age-based categories.
3. Develop a prioritized list of products for which sales must be accelerated (e.g., through promotions or prioritized distribution).

## 🗂️ Repository Structure
```text
bigquery-sales-inventory-age/
├── README.md
├── data/
│   ├── stock_finished_good.csv             # Current Stock Data
│   ├── sales_schedule.csv                  # Shipping Schedule Data per Product Order
│   └── in_finished_good_date.csv           # Date the product entered the finished goods warehouse
├── sql/
│   ├── sales_stock_priority.sql            # Complete query (Cleaning, Join, Classifying & Ranking)
└── assets/
    └── sales_stock_priority.png            # Screenshot of the main query output
```

---

## 🗃️ Data Sources and Analysis Assumptions
* **Tools:** Google BigQuery (Standard SQL)
* **Analysis Cut-Off Date:** `2026-11-21`

### Summary of 3 Dataset Sources (CSV)
1. **`[stock_finished_good]`** (`[stock_finished_good].csv`): Contains master product information such as `order_id`, `product_name`, and `stock`.
2. **`[sales_schedule]`** (`[sales_schedule].csv`): Contains shipment schedule data, including the product quantities to be shipped for each `order_id`.
3. **`[in_finished_good_date]`** (`[in_finished_good_date].csv`): Contains data on when a product enters the finished goods warehouse.


### Definition of Age Categories (*Age of Category*)
* **0 – 30 Days:** New Stock
* **31 – 90 Days:** Requires Monitoring
* **91 – 180 Days:** Medium Priority
* **181 – 365 Days:** High Priority
* **> 365 Days:** Urgent

---

## 🛠️ Query Logic Flow (`sales_stock_priority.sql`)
The entire analysis process is structured in a modular fashion within a single SQL script, utilizing a series of *Common Table Expressions* (`WITH` / CTEs) without performing direct `JOIN` operations between the raw tables:

1. **Data Cleaning CTEs:** Create separate CTEs for each of the three CSV datasets to standardize column structures, remove invalid characters, convert date formats to `DATE`, and filter for active stock (`stock_qty > 0`).
2. **Data Consolidation CTE:** Combine and align the outputs from the three aforementioned CTEs into a unified table structure (e.g., using `UNION ALL` or aggregation by order ID/date).
3. **Inventory Aging CTE:** Calculate the duration of storage using `DATE_DIFF(cutoff_date, entry_date, DAY)` and group the items into age categories using a `CASE WHEN` expression.
4. **Final Query & Sales Priority Ranking:** Sort the final results based on the longest storage duration and the largest stock quantity, utilizing window functions (such as `RANK()` or `DENSE_RANK()`) to generate a list of products that are most urgent to sell.

---

## 📊 Key Findings & Recommendations
* **Key Finding:** There are 66 orders that are over a year old and must be sold off immediately to prevent them from becoming deadstock.
* **Recommended Action:** Focus on the top 20 orders—as identified in the `sales_stock_priority.sql` file—to offer to customers, including a small discount as a form of compensation, similar to a clearance sale.

![Stock Priority Result](assets/sales_stock_priority.png)
