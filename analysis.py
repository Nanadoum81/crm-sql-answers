"""
analysis.py — load a CRM export into SQLite and answer business questions.

What this proves: the second half of API work is data work. Exports land as
CSV; decisions need answers. This project models the export as a small
relational database — contacts own opportunities and activities — loads it
into SQLite, then runs the queries in queries.sql and prints the results.

Run:  python3 analysis.py
"""
import csv
import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

# The sample export is a snapshot. "Today" for age and staleness math is
# the snapshot date, not the wall clock, so results are reproducible.
# Point AS_OF at the real export date when running live data.
AS_OF = "2027-01-15"

TABLES = ("contacts", "opportunities", "activities")


def build_db():
    """Create an in-memory SQLite database from schema.sql + the CSVs."""
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript((BASE_DIR / "schema.sql").read_text())
    for table in TABLES:
        with open(BASE_DIR / f"sample_{table}.csv", newline="") as f:
            rows = list(csv.DictReader(f))
        for row in rows:
            # An empty CSV field means "no value" -> SQL NULL
            # (e.g. an open opportunity has no closed_date).
            for key, value in row.items():
                if value == "":
                    row[key] = None
        columns = ", ".join(rows[0].keys())
        marks = ", ".join(f":{key}" for key in rows[0])
        conn.executemany(f"INSERT INTO {table} ({columns}) VALUES ({marks})", rows)
    return conn


def load_queries():
    """Split queries.sql into (question, sql) pairs, in file order."""
    parsed = []
    for chunk in (BASE_DIR / "queries.sql").read_text().split(";"):
        if "SELECT" not in chunk:
            continue
        comments = [
            line.replace("--", "").strip()
            for line in chunk.split("\n")
            if line.strip().startswith("--")
        ]
        question = comments[-1] if comments else ""
        parsed.append((question, chunk.strip()))
    return parsed


def run_query(conn, sql):
    """Run one query, binding the :as_of snapshot date when it asks for it."""
    if ":as_of" in sql:
        return conn.execute(sql, {"as_of": AS_OF}).fetchall()
    return conn.execute(sql).fetchall()


def main():
    conn = build_db()
    counts = {
        table: conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        for table in TABLES
    }
    print(
        "Loaded {contacts} contacts, {opportunities} opportunities, "
        "{activities} activities into SQLite\n".format(**counts)
    )
    for i, (question, sql) in enumerate(load_queries(), 1):
        # queries.sql labels already carry "Q1:" etc. — don't print it twice.
        label = question
        if label.startswith(f"Q{i}"):
            label = label[len(f"Q{i}"):].lstrip()
            if label.startswith(":"):
                label = label[1:].lstrip()
        print(f"Q{i}: {label}")
        for row in run_query(conn, sql):
            print(f"   {row}")
        print()


if __name__ == "__main__":
    main()
