---
context: payroll
kind: generic
status: draft
---

# payroll

Recording the hours train crew actually work, and working out every staff member's pay for each two-week pay period.
Added by [CR-001](../../changes/CR-001-payroll.md).

**Not responsible for:** trains, routes, positions or anything else that runs the railway (the six traffic contexts);
crew planning (nobody holds it: OPEN-019); tax, deductions and payment to the bank (OPEN-022); keeping staff records
up to date (taken over from the old machine: OPEN-024).

## Why this boundary

Staff, hours and pay change together and are payroll's own words: no traffic concept speaks of them, and none of
payroll's rules reads a train, route or position. Kept apart on purpose so payroll can never reach a traffic function
(NFR-012) and can go live before them (CTX-013). Generic: every employer pays its staff the same way, so a bought
package could fill it (OPEN-028). The split of time recording from pay follows HR Open Standards' time card and payroll
models, named from knowledge and not opened ([domain references](../../references/domains.md)).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [StaffMember](staff-member.md) | aggregate-root |  |
| [WorkSpell](work-spell.md) | aggregate-root | open → closed |
| [PayPeriod](pay-period.md) | value-object |  |
| [PayRun](pay-run.md) | aggregate-root | calculated → released; or discarded |
| [PayLine](pay-line.md) | entity |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| none | | no other context: separate ways |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| the six traffic contexts | nothing | separate ways | payroll must never reach them (NFR-012), and needs nothing of theirs to pay from recorded hours |

## Model

```mermaid
classDiagram
  direction LR
  class StaffMember {
    <<aggregate-root>>
  }
  class WorkSpell {
    <<aggregate-root>>
  }
  class PayPeriod {
    <<value-object>>
  }
  class PayRun {
    <<aggregate-root>>
  }
  class PayLine {
    <<entity>>
  }
  WorkSpell "0..*" --> "1" StaffMember : is worked by
  PayRun "0..1" --> "1" PayPeriod : covers
  PayRun "1" *-- "0..*" PayLine : contains
  PayLine "0..*" --> "1" StaffMember : pays
```

## Built as

Hexagon: [payroll](../../architecture/hexagons.md#payroll). Data: [data](../../architecture/data/payroll.md). Endpoints: [payroll-service API](../../architecture/api/payroll-service.md).

## Use cases here

UC-009 Record work spell; UC-010 Run payroll.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | A new context, payroll, kept apart from the six traffic contexts (separate ways)? | yes | assumed: yes |
| 2026-12-26 | Put planned crews in the routing context's traffic plan? | no: it would tie pay to routing | assumed: no → OPEN-019 |
| 2026-12-26 | Can a train crew member also hold a traffic role (a driver who is also a dispatcher)? | unknown: ask the customer | assumed: unknown → OPEN-027 |
