# Open items

Questions, decisions, actions, risks, concerns and accepted limitations still to settle.

<!-- Kind: question | decision | action | risk | concern | limitation. A limitation's What also gives its impact,
     why it was accepted, the way out in steps, and when to revisit it. -->

| ID | Kind | What | Owner | Due | From |
|---|---|---|---|---|---|
| OPEN-001 | question | Which manager approves an employee's leave when they report to several project managers: a line manager kept by HR, or the manager of the project they work on? (REQ-003) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-002 | question | Who decides which employees need no manager approval, and is it set per person, per role or per leave type? (REQ-003) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-003 | question | Which leave data does HR key in by hand, and which comes from the legacy HR systems; if both change the same value, which wins? (REQ-006, REQ-011) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-004 | question | What limits apply to personal leave a manager awards: per award, per employee per year, per manager? (REQ-008) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-005 | question | Is sick leave asked for ahead like vacation, recorded after it happens, or both, and does it need approval? (REQ-001) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-006 | question | What happens when a manager does not answer a request: a reminder, escalation, or nothing? (REQ-005) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-007 | question | Who keeps the company and site leave rules up to date, and when does a change take effect for requests already made? (REQ-002) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-008 | question | May someone approve for an absent manager, and who? (REQ-003) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-009 | question | Which internal systems may ask for a leave summary, and may it show sick leave? (REQ-010) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-010 | question | How long are leave records and the activity log kept? Leave requests and their employees: at least seven years (NFR-014, from CR-001); still open: how long after that, and how long the activity log is kept (REQ-004, REQ-009) | none | | [note](../notes/2026-12-25-vacation-tracking-brief.md) |
| OPEN-011 | action | Measure today's baselines before the pilot: time from request to final answer, and HR clerk minutes per request (strategy north star) | none | | [strategy](../product/strategy.md) |
| OPEN-012 | question | How many employees, managers and sites will use it, and at what peak? The speed targets NFR-002 and NFR-005 rest on it (CTX-001) | none | | [context](../requirements/context.md) |
| OPEN-013 | decision | What the existing hardware and middleware provide, to choose each adapter still open: database, web framework and portal page, single sign-on protocol, HR feed transport, e-mail, alerts, job runner, service credentials (CTX-008) | none | | [hexagons](../architecture/hexagons.md) |
| OPEN-014 | question | What happens to a leaver's approved leave that falls after their last day: kept, cancelled, or left to HR | none | | [HR integration](../requirements/hr-integration.md) |
| OPEN-015 | question | May compliance auditors see sick leave as sick leave, or only as "absent" as NFR-013 says today? Assumed "absent" until answered (REQ-016, NFR-013) | none | | [note](../notes/2026-12-25-compliance-auditors.md) |
| OPEN-016 | question | Regulators may ask about leave up to seven years back, but the system starts empty: are leave records from before go-live brought in, and from where? (REQ-016, NFR-014) | none | | [note](../notes/2026-12-25-compliance-auditors.md) |
| OPEN-017 | question | Is an employee number ever reused or changed by the HR legacy systems? If so, matching a request to the person seven years later needs more than the number (REQ-016, FR-027) | none | | [note](../notes/2026-12-25-compliance-auditors.md) |
| OPEN-018 | question | An auditor is also an employee: may they still ask for, withdraw and cancel their own leave? Assumed yes, as an employee, never as an auditor (REQ-016) | none | | [note](../notes/2026-12-25-compliance-auditors.md) |
| OPEN-019 | question | Must auditors export what they find for regulators, and must the system record which requests each auditor looked at? Assumed no to both (REQ-016) | none | | [note](../notes/2026-12-25-compliance-auditors.md) |

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
