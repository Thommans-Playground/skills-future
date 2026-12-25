---
uid: 01a2ac40-fd30-7565-892a-5b4b069ff584
type: architecture
service: interchange
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: approved
---

# Interchange: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. The use case step each operation serves is filled by `/vbench:usecase`. Data: [data](../data/interchange.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `receiveOffer` | `interchange.NeighbourInbox` | UC-013 step 1 | neighbour adapter | the changed record | yes, with a request ID |
| `acceptHandover` | `interchange.Handover` | UC-013 step 3 | dispatcher, entry region | the changed record | yes, with a request ID |
| `refuseHandover` | `interchange.Handover` | UC-013 3a | dispatcher, entry region | the changed record | yes, with a request ID |
| `trainNearBoundary` | `interchange.BoundaryWatch` | UC-013 1a, step 5 | messaging (events) | the changed record | yes, with a request ID |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the dispatcher does not control the region | "You do not control this region." | warn, with who and what | AC-013-01 |
| `train-handover.bad-state` | `Refused`: pass boundary point | refuses the train's entry: the dispatcher is warned and protection treats it as a conflict | info | AC-013-07 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
