# From service orders to production economics

## Audit • main at 3948c5d

README, MIT licence, ignore rules and two documents were the entire baseline. Version 1 defined 12 indicators, fixed-date reporting and service order ownership, but had no executable model, data, tests or dashboard. Keep the explicit grain and KPI contracts. Retire SLA, backlog, ratings and technician comparisons. The [original specification](https://github.com/JoalysonLima/service-operations-kpi-dashboard/tree/3948c5d/docs) remains available. Local Power BI caches also need exclusion.

## The investment decision

Northbridge Foods packs chilled portions for next-day UK retail dispatch. Each line runs one SKU per day. Unsold packs cannot carry over. Retailers cap purchases at confirmed demand. Planning targets are set before final orders, so hitting plan can still destroy value. Finance wants a positive incremental return within the observed year.

A fictional Q2 2025 fault on L2 consumes sealing time and rejects more packs. Autumn demand puts both lines under pressure. Compare L2 with its own prior months and L1 for the same SKU. Differences are diagnostic, not causal estimates. The fault is deliberately encoded in the simulation.

1. Finance reconciles revenue to profit after a fixed daily allocation.
2. Planning identifies shortages and unsold output separately. Cut unnecessary runs before adding capacity.
3. Engineering evaluates a repair that halves fault-related stoppage, with unchanged reject rate. Only produce against unmet orders.
4. Quality separately tests a lower reject rate at unchanged input. Never add both benefits without recomputing the shared demand ceiling.

Pilot on matched production days. Record sealed packs, rejects, orders fulfilled and variable spend. Stop if quality deteriorates. Approve rollout only if verified incremental contribution covers the quoted cost. No employee dimension, staffing assumptions or individual comparisons.

## Five-year extension

Retail and wholesale buy separately labelled packs. Unsold lots cannot be relabelled before dispatch. Planning must decide how to allocate capacity before packing. Compare the slower L1 and L4 with the faster lines. Test whether moving the most constrained SKU to a faster line would displace more profitable output. No reallocation savings are assumed.

The simulated cost shock in 2022 compresses margins despite revenue growth. Repricing follows in 2023. By 2025 profit grows while fulfilment falls. Review shortages alongside surplus by SKU, day and channel before funding more capacity.

The 2025 quality case returns £95,250.66 before a £25,000 quote. The sealer case returns £7,134.99 before a £9,000 quote. Pilot quality first and revisit the repair quote. Benefits assume confirmed demand is convertible and the scenarios overlap. These are model outputs, not realised savings.