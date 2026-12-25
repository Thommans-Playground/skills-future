---
name: CrewDuty
context: payroll
type: aggregate-root
status: draft
definition: "One spell on duty by a train crew member, from signing on to signing off, with the trains they crewed; never changed, only corrected by a later duty."
aliases: [duty, shift]
not_to_be_confused_with:
  - { name: TrainRoute, because: "a route is where a train goes; a duty is when a person works, whatever trains they crew" }
relations:
  - { verb: "corrects", to: CrewDuty, from_count: "0..1", to_count: "0..1" }
attributes:
  - { name: dutyId, type: "id", required: true }
  - { name: staffId, type: "StaffMember id", required: true }
  - { name: signedOnAt, type: "date-time", required: true }
  - { name: signedOffAt, type: "date-time, optional", required: true }
  - { name: trainIds, type: "list of Train id", required: true }
  - { name: flags, type: "list: open too long, train not checked", required: true }
  - { name: corrects, type: "duty id, optional", required: true }
  - { name: reason, type: "text, for a correction", required: true }
  - { name: status, type: "state", required: true }
sources: [FR-045, FR-046, FR-047, FR-048, REQ-015]
open_questions:
  - "OPEN-020: crews planned for trains are not known; duty sign-on is the source"
life_out: [remove]
---

# CrewDuty

One spell on duty by a train crew member, from signing on to signing off, with the trains they crewed; never changed, only corrected by a later duty. It is the source of a crew member's hours (FR-047), in place of the planned crews the change request assumed the system knew (OPEN-020).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Signed on and off by the crew member, corrected by the clerk, each on its own. | entity of StaffMember: duties are many and saved one at a time | time and attendance clock records (unverified) |
| Aggregate root | CrewDuty | A duty and its flags are saved together; a correction is a new duty (RULE-017). |  |  |
| Trains | held by ID | Train belongs to tracking; payroll only checks the ID is known. | a copy of the train: would couple payroll to tracking's model |  |

## Built as

Stored in table `pay_crew_duty` of the [payroll data](../../architecture/data/payroll.md); served by the [payroll operations](../../architecture/api/payroll.md), in the payroll hexagon on the [hexagons page](../../architecture/hexagons.md).

## Lifecycle

The table is the record. The [state diagram](diagrams/crew-duty-states.puml) and each use case's own state diagram draw from it, and name the same states.

### States

| State | Means | Ends here? |
|---|---|---|
| `OnDuty` | signed on, not yet off | no |
| `SignedOff` | the current word on that spell of work | no |
| `Corrected` | a later duty corrects it; kept as it was | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | sign on | Train crew member | no duty of theirs is `OnDuty` | `OnDuty` | flagged if a train is not checked | UC-015 step 2 |
| `OnDuty` | sign off | Train crew member |  | `SignedOff` | hours shown | UC-015 step 4 |
| `OnDuty` | open past the set limit | timer |  | `OnDuty` | flagged for the payroll clerk | UC-015 3a |
| (new) | add a missing duty | Payroll clerk | a reason is given | `SignedOff` | logged | UC-015 5a |
| `OnDuty` | corrected by a new duty | Payroll clerk | the correction names it and gives a reason (RULE-017) | `Corrected` | logged | UC-015 5a |
| `SignedOff` | corrected by a new duty | Payroll clerk | the correction names it and gives a reason (RULE-017) | `Corrected` | logged | UC-015 5a |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `OnDuty` | sign on again | refuses: "You are already on duty since <time>" | AC-015-03 |
| `SignedOff` | edit or delete | refuses: "Duties cannot be changed; add a correction" | AC-015-07 |
| `Corrected` | edit or delete | refuses: "Duties cannot be changed; add a correction" | AC-015-07 |

Out of its life on purpose (assumed): removing a duty (`remove`), by RULE-017.
