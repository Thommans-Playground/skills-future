# Plan: UC-005 Avoid collision

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-005-avoid-collision` (lower case), made once the plan is approved.
**Proves:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09 (from [UC-005.feature](UC-005.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards a threatened collision is seen within a second, both dispatchers and both drivers are told, and a train at its braking point is braked. This is the safety core of the system. See [the use case](README.md); it cites REQ-007, FR-012, FR-013, FR-014, FR-015, NFR-003, NFR-008, NFR-011.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-007, FR-012, FR-013, FR-014, FR-015, NFR-003, NFR-008, NFR-011. **Not yet:** they are draft, and so is UC-005; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: UC-001, UC-003.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `api/collision`, `store/postgres` and `railway/client` are chosen; `radio/train`, `events/broker`, `events/consumer` and the redundancy approach are not (Choices still open).
- The service `collision-service` does not exist yet: scaffold it with `/vbench:service` (Python, FastAPI, the stack default) before S-01. It brings a Postgres, a container image, health checks and metrics; this slice needs the Postgres and the health check now, and leaves the metrics dashboards for later (assumed: the recommendation for a project with no type set).

**Dropped or reused before writing steps:** no general stop order outside a collision (out for now).

**The biggest risk first:** the 1-second budget with redundancy. S-07 measures detection time with one computer failed.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | SafeSeparation, CollisionDetector and ThreatenedCollision | collision-avoidance · core | unit | AC-005-02, AC-005-03, AC-005-05, AC-005-06, AC-005-07, AC-005-08 | planned |
| S-02 | collision.Store, collision.Network, collision.TrainLink and collision.Events, with fakes | collision-avoidance · `collision.Store`, `collision.Network`, `collision.TrainLink`, `collision.Events` | contract | AC-005-03, AC-005-04 | planned |
| S-03 | AvoidCollisionService on the fakes | collision-avoidance · core, `collision.OnTrainMoved`, `collision.Intervene` | unit | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08 | planned |
| S-04 | store/postgres, railway/client and api/collision | collision-avoidance · `adapters/outbound/store_postgres`, `adapters/outbound/railway_client`, `adapters/inbound/api_collision` | integration | AC-005-04, AC-005-08 | planned |
| S-05 | radio/train, events/broker and events/consumer | collision-avoidance · `adapters/outbound/radio_train`, `adapters/outbound/events_broker`, `adapters/inbound/events_consumer` | integration | AC-005-01, AC-005-03 | blocked |
| S-06 | redundancy: a second detector takes over | collision-avoidance · composition | system | AC-005-09 | blocked |
| S-07 | the time probe, the wiring and each criterion end to end | collision-avoidance · composition | acceptance | AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 detector and states"]
  S02["S-02 driven ports"]
  S03["S-03 use case on fakes"]
  S04["S-04 real adapters"]
  S05["S-05 real radio and events"]
  S06["S-06 fail-over"]
  S07["S-07 wiring and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
  S06 --> S07
```

## Patterns we use

### Transactional Outbox

**Pattern:** Transactional Outbox
**Problem:** a threatened collision is saved and then announced; if the announcement is lost after the save, monitoring never hear of it.
**Candidates:** publish straight after the save (plain code): loses the event if the process dies between the two; a distributed transaction: the broker is not chosen and may not take part in one.
**Chosen:** an outbox table written in the same transaction as the change, sent by a relay, because it needs nothing from the broker but at-least-once delivery.
**Look out for:** consumers must drop repeats (Idempotent Consumer); the relay's delay counts against the time budget.

```mermaid
flowchart LR
  Service --> Tx["one transaction: change + outbox row"]
  Tx --> Relay
  Relay --> Broker["events/broker (not chosen)"]
```

The brake command itself does not wait for the outbox: it is sent first, then recorded (the use case's Design notes).


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-010, RULE-011, RULE-012) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01, S-03
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 SafeSeparation, CollisionDetector and ThreatenedCollision

**Why:** The safety rules (RULE-010 to RULE-012) call nothing and must be proved first and hardest.

**Where it sits:** collision-avoidance · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `SafeSeparation.breached` from the margin and braking figures.
2. Write `CollisionDetector.judge`, treating a lost train as anywhere it could be.
3. Write `ThreatenedCollision` and its moves; refuse `cancelBrake`.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-005-02, AC-005-03, AC-005-05, AC-005-06, AC-005-07, AC-005-08: the outline rows and each move pass; boundary 999 and 1000 yards

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): add the collision detector and its states

