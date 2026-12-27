# CRM Answers with SQL

Exports land as CSV. Decisions need answers. This project loads a CRM
contacts export into SQLite with Python and answers five real business
questions with SQL: leads per source, leads per pipeline stage, which
sources produce won deals, leads per day, and booked-or-won share per source.

Files: `analysis.py` (loads the CSV, runs the queries), `queries.sql`
(the five questions, each commented in plain English), `sample_contacts.csv`
(sample data with fake businesses — swap in a real export and it just works).

Run: `python3 analysis.py`

Skills shown: SQL (SELECT, WHERE, GROUP BY, CASE), Python + sqlite3,
turning raw exports into decisions.
