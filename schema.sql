-- schema.sql — relational schema for the CRM analytics project.
--
-- Three tables. A contact (lead) owns opportunities (deals in the
-- pipeline) and activities (calls, emails, texts, meetings, notes).
-- Foreign keys keep every opportunity and activity attached to a real
-- contact, and CHECK constraints keep stage/type values honest.

CREATE TABLE contacts (
    contact_id   INTEGER PRIMARY KEY,
    name         TEXT NOT NULL,
    source       TEXT NOT NULL,   -- where the lead came from
    created_date TEXT NOT NULL    -- ISO date (YYYY-MM-DD) the lead arrived
);

CREATE TABLE opportunities (
    opportunity_id INTEGER PRIMARY KEY,
    contact_id     INTEGER NOT NULL REFERENCES contacts (contact_id),
    stage          TEXT NOT NULL
                   CHECK (stage IN ('new', 'contacted', 'booked', 'won', 'lost')),
    value          REAL NOT NULL DEFAULT 0,  -- estimated deal size, dollars
    source         TEXT NOT NULL,            -- source that produced this deal
    created_date   TEXT NOT NULL,
    closed_date    TEXT                      -- NULL while the deal is open
);

CREATE TABLE activities (
    activity_id   INTEGER PRIMARY KEY,
    contact_id    INTEGER NOT NULL REFERENCES contacts (contact_id),
    type          TEXT NOT NULL
                  CHECK (type IN ('call', 'email', 'text', 'meeting', 'note')),
    activity_date TEXT NOT NULL
);

CREATE INDEX idx_opportunities_contact ON opportunities (contact_id);
CREATE INDEX idx_activities_contact    ON activities (contact_id);
