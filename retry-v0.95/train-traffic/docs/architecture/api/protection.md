---
uid: 01a2ac40-fd30-7260-9e69-ff11ac3f4cf4
type: architecture
service: protection
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: approved
---

# Protection: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. The use case step each operation serves is filled by `/vbench:usecase`. Data: [data](../data/protection.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `recordConflicts` | `protection.Predict` | UC-008 step 1 | messaging (events) | the changed record | yes, with a request ID |
| `submitOrder` | `protection.OrderTrain` | UC-009 step 1 | dispatcher, own regions | the changed record | yes, with a request ID |
| `acknowledgeOrder` | `protection.OrderTrain` | UC-009 step 3 | train engineer, own train | the changed record | yes |
| `releaseOrder` | `protection.OrderTrain` | UC-010 step 1 | dispatcher, own regions | the changed record | yes, with a request ID |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the dispatcher does not control the region | "You do not control this region." | warn, with who and what | AC-009-05 |
| `conflict.bad-state` | `Intervened`: automatic release | the system never releases a stop itself (RULE-008) | info | AC-008-08 |
| `movement-order.bad-state` | `InForce`: release while a conflict remains | "A conflict remains for this train"; the order stays in force | info | AC-010-02 |
| `movement-order.bad-state` | `InForce`: release by a dispatcher not in control | "You do not control this region" | info | AC-010-02 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `ConflictPredicted` | `protection` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
| `StopCommanded` | `protection` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
