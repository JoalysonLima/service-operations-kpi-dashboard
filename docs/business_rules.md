# Business Rules — Version 1.0

## Purpose and Analytical Grain

These rules define the initial interpretation of the version 1.0 service-operations metrics. The planned fact-table grain is **one row per service order**. Unless stated otherwise, metrics apply to orders within the analytical period from **2023-01-01 through 2025-12-31**.

## Status Rules

Each service order has one current status from the controlled set below:

| Status | Business meaning |
| --- | --- |
| `Open` | The order has been recorded but has not yet been assigned. |
| `Assigned` | Responsibility has been assigned, but active work has not started. |
| `In Progress` | Work on the order is active. |
| `On Hold` | Work is temporarily blocked; the order remains in backlog and its SLA clock continues to run. A hold or delay reason may be recorded when applicable. |
| `Completed` | The required work has concluded and the order has a valid completion timestamp. |
| `Cancelled` | The order was withdrawn or invalidated and is not treated as completed work. |

Only `Completed` represents successful conclusion. `Cancelled` is a terminal status but not a completion outcome.

Detailed transition history is not part of the version 1.0 fact grain. The allowed transition sequence and any exception transitions remain to be refined during source and dimensional-model design.

## Priority Rules

Priority is a controlled value:

| Priority | Intended interpretation |
| --- | --- |
| `Low` | Routine work with limited operational urgency. |
| `Medium` | Standard work requiring timely attention. |
| `High` | Urgent work with material service impact. |
| `Critical` | Highest-urgency work with severe or widespread service impact. |

Priority contributes to the SLA target together with service type. The final target matrix remains subject to approval.

## Temporal Rules

- `opened_at` is mandatory for every valid service order.
- `started_at` must not be earlier than `opened_at`.
- `completed_at` must not be earlier than `opened_at` or `started_at`.
- Orders with status `Completed` require both `started_at` and `completed_at`.
- Orders with status `Open` or `Assigned` must not have `started_at`.
- Orders not in `Completed` status must not have `completed_at`.
- Any violation of these rules must be flagged as a data-quality issue rather than silently corrected.

## SLA

- Each non-cancelled order is assigned an SLA target in elapsed hours.
- The target is determined by the combination of the order's priority and service type.
- SLA time begins at the order's opening timestamp.
- The SLA deadline equals the opening timestamp plus the applicable elapsed-hour target.
- Completed orders meet SLA when their completion timestamp is on or before the SLA deadline.
- Completed orders breach SLA when their completion timestamp is after the SLA deadline.
- Backlog is overdue when its SLA deadline is earlier than the fixed analysis timestamp.
- Cancelled orders are excluded from principal SLA denominators.
- The precise priority-by-service-type target matrix remains to be approved before implementation.

Elapsed hours include nights, weekends, and holidays. Version 1.0 does not pause the clock for waiting states or other operational exceptions.

## Completion and Resolution Time

- An order is completed only when its status is `Completed`.
- A completed order must have a valid completion timestamp.
- A non-completed order must not contribute to completed-order counts or resolution-time calculations.
- Resolution time is the elapsed duration from opening timestamp to completion timestamp.
- Resolution time must be non-negative.
- Cancelled orders are not treated as completed and are excluded from resolution-time metrics.

## Backlog

- Backlog consists of orders whose status is neither `Completed` nor `Cancelled`.
- Therefore, `Open`, `Assigned`, `In Progress`, and `On Hold` orders belong to backlog.
- `On Hold` does not pause the SLA clock in version 1.0.
- Backlog is evaluated as of the fixed analysis date rather than the system's current date.
- Each order is counted once at the one-order fact grain.

## Overdue Backlog

- Overdue backlog is the subset of backlog whose SLA deadline has passed as of the fixed analysis timestamp.
- An order with an SLA deadline exactly equal to the analysis timestamp is not overdue.
- A backlog order without the inputs required to determine its SLA target must be flagged as a data-quality exception rather than silently classified.

## Cancellation

- `Cancelled` is a terminal, non-completion status.
- Cancelled orders remain available for cancellation-volume analysis.
- Cancelled orders are excluded from the principal denominators for SLA, completion, resolution time, cost, satisfaction, rework, and assignee performance.
- Cancellation reason and cancellation timing may be modelled if included in the final dimensional design, but no detailed taxonomy is yet approved.

## Costs

- Monetary values are expressed in GBP.
- `estimated_cost` must be non-null and non-negative for every valid order.
- `actual_cost` must be non-null and non-negative for orders with status `Completed`.
- Non-completed orders may have a partial `actual_cost` or a null value.
- A null cost must not be interpreted as zero.
- Principal actual-cost analysis is limited to completed orders.
- Principal cost-variance analysis uses completed orders with valid costs and `estimated_cost` greater than zero.
- Version 1.0 does not define accounting accruals, tax treatment, currency conversion, or full procurement reconciliation.

## Satisfaction

- Satisfaction uses an integer scale from 1 to 5.
- A rating must be within that range when present.
- Missing ratings must remain null and must not be replaced with zero or included in the average-rating denominator.
- Satisfaction metrics must show the number or proportion of rated eligible orders alongside averages.
- Cancelled orders are excluded from principal satisfaction metrics.
- The timing and collection channel for ratings remain subject to refinement.

