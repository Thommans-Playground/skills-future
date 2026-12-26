---
id: UC-007
uid: 01a2affb-852a-7a06-8f07-2ce15cb32168
type: usecase
title: Predict failure
level: system-step
actor: none
secondary_actors: [Dispatcher]
contexts: [train-health, routing, railway]
concepts: [FailurePrediction, FailureThreshold, FailurePredictor, FailureLikely, OnboardReading, MaintenanceRecord, OnboardSystem, Train, Route, RouteIssued]
extends:
needs: [UC-006, UC-003]
requirement: [REQ-008]
realises: [FR-019, FR-020]
status: approved
---

# UC-007: Predict failure

## Goal

For each train on a route, the likelihood that each onboard system fails before the end of the route is estimated, and the dispatcher is warned when it passes its threshold, so the train can be serviced before it fails.

**Trigger:** A route is issued (UC-003); or new onboard readings arrive for a train on a route (a timer, every prediction interval).

## Preconditions

- The train has an issued route, which sets the horizon: its expected arrival.
- The thresholds are set (OPEN-004).

## Analysis

The predictor estimates a likelihood per onboard system from its readings and maintenance history. Diagrams: [analysis class diagram](diagrams/uc-007-analysis-class.puml) · [robustness](diagrams/uc-007-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `routeIssued(event)` | 1 | a route is issued for a train | a FailurePrediction is made for each onboard system of the train up to the route's end (RULE-014); failure.likely is sent for each above its threshold | AC-007-01, AC-007-02, AC-007-04 |
| `repredict(now)` | *a | the timer fires | each train on a route is predicted again from its latest readings | AC-007-03 |

## Design

Placed in the train-health hexagon; started by route.issued and a timer. Diagrams: [design sequence](diagrams/uc-007-design-sequence.puml) · [design class diagram](diagrams/uc-007-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive route.issued and the timer | PredictFailureService | application | controller | it is the use case |
| estimate the likelihood | FailurePredictor | domain | pure fabrication | a calculation over readings and history, no thing of its own |
| judge it above the threshold (RULE-014) | FailurePrediction | domain | information expert | it holds the likelihood and its threshold |
| read readings and maintenance history | `health.Store` | port | mechanism: keeping | decided once |
| know the train's onboard systems | `health.Network` | port | protected variations | railway owns them |
| announce failure.likely | `health.Events` | port | mechanism: events | decided once |
| read the time | `health.Store` | port | mechanism: time | one time source |

### Placed in the hexagon

| Step of the flow | Layer | Port | Adapter |
|---|---|---|---|
| 1 route.issued | driving adapter | `health.OnRouteIssued` | `events/consumer` (not chosen) |
| 2, 3 predict | core | `health.Store`, `health.Network` | `store/postgres`, `railway/client` |
| 4 announce | core | `health.Events` | `events/broker` (not chosen) |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | nothing: each prediction is a new record |
| What else runs at the same time? | UC-006 keeps adding readings; UC-008 adds maintenance records, which a later prediction reads |
| How consistent is it? | a prediction uses the readings kept when it starts |
| What if a part crashes mid-way? | the timer predicts again at its next beat |
| What does the actor see while waiting? | the last prediction, with its time |
| What does it cost? | one estimate per onboard system per train per interval |
| Pattern and decision | Strategy for the estimation method, so a better model can replace it (Shadow, then Enforce); the method itself is OPEN-018 |

## Main success scenario

1. A route is issued for a train (UC-003).
2. The system estimates, for each of the train's onboard systems, the likelihood that it fails before the route's end, from its recent readings and maintenance history.
3. The system records each prediction.
4. A likelihood is above that system's threshold (RULE-014): the system announces it, so UC-004 warns the dispatchers of the train's region.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-007-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. route issued"] --> S2
  S2["2. estimate per system"] --> S3
  S3["3. record"] --> S4
  S4["4. above threshold: warn"]
  S2 -- "2a. too few readings" --> E2a["marked unknown"]
  S4 -- "4a. all below threshold" --> E4a["no warning"]
```

## Extensions

- **2a.** A system has too few readings to estimate: the system records its prediction as unknown and says so on the warning list ("IC 101: traction, too few readings to predict").
- **4a.** Every likelihood is at or below its threshold: no warning; the predictions are kept.

### At any step

- **\*a.** The prediction interval passes while the train is on its route: the system predicts again from its latest readings.

## Postconditions

- On success: each onboard system of the train has a prediction up to the route's end; any above its threshold has been announced.
- On any failure: the last predictions stay; the timer tries again.

## Business rules

- RULE-014: likely failure above the threshold

## Acceptance criteria

In [UC-007.feature](UC-007.feature).

## State

No lifecycle state changes: predictions are new records each time.

## Open questions

- OPEN-004: the failure thresholds
- OPEN-018: the prediction method and what data it needs

## Asked

As VBench's asked reference says: each question put to the user, the Gate 1 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Does a prediction run only when a route is issued, or also during the journey? | both: on issue and every prediction interval | assumed: both |
| 2026-12-26 | Gate 1: run /vbench:review-usecase UC-007 first? | yes | assumed: no (nobody to approve a review run; offered, not run) |
| 2026-12-26 | Approve UC-007? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve UC-007? | yes | yes (the user, 2026-12-26: "approve all when it's done") |
