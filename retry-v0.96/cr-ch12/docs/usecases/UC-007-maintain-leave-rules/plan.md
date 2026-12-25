# Plan: UC-007 Maintain the leave rules

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-007-maintain-leave-rules` (lower case), made once the plan is approved.
**Proves:** AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07, AC-007-08, AC-007-09, AC-007-10, AC-007-11 (from [UC-007.feature](UC-007.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

HR keeps the company's and each site's leave rules, from the date HR chose, without a release ([use case](README.md); REQ-006, REQ-009). It is first in the dependency graph; UC-001's plan built the first three rule kinds, this plan adds the rest and the upkeep.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-006, REQ-009. Today they are draft; this plan waits for their approval and for
  UC-007's.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `web`, `db`, `scheduler`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.

## What this plan removed

- No rule editor beyond one form per kind: the kinds are fixed in code.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeavePolicy.addRule, LeaveRule change and retire | leave-policy · core | unit | AC-007-02, AC-007-03, AC-007-04, AC-007-06, AC-007-07, AC-007-08 | planned |
| S-02 | notice, closed period, most days, award limit | leave-policy · core | unit | AC-007-05 | planned |
| S-03 | policy.LeavePolicies with version, policy.Clock | leave-policy · `policy.LeavePolicies`, `policy.Clock`; audit · `audit.ActivityLog` | contract | AC-007-09 | planned |
| S-04 | MaintainRulesService and ActivateRulesService | leave-policy · core, `policy.MaintainRules`, `policy.ActivateRules` | unit | AC-007-01, AC-007-10, AC-007-11 | planned |
| S-05 | in-memory wiring and the acceptance suite | leave-policy · composition | acceptance | AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07, AC-007-08, AC-007-09, AC-007-10, AC-007-11 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The policy and its rules first, then the remaining rule kinds, then the ports, the two services and the wiring.

```mermaid
flowchart TD
  S01["S-01 policy"] --> S02["S-02 rule kinds"]
  S02["S-02 rule kinds"] --> S03["S-03 ports"]
  S03["S-03 ports"] --> S04["S-04 use cases"]
  S04["S-04 use cases"] --> S05["S-05 wiring"]
```

## Patterns we use

### Specification

**Pattern:** Specification (continued from UC-001's plan)
**Problem:** each rule kind is a condition with its own values and words; HR adds values, not kinds.
**Candidates:** plain code: one `if` per value, needing a release; a rule language: HR would need to program.
**Chosen:** one class per kind with `breaches(request)` and `validate(values)`, because only values change.
**Look out for:** two rules of one kind in force on the same days: the policy refuses the clash when saving.


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, comments that restate a rule's code instead of naming the RULE- or LeaveRule kind
it enforces and why it sits where it does; they go stale when HR's rule values change.
**Where it applies:** S-01, S-02, S-04
**Source:** Software Sustainability Institute, "Writing readable source code", section "Comments", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library; not reopened in this run, which had no web access). Quote: "Why certain design or implementation decisions were adopted, especially in cases where the decision may seem counter-intuitive."
**Trade-off:** a little more writing for each decision that needs a reason.

### One convention, enforced by tools

**Practice:** the project's style and naming rules are checked by a formatter and linter before each commit.
**Bad practice it prevents:** style drift across four modules written in many small slices.
**Where it applies:** every step, before its commit.
**Source:** Software Sustainability Institute, "Writing readable source code", sections "Be consistent" and "Coding conventions", https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (as recorded in VBench's practices library). Quote: "The golden rule is to be consistent."
**Trade-off:** the tool's rules apply even where we would have chosen otherwise; the language and tools wait for the
stack decision (OPEN-013).

## The steps

### S-01 LeavePolicy and LeaveRule moves

**Why:** The policy guards its rules' clashes and states; nothing else can.

**Where it sits:** leave-policy · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write `LeavePolicy.addRule(...)`, `LeaveRule.change(...)`, `LeaveRule.retire(...)` with the [LeaveRule lifecycle](../../ontology/leave-policy/leave-rule.md).
2. Test each move and refused move, and the clash of AC-007-04.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-007-02, AC-007-03, AC-007-04, AC-007-06, AC-007-07, AC-007-08. Run the policy unit tests.

**You should see:** `Scheduled` or `InForce` by date; changes to rules in force refused.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-007): add, change and retire leave rules

The policy guards its rules.

Refs: UC-007, AC-007-02, AC-007-03, AC-007-04, AC-007-06, AC-007-07, AC-007-08
```

**Next:** S-02, The remaining rule kinds.
### S-02 The remaining rule kinds

**Why:** UC-001's slice built three rules; the rest are values HR sets.

**Where it sits:** leave-policy · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Write the kinds notice, closed period, most days in one request and award limit, each with `validate(values)` and `breaches(request)`.
2. Test AC-007-05's refusals, and the last three rows of AC-001-05's outline against `RulesCheck`.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-007-05. Run the rule kind tests.

**You should see:** each kind refuses wrong values with the feature's words.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-007): add the remaining leave rule kinds

HR can set every kind the brief names.

Refs: UC-007, AC-007-05
```

**Next:** S-03, The policy and clock ports.
### S-03 The policy and clock ports

**Why:** The services save through these ports.

**Where it sits:** leave-policy · ports `policy.LeavePolicies`, `policy.Clock`; audit · `audit.ActivityLog`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the ports, fakes and contract suites; the save refuses a stale version.
2. Extend the `audit.ActivityLog` suite with before and after values (AC-007-09).

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-007-09. Run the contract suites.

**You should see:** a stale save is refused; the log entry holds before and after.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-007): keep leave policies and read the date

Saved with a version check.

Refs: UC-007, AC-007-09
```

**Next:** S-04, The two services on the fakes.
### S-04 The two services on the fakes

**Why:** The services after their ports.

**Where it sits:** leave-policy · core behind driving ports `policy.MaintainRules` and `policy.ActivateRules`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare both ports.
2. Write `MaintainRulesService` (HR clerks only: AC-007-11; list by scope and state: AC-007-01).
3. Write `ActivateRulesService.activateDueRules()`, idempotent for one day (AC-007-10).

**Test level:** unit: core, unit tests on fakes with a fixed clock

**Check it:** AC-007-01, AC-007-10, AC-007-11. Run the service tests.

**You should see:** running the activation twice changes nothing the second time.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-007): maintain and activate rules through their ports

The flows on fakes.

Refs: UC-007, AC-007-01, AC-007-10, AC-007-11
```

**Next:** S-05, Wire it and run every criterion.
### S-05 Wire it and run every criterion

**Why:** The criteria are what HR and employees see; AC-007-02 and AC-007-03 submit through UC-001's service.

**Where it sits:** composition root, in-memory adapters; the timer is called by the test. It reaches another hexagon only through a declared port.

**What we do:**

1. Add both services to the test composition root.
2. Run `UC-007.feature`.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07, AC-007-08, AC-007-09, AC-007-10, AC-007-11. Run the acceptance suite tagged `@AC-007-`.

**You should see:** eleven scenarios green.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-007): run every rule criterion end to end

The rules HR sets reach the submit check.

Refs: UC-007, AC-007-01, AC-007-02, AC-007-03, AC-007-04, AC-007-05, AC-007-06, AC-007-07, AC-007-08, AC-007-09, AC-007-10, AC-007-11
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-007 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03, S-04: behind the driving port, each class naming `Realises UC-007` |
| D5 Unit and integration | S-01, S-02, S-03, S-04; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-05: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-05: every AC-007-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-007 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
