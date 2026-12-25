---
id: UC-001
uid: 01a2add1-f3a5-78c0-936f-031d86a649d8
type: usecase
title: Broadcast the navigation signal
level: user-goal
actor: User
secondary_actors: []
contexts: [navigation, constellation]
concepts: [NavigationMessage, SystemTime, Satellite, ServiceUser]
extends:
needs: [UC-002]
requirement: [REQ-001, REQ-008]
realises: [FR-001, FR-006, NFR-005, NFR-007, NFR-014]
status: draft
---

# UC-001: Broadcast the navigation signal

## Goal

The user's receiver has, from every satellite in view, a navigation signal carrying that satellite's current navigation message, the system time and its health, so it can work out the user's position.

**Trigger:** A satellite's switch-over time for a newly uploaded navigation message arrives; then every frame of its signal.

## Preconditions

- The satellite is `Operational` or `Unusable` (it is in service).
- A navigation message for it is `Uploaded` (UC-002).

## Analysis

The words this use case needs, and how they relate, then what the actor touches, what coordinates the flow and what is kept (`reference/ooad.md`). Diagrams: [analysis class diagram](diagrams/uc-001-analysis-class.puml) · [robustness](diagrams/uc-001-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `switchMessage(satellite, issueOfData)` | 1, 2 | the message is `Uploaded` | the message is `Broadcasting`; the one before it is `Superseded` | AC-001-02 |
| `broadcastFrame(satellite)` | 3 | the satellite is in service | a frame is transmitted with the current message, the system time, its UTC offset and the health flag | AC-001-01, AC-001-03, AC-001-06 |
| `expireMessage(satellite, issueOfData)` | 3a | the message is `Broadcasting` and its validity has ended | the message is `Expired`; the satellite flags itself unusable; an alert is raised | AC-001-05 |

## Design

The classes that do the work, each in the core, a port or an adapter of the Navigation hexagon in [hexagons](../../architecture/hexagons.md). Diagrams: [design sequence](diagrams/uc-001-design-sequence.puml) · [design class diagram](diagrams/uc-001-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive switchMessage, broadcastFrame, expireMessage | BroadcastSignalService | application | controller | it is the use case, on board |
| move a message to Broadcasting, Superseded or Expired | NavigationMessage | domain | information expert | it holds its validity and state |
| make the frame: message, system time, health | NavigationMessage | domain | information expert | it holds every field the frame carries |
| find and keep messages on board | NavigationMessages | port | mechanism: keeping | no domain object should know on-board memory |
| transmit the frame | SignalTransmitter | port | protected variations | the payload hardware may change |
| read the system time | Clock | port | mechanism: time | one clock for every decision |
| tell the ground a message expired | AlertSink | port | mechanism: alerting | decided once for all hexagons |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | Nothing: one satellite owns its own message store. |
| What else runs at the same time? | UC-002 may upload the next message while this one broadcasts: the switch-over happens only at the message's own switch-over time, so a half-received upload is never broadcast (2a). UC-003 and UC-006 may set the health flag at any time: the flag is read fresh for every frame. UC-008 marks the satellite unusable before a burn. |
| How consistent is it? | One satellite at a time, on board; the ground learns by telemetry. |
| What if a part crashes mid-way? | The on-board store keeps the current message until a complete new one is switched in; after a restart the satellite broadcasts the current message if still valid, otherwise flags itself unusable. |
| What does the actor see while waiting? | Users see the signal or, while unusable, the unusable flag; there is no waiting. |
| What does it cost? | On-board memory for two messages per satellite. |
| Pattern and decision | none |

## Main success scenario

1. The switch-over time of the satellite's newly uploaded navigation message arrives.
2. The satellite starts broadcasting the new navigation message; the one it replaces is superseded.
3. The satellite broadcasts its navigation signal continuously, each frame carrying the current navigation message, the system time with its offset from UTC, and its health flag.
4. The user's receiver picks up the signals of the satellites in view and reads each navigation message.
5. The receiver uses the satellites marked usable to work out the user's position.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-001-sequence.puml) · [use case overview](../diagrams/use-cases.puml) · [NavigationMessage lifecycle](../../ontology/navigation/diagrams/navigation-message-states.puml) · [how NavigationMessage moves here](diagrams/uc-001-state.puml)

```mermaid
flowchart TD
  S1["1. The switch-over time of the satellite's newly uploaded navig"]
  S2["2. The satellite starts broadcasting the new navigation message"]
  S3["3. The satellite broadcasts its navigation signal continuously,"]
  S4["4. The user's receiver picks up the signals of the satellites i"]
  S5["5. The receiver uses the satellites marked usable to work out t"]
  S1 --> S2
  S2 --> S3
  S3 --> S4
  S4 --> S5
  S2 -- "2a. The new message on board is incomplete o" --> E0["the satellite keeps broadcasting the current message wh"]
  S3 -- "3a. The broadcasting message's validity ends" --> E1["the message becomes Expired, the satellite flags itself"]
  S3 -- "3b. The satellite is marked unusable (integr" --> E2["every frame carries the unusable flag, and receivers le"]
  S4 -- "4a. Fewer than four usable satellites are in" --> E3["the receiver cannot work out a position; the system cou"]
```

## Extensions

- **2a.** The new message on board is incomplete or corrupt: the satellite keeps broadcasting the current message while it is valid, and reports the fault by telemetry; the next upload (UC-002) replaces it
- **3a.** The broadcasting message's validity ends with no newer message: the message becomes Expired, the satellite flags itself unusable in its signal, and an alert reaches the operator on duty
- **3b.** The satellite is marked unusable (integrity alert, anomaly or manoeuvre): every frame carries the unusable flag, and receivers leave the satellite out
- **4a.** Fewer than four usable satellites are in view of the user: the receiver cannot work out a position; the system counts it against service availability (NFR-007)

### At any step

- **\*a.** The satellite's navigation payload fails: on-board fault detection flags the signal unusable and UC-006 takes over.

## Postconditions

- On success: every in-service satellite broadcasts a valid navigation message, or the unusable flag.
- On any failure: no satellite broadcasts an expired or unchecked message as usable.

## Business rules

- RULE-002: replace a message before it expires.
- RULE-001: only checked messages are on board to switch to (UC-002).

## Acceptance criteria

In [UC-001.feature](UC-001.feature).

## Examples judged

| Scenario | From | Verdict | Became |
|---|---|---|---|
| Each satellite broadcasts an almanac of the whole constellation | GPS, unverified | later (assumed) |  |
| A health flag tells receivers not to use a satellite | GPS, unverified | adopted (assumed) | AC-001-06 |

## Open questions

- OPEN-002: the accuracy target is a suggestion
- OPEN-006: whether any part of the signal is restricted

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Does a satellite flag itself unusable when its message expires, without the ground? | yes, on board | assumed, not asked |
| 2026-12-25 | Is the almanac of the whole constellation broadcast by every satellite (REQ-001 examples)? | later: not asked for | assumed, not asked |
| 2026-12-25 | Gate 1: run /vbench:review-usecase UC-001 first? | yes | not asked: nobody could answer; left for the user |
