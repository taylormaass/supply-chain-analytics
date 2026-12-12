# Supply Chain Analytics Platform | dbt + DuckDB + Power BI

> End-to-end analytics project: 180,000+ raw supply chain order lines → tested star-schema warehouse → 3-page Power BI dashboard that explains **why deliveries run late and where profit is lost.**

![Dashboard demo](images/dashboard_demo.gif)

---

## Business Problem
A global retailer (DataCo) ships to customers in 160+ countries, and more than half of its orders arrive late. Leadership wants to know:

1. Which shipping modes, regions, and markets drive late deliveries?
2. How accurate are promised delivery times compared with actual delivery times?
3. Which products and categories generate the most profit, and how widespread are losses?
4. Do discounts or late deliveries reduce profit margin?

## Key Findings
- **Every First Class order arrives late.** 100% of shipped First Class orders were late. It promises 1 day and takes 2 on average.
- **Second Class takes twice as long as promised.** It promises 2 days, takes 4, and is late 79.8% of the time. Standard Class (promised 4 days, takes 4) is the only mode that keeps its promise on average.
- **The problem is shipping mode, not geography.** All 5 markets sit between 56.8% and 57.7% late, and all 23 regions fall between 52% and 60%.
- **Lateness is chronic, not seasonal.** The late rate held at about 57% every month from 2015 to 2018.
- **Fewer than 1 in 5 order lines arrive exactly on time**, but most late orders are only 1–2 days late.
- **18.7% of order lines lose money, spread evenly across everything.** Even the 10 best-selling products lose money on 16–20% of their order lines. Margin stays near 12% at every discount level (0–25%) and for every delivery status.

### Recommendations
1. **Reset the promised delivery times for First and Second Class** to match what the operation actually delivers (about 2 and 4 days), or fix the fulfillment step that adds the extra day. The premium options are breaking their promise on almost every order.
2. **Treat lateness as a process problem, not a regional one.** Because every region is late at nearly the same rate, regional fixes won't move the number. The scheduling and fulfillment process itself needs attention.
3. **Investigate the 1 in 5 loss-making order lines.** Losses aren't tied to discounts, products, or late deliveries, which points to how orders are priced or costed overall.

## Dashboard

**Executive Summary:** headline KPIs, late rate over time, performance by shipping mode
![Executive Summary](images/dashboard_overview.png)

**Logistics:** market × shipping mode heatmap, late rate by region, how late orders arrive
![Logistics](images/logistics.png)

**Profitability:** profit by category, margin vs. discount, margin by delivery status, best-selling products
![Profitability](images/profitability.png)

## Architecture

```mermaid
flowchart LR
    A[Kaggle CSV] -->|load_raw.py| B[(DuckDB: raw_orders<br/>Bronze)]
    B -->|dbt staging model| C[stg_orders<br/>Silver]
    C -->|dbt mart models| D[Star schema<br/>Gold]
    D -->|export_gold.py| E[Parquet files]
    E --> F[Power BI dashboard]
```

| Layer | Tool | What happens |
|---|---|---|
| Bronze | Python + DuckDB | Raw CSV loaded as-is |
| Silver | dbt staging model | Cleaned, renamed, typed; PII and unusable columns removed |
| Gold | dbt mart models | Star schema: 1 fact table + 5 dimension tables |
| Quality | dbt tests | **30 automated tests**: uniqueness, not-null, accepted values, and fact-to-dimension relationships |
| Reporting | Power BI | Gold tables imported from Parquet; DAX measures; 3-page dashboard |

## Data Model

```mermaid
erDiagram
    fact_order_lines }o--|| dim_date : "order_date_key (active), ship_date_key (inactive)"
    fact_order_lines }o--|| dim_customer : customer_id
    fact_order_lines }o--|| dim_product : product_id
    fact_order_lines }o--|| dim_geography : geography_key
    fact_order_lines }o--|| dim_shipping_mode : shipping_mode
```

- **fact_order_lines:** one row per order line, with sales, discount, profit, promised vs. actual shipping days, and late/canceled flags
- **dim_date:** one row per calendar day (supports monthly trends and the inactive ship-date relationship used with `USERELATIONSHIP`)
- **dim_customer, dim_product, dim_geography, dim_shipping_mode:** descriptive attributes for filtering and grouping

## Data Quality Decisions
Exploring the raw data first (see `notebooks/01_explore.ipynb`) surfaced issues that were fixed in the silver layer:

- **Grain:** each row is one *order line*, not one order (180,519 lines across about 66k orders), so the fact table is modeled at the order-line level.
- **Unusable columns dropped:** customer email and password were fully masked, product description was empty, and product status was always 0.
- **Duplicate columns removed:** several column pairs held identical values (e.g., `Benefit per order` / `Order Profit Per Order`).
- **PII removed:** customer names and street addresses aren't needed for analysis.
- **Bad values fixed:** zip codes appearing in the customer state column were nulled, and the Spanish country name "EE. UU." was translated to "United States".
- **Dates converted** from text to proper timestamps.
- **Canceled shipments excluded** from all late-delivery metrics so they don't distort the late rate.

## Tech Stack
Python · DuckDB · dbt Core · SQL · Power BI · DAX · Git/GitHub

## How to Run
1. Download the [DataCo Smart Supply Chain dataset](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) and put `DataCoSupplyChainDataset.csv` in the `data/` folder.
2. Run the pipeline:
```bash
pip install -r requirements.txt
python scripts/load_raw.py        # loads the CSV into DuckDB (bronze)
cd dbt_project && dbt build       # builds and tests the silver and gold models
cd ..
python scripts/export_gold.py     # exports gold tables to Parquet for Power BI
```
3. Open `powerbi/supply_chain_dashboard.pbix` in Power BI Desktop and click **Refresh**.

## Repository Structure
```
├── data/             # raw CSV (not committed; see How to Run)
├── scripts/          # Python: load raw data, export gold tables
├── dbt_project/      # dbt models: staging (silver), marts (gold), tests
├── notebooks/        # exploratory analysis
├── powerbi/          # Power BI file (.pbix); exported Parquet files are not committed
├── images/           # dashboard screenshots and demo GIF
├── requirements.txt
└── README.md
```

## Future Work
- Build a model that predicts late delivery at the time an order is placed.
- Translate the remaining Spanish destination country names with a dbt seed table, enabling map visuals.

## About Me
Taylor Maass · B.S. Business Data Analytics, Arizona State University (W. P. Carey) · [LinkedIn](https://www.linkedin.com/in/taylormaass)
