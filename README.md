# Supply Chain Analytics Platform | dbt + DuckDB + Power BI

> End-to-end analytics platform that turns 180,000+ raw supply chain orders into a star-schema warehouse and an executive dashboard, answering *why deliveries run late and where profit is lost.*

![Dashboard overview](images/dashboard_overview.png)
<!-- Replace with your best dashboard screenshot. This image is the first thing recruiters see. -->

---

## Business Problem
A global retailer ships to 160+ countries but more than half of its orders arrive late. Leadership wants to know:

1. Which shipping modes, regions, and markets drive late deliveries?
2. How accurate are scheduled delivery estimates vs. actual delivery times?
3. Which products, categories, and customer segments generate or lose profit?
4. How do discounts affect margin?
5. Can late deliveries be predicted at the time an order is placed?

## Key Findings
<!-- Fill these in once the analysis is done. Use numbers: %, $, counts. 3–5 bullets. -->
- **Finding 1:** _e.g., "First Class shipping is late X% of the time despite being the premium option."_
- **Finding 2:**
- **Finding 3:**
- **Recommendation:**

## Architecture
![Architecture diagram](images/architecture.png)

| Layer | Tool | What happens |
|---|---|---|
| Bronze | Python + DuckDB | Raw CSV loaded as-is |
| Silver | dbt staging models | Cleaned, typed, de-duplicated, PII removed |
| Gold | dbt mart models | Star schema: fact + dimension tables |
| Quality | dbt tests | Uniqueness, not-null, and relationship checks on every model |
| Reporting | Power BI (gold tables exported to Parquet) | DAX measures, 3-page dashboard |

Run the whole pipeline with one command: `dbt build`

## Data Model
![Star schema](images/star_schema.png)

- **fact_orders** — one row per order line: sales, profit, discount, quantity, scheduled vs. actual shipping days, late flag
- **dim_date**, **dim_customer**, **dim_product**, **dim_geography**, **dim_shipping_mode**

## Dashboard
| Page | Purpose |
|---|---|
| Executive Summary | KPIs: revenue, profit margin, on-time rate, avg delivery delay |
| Logistics Deep-Dive | Late-delivery drivers by shipping mode, region, market |
| Profitability | Products, categories, and segments that make or lose money |

## Tech Stack
Python · DuckDB · dbt Core · SQL · Power BI · DAX · Git/GitHub

## How to Run
```bash
pip install -r requirements.txt
python scripts/load_raw.py        # loads the CSV into DuckDB (bronze)
cd dbt_project && dbt build       # builds + tests silver and gold models
python scripts/export_gold.py     # exports gold tables to Parquet for Power BI
```

## Repository Structure
```
├── data/             # raw CSV (not committed — see Data Source)
├── scripts/          # Python: load raw data, export gold tables
├── dbt_project/      # dbt models: staging (silver) and marts (gold), tests
├── notebooks/        # exploratory analysis
├── powerbi/          # Power BI file (.pbix) and DAX measures
├── images/           # Screenshots and diagrams used in this README
└── README.md
```

## Data Source
[DataCo Smart Supply Chain dataset](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) (Kaggle). About 180k orders, 2015–2018.

## About Me
Taylor Maass · B.S. Business Data Analytics, Arizona State University (W. P. Carey) · [LinkedIn](https://www.linkedin.com/in/taylormaass)
