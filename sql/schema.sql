-- PostgreSQL / Supabase schema used by the workflows.
-- Rebuilt from the queries in /workflows: every column they read or write is here.
CREATE TABLE IF NOT EXISTS companies (
  id                  SERIAL PRIMARY KEY,
  name                TEXT NOT NULL,
  clean_name          TEXT,
  domain              TEXT UNIQUE,
  website             TEXT,
  country             TEXT,
  city                TEXT,
  type                TEXT,
  priority            INT,
  description         TEXT,
  source_query        TEXT,
  search_tier         INT,
  search_cycle        INT,
  size_band           TEXT,                   -- large | medium | small | unknown
  is_large            BOOLEAN,
  stage               TEXT,                   -- scraped, qualified, people_found, inbox_only, contacted, replied, ...
  excluded            BOOLEAN NOT NULL DEFAULT FALSE,
  exclude_reason      TEXT,
  confidence          NUMERIC,
  qualify_note        TEXT,
  generic_email       TEXT,
  all_emails          TEXT,
  site_loaded         BOOLEAN,
  review_status       TEXT,
  reply_category      TEXT,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  qualified_at        TIMESTAMPTZ,
  people_searched_at  TIMESTAMPTZ,
  linkedin_searched_at TIMESTAMPTZ,
  last_reviewed_at    TIMESTAMPTZ,
  emailed_at          TIMESTAMPTZ,
  replied_at          TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS contacts (
  id               SERIAL PRIMARY KEY,
  company_id       INT NOT NULL REFERENCES companies(id),
  role_slot        TEXT NOT NULL,             -- primary | decision_maker | company_inbox | referral
  name             TEXT,
  title            TEXT,
  title_tier       INT,
  email            TEXT,
  email_source     TEXT,
  email_status     TEXT,
  is_generic       BOOLEAN DEFAULT FALSE,
  has_email        BOOLEAN,
  linkedin         TEXT,
  apollo_id        TEXT,
  status           TEXT,
  thread_id        TEXT,
  followups_sent   INT DEFAULT 0,
  last_emailed_at  TIMESTAMPTZ,
  meeting_date     TIMESTAMPTZ,
  referred_by      TEXT,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (company_id, role_slot)
);

CREATE TABLE IF NOT EXISTS email_log (
  id               SERIAL PRIMARY KEY,
  company_id       INT REFERENCES companies(id),
  kind             TEXT NOT NULL,             -- intro | referral | followup_1 | followup_2 | reply
  to_emails        TEXT,
  subject          TEXT,
  outlook_id       TEXT,
  conversation_id  TEXT,
  status           TEXT NOT NULL DEFAULT 'sent',
  is_test          BOOLEAN NOT NULL DEFAULT FALSE,
  sent_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS outreach_batch (
  id          SERIAL PRIMARY KEY,
  token       TEXT NOT NULL,
  items       JSONB NOT NULL,
  picks       JSONB,
  status      TEXT NOT NULL DEFAULT 'pending',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at  TIMESTAMPTZ NOT NULL,
  decided_at  TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS suppression_list (
  value       TEXT PRIMARY KEY,               -- email or domain, lower case
  kind        TEXT NOT NULL,                  -- email | domain
  reason      TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS apollo_credit_log (
  id          SERIAL PRIMARY KEY,
  contact_id  INT REFERENCES contacts(id),
  endpoint    TEXT,
  credits     INT NOT NULL DEFAULT 0,
  used_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS automation_errors (
  id             SERIAL PRIMARY KEY,
  workflow       TEXT,
  node           TEXT,
  message        TEXT,
  execution_url  TEXT,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
