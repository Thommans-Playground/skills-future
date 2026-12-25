---
id: UC-013
uid: 01a2adda-54a4-7e7b-a1b6-50cacf4f6e0b
type: usecase
title: Install a software release
level: user-goal
actor: Maintainer
secondary_actors: [Supervisor, Software supplier]
contexts: [operations, ground, constellation]
concepts: [SoftwareRelease, Role, Delegation, AuditRecord, Alert]
extends:
needs: []
requirement: [REQ-009, REQ-006]
realises: [FR-043, FR-044, FR-045, NFR-028, NFR-017]
status: draft
---

# UC-013: Install a software release

## Goal

A new software release is in use on a ground element or satellite, after it was verified and approved by a supervisor who did not prepare it, or the previous release is back in use within 15 minutes if it fails.

**Trigger:** A supplier delivers a new software release.

## Preconditions

- The maintainer and supervisor are signed in with their roles.
- The target element has a twin, or the change is to a satellite's on-board software.

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-013-analysis-class.puml) · [robustness](diagrams/uc-013-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `receiveRelease(release, maintainer)` | 1, 2 | none | a SoftwareRelease `Received`, then `Verified` or `Rejected` | AC-013-01, AC-013-02 |
| `listReleases()` | 3 | none | none: releases with their state and target | AC-013-03 |
| `approveRelease(release, supervisor)` | 3, 4 | the release is `Verified`; the supervisor did not prepare it | the release `Approved` | AC-013-04, AC-013-05, AC-013-06, AC-013-07 |
| `installRelease(release, target)` | 5 | the release is `Approved` | installed on the standby twin first, then the twin takes over; the release `Installed` | AC-013-08 |
| `checkInstallation(release)` | 6 | the release is `Installed` | kept, or `RolledBack` with the previous release restored within 15 minutes | AC-013-09, AC-013-10 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Operations hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-013-design-sequence.puml) · [design class diagram](diagrams/uc-013-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the release operations | InstallReleaseService | application | controller | it is the use case |
| refuse approval by its preparer or before verification | SoftwareRelease | domain | information expert | RULE-012 |
| move through its states | SoftwareRelease | domain | information expert |  |
| verify origin and tests | ReleaseVerifier | port | protected variations | signature tools may change |
| install or upload, and roll back | SoftwareTarget | port | mechanism: failover | install on the standby twin first |
| read delegations | Roster | port | mechanism: who may do what | a supervisor may delegate approval for one shift |
| keep releases | SoftwareReleases | port | mechanism: keeping |  |
| record approvals and installs | AuditRecords | port | mechanism: audit |  |
| alert on rollback | ConsoleNotifier | port | mechanism: alerting |  |
| time the rollback | Clock | port | mechanism: time |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | A target takes one release at a time; a second install waits. |
| What else runs at the same time? | UC-012 may have the target's twin under repair: the install waits (no twin, no install). UC-002 and UC-003 keep running on the twin in service while the standby is upgraded. UC-014 may move control during an install: the install stops and is resumed by the centre in control. |
| How consistent is it? | One release, one transaction; the install is two steps (standby, then switch) each recorded. |
| What if a part crashes mid-way? | An install interrupted is rolled back on restart unless its check passed. |
| What does the actor see while waiting? | The maintainer sees the install progress and the check. |
| What does it cost? | Test time; twins. |
| Pattern and decision | none |

## Main success scenario

1. The maintainer receives a new software release from the supplier.
2. The system verifies the release's origin and its test report.
3. A supervisor who did not prepare the release looks at the verified releases and reviews this one.
4. The supervisor approves the release.
5. The system installs the release on the target's standby twin, then makes the twin the one in service.
6. The system checks the installation against its post-installation tests, records the result, and keeps the release.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-013-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [SoftwareRelease lifecycle](../../ontology/operations/diagrams/software-release-states.puml) · [how SoftwareRelease moves here](diagrams/uc-013-state.puml)

```mermaid
flowchart TD
  S1["1. The maintainer receives a new software release from the supp"]
  S2["2. The system verifies the release's origin and its test report"]
  S3["3. A supervisor who did not prepare the release looks at the ve"]
  S4["4. The supervisor approves the release."]
  S5["5. The system installs the release on the target's standby twin"]
  S6["6. The system checks the installation against its post-installa"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S2 -- "2a. Verification fails" --> E0["the release is rejected with the reason; the maintainer"]
  S4 -- "4a. The supervisor prepared the release" --> E1["the system refuses: 'You prepared this release; another"]
  S4 -- "4b. An operator approves under a supervisor'" --> E2["the approval is accepted and the delegation recorded wi"]
  S4 -- "4c. The person has no supervisor role and no" --> E3["the system refuses: 'Your role cannot do this.'"]
  S4 -- "4d. The release was rejected" --> E4["the system refuses: 'The release failed verification'"]
  S6 -- "6a. The post-installation check fails" --> E5["the system rolls back to the previous release within 15"]
```

## Extensions

- **2a.** Verification fails: the release is rejected with the reason; the maintainer and supplier are told
- **4a.** The supervisor prepared the release: the system refuses: "You prepared this release; another supervisor must approve it"
- **4b.** An operator approves under a supervisor's delegation for this shift: the approval is accepted and the delegation recorded with it
- **4c.** The person has no supervisor role and no delegation: the system refuses: "Your role cannot do this."
- **4d.** The release was rejected: the system refuses: "The release failed verification"
- **6a.** The post-installation check fails: the system rolls back to the previous release within 15 minutes, with no loss of the navigation service, and alerts the maintainer and supervisor

## Postconditions

- On success: the release is in use and recorded with who approved it.
- On any failure: a failed release is rolled back within 15 minutes; an unverified or self-approved release is never installed.

## Business rules

- RULE-012: another supervisor approves a release.
- RULE-011: out of service only behind a twin.
- RULE-010: commands are authenticated and recorded.

## Acceptance criteria

In [UC-013.feature](UC-013.feature).

## Open questions

- OPEN-005: delegation extent

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | May an operator approve a release under a supervisor's delegation? | yes, for one shift, recorded | assumed, not asked |
| 2026-12-25 | Is a release installed on the standby twin first? | yes | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-013 first? | yes | not asked: nobody could answer; left for the user |
