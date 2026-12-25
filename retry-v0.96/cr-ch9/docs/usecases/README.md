# Use cases

Every use case, one row each. The [overview](diagrams/use-cases.puml) groups them by capability; the
[dependency graph](diagrams/dependency-graph.puml) from `order.py` shows what comes first. A use case agreed but not
written yet is a row with State `planned` and no link: `order.py` draws it as planned.

| Step | ID | Use case | Actor | Realises | State | Build order |
|---|---|---|---|---|---|---|
| | UC-015 | [Record a crew duty](UC-015-record-a-crew-duty/README.md) | Train crew member | FR-045, FR-046, FR-048, NFR-019, NFR-021 | draft | |
| | UC-016 | [Pay staff for a pay period](UC-016-pay-staff-for-a-pay-period/README.md) | Payroll clerk | FR-047, FR-049 to FR-052, NFR-019 to NFR-022 | draft | |
