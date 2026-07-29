# Deadline Impact Analysis: Project Duration & Budget Risk

## Overview

This project analyzes project data for a consulting firm (InsightEdge Consulting Group) to investigate why projects without due dates tend to run the longest.

It includes a relational database schema modeling the firm's clients, consultants, projects, time entries, invoicing, and payments; a set of SQL queries comparing project outcomes with vs. without a due date; and a Python script that runs those queries and visualizes the results.

## Business Case

**The Problem**
- Many projects do not have assigned due dates
- These projects are often the longest-running active ones
- Lack of deadlines leads to delays and low urgency

**Why It Matters**
- Long-running projects tie up time and resources
- Can increase overall project costs
- Limits the firm's ability to take on new work

**Opportunity for Improvement**
- Require due dates for all projects
- Use historical data to determine average project timelines
- Set realistic, data-driven deadlines by project type

**What Success Looks Like**
- Fewer long-running active projects
- Faster project completion times
- Better use of resources and improved accountability across teams

## Key Findings

- Projects without a due date run **162 days on average**, vs. **126 days** for projects with one — about 30% longer
- The longest and highest-budget projects are disproportionately the ones lacking deadlines (e.g., the top three longest-running projects, and the single largest budget at $220K, all have no due date)
- High-budget projects without deadlines carry increased cost risk

## Recommendations

- Require due dates for all projects before approval
- Assign a point person responsible for setting and managing long-running projects
- Create standardized timeline ranges by project type (short, medium, long) with built-in buffers
- Update systems and train teams to require due date fields going forward

## Repository Structure

```
.
├── README.md
├── InsightEdgeSQL.sql                 # Database schema + seed data
├── insightsearching.sql               # Standalone analysis queries
├── ProjectDueDateVisualizations.py    # Runs the queries and generates the charts below
├── graph1_top20_duration.png
├── graph2_avg_duration.png
└── graph3_budget_comparison.png
```

## Data Model

`InsightEdgeSQL.sql` defines and seeds a relational schema across 10 tables modeling the firm's core operations:

| Table | Purpose |
|---|---|
| `CLIENTS` | Client companies the firm consults for |
| `CONSULTANT` | Firm consultants and their billing (cost) rate |
| `SPECIALIZATION` | Available consulting specialties (e.g., Accounting, Marketing, Analytics) |
| `CONSULTANT_SPECIALIZATION` | Many-to-many link between consultants and their certified specialties |
| `PROJECT` | Client engagements, including budget, status, start/end dates |
| `PROJECT_ASSIGNMENT` | Which consultants are staffed on which projects, and at what allocation |
| `TIME_ENTRY` | Logged hours per consultant per project, billable or not |
| `INVOICE` | Client invoices generated per project |
| `INVOICE_LINE_ITEM` | Line-item detail tying invoices back to time entries |
| `PAYMENT` | Payments received against invoices |

The script is written to be re-runnable: it disables foreign key checks, drops tables in reverse dependency order, and recreates and reseeds everything on every run.

## Analysis Queries

`insightsearching.sql` contains the four core queries behind the analysis:

1. **Top 20 Projects by Duration** — ranks projects by length, computing duration to a fixed reference date for projects still missing an end date
2. **Average Duration by Due Date Group** — compares mean project duration for projects with vs. without a due date, with group counts
3. **Top 10 Open Projects by Budget** — highest-budget projects with no due date
4. **Top 10 Closed Projects by Budget** — highest-budget projects with a due date

## Visualizations

`ProjectDueDateVisualizations.py` runs these queries against the database and produces three charts, color-coded blue (has due date) vs. orange (no due date):

**Top 20 Longest Projects by Duration**
![Top 20 longest projects by duration](graph1_top20_duration.png)

**Average Project Duration: With vs. Without Due Date**
![Average project duration comparison](graph2_avg_duration.png)

**Budget Comparison: Top 10 Projects With vs. Without a Due Date**
![Budget comparison](graph3_budget_comparison.png)

## Setup

1. Install dependencies:
   ```bash
   pip install mysql-connector-python matplotlib numpy python-dotenv
   ```
2. Load the database schema and seed data:
   ```bash
   mysql -u <user> -p < InsightEdgeSQL.sql
   ```
3. Create a `.env` file in the project root (not committed to git) with your database credentials:
   ```
   DB_HOST=localhost
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=your_password
   DB_NAME=Revised_Insight_Edge_Consulting
   ```
4. Run the analysis:
   ```bash
   python ProjectDueDateVisualizations.py
   ```

Running the script regenerates the three PNG charts above in the working directory. The queries in `insightsearching.sql` can also be run directly against the database for ad hoc analysis.

## Tools & Technologies

- **MySQL** — relational schema, seed data, and analytical queries
- **Python** — `mysql-connector-python`, `matplotlib`, `numpy`, `python-dotenv`
