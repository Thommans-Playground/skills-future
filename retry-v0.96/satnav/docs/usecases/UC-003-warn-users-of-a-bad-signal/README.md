---
id: UC-003
uid: 01a2add1-f3ae-7afa-82f7-ddb33ea205f3
type: usecase
title: Warn users of an untrustworthy signal
level: system-step
actor: none
secondary_actors: [Monitoring station, Supervisor]
contexts: [integrity, navigation, constellation, operations]
concepts: [IntegrityAlert, SignalObservation, IntegrityThreshold, Satellite, NavigationMessage, Alert, IntegrityAlertRaised]
extends: UC-001
needs: [UC-001]
requirement: [REQ-008, REQ-002]
realises: [FR-007, FR-008, FR-028, FR-029, NFR-001, NFR-023]
status: draft
---

# UC-003: Warn users of an untrustworthy signal

## Goal

Within the time to alarm of a satellite's signal going wrong, users' receivers see that satellite marked unusable, and it is marked usable again only once its signal is back and a supervisor confirms.

**Trigger:** A monitoring station's signal observation shows a satellite's error beyond the integrity threshold (this follows UC-001's broadcast).

## Preconditions

- Monitoring stations observe every satellite in view at least once a second.
- The satellite's broadcast message is known to Integrity (published language).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-003-analysis-class.puml) · [robustness](diagrams/uc-003-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `observe(observation)` | 1, 2 | the satellite is in service | when the error exceeds the threshold: an IntegrityAlert `Raised`; `integrity.alert_raised` published | AC-003-01 |
| `markUnusable(alert)` | 3, 4 | the alert is `Raised` | the health flag reaches the satellite; the alert is `Broadcast`; the operator alerted | AC-003-01, AC-003-02, AC-003-03 |
| `signalRecovered(alert)` | 6 | the alert is `Broadcast`; errors within threshold for 15 minutes | the alert is `AwaitingConfirmation`; the supervisor alerted | AC-003-04 |
| `confirmRestore(alert, supervisor)` | 7, 8 | the alert is `AwaitingConfirmation` | the alert is `Cleared`; the satellite marked usable; an audit record kept | AC-003-05, AC-003-06 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Integrity hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-003-design-sequence.puml) · [design class diagram](diagrams/uc-003-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive observations and confirmations | MonitorSignalService | application | controller | it is the use case |
| compare the observation with the threshold | IntegrityAlert | domain | information expert | it holds the threshold and the observed error |
| raise, broadcast, clear | IntegrityAlert | domain | creator | it owns its lifecycle |
| ask Navigation to flag the satellite | HealthFlag | port | indirection | Navigation owns the broadcast |
| keep alerts | IntegrityAlerts | port | mechanism: keeping |  |
| tell Constellation and Operations | EventPublisher | port | mechanism: events |  |
| alert people and escalate | AlertSink | port | mechanism: alerting | RULE-014 lives in Operations |
| check the supervisor may confirm | MonitorSignalService | application | mechanism: who may do what | role from the console |
| record the confirmation | AuditTrail | port | mechanism: audit |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | An alert per satellite: a second breach while one is open joins it (no second alert). |
| What else runs at the same time? | UC-002 may be building the satellite's next message: the health flag set here is read when the message is built and before upload, so a new message cannot clear it. UC-006 may raise an anomaly on the same satellite: both mark it unusable; it returns to use only when both are settled. UC-008 may mark it unusable for a burn at the same time: the same rule. |
| How consistent is it? | The alert is one transaction in Integrity; the satellite's state follows by event in Constellation. |
| What if a part crashes mid-way? | A raised alert not yet broadcast is broadcast again after a restart; the health flag upload is idempotent. |
| What does the actor see while waiting? | The supervisor sees the alert waiting for confirmation with the last 15 minutes of errors. |
| What does it cost? | One observation stream per station; budget in hexagons (NFR-001). |
| Pattern and decision | Push the flag outside the upload cycle (Tactics, NFR-001). |

## Main success scenario

1. A monitoring station observes a satellite's signal and the system compares it with what the satellite's navigation message predicts.
2. The error exceeds the integrity threshold: the system raises an integrity alert for the satellite.
3. The system sends the satellite an unusable health flag through an uplink station in view.
4. The satellite's signal carries the unusable flag; the alert is marked broadcast, the satellite is marked unusable, and the operator on duty is alerted.
5. The operator acknowledges the alert.
6. The system sees the satellite's error back within the threshold for 15 minutes, and asks the supervisor to confirm.
7. The supervisor confirms the satellite can be used again.
8. The system sends the usable flag, clears the alert, and records who confirmed.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-003-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [IntegrityAlert lifecycle](../../ontology/integrity/diagrams/integrity-alert-states.puml) · [how IntegrityAlert moves here](diagrams/uc-003-state.puml)

```mermaid
flowchart TD
  S1["1. A monitoring station observes a satellite's signal and the s"]
  S2["2. The error exceeds the integrity threshold: the system raises"]
  S3["3. The system sends the satellite an unusable health flag throu"]
  S4["4. The satellite's signal carries the unusable flag; the alert "]
  S5["5. The operator acknowledges the alert."]
  S6["6. The system sees the satellite's error back within the thresh"]
  S7["7. The supervisor confirms the satellite can be used again."]
  S8["8. The system sends the usable flag, clears the alert, and reco"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S6 --> S7
  S7 --> S8
  S3 -- "3a. No uplink station sees the satellite" --> E0["the system alerts the supervisor at once with the time "]
  S4 -- "4a. The flag is not seen in the signal withi" --> E1["the system sends it again through another station and a"]
  S5 -- "5a. Nobody acknowledges within 5 minutes" --> E2["the alert is escalated to the supervisor on duty"]
  S6 -- "6a. The error goes beyond the threshold agai" --> E3["the alert goes back to broadcast and the supervisor's r"]
  S7 -- "7a. The person confirming is not a superviso" --> E4["the system refuses: 'Your role cannot do this.'; the sa"]
  S7 -- "7b. The supervisor confirms while the error " --> E5["the system refuses: 'The signal is still outside its th"]
```

## Extensions

- **3a.** No uplink station sees the satellite: the system alerts the supervisor at once with the time the satellite next comes into view (OPEN-011), and keeps trying every station
- **4a.** The flag is not seen in the signal within 10 s: the system sends it again through another station and alerts the supervisor
- **5a.** Nobody acknowledges within 5 minutes: the alert is escalated to the supervisor on duty
- **6a.** The error goes beyond the threshold again while waiting for confirmation: the alert goes back to broadcast and the supervisor's request is withdrawn
- **7a.** The person confirming is not a supervisor: the system refuses: "Your role cannot do this."; the satellite stays unusable
- **7b.** The supervisor confirms while the error is still beyond the threshold: the system refuses: "The signal is still outside its threshold"

### At any step

- **\*a.** One station alone reports the breach and others in view do not: the system still raises the alert (a safe reading) and notes the disagreement for the operator.

## Postconditions

- On success: users' receivers leave out the satellite until a supervisor confirms it is good again.
- On any failure: a satellite is never marked usable while its error is beyond the threshold.

## Business rules

- RULE-003: mark unusable within the time to alarm.
- RULE-004: return to use only when confirmed.
- RULE-014: escalate unacknowledged alerts.

## Acceptance criteria

In [UC-003.feature](UC-003.feature).

## Open questions

- OPEN-002: the threshold and time to alarm are suggestions
- OPEN-011: whether every satellite can be reached in 10 s
- OPEN-005: who may confirm

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | How long must the signal be back within threshold before asking to confirm? | 15 minutes | assumed, not asked |
| 2026-12-25 | When only one station sees a breach, alert or wait? | alert: the safe reading | assumed, not asked |
| 2026-12-25 | Can operators find past integrity alerts by satellite? | yes, on the console | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-003 first? | yes | not asked: nobody could answer; left for the user |
