# Plan: UC-001 Broadcast the navigation signal

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-broadcast-navigation-signal` (lower case), made once the plan is approved.
**Proves:** AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 (from [UC-001.feature](UC-001.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

The user's receiver has, from every satellite in view, a navigation signal carrying that satellite's current navigation message, the system time and its health, so it can work out the user's position. See [the use case](README.md); it comes from REQ-001, REQ-008.

**Build order:** plan 2 of 14. Ordered by `order.py`'s waves, then by risk.

**What was removed:** the store, broker and console technologies are not chosen, so no real adapter step can start yet; the plan builds the core and the ports on fakes first, and those steps are blocked until the choices are made.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-001, REQ-008. They are still draft: the build waits for their approval.
- The use cases it needs are done, from its `needs:` line: UC-002.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: not yet. The hexagons page lists the store and broker under Choices still open, and the adapters as "not chosen"; offer `/vbench:adr` for each before S-06.
- A new service is needed: the Navigation service does not exist yet; it is scaffolded with its stack's skill (`/vbench:service`) before S-01, once the stack is chosen. What it brings is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: NavigationMessage and their rules | Navigation · core | unit | AC-001-01 | planned |
| S-02 | The keeping ports, with in-memory fakes and their contract suite | Navigation · `NavigationMessages` | contract | AC-001-01 | planned |
| S-03 | The driven ports to other hexagons and outside systems, with fakes | Navigation · `SignalTransmitter` | contract | AC-001-01, AC-001-02, AC-001-03 | planned |
| S-04 | The shared mechanism ports, with fakes | Navigation · `Clock`, `AlertSink` | contract | AC-001-05 | planned |
| S-05 | The use case behind `BroadcastSignal`, on the fakes | Navigation · core, `BroadcastSignal` | unit | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 | planned |
| S-06 | The real adapters, through the same contract suites | Navigation · `adapters/outbound/`: OnBoardMessageStore, PayloadDriver, TelemetryAlertRelay | integration | AC-001-01 | blocked |
| S-07 | The wiring, and every criterion end to end | Navigation · composition | acceptance | AC-001-01, AC-001-02, AC-001-03, AC-001-04, AC-001-05, AC-001-06, AC-001-07, AC-001-08, AC-001-09, AC-001-10 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 The domain: NavigationMessage and their "]
  S02["S-02 The keeping ports, with in-memory fakes "]
  S03["S-03 The driven ports to other hexagons and o"]
  S04["S-04 The shared mechanism ports, with fakes"]
  S05["S-05 The use case behind `BroadcastSignal`, o"]
  S06["S-06 The real adapters, through the same cont"]
  S07["S-07 The wiring, and every criterion end to e"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
  S06 --> S07
```

## Patterns we use

### State

**Pattern:** State
**Problem:** a navigation message refuses moves its state does not allow (Rejected never uploaded, Expired never broadcast)
**Candidates:** a status field with if statements: enough while the moves are few
**Chosen:** plain code with a status field and one guard per move, because the lifecycle is short; the State pattern waits
**Look out for:** if more states arrive, the guards grow: move to State then

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** comments that restate the code; here, the reason behind each rule (RULE-002) would be lost.
**Where it applies:** every step that writes code.
**Source:** as recorded in `plugin/reference/practices/README.md` (Software Sustainability Institute, "Writing readable source code"); not re-opened in this run, which had no web access.
**Trade-off:** a little more writing for each decision.

## The steps

### S-01 The domain: NavigationMessage and their rules

**Why:** The rules (RULE-002, RULE-001) live in the aggregates and call nothing, so they are the cheapest place to start and everything else leans on them.

**Where it sits:** Navigation · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write NavigationMessage in `navigation/domain/` with the operations on the design class diagram: switchIn, supersede, expire, frame.
2. Make each refused move a refusal that changes nothing and gives the operators' words from the feature file.

**Test level:** unit: the core, with no ports real.

**Check it:** Unit tests for each move and each refusal; AC-001-01 pass at unit level.

**You should see:** Every allowed move changes the state; every refused move leaves it as it was and returns the exact message.

**If it does not work:** A refusal that changes state first and then fails: test that the state is unchanged after each refusal.

**Commit:**

```text
feat(UC-001): the domain: NavigationMessage and their rules

Refs: UC-001, AC-001-01
```

**Next:** S-02, The keeping ports, with in-memory fakes and their contract suite.

### S-02 The keeping ports, with in-memory fakes and their contract suite

**Why:** The use case saves and finds its aggregates through these ports; it comes after them because it calls them (mechanism: keeping).

**Where it sits:** Navigation · `NavigationMessages`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `NavigationMessages` in `navigation/ports/` with current(satellite), find(satellite, issueOfData), save(message).
2. Write one in-memory fake per port and one contract suite each fake must pass: save then find returns the same aggregate; a save is one transaction.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes; AC-001-01 can be set up from them.

**You should see:** Green contract tests for each keeping port.

**If it does not work:** A fake that is kinder than a real store (never fails, never conflicts): add a conflict case to the suite.

**Commit:**

```text
feat(UC-001): the keeping ports, with in-memory fakes and their contract suite

Refs: UC-001, AC-001-01
```

**Next:** S-03, The driven ports to other hexagons and outside systems, with fakes.

