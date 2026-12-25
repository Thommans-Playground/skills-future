---
uid: 01a2ac40-fd30-769a-a792-5b6a2a0199c5
type: architecture
service: operations
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: approved
---

# Operations: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. The use case step each operation serves is filled by `/vbench:usecase`. Data: [data](../data/operations.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `heartbeatMissed` | `operations.Heartbeat` | UC-014 step 1 | node agents | the changed record | yes, with a request ID |
| `nodeStates` | `operations.NodeHealth` | UC-014 step 4 | system operator | the changed record | yes |
| `takeOutOfService` | `operations.NodeHealth` | UC-014 4a | system operator | the changed record | yes, with a request ID |
| `returnNode` | `operations.NodeHealth` | UC-014 step 5 | system operator | the changed record | yes, with a request ID |
| `createBackup` | `operations.Restore` | UC-014 *b | system operator, schedule | the changed record | yes, with a request ID |
| `restore` | `operations.Restore` | UC-014 4c | system operator | the changed record | yes, with a request ID |
| `readLog` | `operations.Log` | UC-014 *a | system operator | the changed record | yes |
| `writeLog` | `operations.Log` | UC-014 *a | services | the changed record | yes, with a request ID |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the dispatcher does not control the region | "You do not control this region." | warn, with who and what | AC-014-05 |
| `node.bad-state` | `Active`: take out of service | "Take out only a standby node" | info | AC-014-05 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `NodeFailed` | `operations` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
