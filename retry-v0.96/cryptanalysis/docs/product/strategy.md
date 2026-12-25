---
uid: 01a2adc0-461d-79ab-901f-23a5285ffcab
type: product
updated: 2026-12-25
status: draft
---

# Strategy

Draft built on the brief (REQ-001 to REQ-005) and an unconfirmed [discovery](discover.md). No market page: market
research was skipped because no web searches were approved, so the current way and the first segment below are
judgements from the brief and general knowledge.

## Vision

Anyone with a simple substitution cryptogram can get its plaintext from a program that reasons about English the way
a skilled human solver does.

## Positioning

For people with a simple substitution cryptogram who need its plaintext, the cryptogram solver is a reasoning program
that guesses letter substitutions, follows their consequences and backs out of wrong ones using many kinds of
knowledge about English. Unlike solving by hand, or trying keys at random, it keeps a record of every assumption and
retracts only what a wrong one touched.

## Who first

| Segment | Why first | What they gain | What it costs them |
|---|---|---|---|
| A person with one English simple substitution cryptogram, perhaps with a few known letters | the only user the brief names (REQ-001, REQ-002) | the plaintext without restarts (REQ-003) | typing in the cryptogram and any hints |

**Unit economics:** lifetime value unknown, cost of winning one unknown. The brief gives no commercial aim; ask the
brief author whether there is one.

## Strengths, weaknesses, opportunities, threats

| | Item | What we do about it |
|---|---|---|
| Strength | a record of assumptions lets wrong guesses be undone without starting over (REQ-003) | build it into the first slice |
| Strength | many kinds of English knowledge, not letter statistics alone (REQ-004) | start with the cheapest kinds: short words, word patterns, the one-to-one rule |
| Weakness | no target for speed or how many cryptograms it must solve (OPEN-001) | treat targets as unknown; measure a baseline on the first slice |
| Weakness | no test yet for "solved" (OPEN-008) | settle it before the first slice is built |
| Opportunity | experts' heuristics can be added over time (REQ-005) | keep each kind of knowledge separate so one can be added alone |
| Threat | statistical solvers may already solve these well (general knowledge, not searched) | position on reasoning that a person can follow, not on speed |

## North Star

**Cryptograms returned with the correct plaintext, out of those given**: it is the value the person receives, the
message read (REQ-001).

| Input measure | Kind | Leading or lagging | Read from | Baseline | Target | Worked out as | Why this level |
|---|---|---|---|---|---|---|---|
| Assumptions retracted per solved cryptogram | efficiency | leading | the solver's assumption record | unknown | unknown | measure on a test set of cryptograms first | fewer retractions means more promising guesses (REQ-003, REQ-004) |
| Kinds of English knowledge in use | breadth | leading | the list of knowledge kinds built | 0 | the kinds in REQ-004 | count of REQ-004's kinds | each kind is a way to make or reject a guess |
| Share of cryptograms solved with no hint | depth | lagging | a test set run | unknown | unknown | measure on a test set first | hints make solving easier; this shows reasoning alone |

**Balancing measure:** cryptograms reported as solved whose plaintext is wrong. It would rise if the North Star were
gamed by stopping early.

## Objectives

| Objective | Key result | Baseline | Target | By |
|---|---|---|---|---|
| Show that reasoning, not exhaustive search, solves simple substitution cryptograms | share of a test set of published cryptograms returned with the correct plaintext | unknown | unknown (OPEN-001) | unknown |

## Open questions

- OPEN-001: speed, accuracy and capacity targets; every target above stays unknown until it is answered.
- OPEN-009: commercial aim; assumed none, a demonstration system (not asked).
