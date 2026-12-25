---
uid: 01a2ac40-fd30-7f2f-a7a6-ff0994d1e7c0
type: architecture
service: tracking
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: draft
---

# Tracking: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. The use case step each operation serves is filled by `/vbench:usecase`. Data: [data](../data/tracking.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `reportFix` | `tracking.ReportFix` | UC-001 step 1 | device adapters | the changed record | yes, with a request ID |
| `openRegion` | `tracking.Positions` | UC-002 step 1 | dispatcher | the changed record | yes, with a request ID |
| `showTrain` | `tracking.Positions` | UC-002 step 5 | dispatcher | the changed record | yes, with a request ID |
| `acknowledgeAlert` | `tracking.Positions` | UC-002 step 6 | dispatcher, own regions | the changed record | yes |
| `isTrainKnown` | `tracking.Positions` | UC-015 step 2 | payroll service, rate-limited (NFR-019) | yes or no | yes |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the dispatcher does not control the region | "You do not control this region." | warn, with who and what | AC-002-05 |
| `train.bad-state` | `Gone`: position report | ignores it and logs it; the train is the neighbour's | info | AC-013-09 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `PositionUpdated` | `tracking` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
| `TrainWentSilent` | `tracking` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
