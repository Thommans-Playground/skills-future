# Plan: UC-006 Award personal time

**Status:** approved. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-006-award-personal-time` (lower case), made once the plan is approved.
**Proves:** AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06, AC-006-07, AC-006-08 (from [UC-006.feature](UC-006.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The log at the bottom is kept as
you go, with the same step IDs.

## What we are building, and why

A manager gives an employee they approve for extra personal time within the policy's limit ([use case](README.md); REQ-008, REQ-009).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are approved: REQ-008, REQ-009. Today they are draft; this plan waits for their approval and for
  UC-006's.
- The use cases it needs are done, from its `needs:` line: UC-009 (employees and approvers); until it is built, the staff fixture of UC-001's plan.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **none is chosen.** Every adapter on the
  [hexagons page](../../architecture/hexagons.md) waits for OPEN-013 (what the existing hardware and middleware
  offer), so this plan stops before the real adapters: `web`, `db`. `/vbench:adr` is offered for each; each gets
  its own plan step (integration level, the same contract suite) once decided.
- No service exists yet. The single deployable `vacation-tracking` (four modules) is scaffolded with its stack's skill
  before the first plan's S-01, once the stack is chosen (OPEN-013). This slice needs from the scaffold only the module
  layout, the test folders and the linter; a broker, metrics and an image are left out until a real adapter needs them.

## What this plan removed

- No award table: an award is a BalanceEntry of kind `award`.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | LeaveBalance.award within the limit | leave · core | unit | AC-006-01, AC-006-03, AC-006-04 | planned |
| S-02 | leave.RulesCheck awardLimit, leave.LeaveBalances balance and save | leave · `leave.RulesCheck`, `leave.LeaveBalances` | contract | AC-006-02, AC-006-07, AC-006-08 | planned |
| S-03 | AwardPersonalTimeService behind leave.AwardPersonalTime | leave · core, `leave.AwardPersonalTime` | unit | AC-006-05, AC-006-06 | planned |
| S-04 | in-memory wiring and the acceptance suite | leave · composition | acceptance | AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06, AC-006-07, AC-006-08 | planned |

Hexagon · port comes from the use case's Design table and
[the hexagons page](../../architecture/hexagons.md): `core` for the domain and the use case itself, a port's name for
the port and its fake adapter, `composition` for the wiring.

Status is one of `planned`, `red`, `green`, `refactored`, `done`, or `blocked`. `tdd` updates it at each pause.

## The picture

The balance rule first, then the limit and balance ports, then the service and the wiring.

```mermaid
flowchart TD
  S01["S-01 award"] --> S02["S-02 ports"]
  S02["S-02 ports"] --> S03["S-03 use case"]
  S03["S-03 use case"] --> S04["S-04 wiring"]
```

## Patterns we use

### Optimistic Offline Lock (version check)

**Pattern:** Optimistic lock on the aggregate's version
**Problem:** two people may change the same record at the same moment (a decision and a withdrawal; two clerks), and
neither may silently overwrite the other.
**Candidates:** plain code first: last write wins, which loses a decision. A pessimistic lock held while a page is
open: blocks people who walk away.
**Chosen:** a `version` checked on save, because collisions are rare and a "look again" message is cheap.
**Look out for:** the refusal must name what changed; retries must re-read, never re-send the old version.


## Practices we follow

### Explain why, not what

**Practice:** a comment says why a decision was made, not what the next line does.
**Bad practice it prevents:** here, comments that restate a rule's code instead of naming the RULE- or LeaveRule kind
it enforces and why it sits where it does; they go stale when HR's rule values change.
**Where it applies:** S-01, S-03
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

### S-01 LeaveBalance.award

**Why:** RULE-006 is the balance's guard.

**Where it sits:** leave · core. It reaches another hexagon only through a declared port.

**What we do:**

1. Add `award(days, reason, by, limit, key)` and `awardedBy(manager)` to `LeaveBalance`.
2. Test the award, the limit, the half-day steps and the missing reason.

**Test level:** unit: the core calls nothing, so a plain unit test with a fixed clock proves it fast

**Check it:** AC-006-01, AC-006-03, AC-006-04. Run the `LeaveBalance` tests.

**You should see:** 2.5 + 1 is refused with the limit of 3.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-006): award personal time within the yearly limit

RULE-006 in the balance.

Refs: UC-006, AC-006-01, AC-006-03, AC-006-04
```

