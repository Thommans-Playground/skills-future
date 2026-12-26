# Plan: UC-003 Route train

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-003-route-train` (lower case), made once the plan is approved.
**Proves:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12, AC-003-13, AC-003-14, AC-003-15 (from [UC-003.feature](UC-003.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards a dispatcher gets a proposed route over free, available sections, approves it, and the train and trackside equipment receive it; a closed section brings a new proposal. See [the use case](README.md); it cites REQ-001, FR-003, FR-004, FR-005, FR-006, NFR-005, NFR-006, NFR-009.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-001, FR-003, FR-004, FR-005, FR-006, NFR-005, NFR-006, NFR-009. **Not yet:** they are draft, and so is UC-003; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `api/routing`, `store/postgres` and `railway/client` are chosen; `radio/train`, `trackside/routes`, `events/broker`, `events/consumer` and `boundary/neighbour` are not (Choices still open). Their steps are written and logged as blocked.
- The service `routing-service` is scaffolded by UC-002's plan; this plan adds to it.

**Dropped or reused before writing steps:** no route editing by hand: a dispatcher rejects and asks again.

**The biggest risk first:** RULE-001 under concurrency: two dispatchers holding one section at once. S-02 proves it in the database itself, with an exclusion constraint.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Route, RouteStep, SectionReservation and Router | routing · core | unit | AC-003-01, AC-003-02, AC-003-03, AC-003-06, AC-003-07, AC-003-08 | planned |
| S-02 | routing.Routes and routing.Reservations, with fakes | routing · `routing.Routes`, `routing.Reservations` | contract | AC-003-03, AC-003-05 | planned |
| S-03 | routing.TrainLink, routing.TracksideLink and routing.Events, with fakes | routing · `routing.TrainLink`, `routing.TracksideLink`, `routing.Events` | contract | AC-003-04, AC-003-12 | planned |
| S-04 | RouteTrainService on the fakes | routing · core, `routing.RouteTrains`, `routing.OnSectionClosed`, `routing.OnPositionDetermined` | unit | AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12 | planned |
| S-05 | store/postgres for routes and reservations, and api/routing for routes | routing · `adapters/outbound/store_postgres`, `adapters/inbound/api_routing` | integration | AC-003-03, AC-003-06, AC-003-11 | planned |
| S-06 | radio/train, trackside/routes, events/broker and events/consumer | routing · `adapters/outbound/radio_train`, `adapters/outbound/trackside_routes`, `adapters/outbound/events_broker`, `adapters/inbound/events_consumer` | integration | AC-003-04, AC-003-09, AC-003-10, AC-003-12, AC-003-15 | blocked |
| S-07 | boundary/neighbour hand-over | routing · `adapters/outbound/boundary_neighbour` | integration | AC-003-14 | blocked |
| S-08 | the wiring, the time probe and each criterion end to end | routing · composition | acceptance | AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12, AC-003-13, AC-003-14, AC-003-15 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 route and reservations"]
  S02["S-02 stores"]
  S03["S-03 links"]
  S04["S-04 use case on fakes"]
  S05["S-05 stores and API"]
  S06["S-06 real links"]
  S07["S-07 hand-over"]
  S08["S-08 wiring and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
  S06 --> S07
  S07 --> S08
```

## Patterns we use

### Transactional Outbox

**Pattern:** Transactional Outbox
**Problem:** an issued route is saved and then announced; if the announcement is lost after the save, collision avoidance, monitoring and train health never hear of it.
**Candidates:** publish straight after the save (plain code): loses the event if the process dies between the two; a distributed transaction: the broker is not chosen and may not take part in one.
**Chosen:** an outbox table written in the same transaction as the change, sent by a relay, because it needs nothing from the broker but at-least-once delivery.
**Look out for:** consumers must drop repeats (Idempotent Consumer); the relay's delay counts against the time budget.

```mermaid
flowchart LR
  Service --> Tx["one transaction: change + outbox row"]
  Tx --> Relay
  Relay --> Broker["events/broker (not chosen)"]
```

### Anti-Corruption Layer

**Pattern:** Anti-Corruption Layer
**Problem:** the trackside equipment and the neighbours speak their own formats (OPEN-005, OPEN-006).
**Candidates:** use their formats in the core (plain code): every equipment change reaches the core, against NFR-010.
**Chosen:** each adapter translates to and from `Route`, because the core then never changes for equipment.
**Look out for:** a translation that loses meaning: each adapter's contract suite checks round trips.


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-001 to RULE-004) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01, S-04
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 Route, RouteStep, SectionReservation and Router

**Why:** The rules (RULE-001 to RULE-004) call nothing.

**Where it sits:** routing · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `Route` and its moves, refusing approve from issued or rejected.
2. Write `SectionReservation.hold` and `release`.
3. Write `Router.draw` as a shortest path over free, available sections, following the planned path where there is one.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-003-01, AC-003-02, AC-003-03, AC-003-06, AC-003-07, AC-003-08: the outline rows and refusals pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): add Route, SectionReservation and Router

