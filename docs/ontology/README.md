# Ontology

One name for each concept, and how they relate. The YAML in each file is the record.

## Context map

```mermaid
flowchart LR
  HR["HR legacy systems"]:::ext -- "employees · ACL" --> P["people"]
  P -- "employee, site, manager" --> L["leave (core)"]
  L -- "request events" --> N["notification"]
  L -- "every change" --> A["audit"]
  L -- "summary · open host" --> O["other systems"]:::ext
  S["portal single sign-on"]:::ext -- "who is signed in" --> L
  classDef ext stroke-dasharray: 4 3
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| HR legacy systems | people | anti-corruption layer | employees, sites, managers | the HR adapter |
| people | leave | customer-supplier | an employee's site, manager, approval need | in-process |
| leave | audit | published language | every change | in-process |
| leave | notification | published language | request events | the e-mail adapter |
| leave | other systems | open host | leave summary | the summary service |
| portal | leave | conformist | who is signed in | the sign-in adapter |

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [LeaveRequest](leave/leave-request.md) | leave | aggregate-root | one request for leave, and its decision |
| [LeaveCategory](leave/leave-category.md) | leave | aggregate-root | a kind of leave, with its rules |
| [Site](leave/site.md) | leave | aggregate-root | a place of work, with its rules |
| [Rule](leave/rule.md) | leave | value-object | one check a request must pass |
| [LeaveBalance](leave/leave-balance.md) | leave | aggregate-root | one employee's leave of one category for a year |
| [Award](leave/award.md) | leave | entity | personal time a manager gives |
| [Override](leave/override.md) | leave | entity | HR setting a refusal aside |
| [LeaveSummary](leave/leave-summary.md) | leave | value-object | what other systems may know of one employee's leave |
| [Employee](people/employee.md) | people | aggregate-root | a person, as HR describes them |
| [LogEntry](audit/log-entry.md) | audit | entity | who did what, when |

## Events

| Event | Context that publishes | Consumers | What they do with it | Version | Delivery |
|---|---|---|---|---|---|
| `request.submitted` | leave | notification | e-mail the manager when approval is needed | 1 | at least once |
| `request.decided` | leave | notification | e-mail the employee | 1 | at least once |
| `request.cancelled` | leave | notification | e-mail the manager | 1 | at least once |
| `request.waiting` | leave | notification | remind the manager | 1 | at least once |
