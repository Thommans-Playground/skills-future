# Use cases

Every use case, one row each. The [overview](diagrams/use-cases.puml) groups them by capability; the
[dependency graph](diagrams/dependency-graph.puml) from `order.py` shows what comes first. A use case agreed but not
written yet is a row with State `planned` and no link: `order.py` draws it as planned.

| Step | ID | Use case | Actor | Realises | State | Build order |
|---|---|---|---|---|---|---|
| 2 | UC-001 | [Request leave](UC-001-request-leave/README.md) | Employee | FR-001, FR-002, FR-003, FR-004, FR-005, FR-008, FR-013, FR-014, FR-021, NFR-001, NFR-002, NFR-003 | approved | wave 2 |
| 3 | UC-002 | [Decide a leave request](UC-002-decide-leave-request/README.md) | Manager | FR-006, FR-007, FR-014, FR-021, NFR-003, NFR-007 | approved | wave 3 |
| 3 | UC-003 | [Withdraw or cancel a leave request](UC-003-withdraw-or-cancel-leave-request/README.md) | Employee | FR-011, FR-012, FR-014, FR-021 | approved | wave 3 |
| 3 | UC-004 | [See my leave](UC-004-see-my-leave/README.md) | Employee | FR-009, FR-010, NFR-007 | approved | wave 3 |
| 3 | UC-005 | [Override a rule refusal](UC-005-override-rule-refusal/README.md) | HR clerk or system administrator | FR-018, FR-004, FR-005, FR-013, FR-014, FR-021, NFR-007 | approved | wave 3 |
| 2 | UC-006 | [Award personal time](UC-006-award-personal-time/README.md) | Manager | FR-019, FR-021, NFR-007 | approved | wave 2 |
| 1 | UC-007 | [Maintain the leave rules](UC-007-maintain-leave-rules/README.md) | HR clerk | FR-020, FR-021, NFR-007 | approved | wave 1 |
| 2 | UC-008 | [Adjust an employee's leave data](UC-008-adjust-employee-leave-data/README.md) | HR clerk | FR-016, FR-017, FR-021, NFR-007 | approved | wave 2 |
| 1 | UC-009 | [Take in employee changes from HR](UC-009-take-in-employee-changes/README.md) | none | FR-023, FR-024, FR-004, FR-021, NFR-004, NFR-010 | approved | wave 1 |
| 3 | UC-010 | [Give a leave summary](UC-010-give-leave-summary/README.md) | InternalSystem | FR-025, NFR-005, NFR-013 | approved | wave 3 |
| 4 | UC-011 | [Remind approvers](UC-011-remind-approvers/README.md) | none | FR-015 | approved | wave 4 |
| 3 | UC-012 | [Search the activity log](UC-012-search-activity-log/README.md) | HR clerk or system administrator | FR-022, NFR-008, NFR-007, NFR-013 | approved | wave 3 |
| 3 | UC-013 | [Review leave for compliance](UC-013-review-leave-for-compliance/README.md) | Compliance auditor | FR-026, FR-027, NFR-014, NFR-007, NFR-013, NFR-006 | draft | wave 3 |
