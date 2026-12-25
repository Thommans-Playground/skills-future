---
uid: 01a2abd3-8ff0-7b3d-ab76-8cba37631a6f
type: architecture
updated: 2026-12-25
status: draft
system: vacation-tracking
release: none yet
---

# Vacation tracking: solution architecture

Employees ask for leave, rules check it at once, and at most their manager approves. Context:
[system context](../requirements/context.md). Principles: [design principles](principles.md).

### Built and not built

| Part | Designed | Built | State | Why not further |
|---|---|---|---|---|
| leave, leave-policy, staff, audit modules | yes | no | designed only | Plan stage |
| every adapter's technology | no | no | designed only | waits for OPEN-013 |

## Decisions at a glance

No decision is recorded yet. Each open choice is in [Choices still open](hexagons.md#choices-still-open).

## Logical view

One service, `vacation-tracking`, of four modules, one per bounded context: [hexagons](hexagons.md). Domain:
[ontology](../ontology/README.md).

| Flow | Kind | Path |
|---|---|---|
| ask for leave | request and reply | portal page → leave → leave-policy (rules check) → leave saves request, log entry, outbox row → reply |
| tell the manager | event | outbox `leave-request.status-changed` → e-mail sender → CompanyEmail |
| review leave for compliance | request and reply, read only | portal page → leave (`leave.ReviewLeave`) → staff (employee number, name) → reply; nothing is saved (UC-013) |

## Process view

Three timers run beside the people's requests: the nightly HR feed (by 07:00), the daily reminders, and the daily rule
activation. Two submits of one employee are kept apart by a per-employee lock; every other save is guarded by a
version. Connections: [interfaces](interfaces.md).

## Physical view

The existing hardware and middleware (CTX-008); what they are is OPEN-013.

### Persistence

| Data group | Store, and why | Kept for | Trade-off accepted |
|---|---|---|---|
| requests, balances, rules, employees, log | one relational database: transactions across an aggregate and its log entry | requests and the employees they name: at least seven years after the leave's last day (NFR-014); the rest OPEN-010 | one database for four modules, kept apart by table prefix |

RPO and RTO: NFR-011 and NFR-012 in [system](../requirements/system.md).

## Scenarios (+1)

Request leave (UC-001) walks every module and the outbox; take in employee changes (UC-009) walks the anti-corruption
layer and the timers.
