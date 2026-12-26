# Plan: UC-007 Predict failure

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-007-predict-failure` (lower case), made once the plan is approved.
**Proves:** AC-007-01, AC-007-02, AC-007-03, AC-007-04 (from [UC-007.feature](UC-007.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards each train on a route has a prediction per onboard system, and the dispatcher is warned of a likely failure. See [the use case](README.md); it cites REQ-008, FR-019, FR-020.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-008, FR-019, FR-020. **Not yet:** they are draft, and so is UC-007; this plan waits for both approvals.
- The use cases it needs are done, from its `needs:` line: UC-006, UC-003.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `store/postgres` and `railway/client` are chosen; `events/consumer` and `events/broker` are not. The prediction method is open (OPEN-018).
- The service `health-service` is scaffolded by UC-006's plan; this plan adds to it.

**Dropped or reused before writing steps:** no machine-learning platform: a simple method behind a Strategy until OPEN-018 is answered.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | FailurePrediction and FailurePredictor | train-health · core | unit | AC-007-02, AC-007-04 | planned |
| S-02 | health.OnRouteIssued, with the existing driven ports | train-health · `health.OnRouteIssued`, `health.Store` | contract | AC-007-01 | planned |
| S-03 | PredictFailureService on the fakes | train-health · core, `health.OnRouteIssued` | unit | AC-007-01, AC-007-02, AC-007-03, AC-007-04 | planned |
| S-04 | events/consumer for route.issued, and the prediction timer | train-health · `adapters/inbound/events_consumer` | integration | AC-007-01, AC-007-03 | blocked |
| S-05 | the wiring and each criterion end to end | train-health · composition | acceptance | AC-007-01, AC-007-02, AC-007-03, AC-007-04 | planned |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 prediction"]
  S02["S-02 ports"]
  S03["S-03 use case on fakes"]
  S04["S-04 events in"]
  S05["S-05 wiring and acceptance"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
```

## Patterns we use

### Strategy

**Pattern:** Strategy
**Problem:** the estimation method is unknown (OPEN-018) and will improve.
**Candidates:** one function (plain code): a better method rewrites the use case.
**Chosen:** `FailurePredictor` as a Strategy, because a new method can then run beside the old one first (Shadow, then Enforce).
**Look out for:** a method that needs data the store does not keep.


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, safety rules (RULE-014) whose reasons live only in someone's head; a comment that restates the code hides the reason when the rule is later changed.
**Where it applies:** S-01
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not opened again here, web access was off). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each rule, which is cheap next to a rule changed without knowing why.

## The steps

### S-01 FailurePrediction and FailurePredictor

**Why:** RULE-014 calls nothing.

**Where it sits:** train-health · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `FailurePrediction.aboveThreshold`.
2. Write `FailurePredictor.estimate` as a Strategy with a simple method; too few readings give unknown.

**Test level:** unit: the core calls nothing, so plain unit tests prove its rules fast and alone

**Check it:** AC-007-02, AC-007-04: the outline rows pass

**You should see:** green; 21% above 20% warns

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): add failure prediction

RULE-014 calls nothing.

Refs: UC-007, AC-007-02, AC-007-04
```

**Next:** S-02, health.OnRouteIssued, with the existing driven ports

### S-02 health.OnRouteIssued, with the existing driven ports

**Why:** The store gains readings and history queries.

**Where it sits:** train-health · ports. It reaches another hexagon only through a declared port.

**What we do:**

1. Extend the `health.Store` suite with readings and history queries.

**Test level:** contract: one suite states what the port promises; it runs here against the fake adapter and later against the real one

**Check it:** AC-007-01: the suites pass

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): extend the health store for predictions

The store gains readings and history queries.

Refs: UC-007, AC-007-01
```

**Next:** S-03, PredictFailureService on the fakes

### S-03 PredictFailureService on the fakes

**Why:** Every flow without real systems.

**Where it sits:** train-health · core, driving port. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `routeIssued` and `repredict`.

**Test level:** unit: the use case runs on the fakes, so every flow and extension is proved without a database or broker

**Check it:** AC-007-01, AC-007-02, AC-007-03, AC-007-04: each criterion as a unit test

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): add PredictFailureService

Every flow without real systems.

Refs: UC-007, AC-007-01, AC-007-02, AC-007-03, AC-007-04
```

**Next:** S-04, events/consumer for route.issued, and the prediction timer

### S-04 events/consumer for route.issued, and the prediction timer

**Why:** route.issued starts predictions.

**Where it sits:** train-health · adapter `events/consumer`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the consumer; the timer as an in-process scheduler.

**Test level:** integration: a real adapter talks to a real thing (a Postgres in a container, a real HTTP call), run through the port's contract suite

**Check it:** AC-007-01, AC-007-03: a real route.issued starts a prediction

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): add route events and the prediction timer

route.

Refs: UC-007, AC-007-01, AC-007-03
```

**Next:** S-05, the wiring and each criterion end to end

### S-05 the wiring and each criterion end to end

**Why:** Last, the parts are joined.

**Where it sits:** train-health · composition root. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire; run UC-007.feature.

**Test level:** acceptance: each criterion runs end to end through the wired service, as the .feature says

**Check it:** AC-007-01, AC-007-02, AC-007-03, AC-007-04: every scenario passes

**You should see:** green

**If it does not work:** look first at the test data against the criterion; if the cause is new, write an ISS entry in the log.

**Commit:**

```text
feat(UC-007): run UC-007 end to end

Last, the parts are joined.

Refs: UC-007, AC-007-01, AC-007-02, AC-007-03, AC-007-04
```

**Next:** the log, then `/vbench:verify` once tdd has built every step.

## Done when

The rungs of `plugin/skills/verify/references/done.md`, each with the step or check that closes it. The slice is done only when every one is closed.

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-007 and its criteria approved by a person (not yet: draft) |
| D2 Structure | train-health; no new port |
| D3 Design | the Design section and diagrams of [UC-007](README.md) |
| D4 Code | S-03: `PredictFailureService` |
| D5 Unit and integration | S-01 to S-04 |
| D6 System | S-05 |
| D7 Static | lint and type checks clean, and the whole suite green, before the last commit |
| D8 Trace | `check.py` Broken 0 and `coverage.py`: every AC above named by a test |

## Findings and references

None yet: the research helper was not run, because web access was off for this run. Offer it again before the build.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | Gate 2: run /vbench:review-usecase UC-007 on this plan? | yes | assumed: no (no one to answer; offered, not run) |
| 2026-12-26 | Approve this plan? | yes | not asked: only the user can approve; left for them |
| 2026-12-26 | Approve this plan? | yes | yes (the user, 2026-12-26: "approve all when it's done") |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-04 blocked`, 2026-12-26. Waits for the message broker (Choices still open: `events/broker`, `events/consumer`). The user unblocks it with `/vbench:adr` for that choice.