## Rework

- Rework is represented as a new service order linked to the original service order.
- The rework order remains a distinct row and contributes to order volume according to its own dates, status, assignment, cost, and satisfaction.
- The original-order link must not point to the same order.
- The linked original order must have status `Completed`.
- Rework chains are not permitted in version 1.0: a rework order cannot itself be the original order for another rework order.
- Multiple rework orders may link to the same original order, but that original is counted only once in the rework-rate numerator.
- A linked rework order does not alter the original order's resolution time or cost.
- Principal rework rates use eligible completed original orders as the denominator and exclude cancelled orders.
- The qualifying time window remains to be refined before implementation.

## Assignment: Internal Technician or External Provider

- An order may be assigned to one internal technician or one external provider.
- The two assignment types are mutually exclusive: an order must never reference both simultaneously.
- Orders in `Assigned`, `In Progress`, `On Hold`, or `Completed` status are expected to have exactly one assignee type.
- `Open` orders may be unassigned.
- Any historical reassignment behaviour is outside the current one-row-per-order grain unless supported by a separate future design.

## Fair Performance Comparison

- No composite score will be created for internal technicians or external providers.
- Comparisons must present outcome measures separately, such as completed volume, SLA compliance, resolution time, cost where relevant, satisfaction coverage and rating, and rework.
- Every comparison must show the eligible order volume.
- Relevant complexity context must accompany results, including at least priority and service-type mix.
- Internal and external delivery should not be treated as directly equivalent when their work mix differs materially.
- The initial minimum eligibility threshold for rankings is **20 completed orders** after applicable exclusions.
- Assignees below the threshold may appear in descriptive views but must not be included in ranked comparisons.
- Rankings describe observed outcomes and must not be presented as causal assessments of individual or supplier quality.

## Conceptual KPI Definitions

The definitions below govern the 12 version 1.0 KPIs. They are conceptual specifications for future implementation, not evidence that the KPIs have already been built.

### 1. Total Service Orders

**Definition:** Count of all orders opened during the analytical period, including cancelled orders unless a specific status filter is applied.

- **Eligible population:** Orders with a valid `opened_at` within the analytical period.
- **Main exclusions:** Orders opened outside the period and records without a valid `opened_at`.
- **Null handling:** Missing `opened_at` is a data-quality issue; null values in unrelated attributes do not by themselves remove an otherwise eligible order.
- **Interpretation caution:** This is an intake-volume measure, not a measure of completed workload or current backlog.

### 2. Completed Orders

**Definition:** Count of orders with status `Completed`.

- **Eligible population:** Orders opened during the analytical period and validly classified as `Completed` by the analysis cutoff.
- **Main exclusions:** Orders in every other status and records that fail the mandatory completed-order timestamp rules.
- **Null handling:** Missing `started_at` or `completed_at` makes a completed record invalid and must be flagged.
- **Interpretation caution:** The count does not indicate timeliness, cost efficiency, customer satisfaction, or workload complexity.

### 3. Completion Rate

**Definition:** Completed Orders divided by non-cancelled orders opened during the analytical period.

- **Eligible population:** Orders opened during the period, with `Completed` orders in the numerator and all non-cancelled orders in the denominator.
- **Main exclusions:** Cancelled orders and records without a valid `opened_at`.
- **Null handling:** Missing or invalid status prevents classification and must be flagged; missing required completion timestamps invalidates a purported completed outcome.
- **Interpretation caution:** Recent intake and remaining backlog can depress the rate, so the reporting period and service mix must be shown.

### 4. SLA Compliance Rate

**Definition:** Completed orders where `completed_at <= sla_due_at`, divided by completed, non-cancelled orders with a valid SLA.

- **Eligible population:** Valid completed orders with non-null, valid `completed_at` and `sla_due_at`.
- **Main exclusions:** Cancelled and non-completed orders, plus completed orders without a valid SLA deadline or completion timestamp.
- **Null handling:** Missing SLA or completion values are excluded from both numerator and denominator and flagged as data-quality issues.
- **Interpretation caution:** Results must be viewed with priority and service-type mix because those attributes determine the SLA target.

### 5. Current Backlog

**Definition:** Count of orders in `Open`, `Assigned`, `In Progress`, or `On Hold` status at the analysis point.

- **Eligible population:** Orders within the version 1.0 analytical population that are active in one of the four backlog statuses at the analysis cutoff.
- **Main exclusions:** `Completed` and `Cancelled` orders, orders after the analysis cutoff, and invalid statuses.
- **Null handling:** A missing status prevents backlog classification and must be flagged; a missing SLA deadline does not remove an order from backlog.
- **Interpretation caution:** This is a point-in-time stock measure and should be interpreted alongside intake, ageing, and completion volume.

### 6. Overdue Backlog

**Definition:** Count of backlog orders with `sla_due_at` earlier than the analysis timestamp.

