# Use cases

Every use case, one row each. The [overview](diagrams/use-cases.puml) groups them by capability; the
[dependency graph](diagrams/dependency-graph.puml) from `order.py` shows what comes first. A use case agreed but not
written yet is a row with State `planned` and no link: `order.py` draws it as planned.

| Step | ID | Use case | Actor | Realises | State | Build order |
|---|---|---|---|---|---|---|
| | UC-001 | [Track train location](UC-001-track-train-location/README.md) | none (system step) | FR-007, FR-008, FR-009 | draft | wave 1 |
| | UC-002 | [Plan traffic](UC-002-plan-traffic/README.md) | Traffic planner | FR-001, FR-002 | draft | wave 1 |
| | UC-003 | [Route train](UC-003-route-train/README.md) | Dispatcher | FR-003 to FR-006 | draft | wave 2 |
| | UC-004 | [Monitor traffic](UC-004-monitor-traffic/README.md) | Dispatcher | FR-009 to FR-011 | draft | wave 3 |
| | UC-005 | [Avoid collision](UC-005-avoid-collision/README.md) | none (system step) | FR-012 to FR-015 | draft | wave 3 |
| | UC-006 | [Monitor train systems](UC-006-monitor-train-systems/README.md) | Dispatcher | FR-016 to FR-018 | draft | wave 1 |
| | UC-007 | [Predict failure](UC-007-predict-failure/README.md) | none (system step) | FR-019, FR-020 | draft | wave 3 |
| | UC-008 | [Log maintenance](UC-008-log-maintenance/README.md) | Maintenance engineer | FR-021, FR-022 | draft | wave 1 |
