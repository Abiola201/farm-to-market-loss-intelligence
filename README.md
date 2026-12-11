# Farm-to-Market Loss Intelligence: Nigerian Cereals

![Logo](images/Farm_to_Market_Logo.png)

**Where is food lost between the Nigerian farm and the market, and what are those losses worth?**
A PostgreSQL analysis and 4-page Power BI dashboard on maize, rice, sorghum and millet, built entirely from public data.

## Executive Summary

Nigeria's four main cereals lose an estimated **12.8%** of their harvest on average between field and market, worth about **₦1,055 billion** in 2021 at wholesale prices.

- **Production:** 28.34 million tonnes in 2024, up 8.1% from 2014. Rice grew 36.5%; sorghum fell 5.6% and millet 16.0%.
- **Highest loss:** maize loses 17.5% (sorghum 12.3%, rice 11.7%, millet 9.8%) and accounts for 53% of the 4.23 million tonnes lost in 2021.
- **Biggest stage:** harvesting and field drying is the largest modelled loss for all four crops (3.5% to 6.4%).
- **Storage:** 46 of 121 field loss measurements come from storage. Median loss was 0.5% in improved bags (5 records) against 8.5% in granaries and 10.0% in rooms. Samples are small, so this is a signal, not proof.
- **Prices:** in 2022 retail (₦240.0/kg) was only 5.4% above wholesale (₦227.7/kg).
- **Potential savings:** a 20% reduction in losses could be worth about ₦211 billion a year.

![Overview](images/Overview%20farm%20to%20market.png)
![Where Losses Happen](images/Where%20Losses%20Happen.png)
![Prices and Transport](images/Price%20%26%20Transport.png)
![Economic Impact](images/Economic%20Impact.png)

## Project Overview

The project follows four cereals from production to price and answers ten questions: production, loss rates, causes, stages, storage, transport and fuel costs, farmgate/wholesale/retail prices, economic loss, change over time, and ways to reduce losses. No transport or storage records were invented; where the data does not exist, the dashboard says so.

**Tools:** PostgreSQL 16 and pgAdmin 4, Power BI Desktop (DAX, what-if parameter), Excel-readable CSV tables.
**Dashboard preview:** [View the full dashboard PDF](dashboard/Farm-to-Market%20Loss%20Intelligence.pdf).

## Data Sources

| Source | Used for | Main limit |
| --- | --- | --- |
| FAOSTAT crops production | National production, 2014 to 2024 | National only; recent years partly estimated |
| APHLIS | Modelled post-harvest losses by stage and by state (2021, 2022) | Modelled, not measured; transport to market and market storage set to 0 |
| FAO Food Loss and Waste Database | 548 Nigerian cereal records (121 field, survey or literature records from 14 sources) | Only 32 records state a cause |
| WFP food prices and markets | Retail and wholesale cereal prices, 118 markets | Wholesale ends in 2023; mixed units |
| Fuel prices (from the WFP file) | Petrol and diesel as a transport-cost proxy | Four zones only; no 2024 petrol data |

## Data Cleaning & Transformation

Raw downloads were reshaped into eight clean tables. Every step is recorded in [`data/cleaning_log.csv`](data/cleaning_log.csv).

**Prices:** 91,216 rows cut to 18,444 cereal rows; bag and pack prices converted to naira and US dollars per kg; 574 doubtful millet rows flagged.

**APHLIS state losses:** wide layout turned into one row per state, crop and year; empty crops dropped; zero values flagged.

**FAO loss records:** 31,465 world rows cut to 548 Nigerian cereal rows; each row labelled modelled or field evidence; rows with a stated cause flagged.


## Analysis

- **SQL:** one query block per question in [`sql/analysis.sql`](sql/analysis.sql), using medians for prices and field-study records only for causes, stages and storage.
- **Power BI:** a small star-style model (crop, year and state dimensions), DAX measures for production, loss, loss value, price premium and fuel, and a what-if slider for a loss-reduction target.

## Recommendations

1. Target maize first with drying and household-storage support.
2. Promote and test improved storage bags; confirm with larger trials before scaling.
3. Support harvest timing, field drying and threshing.
4. Prioritise the highest-loss states (Niger, Kaduna, Taraba, Bauchi, Gombe).
5. Measure transport and market-storage losses in the field, because APHLIS assumes zero.
6. Collect farmgate prices, freight costs and prices for states with no wholesale data.

## Limitations

- Loss figures are APHLIS **modelled estimates**, not field measurements. The fall from 4.23 million tonnes (2021) to 2.96 million (2022) reflects model inputs and is not an improvement.
- Production is national only; state views use loss tonnes as a proxy.
- Field evidence is thin: 121 measurements from 14 sources (rice 63, maize 40, sorghum 12, millet 6).
- Prices are medians across markets, not like-for-like mark-ups. Rice value is indicative (paddy-equivalent loss, milled-rice price).
- Fuel prices are a proxy for transport cost; no freight, farmgate or distance data exist.

Full write-up: [`Farm-to-Market Loss Intelligence Nigerian Cereals - Case Study.docx`](docs/Farm-to-Market%20Loss%20Intelligence%20Nigerian%20Cereals%20-%20Case%20Study.docx).

## Repository Structure

```text
farm-to-market-loss-intelligence/
│
├── README.md
│
├── data/
│   ├── Farm_to_Market_Cleaned_Data (1).xlsx
│   ├── aphlis_stage_losses.csv
│   ├── aphlis_state_losses.csv
│   ├── cleaning_log.csv
│   ├── fao_loss_records.csv
│   ├── fuel_prices.csv
│   ├── markets.csv
│   ├── prices.csv
│   ├── production.csv
│   └── states.csv
│
├── dashboard/
│   ├── Farm-to-Market Loss Intelligence.pbix
│   ├── Farm-to-Market Loss Intelligence.pdf
│   └── Farm_to_Market_Green_Dashboard.json
│
├── docs/
│   └── Farm-to-Market Loss Intelligence Nigerian Cereals - Case Study.docx
│
├── images/
│   ├── Economic Impact.png
│   ├── Overview farm to market.png
│   ├── Price & Transport.png
│   └── Where Losses Happen.png
│
└── sql/
    ├── create_tables.sql
    ├── load_data.sql
    ├── verify.sql
    └── analysis.sql
```

## How to Reproduce

### Requirements
- PostgreSQL 16
- pgAdmin 4 or PostgreSQL command-line tools (`psql`)
- Power BI Desktop

### Steps

1. Clone or download this repository.
2. Create a PostgreSQL database named `farm_to_market`.
3. Open a terminal in the repository's `sql` folder.
4. Run the table creation script:

   ```bash
   psql -d farm_to_market -f create_tables.sql
   ```

5. Load the CSV datasets:

   ```bash
   psql -d farm_to_market -f load_data.sql
   ```

6. Verify the imported records:

   ```bash
   psql -d farm_to_market -f verify.sql
   ```

7. Open `analysis.sql` in pgAdmin and run each query block separately.

8. Open `dashboard/Farm-to-Market Loss Intelligence.pbix` in Power BI Desktop. The data is stored in the file. To refresh from your own database, configure the data source to connect to `farm_to_market`.

**Important:** The `create_tables.sql` script drops existing project tables before recreating them. Back up any data you need before running it.


## Author

Abiola Damilola Mercy · [GitHub: Abiola201](https://github.com/Abiola201)
