---
id: UC-011
uid: 01a2adda-54a0-7cc1-be32-0a68b3399627
type: usecase
title: Keep communication links up
level: system-step
actor: none
secondary_actors: [Purchased communications provider, Operator]
contexts: [ground, operations]
concepts: [CommunicationLink, CommsProvider, Alert]
extends:
needs: []
requirement: [REQ-007]
realises: [FR-036, FR-037, NFR-025, NFR-008]
status: draft
---

# UC-011: Keep communication links up

## Goal

Traffic between the control centres and the ground sites keeps flowing when a link path fails, by moving to its backup path, and returns to the primary path when it is stable again.

**Trigger:** The link monitor sees a link's primary path fail.

## Preconditions

- The link is `OnPrimary`.
- Its backup path is a different route (assumed: a different provider or medium).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-011-analysis-class.puml) · [robustness](diagrams/uc-011-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `reportLinkFailure(link, path)` | 1, 2 | the link carries traffic | traffic on the other path, or the link `Down`; the operator alerted | AC-011-01, AC-011-02, AC-011-04 |
| `reportLinkRestored(link, path)` | 3, 4 | the link is `OnBackup` or `Down` | after a stable period, traffic back on the primary path | AC-011-03, AC-011-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Ground hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-011-design-sequence.puml) · [design class diagram](diagrams/uc-011-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive link reports | KeepLinksUpService | application | controller | it is the use case |
| decide the path | CommunicationLink | domain | information expert | it knows both paths |
| move the traffic | LinkSwitch | port | mechanism: failover |  |
| keep links | CommunicationLinks | port | mechanism: keeping |  |
| alert the operator | AlertSink | port | mechanism: alerting |  |
| time the stable period | Clock | port | mechanism: time |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | One link at a time. |
| What else runs at the same time? | UC-010 may be switching the same site's power: the link equipment is on critical power. UC-002 uploads and UC-003 flags travel over these links: a failover in 30 s delays them; the integrity flag may take another uplink station in view (UC-003 4a). UC-014 may start if every link to the prime centre is down. |
| How consistent is it? | One link, one transaction. |
| What if a part crashes mid-way? | The link monitor reads the paths again on restart. |
| What does the actor see while waiting? | The operator sees each link's path. |
| What does it cost? | Two paths per link, from different providers. |
| Pattern and decision | none |

## Main success scenario

1. The link monitor sees a link's primary path fail.
2. The system moves the link's traffic to its backup path within 30 s and alerts the operator on duty.
3. The link monitor sees the primary path restored.
4. After the primary path has been stable for the agreed period (assumed: 10 minutes), the system moves the traffic back to it.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-011-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [CommunicationLink lifecycle](../../ontology/ground/diagrams/communication-link-states.puml) · [how CommunicationLink moves here](diagrams/uc-011-state.puml)

```mermaid
flowchart TD
  S1["1. The link monitor sees a link's primary path fail."]
  S2["2. The system moves the link's traffic to its backup path withi"]
  S3["3. The link monitor sees the primary path restored."]
  S4["4. After the primary path has been stable for the agreed period"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S2 -- "2a. The backup path has failed too" --> E0["the link is down; the operator and supervisor are alert"]
  S4 -- "4a. The primary path fails again during the " --> E1["traffic stays on backup and the period starts again"]
  S4 -- "4b. The link was down and the backup path co" --> E2["traffic goes on the backup path at once"]
```

## Extensions

- **2a.** The backup path has failed too: the link is down; the operator and supervisor are alerted; traffic goes by other sites where it can (NFR-008)
- **4a.** The primary path fails again during the stable period: traffic stays on backup and the period starts again
- **4b.** The link was down and the backup path comes back first: traffic goes on the backup path at once

## Postconditions

- On success: traffic flows on a working path; back on the primary once it is stable.
- On any failure: a link with both paths down is known to the operator and supervisor.

## Business rules

- none beyond the failover mechanism (NFR-008)

## Acceptance criteria

In [UC-011.feature](UC-011.feature).

## Open questions

- OPEN-003: failure handling
- OPEN-002: failover time is a suggestion

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How long must a primary path be stable before switching back? | 10 minutes | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-011 first? | yes | not asked: nobody could answer; left for the user |
