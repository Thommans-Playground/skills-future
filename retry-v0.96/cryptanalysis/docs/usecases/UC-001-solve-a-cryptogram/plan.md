# Plan: UC-001 Solve a cryptogram

**Status:** proposed. (proposed, approved, building, done: `build-plan` sets approved, `tdd` sets building and done)
**Branch:** `feat/uc-001-solve-a-cryptogram` (lower case), made once the plan is approved.
**Proves:** AC-001-01 to AC-001-30 (from [UC-001.feature](UC-001.feature))

Read this from top to bottom, one step at a time. The table shows where every step stands. Each step says why it comes
first, what to do, which test level proves it, and what you should see when it works. The findings and the log at the
bottom are kept as you go, with the same step IDs.

## What we are building, and why

Afterwards a person can hand the solver a simple substitution cryptogram, with any hints, and get back the English
plaintext, or a plain report that no further progress can be made. The solver gets there by assumption, consequence
and retraction, as a skilled human solver does ([UC-001](README.md); REQ-001 to REQ-004).

No test names any of the 30 criteria yet (`integrity.py --tests`): every one is in a step below. Criticality is C1, so
any test level proves a criterion; we still give each the level that fits it.

What we cut before writing steps: no store (nothing is kept, CTX-002); no service scaffold (a plain Python package with
pytest is enough for a program one person runs); the plaintext and the CryptogramView are methods on Cryptogram, not
classes of their own; the four extra English heuristics share one heuristic interface rather than four designs.

## Before you start

- You have read [the use case](README.md) and its criteria.
- The requirements it cites are **not approved yet**: REQ-001 to REQ-004 and their FR and NFR rows are Draft. The plan
  can be read now; the build waits for them, and for UC-001's approval.
- The use cases it needs are done, from its `needs:` line: none.
- Create the branch with the name above, from the latest `main`, as `/vbench:branch` says.
- The adapters it builds have their technology chosen: `knowledge/in_process` is a plain call (hexagons page).
  **Two are still open**, in the hexagons page's Choices still open: `cli/solve` (OPEN-003) and `words/file`
  (OPEN-013). Their steps, S-13 and S-14, are blocked until each has an ADR; `/vbench:adr` was not started.
