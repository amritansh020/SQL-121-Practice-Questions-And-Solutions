# 121 SQL Practice Questions, Solved (MySQL 8)

A collection of **121 SQL interview-style questions** with worked solutions, covering everything from basic aggregation to window functions, recursive CTEs, cohort analysis and islands-and-gaps problems. Every question has a runnable table setup and a query tested against the expected output.

## What's inside

| Folder | Questions | Level | Main focus |
|---|---|---|---|
| `assignment_1_window_functions/` | 30 | Easy to Hard | Ranking, running totals, `LAG` / `LEAD`, `NTILE`, window frames, streaks |
| `assignment_2_joins_subqueries/` | 30 | Easy to Medium | Joins, anti-joins, correlated subqueries, `EXISTS`, set operations, pivots |
| `assignment_3_analytics/` | 30 | Medium to Hard | Retention, funnels, sessions, cohorts, RFM, hierarchies, date gaps |
| `easy/` | 4 | Easy | `GROUP BY`, `CASE`, window functions |
| `medium/` | 18 | Medium | Time windows, overlaps, rolling averages, consecutive months |
| `hard/` | 9 | Hard | Trees, deduplication of retries, recovery patterns, purchase gaps |
| **Total** | **121** | | |

## Topics covered

- **Window functions:** `RANK`, `DENSE_RANK`, `ROW_NUMBER`, `LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`, `NTILE`, `PERCENT_RANK`, `CUME_DIST`, and `ROWS` vs `RANGE` frames
- **Aggregation patterns:** conditional aggregation, manual pivots with `CASE`, `GROUP_CONCAT`, `HAVING`
- **Joins and subqueries:** self-joins, `LEFT JOIN ... IS NULL`, `NOT EXISTS`, correlated subqueries, `> ANY` / `> ALL`
- **Set operations:** `UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT` (and `JOIN`-based alternatives for older MySQL)
- **Recursive CTEs:** date series, missing IDs, org hierarchies
- **Analytics problems:** customer retention, conversion funnels, session detection, cohort tables, RFM segmentation, first-touch attribution, price elasticity
- **Islands and gaps:** consecutive login streaks, active periods, consecutive price increases
- **Time-based logic:** rolling windows, overlapping bookings, consecutive months, week-over-week growth

## Repository structure

```
.
├── README.md
├── assignment_1_window_functions/
│   ├── setup.sql
│   └── solutions.sql
├── assignment_2_joins_subqueries/
│   ├── setup.sql
│   └── solutions.sql
├── assignment_3_analytics/
│   ├── setup.sql
│   └── solutions.sql
├── easy/
│   ├── setup.sql
│   └── solutions.sql
├── medium/
│   ├── setup.sql
│   └── solutions.sql
└── hard/
    ├── setup.sql
    └── solutions.sql
```

## How to run

1. **Use MySQL 8.0 or newer.** Window functions and `WITH RECURSIVE` are not available in older versions. Check with `SELECT VERSION();`.
2. **Run the setup script first.** Each folder's `setup.sql` creates its database and tables and inserts the sample data. It starts each table with `DROP TABLE IF EXISTS`, so it is safe to run again.
3. **Run the solutions.** Open `solutions.sql` and run one query at a time, because the file holds many queries.

Each solution is written with a short comment above it explaining the approach, so the logic is easy to follow.

## Notes on the original problem sets

While solving, I checked every query against its expected output. In a few places the published expected output did not match its own sample data. Those are the cases where my result differs, and the reason is noted next to the query.

| Question | What differs |
|---|---|
| Assignment 3, Q1 (retention) | March retention is 2 of 2 (100.00%), not 1 of 2, because both March customers also bought in February |
| Assignment 3, Q5 (bought together) | Bread and Butter appear together in 3 orders, not 4 |
| Assignment 3, Q8 (suspicious transactions) | The standard deviation shown in the file matches neither the population nor the sample formula, so its flagged row is not reproducible |
| Assignment 3, Q12 (inactive customers) | The expected days only work with a current date of 2024-03-31, not 2024-03-01 |
| Medium, Q11 (never interacted) | 11 pairs qualify, not 10, because users 102 and 103 never interacted |
| Medium, Q14 (delivery windows) | The afternoon average is 92.50 minutes, not 105 |
| Hard, Q6 (stock recovery) | The second AAPL average is 143.00, not 142.33 |

Two table-name problems in the hard-level setup were also fixed: Q1 used the wrong schema name, and Q3 and Q4 both defined a table called `users`. Q3's is `trip_users` in `hard/setup.sql`.

## Skills demonstrated

SQL (MySQL 8) · window functions · CTEs and recursion · query optimization basics · data validation against expected results · analytical problem solving

## About

Built as part of my SQL practice for data analytics roles. Questions come from course practice material; solutions and explanations are my own.

- GitHub: [amritansh020](https://github.com/amritansh020)
- LinkedIn: [Amritansh Pandey](https://www.linkedin.com/in/amritansh-pandey-b06413229)

If you find this useful, a star on the repo is appreciated.
