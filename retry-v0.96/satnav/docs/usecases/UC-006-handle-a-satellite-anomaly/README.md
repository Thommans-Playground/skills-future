---
id: UC-006
uid: 01a2adda-5493-70a3-b7f9-c5826a677d25
type: usecase
title: Handle a satellite anomaly
level: user-goal
actor: Operator
secondary_actors: [Supervisor, Uplink station]
contexts: [constellation, navigation, operations]
concepts: [Anomaly, Satellite, Telemetry, Telecommand, Alert, AuditRecord, AnomalyDetected]
extends:
needs: [UC-005]
requirement: [REQ-004, REQ-002, REQ-006]
realises: [FR-018, FR-019, FR-020, FR-028, FR-029, FR-031, FR-032, NFR-021, NFR-022, NFR-023, NFR-016, NFR-017]
status: draft
---

# UC-006: Handle a satellite anomaly

## Goal

A satellite that misbehaves is taken out of users' use at once, and the operator either recovers it, so it is back in service, or the supervisor declares it failed so that a replacement can start.

**Trigger:** Telemetry from a satellite breaks a limit (or a manoeuvre or test goes off nominal).

## Preconditions

- The satellite is `Operational`, `InCheckout` or `Placing`.
- An operator is on duty (Roster).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-006-analysis-class.puml) · [robustness](diagrams/uc-006-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `checkTelemetry(satellite, telemetry)` | 1, 2 | none | when a limit is broken: an Anomaly `Detected`; the satellite `Unusable`; `constellation.anomaly_detected` published; the operator alerted | AC-006-01, AC-006-02 |
| `listOpenAnomalies()` | 3 | none | none: open anomalies with their satellite, limit and age | AC-006-16 |
| `recordCommand(entry)` | 5 | a command or decision is made | an AuditRecord kept with who, when and why | AC-006-04, AC-006-11 |
| `setControlMode(satellite, mode, operator)` | 4 | the operator is on duty | the satellite's control mode is set; routine commands stop or resume | AC-006-03, AC-006-09 |
| `sendRecoveryCommand(anomaly, command, operator)` | 5, 6 | the satellite is in manual mode held by this operator | the command is sent and recorded; the anomaly `Recovering` | AC-006-04, AC-006-05 |
| `resolveAnomaly(anomaly, operator)` | 7, 8 | telemetry is within limits | the anomaly `Resolved`; the satellite back to its earlier state; automatic mode resumed | AC-006-06 |
| `declareFailed(anomaly, supervisor)` | 6a | the anomaly is `Recovering` or `Detected` | the anomaly `Unrecoverable`; the satellite `Failed`; replacement proposed (UC-007) | AC-006-07, AC-006-08 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Constellation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-006-design-sequence.puml) · [design class diagram](diagrams/uc-006-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive the anomaly operations | HandleAnomalyService | application | controller | it is the use case |
| detect a broken limit | Anomaly | domain | creator | it holds the limit and the reading |
| move through its states | Anomaly | domain | information expert |  |
| hold control mode and status | Satellite | domain | information expert | RULE-009 reads its mode |
| send commands | SatelliteLink | port | mechanism: command authentication |  |
| refuse automatic commands in manual mode | HandleAnomalyService | application | mechanism: manual mode guard |  |
| set the health flag | HealthFlag | port | indirection | Navigation owns it |
| keep anomalies, satellites | Anomalies | port | mechanism: keeping |  |
| tell others | EventPublisher | port | mechanism: events |  |
| alert and escalate | AlertSink | port | mechanism: alerting |  |
| record commands and decisions | AuditTrail | port | mechanism: audit |  |
| check role: operator commands, supervisor declares | HandleAnomalyService | application | mechanism: who may do what |  |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Manual mode holds the satellite for one operator until released or the shift ends (handed over to the next operator on duty). |
| What else runs at the same time? | UC-002 may try to upload to the satellite: the manual mode guard refuses (RULE-009). UC-003 may raise an integrity alert on the same satellite: both keep it unusable until each is settled. UC-008 may have a burn planned: it is held while an anomaly is open. Another operator cannot take manual control of a satellite already held (3a). |
| How consistent is it? | One anomaly is one transaction; the satellite and flag follow in the same service, flag first. |
| What if a part crashes mid-way? | An anomaly Detected but not flagged is flagged again on restart; commands are recorded before they are sent. |
| What does the actor see while waiting? | The operator sees telemetry live and each command's result. |
| What does it cost? | Operator time; the alert stream. |
| Pattern and decision | none |

### Control modes

The satellite commanding controller has two modes per satellite. In automatic mode the system sends routine commands (uploads, station-keeping); in manual mode only the operator holding the satellite sends commands, and every automatic command is refused (RULE-009). The operator switches to manual at step 4 and back at step 8; the shift ending hands manual control to the next operator on duty. Diagram: [modes](diagrams/uc-006-modes.puml).

## Main success scenario

1. The system checks each satellite's telemetry against its limits and finds one broken.
2. The system records an anomaly, marks the satellite unusable in its signal at once, and alerts the operator on duty with the telemetry.
3. The operator acknowledges the alert, finds the anomaly among the open anomalies and looks at its telemetry.
4. The operator takes manual control of the satellite; routine automatic commands to it stop.
5. The operator sends recovery commands; each is authenticated, recorded and sent through an uplink station.
6. The satellite's telemetry returns within its limits.
7. The operator marks the anomaly resolved.
8. The system returns the satellite to its state before the anomaly, sends the usable flag if it was operational, returns it to automatic mode, and resolves the alert.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-006-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [Anomaly lifecycle](../../ontology/constellation/diagrams/anomaly-states.puml) · [how Anomaly moves here](diagrams/uc-006-state.puml)

```mermaid
flowchart TD
  S1["1. The system checks each satellite's telemetry against its lim"]
  S2["2. The system records an anomaly, marks the satellite unusable "]
  S3["3. The operator acknowledges the alert, finds the anomaly among"]
  S4["4. The operator takes manual control of the satellite; routine "]
  S5["5. The operator sends recovery commands; each is authenticated,"]
  S6["6. The satellite's telemetry returns within its limits."]
  S7["7. The operator marks the anomaly resolved."]
  S8["8. The system returns the satellite to its state before the ano"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S5 --> S6
  S6 --> S7
  S7 --> S8
  S3 -- "3a. Nobody acknowledges within 5 minutes" --> E0["the alert is escalated to the supervisor on duty"]
  S4 -- "4a. Another operator already holds manual co" --> E1["the system refuses: 'Satellite 7 is held by <operator>'"]
  S5 -- "5a. The satellite does not respond to comman" --> E2["the operator tries another station; the anomaly stays R"]
  S6 -- "6a. Recovery fails" --> E3["the supervisor declares the satellite failed: the anoma"]
  S6 -- "6b. A non-supervisor tries to declare the sa" --> E4["the system refuses: 'Your role cannot do this.'"]
  S8 -- "8a. An integrity alert is still open for the" --> E5["it stays unusable until that alert is cleared (UC-003)"]
```

## Extensions

- **3a.** Nobody acknowledges within 5 minutes: the alert is escalated to the supervisor on duty
- **4a.** Another operator already holds manual control: the system refuses: "Satellite 7 is held by <operator>"
- **5a.** The satellite does not respond to commands: the operator tries another station; the anomaly stays Recovering
- **6a.** Recovery fails: the supervisor declares the satellite failed: the anomaly is unrecoverable, the satellite failed, and a replacement is proposed (UC-007)
- **6b.** A non-supervisor tries to declare the satellite failed: the system refuses: "Your role cannot do this."
- **8a.** An integrity alert is still open for the satellite: it stays unusable until that alert is cleared (UC-003)

### At any step

- **\*a.** The operator's shift ends while holding manual control: manual control passes to the next operator on duty, and the handover is recorded.

## Postconditions

- On success: the satellite is back in service, or declared failed with a replacement proposed; every command and decision is recorded.
- On any failure: the satellite stays unusable to users until recovered.

## Business rules

- RULE-009: no automatic commands in manual mode.
- RULE-010: commands are authenticated and recorded.
- RULE-014: escalate unacknowledged alerts.

## Acceptance criteria

In [UC-006.feature](UC-006.feature).

## Open questions

- OPEN-005: what the system may decide alone
- OPEN-003: failure handling

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Does an anomaly mark the satellite unusable at once, before the operator looks? | yes | assumed, not asked |
| 2026-12-25 | Does manual control pass to the next operator at shift end? | yes, recorded | assumed, not asked |
| 2026-12-25 | Who declares a satellite failed? | a supervisor | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-006 first? | yes | not asked: nobody could answer; left for the user |
