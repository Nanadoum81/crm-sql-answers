"""
analysis.py — load a CRM export into SQLite and answer business questions.

What this proves: the second half of API work is data work. Exports land as
CSV; decisions need answers. This script loads the CSV into a real SQL
database, then runs the five queries in queries.sql and prints the results.

Run:  python3 analysis.py
"""
import csv
import sqlite3

conn = sqlite3.connect(":memory:")
conn.execute("""
    CREATE TABLE contacts (
        name TEXT, source TEXT, stage TEXT, created TEXT
    )
""")

with open("sample_contacts.csv", newline="") as f:
    rows = list(csv.DictReader(f))
conn.executemany(
    "INSERT INTO contacts VALUES (:name, :source, :stage, :created)", rows
)
print(f"Loaded {len(rows)} contacts into SQLite\n")

with open("queries.sql") as f:
    queries = [q.strip() for q in f.read().split(";") if "SELECT" in q]

for i, query in enumerate(queries, 1):
    # The question is the comment line above each SELECT.
    comments = [l.replace("--", "").strip() for l in query.split("\n") if l.strip().startswith("--")]
    question = comments[-1] if comments else ""
    # queries.sql labels already carry "Q1:" etc. — don't print it twice.
    if question.startswith(f"Q{i}:"):
        question = question[len(f"Q{i}:"):].strip()
    print(f"Q{i}: {question}")
    for row in conn.execute(query):
        print(f"   {row}")
    print()
