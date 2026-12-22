# 2. As-is and to-be process

## As-is: how an incident moves today

Reconstructed from the event log. The order of steps is visible in the data; the decisions inside each step are
my assumptions.

```mermaid
flowchart TD
    A([User calls the service desk<br/>99.1% of incidents]) --> B[Agent logs the incident<br/>picks category and priority]
    B --> C{Priority confirmed?}
    C -- "No (23.2%)" --> D[Ticket keeps the first priority guess]
    C -- "Yes (76.8%)" --> E[Assignment rule picks a group<br/>from the category]
    D --> E
    E --> F[Resolver group reviews the ticket]
    F --> G{Is it ours?}
    G -- No --> H[Send it to another group<br/>often back to Group 70<br/>no reason recorded]
    H --> F
    G -- Yes --> I[Work on the incident]
    I --> J[Resolve]
    J --> K{User confirms?}
    K -- "No (1.1% reopened)" --> F
    K -- Yes --> L([Close])
```

### Pain points

| # | Pain point | Evidence |
|---|---|---|
| P1 | The routing rule for some categories sends tickets to the wrong group | Category 23: 87.0% reassigned, first-time-right 19.4%; 911 of 1,063 go to Group 20 first |
| P2 | Tickets bounce back and forth with no record of why | Group 20 → 70: 1,088 hand-offs, 70 → 20: 1,056; no reason field in the data |
| P3 | There is no limit on bouncing | 5,131 incidents were reassigned twice or more; only 31.6% of them met SLA |
| P4 | Priority is often not checked | 23.2% of incidents have no priority confirmation; they met SLA 50.5% of the time vs. 67.3% |
| P5 | Urgent incidents follow the same path as everything else | Critical and High: 60.9% reassigned, 1.0% met SLA |
| P6 | Group 70 is a hub for most movement | 56.1% of all hand-offs go into or out of it |

## To-be: proposed process

```mermaid
flowchart TD
    A([User calls the service desk]) --> B[Agent logs the incident<br/>category, subcategory, priority]
    B --> C{Critical or High?}
    C -- Yes --> D[Mandatory priority check<br/>with a short triage checklist]
    D --> E[Major incident path:<br/>named owner within 15 minutes]
    C -- No --> F[Routing table v2 picks the group<br/>from category + subcategory]
    F --> G[Resolver group reviews the ticket]
    G --> H{Is it ours?}
    H -- No --> I[Return with a reason code<br/>and suggested group]
    I --> J{Second reassignment?}
    J -- No --> G
    J -- Yes --> K[Dispatcher lead decides the owner<br/>owner cannot reassign again]
    K --> M
    H -- Yes --> M[Work on the incident]
    E --> M
    M --> N[Resolve and close]
    I -.-> R[(Reason codes)]
    R -.-> W[Weekly routing review<br/>updates the routing table]
    W -.-> F
```

## Changes and expected effect

| Change | Fixes | Expected effect | How we will know |
|---|---|---|---|
| C1. Routing table v2: category + subcategory → group, starting with Category 23 | P1 | Fewer wrong first assignments | First-time-right for Category 23 from 19.4% toward 60% |
| C2. Reason code when a group sends a ticket back | P2 | Every bounce becomes a data point | ≥ 90% of reassignments carry a code other than "Other" |
| C3. Escalate to the dispatcher lead after the second reassignment | P3 | Long bounce chains stop | Share of incidents with 3+ reassignments (today 11.4%) falls |
| C4. Mandatory priority check and major-incident path for Critical and High | P4, P5 | Urgent incidents get an owner quickly | Critical + High SLA met from 1.0% upward; confirmation 100% |
| C5. Weekly routing review using reason codes | P1, P2, P6 | The routing table keeps improving | Number of rule changes per month; reassignment rate trend |
