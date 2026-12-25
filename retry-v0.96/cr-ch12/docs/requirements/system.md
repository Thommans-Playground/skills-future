# System-wide requirements

Qualities every feature must meet. A quality of one feature belongs in the NFR table of its capability file.

| ID | Quality | Fit criterion | How to check | Priority | Why, and who asked | Status |
|---|---|---|---|---|---|---|
| NFR-006 | Sign-in | Every page and call, except the summary service, is reached only with a valid portal single sign-on session; without one the person is sent to the portal's sign-in | security test: each route called with no session, an expired session and a valid one | Must | The brief's constraint, HR and IT leads (CTX-007) | Approved |
| NFR-007 | Who may do what | Every action is checked on the server against [the access matrix](access.md); a refused call changes nothing and is logged | one test per matrix cell, called directly, not through the page | Must | Leave data is personal (CTX-004); assumed with the access matrix | Approved |
| NFR-008 | Log integrity | No role, administrators included, can change or delete an activity log entry through the application | security test: every role tries to edit and delete an entry; the log's row count and content are unchanged | Must | "an activity log of every transaction", HR and IT leads (REQ-009) | Approved |
| NFR-009 | Accessibility | Every page meets WCAG 2.1 level AA | automated check on every page, plus a keyboard-only and screen-reader walk of asking for leave | Should | Easy to use for every employee (REQ-012, CTX-001); the level is assumed | Approved |
| NFR-010 | Told when it fails | A failed HR feed run, or an e-mail that cannot be handed to the e-mail service for 1 hour, alerts the system administrator within 15 minutes | fault test: stop the feed source and the e-mail service in a test environment and time the alert | Must | Who runs it, assumed answer (REQ-015, CTX-012) | Approved |
| NFR-011 | Data loss at most | After a fault, at most the last 24 hours of changes are lost | restore drill: restore last night's backup into a fresh database and compare with the activity log | Must | Who runs it, assumed answer; personal data, so to be confirmed (REQ-015, CTX-012) | Approved |
| NFR-012 | Back in service | After a fault, the application is working again within 1 working day | restore drill, timed from start to the first request checked | Must | Who runs it, assumed answer (REQ-015, CTX-012) | Approved |
| NFR-013 | Privacy of sick leave | Sick leave shows as sick leave only to the employee, their approving manager and HR clerks; everyone else, other systems included, sees at most "absent" | access test per role and through the summary service | Must | Health-related personal data (CTX-004); assumed, OPEN-009 | Approved |
| NFR-014 | How long leave is kept | Every leave request, with its rules result, decision and override, and the employee record it names, can still be found and shown for at least seven years after the leave's last day | data test: requests whose last day was seven years less a day ago are found by an auditor's search with their employee number; a review finds no deletion or purge that removes a younger record | Must | Regulators ask up to seven years back, compliance team (REQ-016, CTX-013; CR-001) | Draft |

## Data

| Data group | Class | Kept for | Protection |
|---|---|---|---|
| Employees, managers, sites (from HR) | personal | while employed, then at least as long as any leave request that names them (NFR-014); beyond that unknown (OPEN-010) | access by role; no personal data in technical logs |
| Leave requests, balances, awards | personal; sick leave is health-related | requests: at least seven years after the leave's last day (NFR-014), beyond that unknown; balances and awards: at least from the first day of the previous calendar year, beyond that unknown (OPEN-010) | access by role (NFR-007, NFR-013); encrypted backups |
| Leave rules | internal | while in force, and after retirement for explaining old requests | change by HR clerks only |
| Activity log | personal, audit | unknown (OPEN-010); not shortened by NFR-014 | append only (NFR-008) |
| Technical logs | internal | 30 days (assumed) | system administrators only |