The rules (RULE-001 to RULE-004) call nothing.

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03, AC-003-06, AC-003-07, AC-003-08
```

**Next:** S-02, routing.Routes and routing.Reservations, with fakes

### S-02 routing.Routes and routing.Reservations, with fakes

**Why:** The use case saves both.

**Where it sits:** routing · ports `routing.Routes`, `routing.Reservations` (call). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the ports, fakes and suites; one contract: two overlapping slots on a section, saved at once, leave exactly one.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-003-03, AC-003-05: the suites pass on the fakes

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): add route and reservation stores

The use case saves both.

Refs: UC-003, AC-003-03, AC-003-05
```

**Next:** S-03, routing.TrainLink, routing.TracksideLink and routing.Events, with fakes

### S-03 routing.TrainLink, routing.TracksideLink and routing.Events, with fakes

**Why:** The use case sends through them.

**Where it sits:** routing · ports `routing.TrainLink`, `routing.TracksideLink` (call), `routing.Events` (event). It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the ports; fakes that record and can stay silent to test a missing confirmation.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-003-04, AC-003-12: the suites pass on the fakes

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): add the train, trackside and event ports

The use case sends through them.

Refs: UC-003, AC-003-04, AC-003-12
```

**Next:** S-04, RouteTrainService on the fakes

### S-04 RouteTrainService on the fakes

**Why:** Every flow and extension, without real systems.

**Where it sits:** routing · core, driving ports `routing.RouteTrains`, `routing.OnSectionClosed`, `routing.OnPositionDetermined`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the five operations of the design class diagram.
2. Run each criterion on the fakes.

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12: each criterion as a unit test

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): add RouteTrainService

Every flow and extension, without real systems.

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12
```

**Next:** S-05, store/postgres for routes and reservations, and api/routing for routes

### S-05 store/postgres for routes and reservations, and api/routing for routes

**Why:** Chosen technology; the exclusion constraint is the real guard of RULE-001.

**Where it sits:** routing · adapters `store/postgres`, `api/routing`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the tables with the exclusion constraint from the data page.
2. Run S-02's suites; two concurrent holds leave one.
3. Write the route routes of the API page.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-003-03, AC-003-06, AC-003-11: the suites pass against Postgres

**You should see:** green, including the concurrent hold

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): add route storage and the routes API

Chosen technology; the exclusion constraint is the real guard of RULE-001.

Refs: UC-003, AC-003-03, AC-003-06, AC-003-11
```

**Next:** S-06, radio/train, trackside/routes, events/broker and events/consumer

### S-06 radio/train, trackside/routes, events/broker and events/consumer

**Why:** The real train and trackside links, and events in and out.

**Where it sits:** routing · adapters `radio/train`, `trackside/routes`, `events/broker`, `events/consumer`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write each adapter for the chosen technology.
2. Run S-03's suites against them; AC-003-15 against each item of the customer's equipment list.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-003-04, AC-003-09, AC-003-10, AC-003-12, AC-003-15: the suites pass against the real links

**You should see:** a route reaches a test train and a trackside unit

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): add train, trackside and event adapters

The real train and trackside links, and events in and out.

Refs: UC-003, AC-003-04, AC-003-09, AC-003-10, AC-003-12, AC-003-15
```

**Next:** S-07, boundary/neighbour hand-over

### S-07 boundary/neighbour hand-over

**Why:** A train leaving for a neighbour is handed over without retyping (NFR-005).

**Where it sits:** routing · adapter `boundary/neighbour`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the hand-over adapter in the format agreed with each neighbour.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-003-14: a hand-over test against each neighbour's interface

**You should see:** the neighbour receives the train

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): add the neighbour hand-over

A train leaving for a neighbour is handed over without retyping (NFR-005).

Refs: UC-003, AC-003-14
```

**Next:** S-08, the wiring, the time probe and each criterion end to end

### S-08 the wiring, the time probe and each criterion end to end

**Why:** Last, the parts are joined.

**Where it sits:** routing · composition root. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the service.
2. Run UC-003.feature; AC-003-13 with a probe on each hop of drawRoute.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12, AC-003-13, AC-003-14, AC-003-15: every scenario passes

**You should see:** the whole feature green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-003): wire route train and run UC-003 end to end

Last, the parts are joined.

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12, AC-003-13, AC-003-14, AC-003-15
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-003 and its criteria approved by a person (not yet: draft) |
| D2 Structure | routing; no new port |
| D3 Design | the Design section and diagrams of [UC-003](README.md) |
| D4 Code | S-04: `RouteTrainService` behind `routing.RouteTrains` |
| D5 Unit and integration | S-01 to S-07 |
| D6 System | S-08 |
| D7 Static | lint and type checks clean, and the whole suite green, before the last commit |
| D8 Trace | `check.py` Broken 0 and `coverage.py`: every AC above named by a test |

## Findings and references

None yet: the research helper was not run, because web access was off for this run. Offer it again before the build.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-003 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-06 blocked`, 2026-12-26. Waits for the message broker (Choices still open: `events/broker`, `events/consumer`), the train radio link and its message format (Choices still open: `radio/train`; OPEN-006), and the trackside protocol (`trackside/routes`; OPEN-006). The user unblocks it with `/vbench:adr` for that choice.
- `S-07 blocked`, 2026-12-26. Waits for the hand-over interface with neighbouring operators (`boundary/neighbour`; OPEN-005). The user unblocks it with `/vbench:adr` for that choice.
