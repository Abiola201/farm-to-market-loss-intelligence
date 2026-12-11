```sql
-- Farm-to-Market Loss Intelligence
-- Run this script from the sql folder using psql.
-- CSV files are stored in the ../data folder.

\copy states               FROM '../data/states.csv'               WITH (FORMAT csv, HEADER true)
\copy markets              FROM '../data/markets.csv'              WITH (FORMAT csv, HEADER true)
\copy production           FROM '../data/production.csv'           WITH (FORMAT csv, HEADER true)
\copy aphlis_state_losses  FROM '../data/aphlis_state_losses.csv'  WITH (FORMAT csv, HEADER true)
\copy aphlis_stage_losses  FROM '../data/aphlis_stage_losses.csv'  WITH (FORMAT csv, HEADER true)
\copy fao_loss_records     FROM '../data/fao_loss_records.csv'     WITH (FORMAT csv, HEADER true)
\copy prices               FROM '../data/prices.csv'               WITH (FORMAT csv, HEADER true)
\copy fuel_prices          FROM '../data/fuel_prices.csv'          WITH (FORMAT csv, HEADER true)
```