**Next:** S-02, Award limit and balance ports.
### S-02 Award limit and balance ports

**Why:** The service reads the limit from leave-policy and saves the balance with its version.

**Where it sits:** leave · ports `leave.RulesCheck` (add `awardLimit`), `leave.LeaveBalances` (add `balance`, `save` with version and award key). It reaches another hexagon only through a declared port.

**What we do:**

1. Add the operations to the ports, fakes and contract suites.
2. Test: no limit set answers none (AC-006-08); a second save with the same award key adds nothing (AC-006-07).

**Test level:** contract: one suite written against the port and run here against its fake; the real adapter will run the same suite later

**Check it:** AC-006-02, AC-006-07, AC-006-08. Run the contract suites.

**You should see:** the award key stops a double award.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-006): read the award limit and keep the balance

The limit is leave-policy's.

Refs: UC-006, AC-006-02, AC-006-07, AC-006-08
```

**Next:** S-03, AwardPersonalTimeService on the fakes.
### S-03 AwardPersonalTimeService on the fakes

**Why:** The service after its ports.

**Where it sits:** leave · core behind driving port `leave.AwardPersonalTime`. It reaches another hexagon only through a declared port.

**What we do:**

1. Declare the port with `showAwardForm` and `awardPersonalTime`.
2. Write the service: only the approving manager, never on themselves (AC-006-05); log (AC-006-06).

**Test level:** unit: core, unit tests on fakes

**Check it:** AC-006-05, AC-006-06. Run the service tests.

**You should see:** another manager gets "not found".

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-006): award through leave.AwardPersonalTime

The flow on fakes.

Refs: UC-006, AC-006-05, AC-006-06
```

**Next:** S-04, Wire it and run every criterion.
### S-04 Wire it and run every criterion

**Why:** The criteria are what the manager sees.

**Where it sits:** composition root, in-memory adapters. It reaches another hexagon only through a declared port.

**What we do:**

1. Add the service to the test composition root.
2. Run `UC-006.feature`.

**Test level:** acceptance: the criteria are what the employee sees, so they run end to end through the driving port on in-memory adapters

**Check it:** AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06, AC-006-07, AC-006-08. Run the acceptance suite tagged `@AC-006-`.

**You should see:** eight scenarios green.

**If it does not work:** look first at the fake adapter or fixed clock the test uses; write an ISS entry in the log if the cause is new.

**Commit:**

```text
feat(UC-006): run every award criterion end to end

Proved on in-memory data.

Refs: UC-006, AC-006-01, AC-006-02, AC-006-03, AC-006-04, AC-006-05, AC-006-06, AC-006-07, AC-006-08
```

**Next:** the log, then `/vbench:verify` once the plan is built.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-006 and its criteria, once a person approves them (today they are draft) |
| D2 Structure | the hexagons named in each step's Hexagon · port column; no new port beyond the [hexagons page](../../architecture/hexagons.md) |
| D3 Design | the use case's Design table and its design sequence and design class diagrams |
| D4 Code | S-01, S-02, S-03: behind the driving port, each class naming `Realises UC-006` |
| D5 Unit and integration | S-01, S-02, S-03; integration tests of the real adapters come with the adapter plan once OPEN-013 is decided |
| D6 System | S-04: every criterion run end to end on the in-memory adapters |
| D7 Static | the linter, the type checker and the whole suite, green before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04: every AC-006-NN named by a test |

## Findings and references

None: the research helper needs the web, and no web search was approved for this run. The patterns cited are those
of VBench's pattern library (`plugin/reference/patterns/`), not reopened here.

## Asked

Nobody could be asked in this run; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | The adapters are not chosen (OPEN-013): stop before them and plan on in-memory adapters? | yes; `/vbench:adr` for each, later | assumed, not asked: yes, adapters left to a later plan |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-006 on this plan? | no, nobody can answer this run | assumed, not asked: no |
| 2026-12-25 | Approve this plan? | yes | yes (the user, 2026-12-25) |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

No entries yet: the plan is proposed.
