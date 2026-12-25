---
uid: 01a2ac40-fd30-7ea9-8533-80925c8afbc3
type: architecture
service: network
contract: not written yet: the operations below are the driving ports' calls; the message format waits for the messaging decision
updated: 2026-12-25
status: approved
---

# Network: operations and errors

The calls this service answers, through its driving ports on the [hexagons page](../hexagons.md), and what each
failure means. The use case step each operation serves is filled by `/vbench:usecase`. Data: [data](../data/network.md).

## Operations

| Operation | Port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `takeOutOfService` | `network.ManageTrack` | UC-006 step 1 | dispatcher, own regions | the changed record | yes, with a request ID |
| `returnToService` | `network.ManageTrack` | UC-006 step 5 | dispatcher, own regions | the changed record | yes, with a request ID |
| `offerControl` | `network.HandOverControl` | UC-007 step 1 | dispatcher, controller | the changed record | yes, with a request ID |
| `acceptControl` | `network.HandOverControl` | UC-007 step 4 | dispatcher offered to | the changed record | yes, with a request ID |
| `declineControl` | `network.HandOverControl` | UC-007 3a, 3b | dispatcher offered to | the changed record | yes, with a request ID |
| `sections` | `network.Sections` | UC-001 step 4, UC-004 step 4 | services | the changed record | yes |
| `controller` | `network.Control` | UC-004 step 1, UC-008 step 4, UC-009 step 1 | services | the changed record | yes |

## Errors

Every error has a stable `code`; the console picks its message by code.

| Code | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|
| `auth.forbidden` | the role may not do this, or the dispatcher does not control the region | "You do not control this region." | warn, with who and what | AC-006-06 |
| `region.bad-state` | `Controlled`: route, order or closure by another dispatcher | "You do not control this region"; logged | info | AC-007-05 |
| `region.bad-state` | `HandoverOffered`: accept by a dispatcher not offered | "This region was not offered to you" | info | AC-007-04 |
| `track-section.bad-state` | `OutOfService`: take out of service | "Section <id> is already out of service" | info | AC-006-03 |
| `track-section.bad-state` | `OutOfService`: route over it | "Section <id> is not available" | info | AC-004-04 |
| `internal` | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `SectionClosed` | `network` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
| `ControlHandedOver` | `network` | after the save commits | 1 | see the [ontology's Events table](../../ontology/README.md#events) |
