SELECT 'states' t, COUNT(*) n, 37 expected FROM states UNION ALL
SELECT 'markets', COUNT(*), 118 FROM markets UNION ALL
SELECT 'production', COUNT(*), 44 FROM production UNION ALL
SELECT 'aphlis_state_losses', COUNT(*), 296 FROM aphlis_state_losses UNION ALL
SELECT 'aphlis_stage_losses', COUNT(*), 32 FROM aphlis_stage_losses UNION ALL
SELECT 'fao_loss_records', COUNT(*), 548 FROM fao_loss_records UNION ALL
SELECT 'prices', COUNT(*), 18444 FROM prices UNION ALL
SELECT 'fuel_prices', COUNT(*), 3166 FROM fuel_prices;
