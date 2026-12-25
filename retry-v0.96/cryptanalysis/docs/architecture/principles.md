---
uid: 01a2adc8-7ab7-7cd7-a403-802be75255e7
type: architecture
updated: 2026-12-25
status: draft
---

# Design principles

## The constraint the design turns on

Exhaustive search over 26! keys is ruled out (CTX-005): every belief must have a reason, and a wrong one must be undone
without starting over.

## Constraints that shape the design

| Constraint | In short | Kind | Answered by |
|---|---|---|---|
| CTX-003 | simple substitution only: one to one | correctness | P2, RULE-001 |
| CTX-005 | no exhaustive search | performance | P1, RULE-004, RULE-006 |
| CTX-006 | never actively dangerous | security | P4, NFR-005 |
| CTX-002 | nothing kept between solves; the person runs it | strategic | P5 |

## Principles

| # | Principle | Means in practice | Answers | Held by |
|---|---|---|---|---|
| P1 | Every belief has a reason. | each assumption names its heuristic and what it rests on; no assumption by enumeration | CTX-005 | RULE-004, RULE-010, the belief record mechanism in [hexagons](hexagons.md) |
| P2 | The key follows the beliefs. | the key is worked out from the hints, assumptions and conclusions in force; it is never edited | CTX-003 | RULE-001, RULE-003 |
| P3 | Knowledge suggests; the Reasoner decides. | heuristics read a read-only view and return suggestions; only the Reasoner changes the cryptogram | NFR-004 | RULE-010, the heuristic catalogue mechanism |
| P4 | It only reads its input and writes its result. | no file, network or other outside effect beyond reading its word list | CTX-006 | NFR-005; nothing enforces it yet: a layer rule is to come with the code |
| P5 | One solve, one process, nothing kept. | no store, no shared state between solves | CTX-002 | the hexagon layout |

## Open questions

- OPEN-003: user interface and platform
- OPEN-006: meaning of "never actively dangerous"
