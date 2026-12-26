---
id: RULE-017
name: One pay run per pay period, each person once
context: payroll
status: draft
statement: "For each pay period there is at most one pay run that is not discarded, and it holds exactly one pay line for each staff member."
applies_to: [PayRun, PayLine, PayPeriod]
satisfies: [FR-025, AC-010-01, AC-010-04]
enforced_in: []
proved_by: []
open_questions: ["OPEN-022: what follows a released run", "OPEN-023: how other staff are paid", "OPEN-024: where staff records come from", "OPEN-028: whether pay runs are built or bought"]
---

# RULE-017: One pay run per pay period, each person once

Without it someone is paid twice for a period, or left out.
