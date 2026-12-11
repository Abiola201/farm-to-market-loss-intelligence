-- Farm-to-Market Loss Intelligence: analysis queries (one block per question)
-- Run each block separately in pgAdmin (select it, press F5).

-- ===== Q1. Production by crop (national, FAOSTAT) =====
-- 1a. Latest year and change since 2014
SELECT crop,
       MAX(production_t) FILTER (WHERE year = 2014) AS prod_2014_t,
       MAX(production_t) FILTER (WHERE year = 2024) AS prod_2024_t,
       ROUND((MAX(production_t) FILTER (WHERE year = 2024) /
              MAX(production_t) FILTER (WHERE year = 2014) - 1) * 100, 1) AS change_pct
FROM production GROUP BY crop ORDER BY prod_2024_t DESC;

-- 1b. Which states carry the most cereal loss (APHLIS tonnes, a proxy for where the crop is)
SELECT s.zone, a.state, SUM(a.loss_t) AS loss_t_2yr
FROM aphlis_state_losses a JOIN states s USING (state)
GROUP BY s.zone, a.state ORDER BY loss_t_2yr DESC LIMIT 10;

-- ===== Q2. Loss rates by crop (APHLIS, 2021, whole chain) =====
SELECT crop, MAX(crop_total_loss_pct) AS total_loss_pct
FROM aphlis_stage_losses GROUP BY crop ORDER BY total_loss_pct DESC;

-- ===== Q3. Causes reported in field studies =====
SELECT commodity, cause_of_loss, COUNT(*) AS records, ROUND(AVG(loss_pct),2) AS avg_loss_pct
FROM fao_loss_records
WHERE evidence_type <> 'Modelled estimate' AND has_cause
GROUP BY commodity, cause_of_loss ORDER BY records DESC, commodity LIMIT 15;

-- ===== Q4. Where in the chain losses occur =====
-- 4a. APHLIS stage losses (each applies to what remains after the previous stage)
SELECT stage_order, stage,
       ROUND(AVG(loss_pct),2) AS avg_loss_pct_across_crops,
       ROUND(MAX(loss_pct) FILTER (WHERE crop='Maize'),2) AS maize,
       ROUND(MAX(loss_pct) FILTER (WHERE crop='Rice'),2) AS rice,
       ROUND(MAX(loss_pct) FILTER (WHERE crop='Sorghum'),2) AS sorghum,
       ROUND(MAX(loss_pct) FILTER (WHERE crop='Millet'),2) AS millet
FROM aphlis_stage_losses GROUP BY stage_order, stage ORDER BY stage_order;

-- 4b. Field-study records by stage (count and median loss)
SELECT food_supply_stage, COUNT(*) AS records,
       ROUND(percentile_cont(0.5) WITHIN GROUP (ORDER BY loss_pct)::numeric,2) AS median_loss_pct,
       ROUND(MIN(loss_pct),2) AS min_pct, ROUND(MAX(loss_pct),2) AS max_pct
FROM fao_loss_records WHERE evidence_type <> 'Modelled estimate'
GROUP BY food_supply_stage ORDER BY records DESC;

-- ===== Q5. Storage and losses (field studies) =====
SELECT commodity, treatment, COUNT(*) AS records, ROUND(AVG(loss_pct),2) AS avg_loss_pct
FROM fao_loss_records
WHERE evidence_type <> 'Modelled estimate' AND food_supply_stage = 'Storage'
GROUP BY commodity, treatment ORDER BY commodity, avg_loss_pct DESC;

-- ===== Q6. Fuel prices (transport cost context) =====
SELECT s.zone, f.fuel_type, f.year, ROUND(AVG(f.price_ngn_per_litre),1) AS avg_ngn_per_litre, COUNT(*) AS obs
FROM fuel_prices f JOIN states s USING (state)
WHERE f.year IN (2019, 2022) AND f.fuel_type = 'Petrol'
GROUP BY s.zone, f.fuel_type, f.year ORDER BY f.year, s.zone;

-- ===== Q7. Wholesale vs retail price (per kg), by crop and year =====
SELECT crop, year,
       ROUND(percentile_cont(0.5) WITHIN GROUP (ORDER BY price_ngn_per_kg) FILTER (WHERE price_type='Wholesale')::numeric,1) AS wholesale_med,
       ROUND(percentile_cont(0.5) WITHIN GROUP (ORDER BY price_ngn_per_kg) FILTER (WHERE price_type='Retail')::numeric,1)    AS retail_med
FROM prices WHERE unit_check='OK' AND year BETWEEN 2014 AND 2022
GROUP BY crop, year ORDER BY crop, year;

-- ===== Q8. Estimated economic value of cereal losses =====
-- loss tonnes x national median WHOLESALE price per kg for that year (naira).
-- Rice price is milled-local, loss is paddy-equivalent: treat as indicative.
WITH wp AS (
  SELECT crop, year, percentile_cont(0.5) WITHIN GROUP (ORDER BY price_ngn_per_kg) AS ngn_kg
  FROM prices WHERE price_type='Wholesale' AND unit_check='OK' AND year IN (2021,2022)
  GROUP BY crop, year)
SELECT a.year, a.crop, ROUND(SUM(a.loss_t)) AS loss_t, ROUND(wp.ngn_kg::numeric,1) AS ngn_per_kg,
       ROUND((SUM(a.loss_t) * 1000 * wp.ngn_kg / 1e9)::numeric, 1) AS loss_value_billion_ngn
FROM aphlis_state_losses a JOIN wp USING (crop, year)
GROUP BY a.year, a.crop, wp.ngn_kg ORDER BY a.year, loss_value_billion_ngn DESC;

-- ===== Q9. Production, price and loss over time =====
SELECT p.crop, p.year, p.production_t,
       ROUND(percentile_cont(0.5) WITHIN GROUP (ORDER BY pr.price_ngn_per_kg)::numeric,1) AS wholesale_ngn_kg
FROM production p
LEFT JOIN prices pr ON pr.crop=p.crop AND pr.year=p.year AND pr.price_type='Wholesale' AND pr.unit_check='OK'
GROUP BY p.crop, p.year, p.production_t ORDER BY p.crop, p.year;

-- ===== Q10. Scenario: value saved if each crop's loss fell by 20% (2021 prices) =====
WITH wp AS (
  SELECT crop, percentile_cont(0.5) WITHIN GROUP (ORDER BY price_ngn_per_kg) AS ngn_kg
  FROM prices WHERE price_type='Wholesale' AND unit_check='OK' AND year = 2021 GROUP BY crop)
SELECT a.crop, ROUND(SUM(a.loss_t)) AS loss_t_2021,
       ROUND(SUM(a.loss_t) * 0.20) AS saved_t_if_cut_20pct,
       ROUND((SUM(a.loss_t) * 0.20 * 1000 * wp.ngn_kg / 1e9)::numeric, 1) AS saved_billion_ngn
FROM aphlis_state_losses a JOIN wp USING (crop)
WHERE a.year = 2021 GROUP BY a.crop, wp.ngn_kg ORDER BY saved_billion_ngn DESC;