The safety rules (RULE-010 to RULE-012) call nothing and must be proved first and hardest.

Refs: UC-005, AC-005-02, AC-005-03, AC-005-05, AC-005-06, AC-005-07, AC-005-08
```

**Next:** S-02, collision.Store, collision.Network, collision.TrainLink and collision.Events, with fakes

### S-02 collision.Store, collision.Network, collision.TrainLink and collision.Events, with fakes

**Why:** The use case calls them.

**Where it sits:** collision-avoidance · ports (call, and `collision.Events` event). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the ports, fakes and suites; a fake train link can stay silent to test a missing brake confirmation.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-005-03, AC-005-04: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): add collision ports and fakes

The use case calls them.

Refs: UC-005, AC-005-03, AC-005-04
```

**Next:** S-03, AvoidCollisionService on the fakes

### S-03 AvoidCollisionService on the fakes

**Why:** Every flow without real systems.

**Where it sits:** collision-avoidance · core, driving ports. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the three operations; send the brake before the save is acknowledged.

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08: each criterion as a unit test

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): add AvoidCollisionService

Every flow without real systems.

Refs: UC-005, AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08
```

**Next:** S-04, store/postgres, railway/client and api/collision

### S-04 store/postgres, railway/client and api/collision

**Why:** Chosen technology.

**Where it sits:** collision-avoidance · adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the adapters; cache braking figures (Tactics); run S-02's suites.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-005-04, AC-005-08: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): add collision adapters

Chosen technology.

Refs: UC-005, AC-005-04, AC-005-08
```

**Next:** S-05, radio/train, events/broker and events/consumer

### S-05 radio/train, events/broker and events/consumer

**Why:** Brake commands reach trains; positions arrive.

**Where it sits:** collision-avoidance · adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the adapters for the chosen technology; run S-02's suites.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-005-01, AC-005-03: a brake command reaches a test train

**You should see:** confirmed brake

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): add radio and event adapters

Brake commands reach trains; positions arrive.

Refs: UC-005, AC-005-01, AC-005-03
```

**Next:** S-06, redundancy: a second detector takes over

### S-06 redundancy: a second detector takes over

**Why:** NFR-008 and NFR-003: one computer failing must not stop detection.

**Where it sits:** collision-avoidance · composition and deployment. It reaches another hexagon only through a declared port.

**What we do:**

1. Run two instances as the redundancy choice says; take one down in the test.

**Test level:** system: the time is measured across the real hops, against each hop's share of the budget

**Check it:** AC-005-09: detection continues within 1 s

**You should see:** detected with one computer down

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): add detector fail-over

NFR-008 and NFR-003: one computer failing must not stop detection.

Refs: UC-005, AC-005-09
```

**Next:** S-07, the time probe, the wiring and each criterion end to end

### S-07 the time probe, the wiring and each criterion end to end

**Why:** Last, the parts are joined, and the 1 s of NFR-011 is measured per hop.

**Where it sits:** collision-avoidance · composition root. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the service.
2. Run UC-005.feature with a probe from fix to alert.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09: every scenario passes inside 1 s

**You should see:** the whole feature green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-005): wire collision-service and run UC-005 end to end

Last, the parts are joined, and the 1 s of NFR-011 is measured per hop.

Refs: UC-005, AC-005-01, AC-005-02, AC-005-03, AC-005-04, AC-005-05, AC-005-06, AC-005-07, AC-005-08, AC-005-09
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-005 and its criteria approved by a person (not yet: draft) |
| D2 Structure | collision-avoidance; no new port |
| D3 Design | the Design section and diagrams of [UC-005](README.md) |
| D4 Code | S-03: `AvoidCollisionService` behind `collision.OnTrainMoved` and `collision.Intervene` |
| D5 Unit and integration | S-01 to S-06 |
| D6 System | S-07 |
| D7 Static | lint and type checks clean, and the whole suite green, before the last commit |
| D8 Trace | `check.py` Broken 0 and `coverage.py`: every AC above named by a test |

## Findings and references

None yet: the research helper was not run, because web access was off for this run. Offer it again before the build.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-005 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-05 blocked`, 2026-12-26. Waits for the train radio link and its message format (Choices still open: `radio/train`; OPEN-006) and the message broker (Choices still open: `events/broker`, `events/consumer`). The user unblocks it with `/vbench:adr` for that choice.
- `S-06 blocked`, 2026-12-26. Waits for the redundancy approach (Choices still open: redundancy and fail-over; OPEN-009). The user unblocks it with `/vbench:adr` for that choice.
