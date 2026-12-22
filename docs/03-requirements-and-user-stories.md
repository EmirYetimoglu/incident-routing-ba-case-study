# 3. Requirements and user stories

Priority uses MoSCoW: **M**ust, **S**hould, **C**ould, **W**on't (this time).

## Business requirements

| ID | Requirement | Objective |
|---|---|---|
| BR-1 | Incidents reach the group that can resolve them on the first assignment more often. | O2, O3 |
| BR-2 | Every time a ticket is sent back, the organisation knows why. | O1 |
| BR-3 | No incident keeps bouncing without a person deciding who owns it. | O1, O4 |
| BR-4 | Critical and High incidents have a checked priority and a named owner quickly. | O4, O5 |
| BR-5 | Routing quality is measured and reviewed every week. | O1–O4 |

## Functional requirements

| ID | Requirement | Priority | Traces to |
|---|---|:-:|---|
| FR-1 | The system assigns the group from **category + subcategory** using a maintained routing table. | M | BR-1 |
| FR-2 | The routing table can be changed by the tool administrator without a code release and keeps a change history (who, when, old and new group). | M | BR-1, BR-5 |
| FR-3 | When a resolver group reassigns an incident, it must choose a **reason code** from a list and may suggest a target group. | M | BR-2 |
| FR-4 | If the reason code is "Other", a free-text comment of at least 10 characters is required. | M | BR-2 |
| FR-5 | On the **second** reassignment, the incident goes to the dispatcher lead queue instead of the suggested group. | M | BR-3 |
| FR-6 | The group chosen by the dispatcher lead cannot reassign the incident again; it can only escalate to the lead with a comment. | S | BR-3 |
| FR-7 | For Critical and High incidents, the agent cannot save the ticket until the priority confirmation checkbox and the triage checklist are completed. | M | BR-4 |
| FR-8 | Critical and High incidents notify the on-duty major incident manager and show a 15-minute "owner assigned" timer. | S | BR-4 |
| FR-9 | A weekly report lists reassignments by reason code, category and group pair, with the top 10 routing paths. | M | BR-5 |
| FR-10 | The dashboard shows the KPIs in [document 4](04-kpis.md) with a weekly trend and a filter by category and group. | S | BR-5 |
| FR-11 | The system suggests a group from past tickets with the same category and subcategory. | C | BR-1 |
| FR-12 | Automatic routing by machine learning on the ticket text. | W | BR-1 |

### Reason codes (first version)

`Wrong category` · `Needs another skill or team` · `Missing information from caller` · `Duplicate of another incident` ·
`Belongs to a vendor` · `Priority wrong` · `Other (comment required)`

## Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-1 | Assignment by the routing table takes under 2 seconds after the ticket is saved. |
| NFR-2 | Reason codes and routing table changes are kept for at least 24 months for audit and trend analysis. |
| NFR-3 | The extra fields add no more than 15 seconds to a normal (Moderate/Low) ticket. |
| NFR-4 | Only the tool administrator role can edit the routing table; all roles can view it. |

## User stories

**US-1: Right group the first time** (FR-1)
> As a service desk agent, I want the group to be chosen from the category and subcategory, so that I do not
> have to guess and the ticket does not bounce.

```gherkin
Given the routing table maps "Category 23 / Subcategory 174" to "Group 72"
When I save a new incident with that category and subcategory
Then the incident is assigned to "Group 72"
And the assignment history shows "routing table v2" as the source
```

*Example mapping. In the data, Subcategory 174 is the largest part of Category 23 (556 incidents); most of them end
in Group 70 (162) or Group 72 (120), while they start in Group 20. The real mapping comes out of the first routing
review (query Q12).*

**US-2: Say why it is not ours** (FR-3, FR-4)
> As a resolver group member, I want to send a wrong ticket back with a reason, so that the routing rules get fixed
> and I stop receiving the same kind of ticket.

```gherkin
Given an incident is assigned to my group
When I reassign it without choosing a reason code
Then the system does not save the change and asks for a reason code

Given I choose the reason code "Other"
When I leave the comment empty or shorter than 10 characters
Then the system does not save the change
```

**US-3: Stop the ping-pong** (FR-5, FR-6)
> As a dispatcher lead, I want incidents that have already bounced once to come to me, so that I can decide the
> owner before the SLA runs out.

```gherkin
Given an incident has been reassigned once
When a group reassigns it a second time
Then it goes to the "Dispatcher lead" queue, not to the suggested group
And the lead sees both reason codes and the suggested group

Given the lead assigns the incident to "Group 25"
When a member of Group 25 tries to reassign it
Then the only option is "Escalate to lead" with a mandatory comment
```

**US-4: Check urgent priorities** (FR-7, FR-8)
> As the incident process owner, I want every Critical and High ticket to have a confirmed priority and a named
> owner within 15 minutes, so that urgent incidents do not wait in a normal queue.

```gherkin
Given I create an incident with priority "2 - High"
When I try to save without ticking "Priority confirmed" and the triage checklist
Then the incident is not saved

Given a Critical incident is saved
Then the on-duty major incident manager is notified
And a 15-minute "owner assigned" timer is shown on the incident
```

**US-5: See what bounces** (FR-9, FR-10)
> As the service desk manager, I want a weekly list of the top routing paths and reason codes, so that I know
> which rule to change first.

```gherkin
Given a week of reassignments with reason codes
When I open the weekly routing report
Then I see the 10 most common "from group → to group" pairs with counts
And the share of each reason code
And I can filter by category
```

**US-6: Change a rule safely** (FR-2, NFR-4)
> As the tool administrator, I want to change one routing rule and see its history, so that I can undo a bad change.

```gherkin
Given I have the tool administrator role
When I change the group for "Category 23 / Subcategory 174"
Then the change is saved with my name, the time, the old group and the new group
And a user without the administrator role cannot edit the routing table
```
