-- Ten business questions, answered with SQL.
-- The pipeline stage lives on the opportunity, not the contact, because
-- one contact can have several deals over time.
-- Queries that need "today" use the :as_of parameter (the export's
-- snapshot date), bound by the runner in analysis.py.

-- Q1: How many leads came from each source?
SELECT source, COUNT(*) AS leads
FROM contacts
GROUP BY source
ORDER BY leads DESC;

-- Q2: How many opportunities are in each pipeline stage?
SELECT stage, COUNT(*) AS opportunities
FROM opportunities
GROUP BY stage
ORDER BY opportunities DESC;

-- Q3: Which sources actually produce won deals?
SELECT source, COUNT(*) AS won_deals
FROM opportunities
WHERE stage = 'won'
GROUP BY source
ORDER BY won_deals DESC;

-- Q4: How many leads arrived per day?
SELECT created_date, COUNT(*) AS leads
FROM contacts
GROUP BY created_date
ORDER BY created_date;

-- Q5: What share of each source's opportunities got booked or won?
SELECT source,
       COUNT(*) AS total,
       SUM(CASE WHEN stage IN ('booked', 'won') THEN 1 ELSE 0 END) AS booked_or_won,
       ROUND(100.0 * SUM(CASE WHEN stage IN ('booked', 'won') THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_booked_or_won
FROM opportunities
GROUP BY source
ORDER BY booked_or_won DESC;

-- Q6: What share of opportunities reach each funnel stage?
WITH funnel AS (
    SELECT CASE stage
               WHEN 'new' THEN 1
               WHEN 'contacted' THEN 2
               WHEN 'booked' THEN 3
               WHEN 'won' THEN 4
           END AS stage_rank
    FROM opportunities
    WHERE stage != 'lost'
),
stages (stage, stage_rank) AS (
    VALUES ('new', 1), ('contacted', 2), ('booked', 3), ('won', 4)
),
reached AS (
    SELECT s.stage,
           s.stage_rank,
           (SELECT COUNT(*) FROM funnel f WHERE f.stage_rank >= s.stage_rank) AS reached
    FROM stages s
)
SELECT r.stage,
       r.reached,
       ROUND(100.0 * r.reached / (SELECT COUNT(*) FROM funnel), 1) AS pct_of_opportunities,
       ROUND(100.0 * r.reached / prev.reached, 1) AS conversion_from_previous_pct
FROM reached r
LEFT JOIN reached prev ON prev.stage_rank = r.stage_rank - 1
ORDER BY r.stage_rank;

-- Q7: How much revenue has each source won, and how much is still in play?
SELECT source,
       SUM(CASE WHEN stage = 'won' THEN 1 ELSE 0 END) AS won_deals,
       COALESCE(SUM(CASE WHEN stage = 'won' THEN value END), 0) AS won_revenue,
       COALESCE(SUM(CASE WHEN stage NOT IN ('won', 'lost') THEN value END), 0) AS open_pipeline
FROM opportunities
GROUP BY source
ORDER BY won_revenue DESC, source;

-- Q8: How many days do opportunities spend in the pipeline?
SELECT CASE WHEN closed_date IS NOT NULL THEN stage ELSE 'open' END AS outcome,
       COUNT(*) AS opportunities,
       ROUND(AVG(julianday(COALESCE(closed_date, :as_of)) - julianday(created_date)), 1) AS avg_days_in_pipeline
FROM opportunities
GROUP BY outcome
ORDER BY avg_days_in_pipeline;

-- Q9 (uses a CTE): Which open opportunities have gone stale, with no activity in 14 or more days?
WITH last_activity AS (
    SELECT contact_id, MAX(activity_date) AS last_date
    FROM activities
    GROUP BY contact_id
)
SELECT c.name,
       o.stage,
       o.value,
       la.last_date AS last_activity,
       CAST(julianday(:as_of) - julianday(COALESCE(la.last_date, o.created_date)) AS INTEGER) AS days_quiet
FROM opportunities o
JOIN contacts c ON c.contact_id = o.contact_id
LEFT JOIN last_activity la ON la.contact_id = o.contact_id
WHERE o.closed_date IS NULL
  AND (la.last_date IS NULL OR la.last_date < date(:as_of, '-14 days'))
ORDER BY days_quiet DESC;

-- Q10 (uses a window function): How does each source's won revenue rank, and what share of total won revenue is it?
SELECT source,
       COUNT(*) AS won_deals,
       SUM(value) AS won_revenue,
       ROUND(100.0 * SUM(value) / SUM(SUM(value)) OVER (), 1) AS pct_of_total_won_revenue,
       RANK() OVER (ORDER BY SUM(value) DESC) AS revenue_rank
FROM opportunities
WHERE stage = 'won'
GROUP BY source
ORDER BY won_revenue DESC;
