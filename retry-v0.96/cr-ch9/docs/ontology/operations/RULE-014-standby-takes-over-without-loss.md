---
id: RULE-014
name: The standby takes over without loss
context: operations
status: approved
statement: "When an active node fails, its standby becomes active holding every position, route and order the failed node had accepted."
applies_to: [Node]
satisfies: [FR-039, NFR-007]
enforced_in: []
proved_by: []
open_questions: ["OPEN-012: the failover time is assumed"]
---

# RULE-014: The standby takes over without loss

When an active node fails, its standby becomes active holding every position, route and order the failed node had accepted. It serves FR-039, NFR-007; without it, a node failure would lose trains' positions or orders.
