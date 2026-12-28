"""
test_analysis.py — pytest suite for the CRM analytics project.

Builds the real database from schema.sql + the sample CSVs and checks the
queries against values counted by hand from the sample data, so a broken
query or a bad seed row fails loudly instead of silently changing the
report. Run:  python3 -m pytest
"""
import sqlite3

import pytest

from analysis import build_db, load_queries, run_query


@pytest.fixture(scope="module")
def conn():
    return build_db()


@pytest.fixture(scope="module")
def queries():
    return {i: sql for i, (_, sql) in enumerate(load_queries(), 1)}


def test_all_ten_questions_present(queries):
    assert len(queries) == 10


def test_schema_has_three_related_tables(conn):
    tables = {
        row[0]
        for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type = 'table'"
        )
    }
    assert {"contacts", "opportunities", "activities"} <= tables


def test_foreign_keys_enforced(conn):
    with pytest.raises(sqlite3.IntegrityError):
        conn.execute(
            "INSERT INTO opportunities (contact_id, stage, source, created_date) "
            "VALUES (9999, 'new', 'Google', '2027-01-01')"
        )


def test_seed_row_counts(conn):
    counts = {
        t: conn.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
        for t in ("contacts", "opportunities", "activities")
    }
    assert counts == {"contacts": 12, "opportunities": 14, "activities": 23}


def test_leads_by_source(conn, queries):
    result = dict(run_query(conn, queries[1]))
    assert result == {"Google": 5, "Facebook": 3, "Referral": 2, "Instagram": 2}


def test_funnel_conversion(conn, queries):
    rows = run_query(conn, queries[6])
    reached = {stage: n for stage, n, _pct, _conv in rows}
    # 14 opportunities, 1 lost (outside the funnel) -> 13 enter at 'new'.
    assert reached == {"new": 13, "contacted": 9, "booked": 5, "won": 2}
    conversion = {stage: conv for stage, _n, _pct, conv in rows}
    assert conversion["contacted"] == pytest.approx(69.2)
    assert conversion["booked"] == pytest.approx(55.6)
    assert conversion["won"] == pytest.approx(40.0)


def test_stale_opportunities(conn, queries):
    rows = run_query(conn, queries[9])
    names = {row[0] for row in rows}
    assert names == {
        "Alpha Plumbing",
        "Delta HVAC",
        "Epsilon Salon",
        "Eta Fitness",
        "Lambda Cafe",
    }
    # Every flagged deal has been quiet at least 14 days...
    assert all(row[4] >= 14 for row in rows)
    # ...and Lambda Cafe has never had an activity logged at all.
    lam = next(row for row in rows if row[0] == "Lambda Cafe")
    assert lam[3] is None


def test_won_revenue_rank_and_share(conn, queries):
    rows = run_query(conn, queries[10])
    by_source = {row[0]: row for row in rows}
    assert by_source["Facebook"][2] == 7500.0
    assert by_source["Facebook"][3] == pytest.approx(80.2)
    assert by_source["Facebook"][4] == 1
    assert by_source["Google"][2] == 1850.0
    assert sum(row[2] for row in rows) == 9350.0
