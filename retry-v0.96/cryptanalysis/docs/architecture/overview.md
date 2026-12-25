---
uid: 01a2adc8-7ab7-7ecf-b734-3be94589a59b
type: architecture
updated: 2026-12-25
status: draft
system: cryptogram solver
release: none yet
---

# Cryptogram solver: solution architecture

## Context and scope

The solver turns a simple substitution cryptogram back into English plaintext by reasoning as a skilled solver does.
Context: [system context](../requirements/context.md). Principles: [design principles](principles.md).

### Built and not built

| Part | Designed | Built | State | Why not further |
|---|---|---|---|---|
| Solving module | draft | no | designed only | Plan stage: no use case approved yet |
| English knowledge module | draft | no | designed only | Plan stage |
| Command line | draft | no | designed only | the interface is open (OPEN-003) |

## Decisions at a glance

No decision recorded yet. Two choices are open in [hexagons](hexagons.md#choices-still-open): the interface
(OPEN-003) and the word list (OPEN-013).

## Logical view

### Tiers and zones

One zone: the person's own computer. The program has no edge, network or data tier.

### Two flows that show how parts talk

| Flow | Kind | Path |
|---|---|---|
| solve a cryptogram | request and reply, in process | command line → `solving.Solve` → Reasoner ⇄ `solving.Knowledge` → `english_knowledge.Consider` → heuristics → back → plaintext or report |
| load the words | once at start | Lexicon → `english_knowledge.WordSource` → word-list file |

### Domain

Contexts, concepts and the context map: [ontology](../ontology/README.md). Hexagons, ports and shared mechanisms:
[hexagons](hexagons.md). Components: [diagram](diagrams/components.puml).

## Process view

One solve in one process and one thread. The Reasoner asks the heuristics one after another; nothing else runs at the
same time and nothing changes a cryptogram while a heuristic reads it. A solve ends when solved, when nothing is left
to retract, or at the assumption limit (NFR-001, NFR-002). Connections: [interfaces](interfaces.md).

## Development view

One Python program with two packages, `solving` and `english_knowledge`, and a small shared-kernel module; the command
line and the word-list reader are adapters; one composition root wires them.

## Physical view

The person's own computer (CTX-001). No server.

### Persistence

None: nothing is kept between solves (CTX-002). The word list is read-only data shipped with the program. Operations
and errors: [API](api/cryptogram-solver.md).

## Scenarios (+1)

[UC-001](../usecases/UC-001-solve-a-cryptogram/README.md) exercises every hard part: assumptions, retraction and the stop rule. [UC-002](../usecases/UC-002-record-an-expert-s-heuristic/README.md) shows a heuristic added alone.

## Quality attributes

| Attribute | NFR | Tactics used | Measured | Evidence | Met? |
|---|---|---|---|---|---|
| Efficiency: reasoning, not search | NFR-001 | heuristics rank suggestions; dependency-directed retraction | assumptions per solve on the test set | none yet (OPEN-010) | not yet |
| Reliability: every solve ends | NFR-002 | RULE-006 and the assumption limit | runs on the test set and random strings | none yet | not yet |
| Accuracy | NFR-003 | many kinds of English knowledge | share of test set solved correctly | none yet | not yet |
| Modifiability | NFR-004 | heuristic catalogue; heuristics see a read-only view | review of adding one heuristic | none yet | not yet |
| Safety | NFR-005 | no outside effect beyond reading the word list | sandbox run | none yet | not yet |

## Known limitations

None accepted yet.

## Open questions

- OPEN-001: speed, accuracy and capacity targets, and the assumption limit
- OPEN-003: user interface and platform
- OPEN-013: which word list
