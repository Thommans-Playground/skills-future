---
id: RULE-016
name: Overtime beyond 8 hours a day or 40 a week
context: payroll
status: draft
statement: "Of a train crew member's hours in closed work spells, those beyond 8 in a day, and then those beyond 40 of the remaining hours in a pay week, are overtime paid at 1.5 times their normal hourly rate; no hour is counted as overtime twice."
applies_to: [WorkSpell, PayLine, StaffMember]
satisfies: [FR-024, AC-010-02]
enforced_in: []
proved_by: []
open_questions: ["OPEN-021: whether an hour beyond both limits is paid 1.5 once (assumed) and where a day and a week start", "OPEN-028: whether the calculation is built or bought"]
---

# RULE-016: Overtime beyond 8 hours a day or 40 a week

The customer's overtime rule. Daily overtime is counted first; the weekly limit then counts only the hours not already
paid as overtime, so a long day inside a long week is not paid twice (assumed: OPEN-021).
