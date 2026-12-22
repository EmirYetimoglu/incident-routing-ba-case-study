# Incident Routing Improvement: Business Analysis Case Study

My [IT Incident SLA Analysis](https://github.com/EmirYetimoglu/it-incident-sla-analysis) found that the strongest
signal behind missed SLAs is **tickets being passed from group to group**. This case study takes that finding
through a full business analysis: problem and scope, as-is and to-be process, requirements and user stories,
KPIs, and a UAT and rollout plan for a routing improvement.

> **What is real and what is assumed.** All numbers come from a real, public ServiceNow event log
> (24,918 incidents, 141,712 events; Amaral et al., 2018, CC BY 4.0) and can be reproduced with
> [`sql/baseline_kpis.sql`](sql/baseline_kpis.sql). The organisation around the data is not public, so the
> stakeholders, targets and process details are **my assumptions**. They are marked as such in the documents.

## The evidence in one table

| What the data shows | Value |
|---|---:|
| Incidents that met their SLA | 63.4% |
| Incidents reassigned at least once | 45.6% |
| SLA met when never reassigned vs. reassigned 3+ times | 78.4% vs. 25.0% |
| First-time-right routing (first group also resolved it) | 64.8% |
| Category 23: incidents reassigned / first-time-right | 87.0% / 19.4% |
| Incidents first sent to Group 20 that are moved on | 91.9% |
| Hand-offs that go into or out of Group 70 | 56.1% of 19,088 |
| SLA met when priority was not confirmed vs. confirmed | 50.5% vs. 67.3% |
| Critical + High incidents that met SLA | 1.0% (678 incidents) |

## The proposal in brief

1. **Fix the routing table first where it is clearly wrong.** 911 of 1,063 Category 23 incidents go to Group 20
   first, and only about one in five is resolved by the group that first received it.
2. **Ask for a reason when a group sends a ticket back.** A short reason code turns every bounce into data
   for a weekly routing review.
3. **Send repeat bounces to a human.** After the second reassignment, the dispatcher lead decides the owner.
4. **Make priority confirmation mandatory for Critical and High** and give them a separate major-incident path.
5. **Track leading indicators** (reassignment rate, first-time-right) next to the SLA rate.

## Documents

| # | Document | Contents |
|---|---|---|
| 1 | [Problem and scope](docs/01-problem-and-scope.md) | Problem statement, objectives, scope, stakeholders (RACI), assumptions, risks, open questions |
| 2 | [As-is and to-be process](docs/02-process-as-is-to-be.md) | Process flows (Mermaid), pain points tied to the data, changes and expected effect |
| 3 | [Requirements and user stories](docs/03-requirements-and-user-stories.md) | Business, functional and non-functional requirements (MoSCoW), user stories with acceptance criteria |
| 4 | [KPIs](docs/04-kpis.md) | KPI definitions, formulas, baselines, proposed targets, dashboard layout |
| 5 | [UAT and rollout](docs/05-uat-and-rollout.md) | UAT test cases, pilot plan, how to judge success |

## Tools and methods

SQL (SQLite window functions) for the baseline · process mapping with Mermaid flowcharts · MoSCoW prioritisation ·
user stories with Given/When/Then acceptance criteria · RACI · KPI design · UAT planning.

## Reproduce the numbers

1. Build `tickets.db` with the scripts in [it-incident-sla-analysis](https://github.com/EmirYetimoglu/it-incident-sla-analysis).
2. Run the queries in [`sql/baseline_kpis.sql`](sql/baseline_kpis.sql), for example with `sqlite3 tickets.db < sql/baseline_kpis.sql`.

## Source

Amaral, C., Fantinato, M., & Peres, S. (2018). *Incident management process enriched event log* [Dataset].
UCI Machine Learning Repository. https://doi.org/10.24432/C57S4H. License: CC BY 4.0.
