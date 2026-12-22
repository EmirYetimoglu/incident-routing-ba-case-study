# 5. UAT and rollout

## UAT test cases

Run in the test instance with test users for each role. A case passes only if every expected result is seen.

| ID | Story | Steps | Expected result |
|---|---|---|---|
| UAT-01 | US-1 | Create an incident with a category/subcategory that is in routing table v2. | Assigned to the mapped group; history shows "routing table v2". |
| UAT-02 | US-1 | Create an incident with a category/subcategory that is **not** in the table. | Assigned to the default dispatcher queue, not left blank. |
| UAT-03 | US-2 | As a resolver, reassign without a reason code. | Save is blocked with a clear message. |
| UAT-04 | US-2 | Reassign with "Other" and a 5-character comment. | Save is blocked; with a 10+ character comment it saves. |
| UAT-05 | US-3 | Reassign the same incident a second time. | It goes to the dispatcher lead queue; both reason codes are visible. |
| UAT-06 | US-3 | As the group chosen by the lead, try to reassign. | Only "Escalate to lead" is available; comment is mandatory. |
| UAT-07 | US-4 | Create a High incident without the priority confirmation. | Save is blocked. |
| UAT-08 | US-4 | Create a Critical incident with all checks. | Major incident manager is notified; 15-minute timer is shown. |
| UAT-09 | US-4 | Create a Moderate incident. | No extra mandatory fields; time to save not noticeably longer (NFR-3). |
| UAT-10 | US-5 | Generate the weekly routing report for a test week. | Top 10 group pairs and reason code shares match a manual count of the test data. |
| UAT-11 | US-6 | As administrator, change one rule, then view its history. | Old group, new group, user and time are recorded. |
| UAT-12 | US-6 | As a non-administrator, try to edit the routing table. | Edit is not possible; view is. |

**Exit criteria:** all Must-priority cases pass; no open defect blocks ticket creation or assignment;
the process owner signs off.

## Rollout plan

A pilot first, because the evidence is correlation: the pilot tests whether better routing actually moves the SLA.

| Phase | Weeks | What happens | Decision at the end |
|---|---|---|---|
| 0. Fresh baseline | 1–2 | Re-run the baseline queries on the last three months of data. | Are the 2016 patterns still there? If not, re-scope. |
| 1. Pilot | 3–10 | Routing table v2 and reason codes for **Category 23** only; escalation rule for all categories. | Did Category 23 first-time-right and SLA improve vs. the other categories over the same weeks? |
| 2. Extend | 11–14 | Routing table v2 for the next categories by bounce rate (57, 26, 53, 37). | Reassignment rate trend for all incidents. |
| 3. Urgent path | 11–14 | Mandatory priority check and major incident path for Critical and High. | Time to owner; Critical + High SLA. |
| 4. Run | ongoing | Weekly routing review with the dashboard. | Rule changes per month; KPIs vs. targets. |

## How to judge the pilot

- Compare Category 23 with the other categories **over the same weeks** (difference-in-differences), not only
  before vs. after. The 2016 data showed a large month effect (March SLA 39.9% vs. about 77% in April/May), so a plain
  before/after comparison could mislead.
- Success: Category 23 first-time-right rises from 19.4% to at least 60%, and its SLA met rate improves more than
  the other categories' over the same period, while its reopen rate does not rise.
- If first-time-right improves but SLA does not, the delay is inside the groups: hand the finding to capacity
  planning instead of adding more routing rules.
