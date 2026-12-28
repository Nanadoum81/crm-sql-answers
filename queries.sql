-- Business questions, answered with SQL.
-- The pipeline stage lives on the opportunity, not the contact, because
-- one contact can have several deals over time.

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
