# QamarPay Risk Analytics

**A fraud monitoring and risk analytics portfolio project**, built while working as a BI Analyst on the Risk Analytics team of QamarPay, a simulated payments company.

> **About this project.** QamarPay is a fictional company used for a realistic analyst work simulation. The data is **BankSim**, a simulated card-payments dataset (594,643 payments, 4,112 customers, 50 merchants, 1 Jul – 27 Dec 2026). The work itself, the SQL, the dashboard and the findings, is my own.

## Business problem

QamarPay processes card payments for merchants. A small share of payments are fraudulent, and customers also dispute payments through chargebacks. The Risk, Finance and Operations teams need to know:

- How big is the fraud problem?
- Which merchant categories and merchants carry most of the fraud?
- Is fraud growing or shrinking over time?
- Which payments or merchants should be reviewed first?

## What I built

- Queried a **cloud PostgreSQL warehouse** (Neon) with a realistic schema: customers, merchants, transactions, chargebacks and merchant risk.
- Built a **Power BI Fraud Monitoring Dashboard** connected to the warehouse, page by page.
- Delivered each analysis as a **ticket** with acceptance criteria and a deadline, reviewed by a lead analyst through code review.

## Tools

| Tool | Used for |
| --- | --- |
| PostgreSQL (Neon, cloud) | Warehouse queries: joins, CTEs, window functions, data-quality checks |
| Power BI Desktop | Dashboard: KPI cards, charts, slicers, tooltips, DAX measures |
| Git and GitHub | Version control and review |

## Data model

```
core.customers 1 ──< core.transactions >── 1 core.merchants
                          │
                          0..1 core.chargebacks
core.merchants 1 ── 1 core.merchant_risk
```

See [`docs/data_dictionary.md`](docs/data_dictionary.md) for every column.

## Dashboard

<!-- Add screenshots as pages are finished -->
_Screenshots will be added here as each ticket is completed._

## Tickets

| Ticket | Question | Status |
| --- | --- | --- |
| [RISK-101](tickets/RISK-101/) | Baseline: how big is the fraud problem? | In progress |

## Key findings

_Updated as tickets are completed._

## Repository layout

```
qamarpay-risk-analytics/
├── README.md
├── docs/
│   └── data_dictionary.md
├── powerbi/
│   └── fintech-risk-theme.json
├── tickets/
│   └── RISK-101/
│       ├── query.sql
│       ├── notes.md
│       └── screenshots/
├── .env.example
└── .gitignore
```

## Author

Fatima Khan · BI Analyst (portfolio simulation)
