# Operations

Keep the system running: every capability on paired nodes, failures seen and failed over, data backed up and restored, events logged.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-039 | The system shall run each capability on an active node and a standby node, and when the active node fails, switch to the standby without losing train positions, routes or orders. | Must | Approved | REQ-011 |
| FR-040 | The system shall show the system operator the state of every node and link: active, standby, failed or out of service. | Must | Approved | REQ-011 |
| FR-041 | When a node, a link, the GPS feed or a neighbour's link fails, the system shall alert the system operator. | Must | Approved | REQ-011 |
| FR-042 | The system shall let the system operator take a standby node out of service and return it, while its partner stays active. | Should | Approved | REQ-011 |
| FR-043 | The system shall back up traffic plans, routes, maintenance records and the event record, and let the system operator restore them. | Must | Approved | REQ-011 |
| FR-044 | The system shall keep a log of system events and of every operator's actions, which the system operator can read. | Must | Approved | REQ-011 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-007 | Failover time | A failed active node's standby takes over within 1 s, with no position, route or order lost (assumed, OPEN-012) | fault injection on each node pair under load | Must | Approved | REQ-011, REQ-010, CTX-001 |
| NFR-008 | Recoverability | After losing a node pair's store, it is restored from backup with no accepted route, order or maintenance record lost; restore time unknown (OPEN-016) | a restore drill with its time | Must | Approved | REQ-011, CTX-001 |

## Requests

### REQ-011: Keep the system running through a failure

Asked in the [product plan](../product/plan.md) as a new story, from the brief's 99.99% availability with complete functional redundancy, and the question of who runs the system.

> See each node's health, fail over to its standby, back up and restore, and keep the logs.

**Story:** As a system operator (assumed), I want every capability to survive the failure of any one node, and to see and act on failures, so that dispatchers never lose their trains (assumed).

## Out of scope

- Who repairs failed hardware: the operator's own maintenance, outside the system.

## Open questions

- OPEN-004: off-the-shelf parts against full redundancy
- OPEN-015: how long logs and records are kept
- OPEN-016: the restore time after losing a store

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Who runs the system: starts and stops it, backs it up, reads its logs, is told when it fails? | a system operator role, apart from dispatchers | assumed: a system operator → FR-040, FR-041, FR-043, FR-044 |
| 2026-12-25 | How is redundancy given? | an active and a standby node for each capability | assumed: active and standby → FR-039 |
| 2026-12-25 | How quickly must a standby take over? | within 1 s, losing nothing | assumed: 1 s → NFR-007 |
| 2026-12-25 | Can a node be taken out for maintenance? | the standby only, while the partner stays active | assumed: standby only → FR-042 |
| 2026-12-25 | What is backed up? | plans, routes, maintenance records, the event record | assumed: those → FR-043 |
| 2026-12-25 | How fast must a restore be? | unknown | assumed: unknown → OPEN-016 |
