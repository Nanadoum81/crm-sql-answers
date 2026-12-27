# CRM Answers with SQL

Exports land as CSV. Decisions need answers. This project loads a CRM
contacts export into SQLite with Python and answers five real business
questions with SQL: leads per source, leads per pipeline stage, which
sources produce won deals, leads per day, and booked-or-won share per source.

Files: `analysis.py` (loads the CSV, runs the queries), `queries.sql`
(the five questions, each commented in plain English), `sample_contacts.csv`
(sample data with fake businesses — swap in a real export and it just works).

Run: `python3 analysis.py`

## Sample output (on the sample data)

```text
Loaded 12 contacts into SQLite

Q1: How many leads came from each source?
   ('Google', 5)
   ('Facebook', 3)
   ('Referral', 2)
   ('Instagram', 2)

Q2: How many leads are in each pipeline stage?
   ('new', 4)
   ('contacted', 3)
   ('won', 2)
   ('booked', 2)
   ('lost', 1)

Q3: Which sources actually produce won deals?
   ('Google', 1)
   ('Facebook', 1)

Q4: How many leads arrived per day?
   ('2026-12-21', 2)
   ('2026-12-22', 2)
   ('2026-12-23', 2)
   ('2026-12-24', 2)
   ('2026-12-25', 2)
   ('2026-12-26', 2)

Q5: What share of each source's leads got booked or won?
   ('Google', 5, 2)
   ('Instagram', 2, 1)
   ('Facebook', 3, 1)
   ('Referral', 2, 0)
```

Skills shown: SQL (SELECT, WHERE, GROUP BY, CASE), Python + sqlite3,
turning raw exports into decisions.
