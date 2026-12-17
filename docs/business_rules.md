# Measurement contract • 2021–2025

Six physical tables. Calendar joins trading_year for annual indices. Production references calendar, product, line and channel. Runs is the analytical view. Each day has four lines × two 240-minute contract lots. Weekly rotation assigns each SKU to exactly one line per day. Calendar includes leap day. Each line runs 480 scheduled minutes daily. No employee data, inventory transfers, returns, financing or taxes.

## Synthetic assumptions

- Base daily volume per SKU is 970 retail and 876 wholesale before annual growth and seasonal adjustments. Thursday/Friday retail uplift is 8 points. Sundays lose 7. Holiday adjustments take precedence over weekday effects. Orders vary from 92% to 108% of forecast. Deterministic variation is for teaching, not a fitted forecast.
- Salad demand increases 24 points in June–August and falls 15 in November–February. Pies move in the opposite direction (+17 winter, −13 summer). Premium roasts gain 38 points on 10–23 December. Dispatch slows from 24 December and in early January. These are illustrative UK patterns, not measured market rates.
- Base product prices and costs are pence at 2021 rates. Multiply by annual index, divide by 100 and truncate. Then subtract 18p for wholesale. Fixed allocation per lot rises from £175 to £200. Demand fulfilled = total sold / total demand. Plan is expected orders before daily variation, not constrained capacity.
- L2 loses an extra 30 minutes per lot in Q2 2025 with four extra rejection points. Repair restores 15 minutes per affected lot. Annual net cards always compare the complete 2025 portfolio.

- Gross = (240 scheduled minutes − downtime) × packs/minute. Rejects round down to whole packs. Good = gross − rejects.
- Sales = lesser of good and demand. Surplus = good − sales. Shortage = demand − sales. Plan attainment = total good / total plan. Reject rate = total rejects / total gross.
- Revenue = sold × price. Variable cost = gross × input and conversion cost (including rejects and surplus). Contribution = revenue − variable cost. Operating profit deducts the annual schedule’s per-lot cost. This is an allocation, not an avoidable cost. Margin = aggregate profit / aggregate revenue. Undefined ratios remain blank.
- Store integer pence. Divide totals by 100 only for display. Waste spend is already included in variable cost.
- Repair recovers 15 minutes per affected run. Estimate incremental good packs at the simulated yield rounded down, cap at shortage, then round required extra input up. Quality saves up to two percentage points of gross as good packs. Sell only up to shortage. Remaining recovered packs have no cash benefit in this model.
- Annual one-off quotes apply once to the full portfolio. Filtered report benefits are before quotes. No joint savings claim.