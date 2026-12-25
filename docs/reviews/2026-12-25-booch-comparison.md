# VBench Plan compared with the book's chapter 12

Reference: Booch et al., *Object-Oriented Analysis and Design with Applications*, 3rd ed., chapter 12 (Vacation
Tracking System). The answer key was written from the chapter by a separate agent and read only after the plan was done.

**Caveats.** The grading is done by the same assistant that wrote the plan, so treat it as a rough measure. The brief
left out the book's actor and use case lists, but the assistant had seen their names before planning.

## Score: 25 of 37 (68%)

Full = 1, partial = ½, missed = 0.

| # | Checklist item (short) | Score | Where, or what is missing |
|---|---|---|---|
| 1 | Four actors incl. System Admin | ½ | Employee, Manager, HR clerk; no System Admin actor (only OPEN-005) |
| 2 | Manager is a kind of Employee | ½ | Employee reports to Employee; no generalisation drawn |
| 3 | HR clerk who is an employee has two logins | 0 | missed |
| 4 | Eight use cases | ½ | 7 of 8 covered (Manage Time split into UC-001, 003, 004; locations and categories merged in UC-007); Back Up System Logs missing |
| 5 | Portal link; requests and balances shown | 1 | UC-004, FR-006 |
| 6 | Only categories with a positive balance | ½ | balance shown and checked (UC-001 step 2), not filtered |
| 7 | Calendar picker, hours per day, title and description | 0 | only `hours`; no title, description or calendar |
| 8 | Errors shown and explained | 1 | `preview` and the refusal naming the rule (FR-002, FR-019) |
| 9 | Pending, manager e-mailed at once | 1 | UC-001 |
| 10 | Decide each request; refusal needs a reason | 1 | UC-002 |
| 11 | Employee e-mailed on the decision | 1 | UC-002, FR-009 |
| 12 | Withdraw; manager told | 1 | UC-003 (no confirmation step) |
| 13 | Cancel approved leave, incl. last 5 business days with a reason | ½ | UC-003 allows cancel before the first day only (RULE-007) |
| 14 | Edit a pending request | 0 | missed |
| 15 | Rules replace HR's check; one manual approval | 1 | FR-002, FR-004 |
| 16 | Approval optional for some senior staff | 1 | FR-004, OPEN-002 |
| 17 | Award limit set by HR on the employee | 1 | UC-006, UC-008, RULE-004 |
| 18 | Overrides, logged | 1 | UC-005, RULE-006 |
| 19 | Log everything; admin backs up logs | ½ | logging mechanism, NFR-005; no backup use case |
| 20 | Previous calendar year; 18 months ahead | 1 | FR-006, RULE-002 |
| 21 | Web service summary | 1 | UC-010, LeaveSummary |
| 22 | HR legacy feed | 1 | UC-009, anti-corruption layer |
| 23 | Ease of use as the driving goal | 1 | NFR-001, made measurable |
| 24 | Location rules plus company policy; HR owns them; 8-hour day | ½ | Site and category rules, HR owns them (FR-016); no 8-hour day |
| 25 | Grant distinct from Request | ½ | LeaveBalance per year; no expiry |
| 26 | Several approving managers | 0 | one manager (0..1) |
| 27 | Request state machine | 1 | LeaveRequest lifecycle (adds Taken) |
| 28 | Restriction per rule type | ½ | Rule has a kind; kinds left to OPEN-001 |
| 29 | Validation result with a list of errors | 1 | RuleCheck verdict with each failed rule's explanation |
| 30 | Rules on Location, Category and Grant | ½ | on Site and Category, not on the balance |
| 31 | HR-set rule parameters, no scripting | 1 | Rule kind + parameters, managed by HR |
| 32 | Portal single sign-on | 1 | NFR-002, the sign-in mechanism |
| 33 | Layered tiers; browser never reaches the database | ½ | ports and adapters keep the core apart; technology left to OPEN-007 |
| 34 | Existing hardware, middleware and skills | ½ | NFR-004, OPEN-007; no framework choices yet |
| 35 | Session façades, data transfer objects, page beans | ½ | application services behind inbound ports play the façade's part |
| 36 | Surrogate keys; no transaction across pages; queries on the DB | ½ | one transaction per operation; keys not covered |
| 37 | Shared home page; no browser-specific features; browser testing | 0 | missed |

## What the plan has that the chapter does not

- Sick leave kept private from the manager (RULE-005), in views and in the summary service.
- A reminder for managers who do not answer (UC-011), and a `Taken` state.
- Leavers and manager changes from HR handled (UC-009 extensions).
- "Who else is away" for the manager (FR-020), close to the book's coworker restriction.
- E-mails through a transactional outbox, so a mail outage loses nothing.
- Testable acceptance criteria for every use case, and 7 open questions instead of silent assumptions.

## What VBench missed, and why

| Miss | Likely cause in VBench |
|---|---|
| System Admin, log backup | requirements kept operations out of scope; nothing asks "who runs it?" |
| Edit a pending request, title and description, calendar | the use case step does not prompt for the full CRUD of the main aggregate |
| Several managers, two logins | the ontology took HR's one-manager picture without asking about delegation or roles |
| Browser testing, shared home page | no UX or transition step in Plan |
| Concrete rule kinds | left open (OPEN-001) because the brief gave none; the book got them from HR experts |

Ideas for VBench: a "who runs it" prompt in requirements; a CRUD check across each aggregate's use cases; a question
on roles and delegation in the ontology.
