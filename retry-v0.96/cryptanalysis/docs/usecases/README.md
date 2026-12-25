# Use cases

Every use case, one row each. The [overview](diagrams/use-cases.puml) groups them by capability; the
[dependency graph](diagrams/dependency-graph.puml) from `order.py` shows what comes first. A use case agreed but not
written yet is a row with State `planned` and no link: `order.py` draws it as planned.

| Step | ID | Use case | Actor | Realises | State | Build order |
|---|---|---|---|---|---|---|
| | UC-001 | [Solve a cryptogram](UC-001-solve-a-cryptogram/README.md) | Person with a cryptogram | REQ-001 to REQ-004; FR-001 to FR-023, NFR-001 to NFR-003, NFR-005 | draft | |
| | UC-002 | [Record an expert's heuristic](UC-002-record-an-expert-s-heuristic/README.md) | Knowledge engineer | REQ-005; FR-024, FR-015, NFR-004 | draft | |
