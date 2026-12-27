-- Five business questions, answered with SQL.

-- Q1: How many leads came from each source?
SELECT source, COUNT(*) AS leads
FROM contacts
GROUP BY source
ORDER BY leads DESC;

-- Q2: How many leads are in each pipeline stage?
SELECT stage, COUNT(*) AS leads
FROM contacts
GROUP BY stage
ORDER BY leads DESC;

-- Q3: Which sources actually produce won deals?
SELECT source, COUNT(*) AS won_deals
FROM contacts
WHERE stage = 'won'
GROUP BY source
ORDER BY won_deals DESC;

-- Q4: How many leads arrived per day?
SELECT created, COUNT(*) AS leads
FROM contacts
GROUP BY created
ORDER BY created;

-- Q5: What share of each source's leads got booked or won?
SELECT source,
       COUNT(*) AS total,
       SUM(CASE WHEN stage IN ('booked', 'won') THEN 1 ELSE 0 END) AS booked_or_won
FROM contacts
GROUP BY source
ORDER BY booked_or_won DESC;
