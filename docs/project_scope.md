# Project Scope — Version 1.0

## Business Problem

Service operations stakeholders need a shared, reliable view of demand, delivery performance, backlog exposure, cost, satisfaction, and rework. Inconsistent metric definitions and fragmented operational records make it difficult to identify service risks, understand delivery trade-offs, and compare internal and external fulfilment fairly.

## Objectives

Version 1.0 is intended to:

- establish governed definitions for the principal service-operations KPIs;
- model service orders at a consistent analytical grain;
- support operational, coordination, and financial decision-making;
- expose backlog and SLA risk as of a reproducible analysis date;
- enable transparent performance comparisons with volume and complexity context;
- demonstrate an end-to-end PostgreSQL, SQL, and Power BI portfolio workflow using synthetic data.

## Personas

### Operations Manager

Needs an executive view of demand, completion, SLA performance, resolution time, backlog, overdue work, satisfaction, and rework to identify trends and prioritise improvements.

### Service Coordinator

Needs actionable visibility into open workload, assignment, priority, service type, SLA deadlines, and ageing to coordinate daily service delivery.

### Finance/Procurement Manager

Needs visibility into completed-order cost, internal versus external delivery, provider activity, and service context to support cost control and supplier discussions.

## Business Questions

The planned solution should help answer:

1. How many service orders were opened, completed, cancelled, or left in backlog?
2. How are service volumes and statuses changing over time?
3. What proportion of eligible orders met their SLA targets?
4. Which priorities and service types contribute most to SLA misses?
5. What is the backlog as of 2025-12-31, and how much of it is overdue?
6. How long do completed orders take to resolve?
7. What are the actual costs of completed service orders, expressed in GBP?
8. How do internal technicians and external providers compare when volume and complexity are shown alongside outcomes?
9. What satisfaction patterns are visible among rated orders?
10. How frequently does completed work lead to a linked rework order?

## Included Scope

- Analytical period from 2023-01-01 to 2025-12-31.
- Fixed analysis date of 2025-12-31 for point-in-time backlog and overdue logic.
- A future synthetic dataset of approximately 25,000 service orders.
- One fact-table row per service order.
- Statuses: `Open`, `Assigned`, `In Progress`, `Completed`, and `Cancelled`.
- Assignment to one internal technician or one external provider, never both for the same order.
- Priority and service type as inputs to the SLA target.
- SLA targets measured in elapsed hours.
- Order opening and completion dates sufficient to derive resolution time.
- Backlog, overdue backlog, completion, cancellation, SLA, cost, satisfaction, and rework analysis.
- Actual cost in GBP, required for completed orders.
- Satisfaction ratings on a 1-to-5 scale, with missing ratings retained as null.
- Rework represented by a new order linked to its original order.
- Performance rankings restricted initially to assignees with at least 20 completed orders.
- PostgreSQL as the planned database platform and Power BI as the planned reporting platform.

## Out of Scope

- Real, production, personal, confidential, or client-identifiable data.
- Live integrations with service-management, finance, HR, or procurement systems.
- Real-time or streaming reporting.
- Predictive modelling, forecasting, optimisation, or machine learning.
- Automated alerting or workflow execution.
- Workforce scheduling, route optimisation, or inventory management.
- A composite score for technicians or external providers.
- Contract negotiation, supplier risk scoring, or financial-accounting reconciliation.
- Row-level security, enterprise identity integration, or production deployment.
- Mobile-specific report design.
- Data generation, database implementation, SQL, DAX, Power Query, Power BI themes, or report files within this documentation-only phase.

## Planned Deliverables

The broader version 1.0 project is expected to produce:

- approved project scope and business-rule documentation;
- a documented PostgreSQL dimensional model;
- a reproducible synthetic dataset and data-quality checks;
- PostgreSQL schema objects and SQL transformation logic;
- documented KPI definitions and validation evidence;
- a Power BI semantic model and role-oriented report pages;
- project documentation covering setup, limitations, and analytical findings.

These deliverables are planned; only the documentation foundation is present at the current stage.

## Success Criteria

Version 1.0 will be considered successful when:

- every reported KPI has an unambiguous, documented definition;
- results reconcile to validated PostgreSQL queries at total and relevant slice levels;
- cancelled orders are excluded consistently from principal metric denominators;
- point-in-time backlog and overdue results reproduce correctly for 2025-12-31;
- completed orders have valid completion timestamps and actual costs;
- assignment exclusivity is enforced or demonstrably validated;
- missing satisfaction ratings remain null and are not treated as zero;
- rework links can be traced from the new order to the original order;
- performance comparisons show eligible volume and relevant complexity context;
- the report addresses the defined business questions for all three personas;
- no sensitive or non-synthetic data is included.

## Version 1.0 Limitations

- The synthetic dataset will approximate operational behaviour and cannot establish real-world performance benchmarks.
- The analysis uses a fixed historical period and a fixed point-in-time date rather than live operational state.
- SLA uses elapsed hours; business calendars, working hours, holidays, pauses, and exception windows are not included.
- One row per order limits analysis of event-level status history and assignment changes unless separately designed in a future version.
- Cost analysis is operational and does not replace accounting or procurement reconciliation.
- Satisfaction analysis is limited to submitted ratings and may be affected by non-response bias.
- Rankings use a minimum-volume threshold but do not constitute causal or fully risk-adjusted performance evaluation.
- Dimensional attributes and history-handling conventions remain subject to refinement during model design.
