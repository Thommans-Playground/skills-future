---
uid: 01a2abd3-8ff1-7dae-a5a0-9a1212e997fe
type: architecture
updated: 2026-12-25
status: approved
---

# Design principles

The few rules this design keeps.

## The constraint the design turns on

An employee must get a right answer at once from the rules (REQ-002), on the company's existing hardware and
middleware (CTX-008), inside the portal (CTX-006).

## Constraints that shape the design

| Constraint | In short | Kind | Answered by |
|---|---|---|---|
| CTX-006 | part of the intranet portal | external | one service behind the portal; pages sit in the portal |
| CTX-007 | sign-in through the portal | security | P3 |
| CTX-008 | existing hardware and middleware | strategic | every adapter's technology waits for OPEN-013 |
| CTX-002 | policy differs by site | functional | P1 |
| CTX-004 | sick leave is health data | regulatory | P4 |

## Principles

| # | Principle | Means in practice | Answers | Held by |
|---|---|---|---|---|
| P1 | Rules are data, kinds are code. | HR changes rule values without a release; a new kind of rule is a release | CTX-002, FR-020 | LeaveRule, RULE-009 |
| P2 | Save before telling. | e-mail follows a committed change through the outbox, never inside it | FR-013, FR-014 | the sending mechanism ([hexagons](hexagons.md)) |
| P3 | Outside words stop at the edge. | legacy HR fields and the portal's token never reach the core | CTX-007, CTX-009 | the `hr-feed` and `portal-sso` adapters |
| P4 | Show the least. | sick leave is "absent" to anyone who does not need more | CTX-004, NFR-013 | the who-may-do-what mechanism; LeaveSummary |
| P5 | Nothing changes without its log entry. | the entry is written in the same transaction | FR-021, NFR-008 | RULE-008, the history mechanism |
