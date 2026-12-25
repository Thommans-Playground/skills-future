# Use cases

Every use case, one row each. The [overview](diagrams/use-cases.puml) groups them by capability; the
[dependency graph](diagrams/dependency-graph.puml) from `order.py` shows what comes first. A use case agreed but not
written yet is a row with State `planned` and no link: `order.py` draws it as planned.

| Step | ID | Use case | Actor | Realises | State | Build order |
|---|---|---|---|---|---|---|
| | UC-001 | [Broadcast the navigation signal](UC-001-broadcast-navigation-signal/README.md) | User | FR-001, FR-006 | draft | 2 |
| | UC-002 | [Update the navigation data on the satellites](UC-002-update-navigation-data/README.md) | none (upload cycle timer) | FR-002, FR-003, FR-004, FR-005, FR-006, FR-030 | draft | 1 |
| | UC-003 | [Warn users of an untrustworthy signal](UC-003-warn-users-of-a-bad-signal/README.md) | none (monitoring station observation) | FR-007, FR-008, FR-028, FR-029 | draft | 3 |
| | UC-004 | [Launch a satellite into its orbital slot](UC-004-launch-a-satellite-into-its-slot/README.md) | Supervisor | FR-011, FR-012, FR-013, FR-014, FR-017, FR-026, FR-027 | draft | 4 |
| | UC-005 | [Check out and commission a satellite](UC-005-commission-a-satellite/README.md) | Supervisor | FR-015, FR-016 | draft | 5 |
| | UC-006 | [Handle a satellite anomaly](UC-006-handle-a-satellite-anomaly/README.md) | Operator | FR-018, FR-019, FR-020, FR-028, FR-029, FR-031, FR-032 | draft | 6 |
| | UC-007 | [Replace a failed satellite](UC-007-replace-a-failed-satellite/README.md) | Supervisor | FR-021, FR-022, FR-026 | draft | 8 |
| | UC-008 | [Keep a satellite in its orbital slot](UC-008-keep-a-satellite-in-its-slot/README.md) | Operator | FR-023, FR-024, FR-030, FR-032, FR-009, FR-010 | draft | 7 |
| | UC-009 | [Retire a satellite](UC-009-retire-a-satellite/README.md) | Supervisor | FR-025, FR-026, FR-009 | draft | 9 |
| | UC-010 | [Keep a ground site powered](UC-010-keep-a-ground-site-powered/README.md) | none (power monitor) | FR-033, FR-034, FR-035 | draft | 10 |
| | UC-011 | [Keep communication links up](UC-011-keep-communication-links-up/README.md) | none (link monitor) | FR-036, FR-037 | draft | 11 |
| | UC-012 | [Repair ground equipment](UC-012-repair-ground-equipment/README.md) | Maintainer | FR-040, FR-041, FR-042 | draft | 13 |
| | UC-013 | [Install a software release](UC-013-install-a-software-release/README.md) | Maintainer | FR-043, FR-044, FR-045 | draft | 14 |
| | UC-014 | [Take over control at the standby control centre](UC-014-take-over-at-the-standby-centre/README.md) | Supervisor | FR-038, FR-039 | draft | 12 |
