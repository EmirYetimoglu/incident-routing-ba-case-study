-- Baseline numbers for the incident routing case study.
-- Runs on tickets.db built by github.com/EmirYetimoglu/it-incident-sla-analysis (SQLite 3.25+).
-- Tables: incidents (one row per incident, latest state) and events (full event log).

-- Q1. Baseline KPIs
SELECT COUNT(*)                                                   AS incidents,
       ROUND(100.0 * AVG(made_sla), 1)                            AS sla_met_pct,
       ROUND(100.0 * AVG(reassignment_count > 0), 1)              AS reassigned_pct,
       ROUND(100.0 * AVG(reopen_count > 0), 1)                    AS reopened_pct,
       ROUND(100.0 * AVG(u_priority_confirmation), 1)             AS priority_confirmed_pct
FROM incidents;

-- Q2. Categories that bounce most (top 10 by volume)
SELECT category,
       COUNT(*)                                                   AS incidents,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM incidents), 1) AS share_pct,
       ROUND(100.0 * AVG(reassignment_count > 0), 1)              AS reassigned_pct,
       ROUND(100.0 * AVG(made_sla), 1)                            AS sla_met_pct
FROM incidents
GROUP BY category
ORDER BY incidents DESC
LIMIT 10;

-- Q3. First assignment group: how often its incidents are moved on
WITH ordered AS (
    SELECT number, assignment_group,
           ROW_NUMBER() OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS rn
    FROM events
    WHERE assignment_group IS NOT NULL
),
first_group AS (
    SELECT number, assignment_group AS first_group FROM ordered WHERE rn = 1
)
SELECT f.first_group,
       COUNT(*)                                                   AS incidents,
       ROUND(100.0 * AVG(i.reassignment_count > 0), 1)            AS moved_on_pct,
       ROUND(100.0 * AVG(i.made_sla), 1)                          AS sla_met_pct
FROM first_group f
JOIN incidents i ON i.number = f.number
GROUP BY f.first_group
ORDER BY incidents DESC
LIMIT 8;

-- Q4. Most common hand-offs between groups (group A -> group B)
WITH ordered AS (
    SELECT number, assignment_group,
           LAG(assignment_group) OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS prev_group
    FROM events
    WHERE assignment_group IS NOT NULL
)
SELECT prev_group AS from_group,
       assignment_group AS to_group,
       COUNT(*) AS handoffs
FROM ordered
WHERE prev_group IS NOT NULL AND prev_group <> assignment_group
GROUP BY prev_group, assignment_group
ORDER BY handoffs DESC
LIMIT 10;

-- Q5. Where Category 23 starts and where it ends
WITH ordered AS (
    SELECT number, assignment_group,
           ROW_NUMBER() OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS rn
    FROM events
    WHERE assignment_group IS NOT NULL
)
SELECT o.assignment_group AS first_group,
       i.assignment_group AS final_group,
       COUNT(*)           AS incidents
FROM ordered o
JOIN incidents i ON i.number = o.number
WHERE o.rn = 1 AND i.category = 'Category 23'
GROUP BY o.assignment_group, i.assignment_group
ORDER BY incidents DESC
LIMIT 5;

-- Q6. Priority confirmed at triage vs SLA
SELECT u_priority_confirmation                                    AS priority_confirmed,
       COUNT(*)                                                   AS incidents,
       ROUND(100.0 * AVG(made_sla), 1)                            AS sla_met_pct
FROM incidents
GROUP BY u_priority_confirmation;

-- Q7. Critical and High incidents: reassignment and SLA
SELECT priority,
       COUNT(*)                                                   AS incidents,
       ROUND(100.0 * AVG(reassignment_count > 0), 1)              AS reassigned_pct,
       ROUND(100.0 * AVG(made_sla), 1)                            AS sla_met_pct
FROM incidents
GROUP BY priority
ORDER BY priority;

-- Q7b. Critical and High together
SELECT COUNT(*)                                                   AS incidents,
       ROUND(100.0 * AVG(reassignment_count > 0), 1)              AS reassigned_pct,
       ROUND(100.0 * AVG(made_sla), 1)                            AS sla_met_pct
FROM incidents
WHERE priority IN ('1 - Critical', '2 - High');

-- Q8. First-time-right routing: the group that first received the incident also resolved it.
--     Only incidents where both the first and the final group are known (22,761).
WITH ordered AS (
    SELECT number, assignment_group,
           ROW_NUMBER() OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS rn
    FROM events
    WHERE assignment_group IS NOT NULL
)
SELECT CASE WHEN i.category = 'Category 23' THEN 'Category 23' ELSE 'All other categories' END AS scope,
       COUNT(*)                                                     AS incidents,
       ROUND(100.0 * AVG(o.assignment_group = i.assignment_group), 1) AS first_time_right_pct
FROM ordered o
JOIN incidents i ON i.number = o.number
WHERE o.rn = 1 AND i.assignment_group IS NOT NULL
GROUP BY scope
UNION ALL
SELECT 'All incidents',
       COUNT(*),
       ROUND(100.0 * AVG(o.assignment_group = i.assignment_group), 1)
FROM ordered o
JOIN incidents i ON i.number = o.number
WHERE o.rn = 1 AND i.assignment_group IS NOT NULL;

-- Q9. Share of all group hand-offs that go into or out of Group 70
WITH ordered AS (
    SELECT number, assignment_group,
           LAG(assignment_group) OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS prev_group
    FROM events
    WHERE assignment_group IS NOT NULL
)
SELECT COUNT(*)                                                                    AS handoffs,
       SUM(prev_group = 'Group 70' OR assignment_group = 'Group 70')               AS via_group_70,
       ROUND(100.0 * SUM(prev_group = 'Group 70' OR assignment_group = 'Group 70') / COUNT(*), 1) AS via_group_70_pct
FROM ordered
WHERE prev_group IS NOT NULL AND prev_group <> assignment_group;

-- Q10. Long bounce chains: incidents reassigned twice or more
SELECT COUNT(*)                                                   AS incidents,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM incidents), 1) AS share_pct,
       ROUND(100.0 * AVG(made_sla), 1)                            AS sla_met_pct
FROM incidents
WHERE reassignment_count >= 2;

-- Q11. Knowledge flag vs SLA (open question for stakeholders)
SELECT knowledge,
       COUNT(*)                                                   AS incidents,
       ROUND(100.0 * AVG(made_sla), 1)                            AS sla_met_pct
FROM incidents
GROUP BY knowledge;

-- Q12. Category 23: which group finally resolves each subcategory (input for routing table v2)
SELECT subcategory,
       assignment_group                                           AS final_group,
       COUNT(*)                                                   AS incidents
FROM incidents
WHERE category = 'Category 23' AND assignment_group IS NOT NULL
GROUP BY subcategory, assignment_group
ORDER BY incidents DESC
LIMIT 10;
