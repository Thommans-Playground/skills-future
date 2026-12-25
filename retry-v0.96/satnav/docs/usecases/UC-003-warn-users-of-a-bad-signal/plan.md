# Plan: UC-003 Warn users of an untrustworthy signal

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-003-warn-users-of-a-bad-signal` (lower case), made once the plan is approved.
**Proves:** AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12 (from [UC-003.feature](UC-003.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the bottom are kept as you go, with the same step IDs.

## What we are building, and why

Within the time to alarm of a satellite's signal going wrong, users' receivers see that satellite marked unusable, and it is marked usable again only once its signal is back and a supervisor confirms. See [the use case](README.md); it comes from REQ-008, REQ-002.

**Build order:** plan 3 of 14. Second risk: the time to alarm (NFR-001) depends on reaching a satellite through an uplink station in 10 s (OPEN-011); a probe measures each hop.

**What was removed:** the store, broker and console technologies are not chosen, so no real adapter step can start yet; the plan builds the core and the ports on fakes first, and those steps are blocked until the choices are made.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-008, REQ-002. They are still draft: the build waits for their approval.
- The use cases it needs are done, from its `needs:` line: UC-001.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: not yet. The hexagons page lists the store and broker under Choices still open, and the adapters as "not chosen"; offer `/vbench:adr` for each before S-07.
- A new service is needed: the Integrity service does not exist yet; it is scaffolded with its stack's skill (`/vbench:service`) before S-01, once the stack is chosen. What it brings is decided then.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The domain: IntegrityAlert, SignalObservation, IntegrityThreshold and their rules | Integrity · core | unit | AC-003-06, AC-003-08 | planned |
| S-02 | The keeping ports, with in-memory fakes and their contract suite | Integrity · `IntegrityAlerts` | contract | AC-003-01 | planned |
| S-03 | The driven ports to other hexagons and outside systems, with fakes | Integrity · `BroadcastMessages`, `HealthFlag` | contract | AC-003-01, AC-003-02, AC-003-03 | planned |
| S-04 | The shared mechanism ports, with fakes | Integrity · `EventPublisher`, `AlertSink`, `AuditTrail` | contract | AC-003-01, AC-003-04, AC-003-05, AC-003-06 | planned |
| S-05 | The use case behind `MonitorSignal`, on the fakes | Integrity · core, `MonitorSignal` | unit | AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12 | planned |
| S-06 | A time probe for NFR-001 on the thin slice | Integrity · composition | system | AC-003-01 | planned |
| S-07 | The real adapters, through the same contract suites | Integrity · `adapters/outbound/`: AlertStore | integration | AC-003-01 | blocked |
| S-08 | The wiring, and every criterion end to end | Integrity · composition | acceptance | AC-003-01, AC-003-02, AC-003-03, AC-003-04, AC-003-05, AC-003-06, AC-003-07, AC-003-08, AC-003-09, AC-003-10, AC-003-11, AC-003-12 | blocked |

Hexagon · port comes from the use case's Design table and [the hexagons page](../../architecture/hexagons.md).

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 The domain: IntegrityAlert, SignalObserv"]
  S02["S-02 The keeping ports, with in-memory fakes "]
  S03["S-03 The driven ports to other hexagons and o"]
  S04["S-04 The shared mechanism ports, with fakes"]
  S05["S-05 The use case behind `MonitorSignal`, on "]
  S06["S-06 A time probe for NFR-001 on the thin sli"]
  S07["S-07 The real adapters, through the same cont"]
  S08["S-08 The wiring, and every criterion end to e"]
  S01 --> S02
  S02 --> S03
  S03 --> S04
  S04 --> S05
  S05 --> S06
  S06 --> S07
  S07 --> S08
```

## Patterns we use

### Publisher-Subscriber

**Pattern:** Publisher-Subscriber
**Problem:** Constellation and Operations must hear of an integrity alert without Integrity waiting for them
**Candidates:** direct calls: Integrity would wait for both and fail with them
**Chosen:** publish `integrity.alert_raised`, because the health flag must not wait for anyone (NFR-001)
**Look out for:** a lost event leaves the satellite usable in Constellation: the Transactional Outbox below closes that

### Transactional Outbox

**Pattern:** Transactional Outbox
**Problem:** the alert must be saved and its event published together
**Candidates:** publish after save: a crash between them loses the event
**Chosen:** save the event with the alert and relay it, because a lost integrity event is a safety gap
**Look out for:** the relay adds a little delay: it is outside the 10 s path, which goes by `HealthFlag` directly

## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** comments that restate the code; here, the reason behind each rule (RULE-003) would be lost.
**Where it applies:** every step that writes code.
**Source:** as recorded in `plugin/reference/practices/README.md` (Software Sustainability Institute, "Writing readable source code"); not re-opened in this run, which had no web access.
**Trade-off:** a little more writing for each decision.

## The steps

### S-01 The domain: IntegrityAlert, SignalObservation, IntegrityThreshold and their rules

**Why:** The rules (RULE-003, RULE-004, RULE-014) live in the aggregates and call nothing, so they are the cheapest place to start and everything else leans on them.

**Where it sits:** Integrity · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write IntegrityAlert in `integrity/domain/` with the operations on the design class diagram: raise, markBroadcast, recovered, confirm.
2. Write SignalObservation in `integrity/domain/` with the operations on the design class diagram: its fields.
3. Write IntegrityThreshold in `integrity/domain/` with the operations on the design class diagram: exceededBy.
4. Make each refused move a refusal that changes nothing and gives the operators' words from the feature file.

**Test level:** unit: the core, with no ports real.

**Check it:** Unit tests for each move and each refusal; AC-003-06, AC-003-08 pass at unit level.

**You should see:** Every allowed move changes the state; every refused move leaves it as it was and returns the exact message.

**If it does not work:** A refusal that changes state first and then fails: test that the state is unchanged after each refusal.

**Commit:**

```text
feat(UC-003): the domain: IntegrityAlert, SignalObservation, IntegrityThreshold and their rules

Refs: UC-003, AC-003-06, AC-003-08
```

**Next:** S-02, The keeping ports, with in-memory fakes and their contract suite.

### S-02 The keeping ports, with in-memory fakes and their contract suite

**Why:** The use case saves and finds its aggregates through these ports; it comes after them because it calls them (mechanism: keeping).

**Where it sits:** Integrity · `IntegrityAlerts`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `IntegrityAlerts` in `integrity/ports/` with openFor(satellite), save(alert).
2. Write one in-memory fake per port and one contract suite each fake must pass: save then find returns the same aggregate; a save is one transaction.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes; AC-003-01 can be set up from them.

**You should see:** Green contract tests for each keeping port.

**If it does not work:** A fake that is kinder than a real store (never fails, never conflicts): add a conflict case to the suite.

**Commit:**

```text
feat(UC-003): the keeping ports, with in-memory fakes and their contract suite

Refs: UC-003, AC-003-01
```

**Next:** S-03, The driven ports to other hexagons and outside systems, with fakes.

### S-03 The driven ports to other hexagons and outside systems, with fakes

**Why:** The flow reaches other hexagons and outside systems only through these ports; fakes let the use case be tested before any real adapter exists.

**Where it sits:** Integrity · `BroadcastMessages`, `HealthFlag`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare `BroadcastMessages` (current(satellite)) with a fake that records each call.
2. Declare `HealthFlag` (setUnusable(satellite), setUsable(satellite)) with a fake that records each call.
3. Write a contract suite per port; the real adapter runs the same suite later.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** Each contract suite passes against its fake.

**You should see:** Green contract tests; each fake can play the failure cases the extensions need.

**If it does not work:** A contract that only covers success: give each port its failure case from the extensions.

**Commit:**

```text
feat(UC-003): the driven ports to other hexagons and outside systems, with fakes

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03
```

**Next:** S-04, The shared mechanism ports, with fakes.

### S-04 The shared mechanism ports, with fakes

**Why:** Alerts, the audit trail, events and the clock are decided once on the hexagons page; this use case uses them through their ports.

**Where it sits:** Integrity · `EventPublisher`, `AlertSink`, `AuditTrail`. It reaches another hexagon only through a declared port.

**What we do:**

1. Use or declare `EventPublisher` with a fake (publish(event)).
2. Use or declare `AlertSink` with a fake (raise(alert)).
3. Use or declare `AuditTrail` with a fake (record(entry)).
4. A controllable fake clock, so time limits can be tested without waiting.

**Test level:** contract: one suite per port, run against its fake here and against the real adapter later.

**Check it:** The contract suites pass against the fakes.

**You should see:** Alerts, records and events can be read back from the fakes in tests.

**If it does not work:** A real clock in a unit test: always the fake clock.

**Commit:**

```text
feat(UC-003): the shared mechanism ports, with fakes

Refs: UC-003, AC-003-01, AC-003-04, AC-003-05
```

**Next:** S-05, The use case behind `MonitorSignal`, on the fakes.

### S-05 The use case behind `MonitorSignal`, on the fakes

**Why:** MonitorSignalService carries the main scenario and every extension; with every port faked, each criterion can be run as a fast test.

