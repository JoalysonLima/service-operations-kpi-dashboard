# Service Operations KPI Dashboard — SQL & Power BI

## Overview

Service operations teams need a consistent view of workload, service-level performance, resolution time, cost, satisfaction, and rework. When operational records are fragmented or interpreted inconsistently, managers cannot reliably assess backlog risk, compare delivery models, or prioritise improvement work.

This portfolio project will define and develop an analytical solution for service operations using a PostgreSQL data model, SQL transformations, and a Power BI dashboard. The solution is intended to support transparent, contextualised decision-making rather than produce a single composite performance score.

> **Project status:** In development. This repository currently contains the version 1.0 documentation foundation only. The database, analytical logic, KPIs, and dashboard have not yet been built.

## Solution Objective

The planned solution will provide a governed view of service orders so that operational and financial stakeholders can:

- monitor demand, completion, backlog, and overdue backlog;
- evaluate SLA compliance and resolution time;
- review actual cost for completed work;
- analyse customer satisfaction and rework;
- compare internal technicians and external providers with appropriate volume and complexity context.

## Planned Technologies

- Python
- PostgreSQL
- SQL
- Power BI
- DAX
- Power Query
- Git and GitHub

The planned analytical period is **2023-01-01 through 2025-12-31**, with a fixed analysis date of **2025-12-31**. The future synthetic dataset is expected to contain approximately **25,000 service orders**, with monetary values expressed in **GBP**.

## Version 1.0 Scope

Version 1.0 is planned to cover:

- one service-order fact row per order;
- operational status, priority, service type, assignment, and key dates;
- SLA targets based on priority and service type, measured in elapsed hours;
- completion, backlog, overdue backlog, resolution time, cancellation, cost, satisfaction, and rework analysis;
- assignment to either an internal technician or an external provider;
- role-oriented reporting for executive, operational, regional, and vendor/procurement stakeholders;
- performance comparisons accompanied by workload volume and complexity context.

Detailed boundaries are documented in [docs/project_scope.md](docs/project_scope.md), and metric definitions are documented in [docs/business_rules.md](docs/business_rules.md).

## Current Repository Structure

```text
.
├── docs/
│   ├── business_rules.md
│   └── project_scope.md
├── .gitignore
├── LICENSE
└── README.md
```

No data, database objects, analytical scripts, or Power BI files are included at this stage.

## Roadmap

1. Finalise business definitions and dimensional-model decisions.
2. Design the PostgreSQL dimensional model.
3. Create and validate a synthetic service-order dataset.
4. Implement SQL ingestion, quality checks, and analytical views.
5. Build and validate the Power BI semantic model and report.
6. Document findings, limitations, and reproducibility steps.

Each future phase will be implemented and validated separately.

## Data Notice

All data planned for this project will be synthetic. It must not contain personal, confidential, production, or client-identifiable information. Any resemblance to real organisations, people, service orders, or commercial arrangements will be coincidental.

## Licence

This project is licensed under the MIT License. See [LICENSE](LICENSE).
