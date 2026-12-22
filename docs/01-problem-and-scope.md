# 1. Problem and scope

## Problem statement

Only **63.4%** of 24,918 incidents met their SLA. Almost half of all incidents (**45.6%**) were reassigned to
another group at least once, and each reassignment goes with a lower chance of meeting the SLA
(78.4% with no reassignment, 25.0% with three or more). The pattern holds within one priority level, so it is not
explained by priority mix alone.

The cost is concentrated: a few categories and groups produce most of the bouncing, and the most urgent
incidents are hit hardest (Critical and High: 60.9% reassigned, 1.0% met SLA).

## Evidence

| Finding | Number | Query |
|---|---|---|
| SLA met, all incidents | 63.4% | Q1 |
| Reassigned at least once | 45.6% | Q1 |
| First-time-right routing | 64.8% of 22,761 incidents with known groups | Q8 |
| Category 23 reassigned | 87.0% of 1,063 (next highest in the top 10: Category 57, 64.5%) | Q2 |
| Category 23 first sent to Group 20 | 911 of 1,063 | Q5 |
| Incidents first sent to Group 20 that are moved on | 91.9% of 1,389 | Q3 |
| Hand-offs Group 20 → 70 and 70 → 20 | 1,088 and 1,056 | Q4 |
| Hand-offs that pass through Group 70 | 56.1% of 19,088 | Q9 |
| SLA met, priority not confirmed vs. confirmed | 50.5% vs. 67.3% | Q6 |
| Critical / High met SLA | 1.9% / 0.5% | Q7 |

All of these are correlations. Complex incidents may both take longer and collect more reassignments, so some of
the effect runs the other way. The pilot in [document 5](05-uat-and-rollout.md) is designed to test cause and effect.

## Objectives

Targets are **proposals** to agree with the process owner, measured over the first three months after go-live.

| # | Objective | Baseline | Proposed target |
|---|---|---:|---:|
| O1 | Fewer incidents passed between groups | 45.6% reassigned | ≤ 35% |
| O2 | More incidents resolved by the first group | 64.8% first-time-right | ≥ 75% |
| O3 | Fix the worst routing path | Category 23: 19.4% first-time-right | ≥ 60% |
| O4 | More incidents meet SLA | 63.4% | ≥ 70% |
| O5 | Priority checked on every urgent ticket | 76.8% confirmed (all priorities) | 100% for Critical and High |

## Scope

**In scope**
- Routing rules from category / subcategory to assignment group
- The reassignment step: reason codes, a limit before escalation
- Triage checks for priority at ticket creation
- A routing review routine and the KPIs that feed it

**Out of scope**
- Changing SLA targets themselves (flagged as an open question for Critical and High)
- Staffing and shift planning for resolver groups
- Self-service portal and chatbot changes (phone is 99.1% of intake, so the channel is not the lever)
- Problem management and root-cause work on the incidents themselves

## Stakeholders (assumed roles)

| Role | Interest | R | A | C | I |
|---|---|:-:|:-:|:-:|:-:|
| Incident management process owner | SLA performance, process design | | ✓ | | |
| Service desk manager (Group 70) | Dispatch workload, routing quality | ✓ | | | |
| Service desk agents / dispatchers | Fast, correct first assignment | ✓ | | | |
| Resolver group leads (20, 25, 39, 72, ...) | Fewer wrong tickets, clear ownership | | | ✓ | |
| ITSM tool administrator | Configures rules, fields, reports | ✓ | | | |
| Business analyst | Requirements, KPIs, UAT | ✓ | | | |
| End users / callers | Faster resolution | | | | ✓ |

## Assumptions

- Groups and categories in the data are anonymised. I assume Group 70 is the central service desk, because 56.1%
  of all hand-offs go into or out of it and it first receives 12,885 incidents.
- The tool (ServiceNow) supports assignment rules, mandatory fields and a reason field on reassignment.
- The 2016 data still reflects how routing works. Before the pilot, a fresh three-month extract should confirm
  the baseline.

## Risks

| Risk | Effect | Mitigation |
|---|---|---|
| Reason codes are skipped or always "Other" | No useful data for the review | Short list (≤ 8 codes), "Other" needs a comment, monthly check of "Other" share |
| Escalation after two bounces overloads the dispatcher lead | New bottleneck | Measure queue size in the pilot; add a second reviewer if > 20 per day |
| Agents slow down at intake because of extra checks | Longer time to assign | Mandatory confirmation only for Critical and High |
| Better routing does not raise SLA because the delay is inside the groups | Objective O4 missed | Track time-in-group per group; hand to capacity planning if needed |

## Open questions for stakeholders

1. Why are Category 23 incidents routed to Group 20 first? Was the rule ever reviewed?
2. Group 20 and Group 70 pass about 1,000 tickets each way. Is Group 20 the right owner for anything in Category 23?
3. Are the Critical and High SLA targets realistic, or is there no working escalation path?
4. Does a ticket with an unconfirmed priority get a different SLA clock?
5. What does the `knowledge` flag mean in practice? Incidents with it set met SLA far less often (26.8% vs. 69.5%).
