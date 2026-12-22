# 4. KPIs

Baselines come from the 2016 event log (queries in [`sql/baseline_kpis.sql`](../sql/baseline_kpis.sql)).
Targets are **proposals** for the first three months after go-live.

## KPI definitions

| KPI | Definition | Formula | Baseline | Target | Type | Owner |
|---|---|---|---:|---:|---|---|
| SLA met rate | Share of closed incidents that met their SLA | `AVG(made_sla)` | 63.4% | ≥ 70% | Lagging | Process owner |
| Reassignment rate | Share of incidents reassigned at least once | `AVG(reassignment_count > 0)` | 45.6% | ≤ 35% | Leading | Service desk manager |
| First-time-right routing | Share of incidents resolved by the group that first received them | first group = final group (Q8) | 64.8% | ≥ 75% | Leading | Service desk manager |
| Long bounce share | Share of incidents reassigned 3+ times | `AVG(reassignment_count >= 3)` | 11.4% | ≤ 5% | Leading | Dispatcher lead |
| Category 23 first-time-right | As above, Category 23 only | Q8 | 19.4% | ≥ 60% | Leading | Service desk manager |
| Priority confirmed (Critical/High) | Share of Critical and High incidents with priority confirmed | `AVG(u_priority_confirmation)` | 76.8% (all priorities) | 100% | Leading | Process owner |
| Critical + High SLA met | SLA met rate for priorities 1 and 2 | Q7 | 1.0% | Agree with process owner* | Lagging | Major incident manager |
| Reopen rate | Share of incidents reopened at least once | `AVG(reopen_count > 0)` | 1.1% | ≤ 1.1% (no increase) | Guardrail | Process owner |
| Reason code coverage | Share of reassignments with a code other than "Other" | new field | n/a | ≥ 90% | Data quality | Tool administrator |
| Time to owner (Critical/High) | Minutes from creation to the first named assignee | new timer | n/a | ≤ 15 min | Leading | Major incident manager |

\* With a 1.0% hit rate, the right target depends on whether the SLA itself is realistic (open question 3).

**Leading vs. lagging.** The SLA rate tells us we missed; reassignment rate and first-time-right tell us
*while the incident is still open* that we are about to miss. The weekly review should look at the leading
indicators first.

**Guardrail.** Pushing groups to stop reassigning could make them keep tickets they cannot solve. The reopen rate
and time-in-group per group show if that happens.

## Dashboard layout

One page, refreshed daily, reviewed weekly.

```
┌───────────────────────────────────────────────────────────────────────────┐
│  Filters: date range · category · assignment group · priority              │
├──────────────┬──────────────┬──────────────┬──────────────┬────────────────┤
│ SLA met      │ Reassigned   │ First-time-  │ 3+ bounces   │ Crit+High SLA  │
│ 63.4%  ▲▼    │ 45.6%  ▲▼    │ right 64.8%  │ 11.4%        │ 1.0%           │
├──────────────┴──────────────┴──────────────┴──────────────┴────────────────┤
│  Weekly trend: SLA met vs. reassignment rate (one axis each, two charts)   │
├────────────────────────────────────┬──────────────────────────────────────┤
│  Top 10 routing paths              │  Reason codes this week              │
│  Group 20 → Group 70   1,088       │  Wrong category          ███████     │
│  Group 70 → Group 39   1,060       │  Needs another skill     █████       │
│  Group 70 → Group 20   1,056       │  Missing information     ███         │
│  ...                               │  ...                                 │
├────────────────────────────────────┴──────────────────────────────────────┤
│  Categories: volume × reassignment rate (click a category to filter)       │
└───────────────────────────────────────────────────────────────────────────┘
```

Routing-path counts shown are the 2016 baseline from query Q4; reason codes do not exist yet, so that panel
starts empty.