- **Eligible population:** Orders included in Current Backlog with a valid `sla_due_at`.
- **Main exclusions:** Completed and cancelled orders, backlog orders without a valid SLA deadline, and orders whose SLA deadline equals or follows the analysis timestamp.
- **Null handling:** A null or invalid `sla_due_at` is excluded from overdue classification and flagged; it must not be treated as on time.
- **Interpretation caution:** SLA uses elapsed hours and continues during `On Hold`, so overdue volume does not account for business-hour calendars or paused-clock exceptions.

### 7. Average Resolution Time

**Definition:** Average elapsed time between `opened_at` and `completed_at` for valid completed orders.

- **Eligible population:** Completed orders with valid, chronologically consistent opening and completion timestamps.
- **Main exclusions:** Cancelled and non-completed orders, negative durations, and records missing either required timestamp.
- **Null handling:** Invalid or null required timestamps are excluded and flagged rather than replaced or imputed.
- **Interpretation caution:** An average can be influenced by extreme durations and must be contextualised by volume, priority, service type, and complexity.

### 8. Total Actual Cost

**Definition:** Sum of `actual_cost` for eligible completed orders.

- **Eligible population:** Completed orders with a valid, non-negative `actual_cost`.
- **Main exclusions:** Non-completed and cancelled orders, and completed records with invalid actual cost.
- **Null handling:** Null `actual_cost` on a completed order is a data-quality issue and is excluded; it must not be converted to zero.
- **Interpretation caution:** This measures recorded completed-work cost, not committed spend, partial open-order cost, or full accounting expense.

### 9. Cost Variance Percentage

**Definition:** `(SUM(actual_cost) - SUM(estimated_cost)) / SUM(estimated_cost)` for eligible completed orders.

- **Eligible population:** Completed orders with valid, non-negative actual cost and valid `estimated_cost` greater than zero, provided their total estimated cost is greater than zero.
- **Main exclusions:** Non-completed and cancelled orders, null or invalid costs, and orders with zero estimated cost.
- **Null handling:** A record missing either cost is excluded and flagged; no null cost is treated as zero.
- **Interpretation caution:** This aggregate ratio must not be presented as the simple average of order-level percentages and should be shown with cost and order volume.

### 10. Rework Rate

**Definition:** Eligible completed original orders with at least one valid linked rework order, divided by all eligible completed original orders.

- **Eligible population:** Valid completed original orders; an original enters the numerator once when one or more valid rework orders link to it.
- **Main exclusions:** Cancelled or non-completed originals, self-references, invalid links, and rework chains.
- **Null handling:** The absence of a valid linked rework order contributes zero to the numerator; missing identifiers that prevent relationship validation must be flagged.
- **Interpretation caution:** Multiple rework orders do not increase the numerator for one original, and the rate depends on reliable relationship capture and the eventual qualifying-window definition.

### 11. Average Customer Rating

**Definition:** Average of non-null customer ratings for eligible completed orders.

- **Eligible population:** Completed orders with a valid integer rating from 1 to 5.
- **Main exclusions:** Non-completed and cancelled orders, null ratings, and values outside the controlled scale.
- **Null handling:** Missing ratings remain null and are excluded from the average rather than converted to zero.
- **Interpretation caution:** The result represents respondents only and must be shown with rating coverage because non-response bias may be material.

### 12. Rated Orders Percentage

**Definition:** Completed orders with a valid customer rating divided by all eligible completed orders.

- **Eligible population:** Valid completed orders, with those rated from 1 to 5 in the numerator and all eligible completed orders in the denominator.
- **Main exclusions:** Non-completed and cancelled orders; invalid ratings do not enter the numerator and must be flagged.
- **Null handling:** A null rating remains in the eligible denominator but not the numerator.
- **Interpretation caution:** This is a response-coverage measure, not a satisfaction score, and should accompany Average Customer Rating.

## Fixed Analysis Date

- The fixed analysis date is the end of **2025-12-31**.
- Future implementation must represent this boundary with the exclusive timestamp **2026-01-01 00:00:00** in the **Europe/London** timezone.
- Backlog and overdue logic must use this date, not the date on which a query or report is refreshed.
- Orders and events at or after the exclusive boundary are outside the version 1.0 analysis point.
- Orders or events after the fixed analytical boundary must not change version 1.0 point-in-time results.

## Items Subject to Dimensional-Model Refinement

The following design points are intentionally unresolved at this documentation stage:

- the exact SLA target matrix by priority and service type;
- timestamp precision and timezone storage conventions, while preserving the approved Europe/London analysis boundary;
- status transition validation and treatment of exceptional transitions;
- slowly changing dimension strategy for technicians, providers, service types, and organisational attributes;
- representation of reassignment or status history beyond the current fact grain;
- cancellation-reason and service-type taxonomies;
- the precise set of complexity attributes used in comparisons;
- the qualifying time window for rework relationships;
- satisfaction collection timing and response-coverage thresholds;
- cost component detail and treatment of incomplete non-completed work;
- rules for orders opened before the analytical period but active within it;
- handling of late-arriving facts, corrected timestamps, and unknown dimension members.

These points must be resolved and documented before the relevant database or semantic-model logic is implemented.
