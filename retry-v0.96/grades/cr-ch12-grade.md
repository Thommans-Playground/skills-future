# CR-001 (ch12, compliance auditors): grade against the impact key

| # | Item (short) | Score | Evidence |
|---|---|---|---|
| 1 | Auditor actor, read-only, all requests | 1 | access.md: new "Compliance auditor" role and column, "Look at any leave request... all, read only", "—" everywhere else; CTX-001 updated; context diagram |
| 2 | New audit use case | 1 | UC-013 "Review leave for compliance": search by employee number, name, site, dates; detail with decision, who, when, override; 11 criteria, 5 diagrams |
| 3 | Explicit employee ID mapped to HR legacy | 1 | Employee already had `hrNumber`; definition now says "employee number", text says it is the number HR's other systems use; FR-026/027 find and show it |
| 4 | Decisions and history traceable | 1 | FR-027: status, rules broken, manager decision with who and when, override with who, role, when, why; ManagerDecision/Override sources. Gap: withdraw/cancel times are not shown as a history list |
| 5 | Retention to 7 years incl. logs/archiving | ½ | NFR-014 keeps requests and employees 7 years after the leave's last day (system.md, data D9, overview). Activity log left "unknown (OPEN-010); not shortened by NFR-014", so logs are not kept 7 years |
| 6 | Read-only role via portal SSO, no modify | 1 | AC-013-06/07, `auth.forbidden` extended; sign-in through the existing `portal-sso` adapter and interface I1; role granted by a system administrator |
| 7 | Audit pages and query logic across employees | 1 | `leave.ReviewLeave` driving port, web page that calls only it, API `reviewLeaveRequests` / `showReviewedRequest`, StaffDirectory/FindEmployee find by number/name/site, leavers included |
| 8 | Schema change for ID and retention | 1 | staff.md: `roles` gains `compliance-auditor`, `hr_number` note, new indexes; leave.md: `first_day` index, D9 retention 7 years |
| 9 | Validation rules unchanged | 1 | Leave-policy/rule records untouched in the diff; CR Impact: UC-007 and other plans "nothing", UC-013 "No RULE- applies" |
| 10 | Employee/manager flows and state machine unchanged | 1 | UC-002..UC-012 untouched; UC-001 plan gets a log entry only, "no step changes"; LeaveRequest changed in `sources` only, states untouched; UC-013 "changes no state" |
| 11 | Privacy / sick leave | 1 | OPEN-015; sick leave shown as "absent" to auditors (NFR-013, P4) until answered |
| 12 | Customer question | 1 | OPEN-015 (sick leave), OPEN-016 (is pre-go-live data brought in), OPEN-018, OPEN-019 (export, logging what auditors looked at) |
| 13 | Reused employee IDs | 1 | OPEN-017, also cited in Employee, staff data D2 and the CR Impact table |
| 14 | Failed validation attempts kept for audit? | ½ | Not raised as a question. In this design rule-refused requests are already kept (`RuleRefused` state) and FR-027 shows the rules broken, so the need is largely met by design |
| 15 | Build iteration with security tests | 1 | UC-013 placed in build order wave 3 (needs UC-001); AC-013-06 scenario outline proves an auditor cannot approve, cancel, override, award, adjust, change rules or search the log. No UC-013 plan yet (draft) |

**Total: 14 / 15**

- Did well: a tidy, proportionate change. A role (not a new Auditor type) in the access matrix, one read-only port and two read operations, NFR-014 for retention, and UC-013 with concrete Gherkin, including a "cannot change anything" outline. Approved flows, rules and the state machine were left alone, and the CR's Impact table says why each neighbour needs nothing.
- Risks well covered: five sharp open items (sick leave, back-loading 7 years of data, reused employee numbers, auditors' own leave, export/look-up logging), each with a stated assumption.
- Missed: the activity log and its archiving were kept out of the 7-year retention, on the assumption that auditors do not read the log. A regulator could still ask for it. Failed rule checks were not raised as an audit question, though the design keeps refused requests anyway.
- Over-reach / process: sized XXL at depth L and "approved (assumed yes)" with nobody asked, and no reviewer agents were run. Auditors were barred from the activity log by assumption, which may be narrower than the customer wants. Several approved pages (access, context, architecture) were reset to draft.
