---
uid: 01a2ac40-fd30-78c5-8b17-75b549f4e04b
type: architecture
service: train-health
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: approved
---

# Train health: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. The use case step each operation serves is filled by `/vbench:usecase`. Data: [data](../data/train-health.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `receiveReading` | `health.ReportReading` | UC-011 step 1 | onboard adapter | the changed record | yes, with a request ID |
| `predictFailure` | `health.Predict` | UC-011 step 4 | messaging (events) | the changed record | yes, with a request ID |
| `recordMaintenance` | `health.RecordMaintenance` | UC-012 step 3 | maintenance crew | the changed record | yes, with a request ID |
| `correctRecord` | `health.RecordMaintenance` | UC-012 3a | maintenance crew | the changed record | yes, with a request ID |
| `fitUnit` | `health.RecordMaintenance` | UC-012 3d | maintenance crew | the changed record | yes, with a request ID |
| `showHistory` | `health.History` | UC-012 step 1 | maintenance crew, dispatcher, engineer of the train | the changed record | yes, with a request ID |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the dispatcher does not control the region | "You do not control this region." | warn, with who and what | AC-012-08 |
| `maintenance-record.bad-state` | `Recorded`: edit or delete | "Maintenance records cannot be changed; add a correction" | info | AC-012-06 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `UnitAlarmRaised` | `train-health` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
| `FailureRiskRaised` | `train-health` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
| `MaintenanceRecorded` | `train-health` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
