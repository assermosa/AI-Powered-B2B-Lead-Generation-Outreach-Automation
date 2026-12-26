# AI-Powered B2B Lead Generation & Outreach Automation

An n8n system that finds companies, picks the right contact, sends approved outreach emails, follows up, and sorts the replies with an LLM. I built it for a landscape architecture studio.

Names, emails, IDs and links have been replaced with placeholders. No credentials or lead data are included.

## How it works

```mermaid
flowchart TD
    A[01 Discovery<br/>Brave Search] --> B[02 Size filter<br/>Apollo]
    B --> C[03 Enrichment<br/>website + Gemini]
    C --> D[04 People discovery<br/>Apollo]
    D -->|nobody found| E[05 LinkedIn fallback<br/>Brave + Gemini]
    D --> F[06 Email finder<br/>Apollo, daily budget]
    E --> F
    F --> G[07 Outreach<br/>approval link on Telegram]
    G --> H{08 Reviewer approves}
    H -->|yes| I[Send from Outlook]
    I -->|no reply after 4 and 10 days| G
    I -->|reply| J[10 Reply handler<br/>Gemini]
    J --> K[Draft reply]
    J --> L[Calendar event + Teams link]
```

All workflows share one PostgreSQL (Supabase) database.

## Workflows

| File | What it does |
|---|---|
| `01-discovery` | Searches for companies and saves new domains, only when the queue is low |
| `02-size-filter` | Checks company size and removes small companies |
| `03-enrichment` | Reads each website, picks the best inbox, and qualifies the company with Gemini |
| `04-people-discovery` | Finds one person per company, by job title tiers |
| `05-linkedin-fallback` | Looks for a person through public search results when Apollo finds nobody |
| `06-email-finder` | Gets emails while spreading the monthly Apollo credits over the days left |
| `07-outreach` | Prepares new emails and due follow-ups, then sends the approval link |
| `08-approval-and-send` | Shows the approval page and sends only the emails that were ticked |
| `09-sheet-sync` | Copies the leads to Google Sheets |
| `10-reply-handler` | Sorts replies into 11 categories, drafts answers and creates meetings |
| `11-daily-monitoring` | Logs daily numbers and sends a summary |
| `12-error-alerts` | Sends an alert and logs the error when a workflow fails |

## Safety rules

- **Human approval:** no outreach email is sent without a tick on the approval page. AI replies are saved as drafts.
- **One-time links:** each approval link has a random token, expires after 8 hours, and works once.
- **Daily limit:** 10 emails a day in the first week, then 20.
- **Opt-outs:** unsubscribed and bounced addresses go to a suppression list.
- **Follow-ups:** two at most, and they stop when the company replies.

## Tech stack

n8n, Google Gemini, PostgreSQL (Supabase), Apollo API, Brave Search API, Microsoft Outlook and Teams, Telegram, Google Sheets, JavaScript, SQL

## Setup

1. Run `sql/schema.sql` on a PostgreSQL or Supabase database.
2. Import the files in `workflows/` into n8n.
3. Add your credentials in n8n: Postgres, Gemini, Apollo, Brave Search, Outlook, Telegram and Google Sheets.
4. Replace the placeholders: `REVIEWER_1_CHAT_ID`, `REVIEWER_2_CHAT_ID`, `YOUR_GOOGLE_SHEET_ID`, `YOUR_CALENDAR_ID`, `YOUR-N8N-HOST`, the `example.com` addresses and the sender name.
5. Set `12-error-alerts` as the error workflow for the others.
6. In the `Settings` node of `07-outreach`, change `test_to` to your own email and test the flow. While it is set, every email goes only to that address. Empty it to go live.

`sql/schema.sql` was rebuilt from the queries in the workflows, so column types may differ from the original database.

## Author

Asser Mosa: [LinkedIn](https://www.linkedin.com/in/assermosa/) | [GitHub](https://github.com/assermosa)
