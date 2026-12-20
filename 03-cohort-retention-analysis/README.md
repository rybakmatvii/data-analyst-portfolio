# Cohort Retention Analysis

Final project of the GoIT Data Analyst course. It compares the retention of users who signed up with a promo and without it.

**Tools:** SQL (PostgreSQL), Google Sheets

## Open the project
- [SQL query](cohort_retention.sql)
- [Cohort tables, Retention Rate and conclusions in Google Sheets](https://docs.google.com/spreadsheets/d/1ip7Mw7YwiRMPR57LRKnsp6FhYN4GsNWN8LYsoc8-2qs/edit)

## What I did
- Cleaned and validated dates written in different formats (dots, slashes, 2- and 4-digit years)
- Removed test events and empty values
- Joined users and events with CTEs, calculated the cohort month and months since signup
- Built cohort tables and Retention Rate for January-June 2025 in Google Sheets

## Result
Promo users churn faster after month 1, while organic users keep higher retention.

The raw tables are stored in the course database, so the query cannot be run without access to it.
