# Zomato Global Restaurant Analytics

End-to-end data analytics and business intelligence project built on a global restaurant dataset — from raw CSV ingestion and SQL/Python data engineering to an interactive 6-page Power BI executive dashboard.

![Power BI Dashboard Preview](Power%20BI%20Dashboard.png)

---

## Project Overview

Analyzed **9,551 restaurants across 15 countries** to evaluate market concentration, rating distributions, delivery adoption, and price-to-value performance across the global food service industry. Built for **KPI reporting**, **platform performance benchmarking**, and **data-driven operational decision-making**.

---

## Tech Stack & Skills Applied

- **Databases & SQL (PostgreSQL):** Schema design, `COPY` ingestion, data cleaning, lookup mapping, window functions (`RANK()`, `ROW_NUMBER()`), CTEs, and analytical views
- **Python (Pandas, SQLAlchemy):** Database connectivity, data type standardization, cuisine splitting/explosion, and 99th-percentile cost outlier detection
- **Business Intelligence (Power BI):** Data modeling, custom DAX measures, KPI reporting, and a 6-page interactive dashboard

---

## Analytics Workflow

1. **Data Ingestion (`PostgreSQL`):** Loaded raw `zomato.csv` (`9,551` rows, `21` columns) into `raw_zomato` and validated row counts.
2. **Data Cleaning & Enrichment (`SQL` + `Python`):**
   - Handled missing `cuisines` (`'Unknown'`), normalized `Yes`/`No` service flags, mapped `country_code` to `country_name` across 15 countries, and categorized `rating_status` bands.
   - Standardized types in Python, exploded multi-cuisine strings for granular analysis, and flagged `avg_cost_for_two` outliers above the 99th percentile.
3. **Advanced SQL Analytics:** Built city-level restaurant rankings using `RANK()` window functions, identified top cuisines per country via CTEs, calculated a price-to-rating `value_score`, and created `vw_service_summary`.
4. **Interactive Dashboarding (`Power BI`):** Built a 6-page report covering **Executive Overview**, **Geographic Analysis**, **Cuisine Intelligence**, **Ratings & Quality**, **Price & Value**, and **Service Features**.

---

## Key Insights

- **High Market Concentration:** India accounts for **90.6%** (`8,652` of `9,551`) of all restaurants in the dataset, followed by the USA (`434`) and the UK (`80`).
- **Ratings & Quality:** The global average rating is **3.44**, with **22.5%** (`2,148`) of restaurants remaining unrated (`0.0`) and **4.07%** achieving an *Excellent* rating.
- **Delivery Expansion Opportunity:** Only **25.66%** (`2,451`) of restaurants offer online delivery and **12.1%** (`1,158`) offer table booking, highlighting growth potential in underserved markets.
- **Price & Value Positioning:** Budget (**46.53%**) and Moderate (**32.59%**) tiers represent nearly **80%** of listings and deliver the strongest rating-to-cost value.

---

## Repository Structure

| File | Description |
| --- | --- |
| `zomato.csv` | Raw global restaurant dataset (`9,551` rows, `21` columns) |
| `zomato_sql.sql` | PostgreSQL scripts for schema setup, cleaning, EDA, window functions, CTEs, and views |
| `zomatopython.ipynb` | Python notebook for PostgreSQL integration, type fixing, cuisine explosion, and outlier flagging |
| `zomatopbi.pbix` | Power BI workbook with data model, DAX measures, and 6 report pages |
| `Power BI Dashboard.png` | Preview screenshot of the Executive Overview dashboard page |
| `README.md` | Project documentation |

---

## About the Author

**Niranjan Bhagat**  
Electronics & Communication Engineering Student at **BIT Mesra** (2022–2026) | Focused on **SQL, Python, Data Analysis, Business Intelligence & Operations**

- **Location:** Ranchi, Jharkhand, India
- **GitHub:** [github.com/niranjan8294](https://github.com/niranjan8294)
- **LinkedIn:** [linkedin.com/in/niranjan-bhagat-5263752b7](https://www.linkedin.com/in/niranjan-bhagat-5263752b7)
- **Email:** [niranjanbhagat5773@gmail.com](mailto:niranjanbhagat5773@gmail.com)