- The project is one Python package, `cryptogram_solver`, with the packages `solving`, `english_knowledge` and a small
  `shared_kernel` module, and tests under `tests/unit`, `tests/contract`, `tests/integration`, `tests/acceptance`
  (assumed: Python and pytest, VBench's default backend test stack).

## The steps at a glance

The first eight steps are one thin slice through every layer but the two open adapters: it answers the biggest risk,
whether reasoning alone solves a real cryptogram (OPEN-011), before we add breadth.

| Step | What it does | Hexagon · port | Test level | Proves | Status |
|---|---|---|---|---|---|
| S-01 | Key, cipher words, Cryptogram opening, refusals, hints, plaintext | Solving · core | unit | AC-001-02, AC-001-03, AC-001-05, AC-001-07, AC-001-28 | planned |
| S-02 | The belief record: assumptions, conclusions, retraction | Solving · core | unit | AC-001-09, AC-001-11, AC-001-12 | planned |
| S-03 | The Reasoner: next assumption, stuck, contradiction, solved, limit | Solving · core | unit | AC-001-13, AC-001-26, AC-001-27, AC-001-29 | planned |
| S-04 | The `solving.Knowledge` port, its fake and its contract suite | Solving · `solving.Knowledge` | contract | AC-001-10 | planned |
| S-05 | The use case behind `solving.Solve`, on the fake knowledge | Solving · core, `solving.Solve` | unit | AC-001-04, AC-001-06, AC-001-10, AC-001-14, AC-001-15 | planned |
| S-06 | English knowledge core: Lexicon by pattern, short words, pattern words, impossible words, behind `english_knowledge.Consider`, on a fake `english_knowledge.WordSource` | English knowledge · core, `english_knowledge.Consider`, `english_knowledge.WordSource` | unit, contract | AC-001-16, AC-001-17, AC-001-21 | planned |
| S-07 | The real `knowledge/in_process` adapter, through the S-04 contract suite | Solving · `knowledge/in_process` | integration | AC-001-10 | planned |
| S-08 | Risk probe: the two example cryptograms solved end to end on the port, assumptions counted | composition | acceptance | AC-001-01, AC-001-23 | planned |
| S-09 | Heuristic: letter frequency, vowels and consonants | English knowledge · core | unit | AC-001-18 | planned |
| S-10 | Heuristic: letter pairs and doubles | English knowledge · core | unit | AC-001-19 | planned |
| S-11 | Heuristic: prefixes and suffixes | English knowledge · core | unit | AC-001-20 | planned |
| S-12 | Heuristic: grammar | English knowledge · core | unit | AC-001-22 | planned |
| S-13 | The real `words/file` adapter, through the S-06 contract suite | English knowledge · `words/file` | integration | AC-001-17, AC-001-21 | blocked |
| S-14 | The `cli/solve` driving adapter | Solving · `cli/solve` | integration | AC-001-08 | blocked |
| S-15 | The wiring, and every criterion end to end | composition | acceptance | AC-001-01 to AC-001-07, AC-001-09, AC-001-14, AC-001-23 to AC-001-26, AC-001-30 | blocked |

## The picture

The arrows say what must come first.

```mermaid
flowchart TD
  S01["S-01 Key and Cryptogram"] --> S02["S-02 Belief record"] --> S03["S-03 Reasoner"]
  S03 --> S04["S-04 Knowledge port + fake"] --> S05["S-05 Solve service"]
  S04 --> S06["S-06 English knowledge core"] --> S07["S-07 in-process adapter"]
  S05 --> S08["S-08 Risk probe"]
  S07 --> S08
  S08 --> S09["S-09 frequency"] --> S10["S-10 pairs"] --> S11["S-11 affixes"] --> S12["S-12 grammar"]
  S06 --> S13["S-13 word list (blocked)"]
  S05 --> S14["S-14 command line (blocked)"]
  S12 --> S15["S-15 wiring, all criteria"]
  S13 --> S15
  S14 --> S15
```

## Patterns we use

### Strategy, for the heuristics

**Pattern:** Strategy (VBench pattern library, `patterns/behavioural.md`)
**Problem:** many kinds of English knowledge must each look at the cryptogram and answer in the same shape, and new
ones must be added alone (NFR-004).
**Candidates:** one big function with a branch per kind: simple, but every new kind edits it; a rule engine: more than
we need.
**Chosen:** Strategy: every heuristic implements one `consider(view)` that returns suggestions, conclusions and
contradictions, because the Reasoner then never knows which heuristics exist.
**Look out for:** a heuristic that needs another heuristic's answer; if that appears, the Reasoner passes findings
round, not the heuristics to each other.

```mermaid
flowchart LR
  C["Consider service"] --> H["Heuristic: consider(view)"]
  H --> A["short words"]
  H --> B["pattern words"]
  H --> D["letter pairs ..."]
```

### Shared Kernel and Modular Monolith

**Pattern:** Shared Kernel, Modular Monolith (VBench pattern library, `patterns/domain.md`)
**Problem:** two contexts in one program both speak of letters, pairings and cipher words.
**Candidates:** translate at the edge (an anti-corruption layer): pointless, the words are the same; one package for
everything: knowledge would leak into the Reasoner.
**Chosen:** a small `shared_kernel` module with Substitution, CipherWord and CryptogramView, and two packages that
reach each other only through `solving.Knowledge`.
**Look out for:** the kernel growing; anything added to it is changed by both sides together.

The blackboard architecture (the Cryptogram as the blackboard, the heuristics as knowledge sources, the Reasoner as
control) and dependency-directed backtracking from truth maintenance are the ideas behind the whole design; they are
not in VBench's pattern library, so they are named here in plain words only.

## Practices we follow

### One convention, enforced by tools

**Practice:** the project's style and naming rules are checked by a formatter and linter before each commit.
**Bad practice it prevents:** style drift across fifteen steps written at different times.
**Where it applies:** every step, before its commit.
**Source:** from VBench's practices library: Software Sustainability Institute, "Writing readable source code",
https://www.software.ac.uk/guide/writing-readable-source-code, read 2026-12-08 (by VBench). Quote: "The golden rule is
to be consistent."
**Trade-off:** the tool's rules apply even where we would have chosen otherwise.

## The steps

### S-01 Key, cipher words, Cryptogram opening, refusals, hints, plaintext

**Why:** everything else rests on the one-to-one key and on a Cryptogram that refuses what cannot be solved. It calls
nothing, so it is the safest place to start.

**Where it sits:** Solving · core. It reaches no other hexagon.

**What we do:**

1. In `shared_kernel`, write `Substitution` (two letters) and `CipherWord` (letters, position, pattern such as ABCA).
2. In `solving`, write `Key.with(substitution)`, which returns a new key or a Contradiction of kind "two plain letters"
   or "two cipher letters" (RULE-001), and `Key.without(substitutions)`.
3. Write `Cryptogram.open(ciphertext, hints)`: upper-case the letters, refuse no letter with `cryptogram.no-letter`,
   split the cipher words, put each hint in the key, refuse a clash with `hints.clash` naming both hints (RULE-002).
4. Write `Cryptogram.plaintext()`: every letter through the key, every other character in place (RULE-009).

**Test level:** unit: these are core rules with no port.

**Check it:** AC-001-05 (no letter), AC-001-07 (clashing hints, both rows), AC-001-28 (a plaintext letter twice is a
contradiction), and AC-001-02 and AC-001-03 at the level of `plaintext()` with a full key.

**You should see:** `pytest tests/unit/solving -q` green, with the outline rows of AC-001-05 and AC-001-07 as separate
test cases.

**If it does not work:** look first at case: a lower-case ciphertext must give the same cipher words as upper case.

**Commit:**

```text
feat(UC-001): one-to-one key and the cryptogram's opening checks

The key refuses a clash and hints go in before anything else, so no later step can break RULE-001 or RULE-002.

Refs: UC-001, AC-001-02, AC-001-03, AC-001-05, AC-001-07, AC-001-28
```

**Next:** S-02, the belief record.

### S-02 The belief record: assumptions, conclusions, retraction

**Why:** recovering from a wrong guess without starting over is the heart of REQ-003. It must be right before any
reasoning uses it.

**Where it sits:** Solving · core.

**What we do:**

1. Write `Assumption` (order, substitution, suggestedBy, restsOn, state) and `Conclusion` (substitution, drawnBy,
   restsOn, state).
2. Write `Cryptogram.assume(...)` and `Cryptogram.conclude(...)`, each putting its substitution in the key through
   `Key.with` (mechanism: belief record).
3. Write `Cryptogram.retract(assumption, because)`: walk `restsOn` backwards, retract every dependant, take their
   letters out of the key, never a hint (RULE-002, RULE-003; mechanism: retraction).
4. Write `latestAssumption()` and `latestAssumptionOf(contradiction)` (OPEN-014: the latest assumption it rests on).

**Test level:** unit.

**Check it:** AC-001-11 (consequences reach every occurrence, conclusions carry their basis), AC-001-12 (exactly what
rests on it is retracted), AC-001-09 at unit level (a hint is never in a retraction).

**You should see:** the AC-001-12 test with A1, A2, A3 and C1 passes: A2, A3 and C1 retracted, A1 and the hints kept.

**If it does not work:** look for a dependant reached through a conclusion: retraction must follow conclusions too.

**Commit:**

```text
feat(UC-001): belief record with dependency-directed retraction

A wrong assumption takes out exactly what rests on it, so the solver never starts over.

Refs: UC-001, AC-001-09, AC-001-11, AC-001-12
```

**Next:** S-03, the Reasoner.

### S-03 The Reasoner: next assumption, stuck, contradiction, solved, limit

**Why:** one place decides what to believe next and when to stop; it is pure logic on the Cryptogram, so it is tested
before any heuristic exists, with suggestions written by hand.

**Where it sits:** Solving · core.

**What we do:**

1. Write `Reasoner.decide(cryptogram, suggestions, conclusions, contradictions, allWordsKnown)` returning the next
   step: assume, conclude, retract, or end as Solved or Unsolvable (mechanisms: choosing the next assumption, ending a
   solve).
2. Order suggestions by strength; skip any pairing retracted on the same basis (RULE-006).
3. A contradiction resting on an assumption: retract the latest one (5a); resting on hints alone: Unsolvable (5b).
4. Nothing left: retract the latest assumption (3b), or Unsolvable when none is in force (3c).
5. The assumption limit, held in one place on the service and passed in: Unsolvable when reached (3d; its value is
   OPEN-001, a test sets 3).
6. Solved only when every letter is keyed and `allWordsKnown` (RULE-005).

**Test level:** unit.

**Check it:** AC-001-13 (stuck), AC-001-27 (no repeat on the same basis), AC-001-29 (not solved while a word is
unknown), AC-001-26 at unit level (the limit).

**You should see:** each branch of `decide` covered by one named test.

**If it does not work:** a loop that never ends is RULE-006 broken: print the basis of each skipped pairing.

**Commit:**

```text
feat(UC-001): the Reasoner decides the next step and when to stop

Every solve now ends, and every assumption has a reason.

Refs: UC-001, AC-001-13, AC-001-26, AC-001-27, AC-001-29
```

**Next:** S-04, the knowledge port.

### S-04 The `solving.Knowledge` port, its fake and its contract suite

**Why:** the service in S-05 calls this port, so it must exist first; the fake lets us drive the solve with chosen
suggestions.

**Where it sits:** Solving · port `solving.Knowledge` (call), made in `solving/ports/`.

**What we do:**

1. Declare `consider(view)`, `check(hypothesis, view)` and `allWordsKnown(view)`.
2. Write `FakeKnowledge`, which answers from a script of suggestions per view and a small word set.
3. Write the contract suite: every suggestion names a heuristic; `allWordsKnown` is false while a letter is unkeyed;
   `check` fails a hypothesis that makes another word impossible.

**Test level:** contract: one suite, run here against the fake and in S-07 against the real adapter.

**Check it:** AC-001-10 in part: every suggestion names a heuristic, so every assumption can.

**You should see:** `pytest tests/contract -q` green against `FakeKnowledge`.

**If it does not work:** the CryptogramView may expose too much; it should hold only ciphertext, cipher words, key in
force and beliefs in force.

**Commit:**

```text
feat(UC-001): knowledge port with a fake and its contract suite

Refs: UC-001, AC-001-10
```

**Next:** S-05, the use case itself.

### S-05 The use case behind `solving.Solve`, on the fake knowledge

**Why:** now the parts make a solve: open, then loop asking knowledge and the Reasoner until the end.

**Where it sits:** Solving · core, driving port `solving.Solve`. It reaches English knowledge only through
`solving.Knowledge`.

**What we do:**

1. Write `SolveCryptogramService.solve(ciphertext, hints)` implementing `solving.Solve` (mechanisms: one solve at a
   time, refusals).
2. The loop: `view()`, `consider`, `allWordsKnown`, `decide`, apply; for a word hypothesis, `check` first and make one
   assumption per new letter, each coming from it (3a; OPEN-012).
3. Return Solved with the plaintext and the record, Unsolvable with the record, or Refused with its code.

**Test level:** unit, on `FakeKnowledge`.

**Check it:** AC-001-06 (hints before the first assumption), AC-001-10 (each assumption names its heuristic),
AC-001-15 (a failed hypothesis makes no assumption), AC-001-14 (no possible reading ends Unsolvable), AC-001-04 (the
same input twice gives the same record).

**You should see:** a scripted solve of "ZIT ZIZ" drops the THE hypothesis and makes no assumption from it.

**If it does not work:** non-determinism usually comes from iterating a set: sort suggestions by strength, then by
letter.

**Commit:**

```text
feat(UC-001): solve a cryptogram on the knowledge port

Refs: UC-001, AC-001-04, AC-001-06, AC-001-10, AC-001-14, AC-001-15
```

**Next:** S-06, English knowledge.

### S-06 English knowledge core behind `english_knowledge.Consider`, on a fake `english_knowledge.WordSource`

**Why:** the slice needs real knowledge to answer the risk; we start with the three kinds a solver uses first.

**Where it sits:** English knowledge · core, driving port `english_knowledge.Consider` (call), driven port
`english_knowledge.WordSource` (call), made in `english_knowledge/ports/`.

**What we do:**

1. Declare `english_knowledge.WordSource`; write a fake with about two hundred common words and a contract suite (one
   word a line, upper case, a frequency each).
2. Write `Lexicon.matching(pattern)` for lengths and letter patterns such as S?ALL and ABCA.
3. Write three heuristics behind one interface (Strategy): short words (FR-017), pattern words (FR-018), impossible
   word (FR-022, RULE-007), each with its source "brief, What the system must do" (RULE-008).
4. Write the Consider service: ask every heuristic, gather the answers; `allWordsKnown` against the Lexicon.

**Test level:** unit for the heuristics and Lexicon; contract for `english_knowledge.WordSource` against its fake.

**Check it:** AC-001-16 (one-letter word: A or I), AC-001-17 (S?ALL gives SMALL and SHALL only among fitting words),
AC-001-21 (SQALL is an impossible word).

**You should see:** the pattern lookup returns SMALL and SHALL for S?ALL from the fake list, and nothing else.

**If it does not work:** check that the pattern counts repeated cipher letters: in LDQSS the two S must be one letter.

**Commit:**

```text
feat(UC-001): first English heuristics and the Lexicon

Refs: UC-001, AC-001-16, AC-001-17, AC-001-21
```

**Next:** S-07, the in-process adapter.

### S-07 The real `knowledge/in_process` adapter

**Why:** joins the two hexagons through the declared port, and proves the real knowledge keeps the same contract as
the fake.

**Where it sits:** Solving · adapter `knowledge/in_process`, implementing `solving.Knowledge`.

**What we do:**

1. Write the adapter as a plain call to `english_knowledge.Consider`.
2. Run the S-04 contract suite against it.

**Test level:** integration: the real adapter with the real English knowledge core and the fake word list.

**Check it:** AC-001-10 holds with real heuristics.

**You should see:** the same contract suite green on both adapters.

**If it does not work:** a contract failure here is a heuristic answering out of shape: fix the heuristic, not the
suite.

**Commit:**

```text
feat(UC-001): in-process knowledge adapter

Refs: UC-001, AC-001-10
```

**Next:** S-08, the risk probe.

### S-08 Risk probe: the example cryptograms end to end on the port

**Why:** this is the question the whole product rests on (OPEN-011): do these heuristics, with backtracking, solve a
real cryptogram without exhaustive search? We find out now, before breadth.

**Where it sits:** composition: a test composition root wiring the service, the in-process adapter, English knowledge
and the fake word list. No command line yet.

**What we do:**

1. Wire the parts in a test composition root.
2. Solve the two ciphertexts of AC-001-01 through `solving.Solve`; record the number of assumptions each takes (the
   cheap probe for NFR-001, whose limit is still OPEN-001).
3. Write the numbers in the log, as a finding for the brief author.

**Test level:** acceptance, on the port.

**Check it:** AC-001-01; AC-001-23 in its probe form: the count is recorded, to be held to the limit once agreed.

**You should see:** both plaintexts, and two assumption counts in the log.

**If it does not work:** this is the plan's main finding, not a failure to hide: log an ISS entry with where the
heuristics ran out, and offer the brief author to bring S-09 to S-12 forward or to ask for a hint when stuck
(OPEN-002).

**Commit:**

```text
test(UC-001): risk probe solves the example cryptograms end to end

Refs: UC-001, AC-001-01, AC-001-23
```

**Next:** S-09, letter frequency.

### S-09 Heuristic: letter frequency, vowels and consonants

**Why:** ranks guesses when no word gives a clue (FR-019).

**Where it sits:** English knowledge · core, one new heuristic in the catalogue; LetterStatistics as fixed figures.

**What we do:** write the heuristic and its LetterStatistics; source "brief, What the system must do".

**Test level:** unit.

**Check it:** AC-001-18: T=E ranks above T=Z for the most frequent cipher letter.

**You should see:** the new heuristic in the catalogue and nothing else changed (NFR-004 in practice).

**If it does not work:** the strength scale may differ from the others: keep one scale for every heuristic.

**Commit:**

```text
feat(UC-001): letter frequency heuristic

Refs: UC-001, AC-001-18
```

**Next:** S-10, letter pairs.

### S-10 Heuristic: letter pairs and doubles

**Why:** catches QQ and ZG, favours LL and QU (FR-020).

**Where it sits:** English knowledge · core.

**What we do:** write the heuristic over pair frequencies in LetterStatistics.

**Test level:** unit.

**Check it:** AC-001-19: S=L (LL) ranks above S=Q (QQ).

**You should see:** the ranking flip when the doubled letter is in question.

**If it does not work:** check pairs across word breaks are not counted.

**Commit:**

```text
feat(UC-001): letter pair heuristic

Refs: UC-001, AC-001-19
```

**Next:** S-11, affixes.

### S-11 Heuristic: prefixes and suffixes

**Why:** endings such as ING and ED reveal three letters at once (FR-021).

**Where it sits:** English knowledge · core.

**What we do:** write the heuristic: cipher words sharing an ending suggest a common suffix; likewise beginnings.

**Test level:** unit.

**Check it:** AC-001-20: O, F, U suggested as I, N, G.

**You should see:** one suggestion carrying three pairings, named by the affix heuristic.

**If it does not work:** a suggestion of three pairings becomes three assumptions coming from it (as 3a does).

**Commit:**

```text
feat(UC-001): affix heuristic

Refs: UC-001, AC-001-20
```

**Next:** S-12, grammar.

### S-12 Heuristic: grammar

**Why:** prefers sentences that can be English (FR-023); the costliest kind, so last.

**Where it sits:** English knowledge · core.

**What we do:** write a small heuristic over common two-word sequences (IT IS against IF IS); no parser.

**Test level:** unit.

**Check it:** AC-001-22: Z=T ranks above Z=F.

**You should see:** the ranking by word pairs, nothing more.

**If it does not work:** keep it to word pairs; a full grammar is a later decision.

**Commit:**

```text
feat(UC-001): grammar heuristic over word pairs

Refs: UC-001, AC-001-22
```

**Next:** S-13, the word list adapter.

### S-13 The real `words/file` adapter (blocked)

**Why:** the real Lexicon decides what "solved" means in practice (RULE-005).

**Where it sits:** English knowledge · adapter `words/file`, implementing `english_knowledge.WordSource`.

**What we do:** once the word list is chosen, read it once at start; run the S-06 contract suite against it.

**Test level:** integration.

**Check it:** AC-001-17 and AC-001-21 against the real list.

**You should see:** the same contract suite green.

**If it does not work:** proper nouns: see OPEN-013.

**Commit:**

```text
feat(UC-001): word list adapter

Refs: UC-001, AC-001-17, AC-001-21
```

**Next:** S-14, the command line.

### S-14 The `cli/solve` driving adapter (blocked)

**Why:** the person's way in. Blocked: the interface is OPEN-003 and has no ADR.

**Where it sits:** Solving · adapter `cli/solve`, calling `solving.Solve`.

**What we do:** parse the ciphertext and `C=O` hints, refuse a malformed hint with `request.invalid`, print the
answer or the report, the record with `--show-record`, and the exit codes on the [API page](../../architecture/api/cryptogram-solver.md).

**Test level:** integration: the real command line on the real core with a fake knowledge.

**Check it:** AC-001-08.

**You should see:** "A hint is written as C=O." for each malformed row.

**If it does not work:** quoting in the shell: test through the argument list, not a shell string.

**Commit:**

```text
feat(UC-001): command line for solving

Refs: UC-001, AC-001-08
```

**Next:** S-15, the wiring.

### S-15 The wiring, and every criterion end to end (blocked)

**Why:** the composition root wires the real adapters; every criterion runs end to end.

**Where it sits:** composition root.

**What we do:**

1. Wire `cli/solve`, the service, `knowledge/in_process`, English knowledge and `words/file`.
2. Run the acceptance suite: the AC-001 outlines through the command line.
3. Run the test set (OPEN-010) for AC-001-23 and AC-001-25, the random strings for AC-001-24, and a sandboxed run
   for AC-001-30.

**Test level:** acceptance.

**Check it:** AC-001-01 to AC-001-07, AC-001-09, AC-001-14, AC-001-23 to AC-001-26, AC-001-30.

**You should see:** the acceptance suite green; AC-001-23 and AC-001-25 waiting only for their agreed numbers.

**If it does not work:** compare with the S-08 probe: the difference is the real word list or the command line.

**Commit:**

```text
feat(UC-001): wire the solver end to end

Refs: UC-001, AC-001-01, AC-001-23, AC-001-24, AC-001-25, AC-001-30
```

**Next:** the log, then `/vbench:verify`.

## Done when

| Rung | Closed by |
|---|---|
| D1 Requirement | UC-001 and its criteria approved by a person (not yet) |
| D2 Structure | Solving and English knowledge hexagons; ports `solving.Solve`, `solving.Knowledge`, `english_knowledge.Consider`, `english_knowledge.WordSource` on the hexagons page |
| D3 Design | UC-001's Design section and its design sequence and class diagrams |
| D4 Code | S-01 to S-14, each module naming "Realises UC-001" |
| D5 Unit and integration | S-01 to S-07, S-09 to S-14 |
| D6 System | S-08 (on the port), S-15 (through the command line) |
| D7 Static | formatter, linter and type checks, and the whole suite, before each commit |
| D8 Trace | `check.py` and `coverage.py` after S-15 |

## Findings and references

None yet: no research was run (no web searches approved).

## Asked

As `plugin/reference/asked.md` says: each question put to the user, the Gate 2 offer and the approval.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Which risk goes first? | whether reasoning alone solves a real cryptogram: a thin slice to S-08 | assumed: the reasoning core, thin slice first |
| 2026-12-25 | Python and pytest, as one package with no service scaffold? | yes | assumed: yes |
| 2026-12-25 | Start /vbench:adr for the command line and the word list now? | yes, before S-13 and S-14 | assumed: not started; S-13 to S-15 blocked |
| 2026-12-25 | Gate 2: run /vbench:review-usecase UC-001 on this plan? | yes | assumed: not run; no one to approve the token cost |

## Log

Newest at the bottom. Never edit an entry you have written. Correct it with a new one.

- `S-13 blocked`, 2026-12-25. Waits for an ADR choosing the word list (OPEN-013). Who can unblock it: whoever
  answers OPEN-013, then `/vbench:adr`.
- `S-14 blocked`, 2026-12-25. Waits for an ADR choosing the interface (OPEN-003). Who can unblock it: the brief
  author, then `/vbench:adr`.
- `S-15 blocked`, 2026-12-25. Waits for S-13 and S-14, and for the test set (OPEN-010) and the agreed limits
  (OPEN-001) for AC-001-23 and AC-001-25. Who can unblock it: the brief author.
