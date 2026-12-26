---
name: PayRun
context: payroll
type: aggregate-root
status: draft
definition: "The working out of every staff member's pay for one pay period, held until a payroll officer releases it."
aliases: [payroll run]
not_to_be_confused_with: []
relations:
  - { verb: "covers", to: PayPeriod, from_count: "0..1", to_count: "1" }
  - { verb: "contains", to: PayLine, from_count: "1", to_count: "0..*", kind: composition }
attributes:
  - { name: period, type: "PayPeriod", required: true }
  - { name: startedBy, type: "payroll officer", required: true }
  - { name: releasedBy, type: "payroll officer", required: false }
sources: [FR-024, FR-025, NFR-013]
open_questions: ["OPEN-022: what happens after release: payment and payslips and reports"]
life_out: [change]
---

# PayRun

The working out of every staff member's pay for one pay period, held until a payroll officer releases it. Nobody is
paid from a pay run that is not released.

Rules: RULE-016, RULE-017.

**Out of its life here:** change, because a calculated run is discarded and run again (UC-010 5a), and a released
run never changes; how a released run is corrected waits for OPEN-022.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | A period's pay is checked and released whole. | a pay line per person on its own: a release could leave half the staff unpaid | HR Open Standards payroll run, unverified |
| Aggregate root | PayRun | Its pay lines are saved and released with it. | | |

## Built as

Stored in table `py_pay_run`, its lines in `py_pay_line`, of the [payroll data](../../architecture/data/payroll.md); served by the [payroll-service API](../../architecture/api/payroll-service.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/pay-run-states.puml) and each use case's own state diagram draw
from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `calculated` | every staff member's pay is worked out and held for checking; nobody is paid | no |
| `released` | the payroll officer has released it; it can no longer change | yes |
| `discarded` | the payroll officer threw it away before release, so the period can be run again | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | start the pay run | payroll officer | the period has ended; no other pay run of the period that is not discarded (RULE-017); no open spell in the period; every staff member has pay terms | `calculated` | one pay line per staff member (RULE-016) | UC-010 step 3 |
| `calculated` | release | payroll officer | | `released` | ready to be paid (OPEN-022) | UC-010 step 6 |
| `calculated` | discard | payroll officer | | `discarded` | | UC-010 5a |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `calculated` or `released` | start another for the same period | refuses: "Payroll for this period has already been run."; nothing changes | AC-010-04 |
| `released` | release or discard | refuses: "This pay run has already been released."; it stays `released` | AC-010-10 |
