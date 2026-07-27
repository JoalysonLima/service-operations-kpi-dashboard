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
| `Completed` | The required work has concluded and the order has a valid completion timestamp. |
| `Cancelled` | The order was withdrawn or invalidated and is not treated as completed work. |

Only `Completed` represents successful conclusion. `Cancelled` is a terminal status but not a completion outcome.

Detailed transition history is not part of the version 1.0 fact grain. The allowed transition sequence and any exception transitions remain to be refined during source and dimensional-model design.

## SLA

- Each non-cancelled order is assigned an SLA target in elapsed hours.
- The target is determined by the combination of the order's priority and service type.
- SLA time begins at the order's opening timestamp.
- The SLA deadline equals the opening timestamp plus the applicable elapsed-hour target.
- Completed orders meet SLA when their completion timestamp is on or before the SLA deadline.
- Completed orders breach SLA when their completion timestamp is after the SLA deadline.
- Open backlog is overdue when its SLA deadline is earlier than the fixed analysis timestamp.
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
- Therefore, `Open`, `Assigned`, and `In Progress` orders belong to backlog.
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
- Actual cost is mandatory for orders with status `Completed`.
- Actual cost must be non-negative.
- Non-completed orders may have no actual cost; null must not be interpreted as zero.
- Principal actual-cost analysis is limited to completed orders.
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
- A linked rework order does not alter the original order's resolution time or cost.
- Principal rework rates use eligible completed original orders as the denominator and exclude cancelled orders.
- Rules for multiple rework orders, chained rework, and the qualifying time window remain to be refined before implementation.

## Assignment: Internal Technician or External Provider

- An order may be assigned to one internal technician or one external provider.
- The two assignment types are mutually exclusive: an order must never reference both simultaneously.
- Orders in `Assigned`, `In Progress`, or `Completed` status are expected to have exactly one assignee type.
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

## Fixed Analysis Date

- The fixed analysis date is **2025-12-31**.
- Backlog and overdue logic must use this date, not the date on which a query or report is refreshed.
- Implementation must define and apply a consistent analysis timestamp and timezone convention.
- Orders or events after the fixed analytical boundary must not change version 1.0 point-in-time results.

## Items Subject to Dimensional-Model Refinement

The following design points are intentionally unresolved at this documentation stage:

- the exact SLA target matrix by priority and service type;
- timestamp precision, timezone storage, and the end-of-day convention for the analysis date;
- status transition validation and treatment of exceptional transitions;
- slowly changing dimension strategy for technicians, providers, service types, and organisational attributes;
- representation of reassignment or status history beyond the current fact grain;
- cancellation-reason and service-type taxonomies;
- the precise set of complexity attributes used in comparisons;
- multiple, chained, or time-bounded rework relationships;
- satisfaction collection timing and response-coverage thresholds;
- cost component detail and treatment of incomplete non-completed work;
- rules for orders opened before the analytical period but active within it;
- handling of late-arriving facts, corrected timestamps, and unknown dimension members.

These points must be resolved and documented before the relevant database or semantic-model logic is implemented.
