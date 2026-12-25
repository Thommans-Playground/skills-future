---
context: staff
kind: supporting
status: approved
---

# Staff

Who works here, at which site, who approves their leave, and which roles they hold in this application, as HR's
legacy systems and the portal's sign-on say.

**Not responsible for:** the employee master record, which stays in HR's legacy systems; leave of any kind (leave).

## Why this boundary

HR's model of a person is not ours: it is translated once, at this context's edge, so the core never sees legacy
field names. HR data standards model the person and their employment apart from time off in the same way
(unverified, see [domain references](../../references/domains.md)).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Employee](employee.md) | aggregate-root | Active → Left |
| [Site](site.md) | value-object | |
| [EmployeeChanged](employee-changed.md) | domain-event | |
| [HrLegacySystem](hr-legacy-system.md), [PortalSignOn](portal-sign-on.md) | external-system | |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| employee lookup (site, approving manager, needs approval, roles); find by employee number, name or site | query | leave, leave-policy |
| who is signed in | query | every driving adapter |
| `employee.changed` | event | leave |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| HrLegacySystem | the HR feed | anti-corruption layer | keeps the legacy model out of the core |
| PortalSignOn | the sign-in check | conformist | we take the portal's session as it is |
| audit | the activity log | conformist | approval marks and roles are logged |

## Model

```mermaid
classDiagram
  direction LR
  class Employee { <<aggregate-root>> }
  Employee "0..*" --> "1" Site : works at
  Employee "0..*" --> "0..1" Employee : is approved by
```

## Built as

Data: [staff data](../../architecture/data/staff.md). Hexagon: [staff](../../architecture/hexagons.md#staff).