### S-03 The driven ports to other hexagons and outside systems, with fakes

**Why:** The flow reaches other hexagons and outside systems only through these ports; fakes let the use case be tested before any real adapter exists.

**Where it sits:** Navigation · `SignalTransmitter`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `SignalTransmitter` (transmit(frame)) with a fake that records each call and can be told to fail.
2. Write a contract suite per port; the real adapter runs the same suite later.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** Each contract suite passes against its fake.

**You should see:** Green contract tests; each fake can play the failure cases the extensions need.

**If it does not work:** A contract that only covers success: give each port its failure case from the extensions.

**Commit:**

```text
feat(UC-001): the driven ports to other hexagons and outside systems, with fakes

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03
```

**Next:** S-04, The shared mechanism ports, with fakes.

### S-04 The shared mechanism ports, with fakes

**Why:** Alerts, the audit trail, events and the clock are decided once on the hexagons page; this use case uses them through their ports.

**Where it sits:** Navigation · `Clock`, `AlertSink`. It reaches another hexagon only through a declared port.

**What we do:**

1. Use or declare `Clock` with a fake (now()).
2. Use or declare `AlertSink` with a fake (raise(alert)).
3. A controllable fake clock, so time limits can be tested without waiting.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes.

**You should see:** Alerts, records and events can be read back from the fakes in tests.

**If it does not work:** A real clock in a unit test: always the fake clock.

**Commit:**

```text
feat(UC-001): the shared mechanism ports, with fakes

Refs: UC-001, AC-001-05
```

**Next:** S-05, The use case behind `BroadcastSignal`, on the fakes.

### S-05 The use case behind `BroadcastSignal`, on the fakes

**Why:** BroadcastSignalService carries the main scenario and every extension; with every port faked, each criterion can be run as a fast test.

**Where it sits:** Navigation · core, `BroadcastSignal`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write BroadcastSignalService implementing `BroadcastSignal`: switchMessage, broadcastFrame, expireMessage.
2. Follow the design sequence diagram: the core calls only ports, never an adapter.
3. Write one test per criterion in the feature file, through the driving port, on the fakes.
4. Name the use case in the code (`Realises UC-001`).

**Test level:** unit: the core, with no ports real.

**Check it:** Every criterion, AC-001-01 to AC-001-10, passes at unit level on the fakes.

**You should see:** The whole feature file runs green in seconds.

**If it does not work:** A test that reaches into the domain object instead of going through the port: go through the port.

**Commit:**

```text
feat(UC-001): the use case behind `BroadcastSignal`, on the fakes

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03
```

**Next:** S-06, The real adapters, through the same contract suites.

### S-06 The real adapters, through the same contract suites

**Why:** Each real adapter must pass the contract suite its fake passed, so the use case keeps working when the fakes go.

**Where it sits:** Navigation · `adapters/outbound/`: OnBoardMessageStore, PayloadDriver, TelemetryAlertRelay. It reaches another hexagon only through a declared port.

**What we do:**

1. Build OnBoardMessageStore and run its port's contract suite against it.
2. Build PayloadDriver and run its port's contract suite against it.
3. Build TelemetryAlertRelay and run its port's contract suite against it.

**Test level:** integration: a real adapter against its outside part.

**Check it:** Every contract suite passes against the real adapter.

**You should see:** The same green suites, now on real parts.

**If it does not work:** The adapter technology is not chosen yet: see the log.

**Commit:**

```text
feat(UC-001): the real adapters, through the same contract suites

Refs: UC-001, AC-001-01
```

**Next:** S-07, The wiring, and every criterion end to end.

### S-07 The wiring, and every criterion end to end

**Why:** At criticality C4 every criterion needs an acceptance test (integrity.py).

**Where it sits:** Navigation · composition. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the real adapters in the composition root.
2. Run the feature file as acceptance tests against the wired hexagon.

**Test level:** acceptance: each criterion, as C4 needs.

**Check it:** AC-001-01 to AC-001-10 pass at acceptance level; `integrity.py --tests` shows them proved.

**You should see:** The feature file green end to end.

**If it does not work:** A criterion that passes on fakes but not wired: compare the adapter with its contract suite first.

**Commit:**

```text
feat(UC-001): the wiring, and every criterion end to end

Refs: UC-001, AC-001-01, AC-001-02, AC-001-03
```

**Next:** the log, then `/vbench:verify`.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-001 and its criteria, once approved (still draft) |
| D2 Structure | the Navigation hexagon; its aggregates and ports are on the hexagons page |
| D3 Design | the Design section and diagrams of [the use case](README.md) |
| D4 Code | S-05 and earlier: behind `BroadcastSignal`, naming UC-001 |
| D5 Unit and integration | S-01 to S-06 |
| D6 System | S-07 |
| D7 Static | lint, types and the whole suite, before each commit |
| D8 Trace | `check.py`, `coverage.py UC-001` and `integrity.py --tests` |

## Findings and references

None yet. The research helper was not run: this run had no web access.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-001 on this plan? | yes | not asked: nobody could answer; left for the user |
| 2026-12-25 | Approve this plan? | yes | not asked: the plan stays proposed |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-06 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, the adapters marked "not chosen"); `/vbench:adr` can unblock it, with the user.
- `S-07 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, and the real adapters of S-06); `/vbench:adr` can unblock it, with the user.
