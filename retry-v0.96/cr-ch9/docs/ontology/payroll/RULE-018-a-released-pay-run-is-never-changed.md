---
id: RULE-018
name: A released pay run is never changed
context: payroll
status: draft
statement: "A pay period has at most one released pay run; a released pay run and its payslips are never changed; pay found wrong later is corrected by an adjustment in a later pay run that names the run it corrects."
applies_to: [PayRun, Payslip]
satisfies: [FR-051, FR-052]
enforced_in: []
proved_by: []
open_questions:
  - "OPEN-023: the bank, its payment format and cut-off"
---

# RULE-018: A released pay run is never changed

A pay period has at most one released pay run; a released pay run and its payslips are never changed; pay found wrong later is corrected by an adjustment in a later pay run that names the run it corrects. It serves FR-051 and FR-052; without it, staff could be paid twice for one period, and what was paid could not be shown.
