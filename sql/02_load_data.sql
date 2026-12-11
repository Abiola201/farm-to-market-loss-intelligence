-- Run in psql, from the folder holding the CSVs (\copy reads from YOUR computer).
-- Load order matters: parents first.
\copy states               FROM 'states.csv'               WITH (FORMAT csv, HEADER true)
\copy markets              FROM 'markets.csv'              WITH (FORMAT csv, HEADER true)
\copy production           FROM 'production.csv'           WITH (FORMAT csv, HEADER true)
\copy aphlis_state_losses  FROM 'aphlis_state_losses.csv'  WITH (FORMAT csv, HEADER true)
\copy aphlis_stage_losses  FROM 'aphlis_stage_losses.csv'  WITH (FORMAT csv, HEADER true)
\copy fao_loss_records     FROM 'fao_loss_records.csv'     WITH (FORMAT csv, HEADER true)
\copy prices               FROM 'prices.csv'               WITH (FORMAT csv, HEADER true)
\copy fuel_prices          FROM 'fuel_prices.csv'          WITH (FORMAT csv, HEADER true)
