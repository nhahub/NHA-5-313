# DataCo Global Supply Chain Dataset Analysis

## Project overview
This project analyses the DataCo Global Supply Chain dataset to describe completed sales, customer and market mix, delivery outcomes, historical daily order demand, and late-delivery risk. The analysis is a historical decision-support project, not a live operational application.

## Repository structure
- `01_SQL_Analysis/` — 14-query SQLite analysis script, execution log, findings and query result CSVs.
- `02_Data_and_Model/` — cleaned dataset, data dictionary, data-quality report, SQLite database, schema SQL and four exported model tables.
- `03_Python_Analysis/` — data preparation, descriptive analysis, forecasting and machine-learning notebooks; findings, charts, results and dependencies.
- `04_Tableau/` — packaged Tableau workbook.

## Dataset and model
The cleaned analysis file contains 180,519 order-item rows. The relational model separates customers, products, orders and order items into `dim_customer`, `dim_product`, `dim_order` and `fact_order_items`. Order-level delivery calculations use `dim_order` so that multi-item orders are counted once.

The dataset ends on 31 January 2018. The source does not specify a currency and does not contain supplier, purchase-order, inventory, bill-of-materials or production-capacity data. Forecast values are historical projections and are not current operating forecasts.

## Requirements
- Python 3.10 or later
- Jupyter Notebook / JupyterLab
- SQLite 3
- Python packages listed in `03_Python_Analysis/requirements.txt`

Install the Python dependencies from the repository root:

```bash
python -m pip install -r 03_Python_Analysis/requirements.txt
```

## Running the Python analysis
1. Open a terminal at the repository root.
2. Change directory to `03_Python_Analysis`.
3. Start Jupyter:

```bash
cd 03_Python_Analysis
jupyter lab
```

4. Run `Data_Analysis.ipynb` and `Forecasting_and_ML.ipynb`. Both notebooks load the shared cleaned dataset from `../02_Data_and_Model/DataCoSupplyChain_Cleaned.csv` and write generated charts and tables to their local `charts/` and `results/` folders.

`Data_Preparation.ipynb` is the source-to-cleaned preparation notebook. To rerun it, place the original course source file `DataCoSupplyChainDataset.csv` in `03_Python_Analysis/` before execution. The original raw source file is not included in this repository package; use only an approved local copy and do not publish personal or credential fields.

## Running SQL analysis
Open `02_Data_and_Model/DataCo_SupplyChain.db` with SQLite. Execute `01_SQL_Analysis/SupplyChain_Analysis.sql` against that database. The `results/` folder contains the query exports from the prepared analysis run. `DataCo_Model_SQLite.sql` documents the schema used to create the four-table model.

## Tableau dashboard
Open `04_Tableau/DataCo_Supply_Chain_Performance_Final.twbx` in Tableau Desktop. The published Tableau Public URL should be inserted here by the Project Team Leader after checking the final published view:

**Published dashboard URL:** [ADD THE OFFICIAL TABLEAU PUBLIC LINK]

## Main findings
- Completed net sales: 10.86 million in source monetary units.
- Completed orders: 21,716.
- Completed units: 126,624.
- Late-delivery rate: 57.31% of 62,897 eligible orders, excluding shipping-cancelled orders.
- Random Forest demand forecast benchmark: MAE 1.59 versus 2.29 for the 7-day seasonal-naive benchmark.
- Late-delivery risk model: ROC-AUC 0.744; precision 88.5%; recall 53.9% at the reported threshold.

## Limitations
- Historical data only; it ends on 31 January 2018.
- No known currency code is provided by the source.
- No supplier, purchase-order, stock-on-hand, BOM or production-capacity fields are available.
- The risk model supports prioritisation for manual review; it does not make operational decisions.