**Where it sits:** Integrity · core, `MonitorSignal`. It reaches another hexagon only through a declared port.

**What we do:**

1. Write MonitorSignalService implementing `MonitorSignal`: observe, markUnusable, signalRecovered, confirmRestore.
2. Follow the design sequence diagram: the core calls only ports, never an adapter.
3. Write one test per criterion in the feature file, through the driving port, on the fakes.
4. Name the use case in the code (`Realises UC-003`).

**Test level:** unit: the core, with no ports real.

**Check it:** Every criterion, AC-003-01 to AC-003-12, passes at unit level on the fakes.

**You should see:** The whole feature file runs green in seconds.

**If it does not work:** A test that reaches into the domain object instead of going through the port: go through the port.

**Commit:**

```text
feat(UC-003): the use case behind `MonitorSignal`, on the fakes

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03
```

**Next:** S-06, A time probe for NFR-001 on the thin slice.

### S-06 A time probe for NFR-001 on the thin slice

**Why:** This is the riskiest slice of the project: the time to alarm against its 10 s, hop by hop as the hexagons page shares it. A budget that cannot hold should show now, not at the load test.

**Where it sits:** Integrity · composition. It reaches another hexagon only through a declared port.

**What we do:**

1. Add a probe that stamps each hop: station data adapter in 0.5 s, compare, raise, health flag, uplink and on-board switch.
2. Run one satellite, one station and one message through every layer with the fakes, then with the real store when it exists.
3. Compare each hop with its share on the hexagons page Time budget table.

**Test level:** system: the thin slice through every layer, timed.

**Check it:** AC-003-01: the probe reports each hop against its share.

**You should see:** A table of hop times under their shares.

**If it does not work:** A hop over its share: write an ISS entry and raise it before the next slice.

**Commit:**

```text
feat(UC-003): a time probe for NFR-001 on the thin slice

Refs: UC-003, AC-003-01
```

**Next:** S-07, The real adapters, through the same contract suites.

### S-07 The real adapters, through the same contract suites

**Why:** Each real adapter must pass the contract suite its fake passed, so the use case keeps working when the fakes go.

**Where it sits:** Integrity · `adapters/outbound/`: AlertStore. It reaches another hexagon only through a declared port.

**What we do:**

1. Build AlertStore and run its port's contract suite against it.

**Test level:** integration: a real adapter against its outside part.

**Check it:** Every contract suite passes against the real adapter.

**You should see:** The same green suites, now on real parts.

**If it does not work:** The adapter technology is not chosen yet: see the log.

**Commit:**

```text
feat(UC-003): the real adapters, through the same contract suites

Refs: UC-003, AC-003-01
```

**Next:** S-08, The wiring, and every criterion end to end.

### S-08 The wiring, and every criterion end to end

**Why:** At criticality C4 every criterion needs an acceptance test (integrity.py).

**Where it sits:** Integrity · composition. It reaches another hexagon only through a declared port.

**What we do:**

1. Wire the real adapters in the composition root.
2. Run the feature file as acceptance tests against the wired hexagon.

**Test level:** acceptance: each criterion, as C4 needs.

**Check it:** AC-003-01 to AC-003-12 pass at acceptance level; `integrity.py --tests` shows them proved.

**You should see:** The feature file green end to end.

**If it does not work:** A criterion that passes on fakes but not wired: compare the adapter with its contract suite first.

**Commit:**

```text
feat(UC-003): the wiring, and every criterion end to end

Refs: UC-003, AC-003-01, AC-003-02, AC-003-03
```

**Next:** the log, then `/vbench:verify`.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-003 and its criteria, once approved (still draft) |
| D2 Structure | the Integrity hexagon; its aggregates and ports are on the hexagons page |
| D3 Design | the Design section and diagrams of [the use case](README.md) |
| D4 Code | S-06 and earlier: behind `MonitorSignal`, naming UC-003 |
| D5 Unit and integration | S-01 to S-07 |
| D6 System | S-08 |
| D7 Static | lint, types and the whole suite, before each commit |
| D8 Trace | `check.py`, `coverage.py UC-003` and `integrity.py --tests` |

## Findings and references

None yet. The research helper was not run: this run had no web access.

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-003 on this plan? | yes | not asked: nobody could answer; left for the user |
| 2026-12-25 | Approve this plan? | yes | not asked: the plan stays proposed |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-07 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, the adapters marked "not chosen"); `/vbench:adr` can unblock it, with the user.
- `S-08 blocked`, 2026-12-25. Waits for the technology choices still open on the hexagons page (store, broker, and the real adapters of S-07); `/vbench:adr` can unblock it, with the user.
