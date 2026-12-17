# Northbridge Foods | Production & profitability

A fictional UK chilled-food plant has four packing lines and a fixed dispatch window. Should it repair a sealer, improve material yield or accept more volume? This portfolio case connects daily production decisions to operating profit in GBP.

**100% synthetic data.** No employer records, real prices, personnel or performance claims. The service-oriented repository slug is historical.

[Business case](docs/project_scope.md) · [Metric definitions](docs/business_rules.md) · [Build guide (PT-BR)](docs/BUILD.md)

![Executive report design using simulated results](bi/overview.svg)

PostgreSQL → Power Query (Import) → star schema → DAX → Power BI Desktop. The preview is a design specification. Desktop validation is pending.

MIT licence.

## Five-year analysis • 2021–2025

14,608 synthetic channel lots across four products. In 2025 profit rose 21.14% while order fulfilment fell 1.58 percentage points. Explore why better margins can coexist with lost sales. [Annual reconciliation and seasonal checks](sql/04_regression.sql).
