# Plan: UC-002 Record an expert's heuristic

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-002-record-an-expert-s-heuristic` (lower case), made once the plan is approved.
**Proves:** AC-002-01 to AC-002-07 (from [UC-002.feature](UC-002.feature))

Read this from top to bottom, one step at a time. Each step says why it comes now, what to do, which test level proves
it, and what you should see when it works.

## What we are building, and why

Afterwards a knowledge engineer can put a heuristic from an expert solver's session into the solver with its source,
see every heuristic listed with its kind and sources, and trust that the solver will not start with a heuristic that
has no source or shares a name ([UC-002](README.md); REQ-005).

No test names any of its 7 criteria yet (`integrity.py --tests`): every one is in a step below. What we cut: no
editing of heuristics while the solver runs (they are code, changed under review), and no filter on the listing (the
Asked table of UC-002 says why).

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are **not approved yet**: REQ-005, FR-015, FR-024 and NFR-004 are Draft.
- The use cases it needs are done, from its `needs:` line: UC-001 (its plan's S-06 makes the heuristic interface and
  the catalogue this plan checks).
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: **not yet** for `cli/heuristics` (OPEN-003, hexagons page's
  Choices still open). S-03 is blocked until it has an ADR.

## The steps at a glance

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | The catalogue's start check: a source for each heuristic, names unique | English knowledge · core | unit | AC-002-02, AC-002-03 | planned |
| S-02 | The listing behind `english_knowledge.ListHeuristics` | English knowledge · core, `english_knowledge.ListHeuristics` | unit | AC-002-01, AC-002-07 | planned |
| S-03 | The `cli/heuristics` driving adapter | English knowledge · `cli/heuristics` | integration | AC-002-01 | blocked |
| S-04 | The start check in the composition root, and every criterion end to end | composition | acceptance | AC-002-01 to AC-002-07 | blocked |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 catalogue check"] --> S02["S-02 listing"] --> S03["S-03 command line (blocked)"] --> S04["S-04 wiring, all criteria"]
```

## Patterns we use

None new: heuristics are already Strategies behind one interface (UC-001's plan, S-06). The catalogue is a plain list
the heuristics package fills itself, so adding one touches nothing outside it (NFR-004).

## Practices we follow

### One convention, enforced by tools

**Practice:** style and naming rules checked by a formatter and linter before each commit.
**Bad practice it prevents:** each knowledge engineer writing heuristics in their own style.
**Where it applies:** S-01 to S-04.
**Source:** from VBench's practices library: Software Sustainability Institute, "Writing readable source code",
https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (by VBench). Quote: "The golden rule is
to be consistent."
**Trade-off:** the tool's rules apply even where we would have chosen otherwise.

## The steps

### S-01 The catalogue's start check

**Why:** a heuristic with no source is the builders' guess, not an expert's (RULE-008); a shared name would make the
record ambiguous (RULE-011). Both must be refused before any solve.

**Where it sits:** English knowledge · core (mechanism: heuristic catalogue).

**What we do:**

1. Give `Heuristic` its `sources` (one or more HeuristicSource: expert session by role and date, or the brief).
2. Write `HeuristicCatalogue.check()`: refuse `heuristic.no-source` naming the heuristic; refuse
   `heuristic.duplicate-name` naming the name.

**Test level:** unit.

**Check it:** AC-002-02, AC-002-03.

**You should see:** "Heuristic vowel spread names no source." and "Two heuristics are named short words." from two
small test catalogues.

**If it does not work:** compare names after trimming spaces and ignoring case, or two near-duplicates slip through.

**Commit:**

```text
feat(UC-002): refuse heuristics with no source or a shared name

Refs: UC-002, AC-002-02, AC-002-03
```

**Next:** S-02, the listing.

### S-02 The listing behind `english_knowledge.ListHeuristics`

**Why:** the knowledge engineer needs to see what the solver knows and where each piece came from (FR-024).

**Where it sits:** English knowledge · core, driving port `english_knowledge.ListHeuristics` (call), made in
`english_knowledge/ports/`.

**What we do:**

1. Declare the port; write `ListHeuristicsService.listHeuristics()` returning one line per heuristic: name, kind,
   sources joined by "; ".

**Test level:** unit.

**Check it:** AC-002-01 (two heuristics listed exactly), AC-002-07 (old and new sources both shown).

**You should see:** the two lines of AC-002-01 word for word.

**If it does not work:** keep the order stable: by name.

**Commit:**

```text
feat(UC-002): list heuristics with kind and sources

Refs: UC-002, AC-002-01, AC-002-07
```

**Next:** S-03, the command line.

### S-03 The `cli/heuristics` driving adapter (blocked)

**Why:** the knowledge engineer's way in. Blocked: the interface is OPEN-003 and has no ADR.

**Where it sits:** English knowledge · adapter `cli/heuristics`, calling `english_knowledge.ListHeuristics`.

**What we do:** print the lines; print a refusal and exit 4 when the start check fails ([API](../../architecture/api/cryptogram-solver.md)).

**Test level:** integration.

**Check it:** AC-002-01 through the command line.

**You should see:** the same two lines on standard output, exit 0.

**If it does not work:** check the start check runs before the listing, not after.

**Commit:**

```text
feat(UC-002): command line for the heuristic listing

Refs: UC-002, AC-002-01
```

**Next:** S-04, the wiring.

### S-04 The start check in the composition root, and every criterion end to end (blocked)

**Why:** the check must run at every start, before any solve, and the whole use case must hold end to end.

**Where it sits:** composition root.

**What we do:**

1. Run `HeuristicCatalogue.check()` at start; stop with its refusal.
2. Acceptance tests: AC-002-01 to AC-002-03 through the command line; AC-002-05 and AC-002-06 by a solve (UC-001)
   with a test heuristic added or removed; AC-002-04 by a check in the pipeline that a change adding one heuristic
   touches only the heuristics package.

**Test level:** acceptance.

**Check it:** AC-002-01 to AC-002-07.

**You should see:** the acceptance suite green, and the record of a solve naming "double letters" when it is present
and never when it is removed.

**If it does not work:** AC-002-04 failing means registration lives outside the package: move it inside.

**Commit:**

```text
feat(UC-002): start check wired, heuristics recorded end to end

Refs: UC-002, AC-002-01, AC-002-04, AC-002-05, AC-002-06
```

**Next:** the log, then `/vbench:verify`.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-002 and its criteria approved by a person (not yet) |
| D2 Structure | English knowledge hexagon; port `english_knowledge.ListHeuristics` on the hexagons page |
| D3 Design | UC-002's Design section and its design sequence and class diagrams |
| D4 Code | S-01 to S-03, each module naming "Realises UC-002" |
| D5 Unit and integration | S-01 to S-03 |
| D6 System | S-04 |
| D7 Static | formatter, linter and type checks, and the whole suite, before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-04 |

## Findings and references

None yet: no research was run (no web searches approved).

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Start /vbench:adr for the command line now? | yes, before S-03 | assumed: not started; S-03 and S-04 blocked |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-002 on this plan? | yes | assumed: not run; no one to approve the token cost |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-03 blocked`, 2026-12-25. Waits for an ADR choosing the interface (OPEN-003). Who can unblock it: the brief
  author, then `/vbench:adr`.
- `S-04 blocked`, 2026-12-25. Waits for S-03, and for UC-001's plan to be built. Who can unblock it: the build of
  UC-001 and S-03.
