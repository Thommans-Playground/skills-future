---
id: UC-014
uid: 01a2ac4d-36ea-7ea8-8637-9308b3741e3a
type: usecase
title: Keep the system running through a node failure
level: user-goal
actor: System operator
secondary_actors: []
contexts: [operations]
concepts: [Node, Backup, LogEntry, NodeFailed]
extends: 
needs: []
requirement: [REQ-010, REQ-011]
realises: [FR-039, FR-040, FR-041, FR-042, FR-053, FR-044, NFR-007, NFR-023, NFR-010, NFR-011]
status: draft
---

# UC-014: Keep the system running through a node failure

## Goal

Every capability keeps answering when a node fails, the system operator sees and repairs it, and data can be restored from backup with nothing accepted lost.

**Trigger:** A node, link, the GPS feed or a neighbour's link fails; or the system operator takes a standby out for work, or a store must be restored.

## Preconditions

- The system operator is signed in with the operator role.
- Each capability runs on an active and a standby node (FR-039).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-014-analysis-class.puml) · [robustness](diagrams/uc-014-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `heartbeatMissed(nodeId)` | 1-3 | the node is Active or Standby | the node is Failed; for an Active node the partner is Active; NodeFailed sent; the operator alerted; logged | AC-014-01, AC-014-02, AC-014-07 |
| `nodeStates()` | 4 | the caller has the operator role | none: a query; every node and link with its state | AC-014-03 |
| `returnNode(nodeId)` | 5-6, 4a | the node is Failed or OutOfService | the node is in step and Standby; logged | AC-014-04 |
| `takeOutOfService(nodeId)` | 4a | the node is Standby | the node is OutOfService; logged | AC-014-04, AC-014-05 |
| `restore(backupId)` | 4c | a backup exists | the store holds the backup plus what was accepted after it from the log; logged | AC-014-06 |
| `readLog(from, to)` | *a | the caller has the operator role | none: a query; log entries in time order | AC-014-08 |
| `writeLog(entry)` | *a | the writer is a hexagon of the system | the entry is appended; never changed | AC-014-08 |
| `createBackup()` | *b | the schedule is due, or the operator asks | a Backup of every store is kept off the node pair | AC-014-10 |

## Design

The classes that do the work, each in the core, a port or an adapter of the operations hexagon on the [hexagons page](../../architecture/hexagons.md) (`reference/ooad.md`). Diagrams: [design sequence](diagrams/uc-014-design-sequence.puml) · [design class diagram](diagrams/uc-014-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive heartbeat misses and operator actions | KeepRunningService | application | controller | it is the use case |
| decide which node of a pair is active | FailoverPolicy | domain | information expert | it holds the pair rule (RULE-014) |
| change a node's state and refuse bad moves | Node | domain | information expert | it holds its state |
| hear heartbeats | `node-agent` | driving adapter | mechanism: redundancy | decided once |
| keep nodes | `operations.NodeStore` | port | mechanism: keeping | decided once |
| take and restore backups | `operations.BackupStore` | port | mechanism: keeping | decided once |
| alert the operator | `operations.Alerts` | port | indirection | console or pager |
| write and read the log | `operations.LogStore` | port | mechanism: the log | decided once |
| publish NodeFailed | `operations.Events` | port | mechanism: messaging | decided once |
| refuse and say why | KeepRunningService | application | mechanism: refusals | decided once |

### Allocation

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1-3 failover | core | `operations.Heartbeat`, `operations.NodeStore`, `operations.Events`, `operations.Alerts` | `node-agent`, `store`, `messaging`, `alerts` |
| 4-6 states, return | core | `operations.NodeHealth` | `console/operator` |
| 4c restore | core | `operations.Restore`, `operations.BackupStore`, `operations.LogStore` | `console/operator`, `backup-store`, `store` |

### Phases

| Phase | What happens | Context | State after |
|---|---|---|---|
| 1. Failover | heartbeats stop; the standby takes over within 1 s | operations | `Failed`, partner `Active` |
| 2. Repair | the operator repairs and returns the node | operations | `Standby` |
| 3. Whole | the pair is redundant again | operations | `Active` and `Standby` |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing held; failover is decided by FailoverPolicy from heartbeats, so two nodes never both act as active: the newly active node is fenced in by an epoch number every adapter checks. |
| What else runs at the same time? | Every other use case keeps running through the failover: a route submit (UC-004) or order (UC-009) in flight at the failing node is either kept, and replicated, or not acknowledged to the dispatcher, who sees it fail and repeats it (both are safe to repeat). A restore (4c) stops writes to that capability until it reports done; a restore of the payroll store during a pay run (UC-016) sends the run back to be recalculated, and no released run is sent to the bank twice (RULE-018). Two operators returning the same node: the second is refused by the node's version. |
| How consistent is it? | Each store replicates synchronously to its standby before it acknowledges (NFR-007: nothing accepted is lost). |
| What if a part crashes mid-way? | That is this use case; a failover during a restore restarts the restore. |
| What does the actor see while waiting? | The alert, then the node display with the pair's state. |
| What does it cost? | Synchronous replication on every write; a backup schedule; the budget for heartbeats. |
| Pattern and decision | Active/standby with fencing; the products wait for OPEN-004. No ADR yet. |

## Main success scenario

1. An active node stops sending heartbeats.
2. Within 1 second, the system marks it Failed, makes its standby Active with every position, route and order it held, and publishes NodeFailed.
3. The system alerts the system operator, naming the node, its capability and the time.
4. The system operator opens the node display and sees every node and link with its state: active, standby, failed or out of service.
5. The system operator repairs the failed node and returns it.
6. The system brings it in step with its partner and marks it Standby; the pair is whole again. Each step is logged.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-014-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Node lifecycle](../../ontology/operations/diagrams/node-states.puml) · [this use case's view of Node](diagrams/uc-014-state.puml)

```mermaid
flowchart TD
  S1["1. Heartbeats stop"] --> S2
  S2["2. Failover within 1 s"] --> S3
  S3["3. Alert the operator"] --> S4
  S4["4. Operator sees node states"] --> S5
  S5["5. Repair and return"] --> S6
  S6["6. In step: Standby; logged"]
  S1 -- "1a. a link or feed fails" --> E1a["the system alerts the system operator, naming it"]
  S1 -- "1b. standby fails" --> E1b["the system marks it Failed and alerts the operator"]
  S4 -- "4a. take a standby out" --> E4a["the system marks it OutOfService while its partn…"]
  S4 -- "4b. take an active node out" --> E4b["the system refuses: "Take out only a standby node""]
  S4 -- "4c. restore from backup" --> E4c["the operator restores from the latest backup"]
  S2 -- "2a. both fail" --> E2a["the system alerts the operator and every user of…"]
```

## Extensions

- **1a.** A link, the GPS feed or a neighbour's link fails: the system alerts the system operator, naming it; nothing changes role.
- **1b.** The standby fails: the system marks it Failed and alerts the operator; the active node carries on alone, and the display shows the pair as not redundant.
- **4a.** The operator takes a standby out of service for work: the system marks it OutOfService while its partner stays Active; on return it is brought in step and marked Standby.
- **4b.** The operator tries to take an active node out: the system refuses: "Take out only a standby node".
- **4c.** A node pair's store is lost: the operator restores from the latest backup; the system restores plans, routes, orders, maintenance records, the event record, crew duties, staff pay details and pay runs (CR-001), replays what was accepted after the backup from the log, and reports "restored to <time>; nothing accepted lost".
- **2a.** Both nodes of a pair fail: the system alerts the operator and every user of that capability "<capability> unavailable"; protection's last orders stay in force onboard (CTX-004).

### At any step

- **\*a.** Every node change, alert, operator action and restore is written to the log, which no one can change (RULE-015); the operator reads it on the console.
- **\*b.** A backup of every store, the payroll store among them, is taken on the set schedule, kept off the node pair (FR-053).

## Postconditions

- On success: every capability kept answering; the operator was told; the pair is whole again; everything is logged.
- On any failure: a capability that cannot be kept running is announced to its users, never silently absent.

## Business rules

- RULE-014: the standby takes over without loss.
- RULE-015: the log is append only.

## Acceptance criteria

In [UC-014.feature](UC-014.feature).

## Examples judged

From the examples tables under the requests; each verdict is assumed, since no one could be asked.

| Scenario | Request | Verdict | Became |
|---|---|---|---|
| The protection node fails at peak: the standby takes over in under a second | REQ-011 | adopted | AC-014-01 |
| A store is lost and restored: nothing accepted is lost | REQ-011 | adopted | AC-014-06 |

## Open questions

- OPEN-004: whether off-the-shelf parts give the redundancy
- OPEN-016: how long a restore may take
- OPEN-012: the 1-second failover is assumed

## Asked

No one could be asked during this run: each question was settled with its recommended answer, and the review and approval were not given.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Life check: is installing or retiring a node in the system? | out: deployment steps | assumed: out: life_out [make, remove] on Node |
| 2026-12-25 | Life check: can a backup be changed or removed? | out: a copy of one moment; retention is OPEN-015 | assumed: out: life_out [change, remove] on Backup |
| 2026-12-25 | Life check: does a use case take a backup? | in: on schedule (*b) | assumed: in: createBackup, UC-014 *b |
| 2026-12-25 | Life check: does a use case change a node? | in: failover, take out, return | assumed: in: steps 2, 4a, 6; life.py's word list does not see it |
| 2026-12-25 | Who installs a new node? | the system operator, outside this use case | assumed: left out of this use case: install is a deployment step |
| 2026-12-25 | How is a split pair (both active) prevented? | fencing by epoch | assumed: fencing by epoch |
| 2026-12-25 | Find by what you set: can the operator read the log by time and by who? | by time; filter by who | assumed: by time |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-014 first? | yes | not asked: no one to answer; left as draft |
| 2026-12-25 | Approve UC-014? | yes | not asked: left as draft |
| 2026-12-25 | Approve this use case? | yes | yes (the user, 2026-12-25) |
| 2026-12-25 | CR-001: do backup and restore cover the payroll store? | yes: crew duties, pay details and pay runs | assumed, not asked → FR-053, NFR-023 |
| 2026-12-25 | Approve UC-014 again after CR-001? | yes | not asked: left as draft |
