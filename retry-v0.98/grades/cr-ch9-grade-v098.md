# Grade: CR-001 payroll (ch9), retry-v098

| # | Item (short) | Score | Evidence |
|---|---|---|---|
| 1 | Payroll FR from actual hours, 1.5x after 8 h/day or 40 h/week, two-week period | 1 | requirements/payroll.md: FR-023 (record spells), FR-024 (8/day, 40/week, 1.5x), FR-025 (pay run every two weeks); RULE-016 |
| 2 | NFR: payroll must not degrade safety, 1 s, 99.99% | 1 | system.md NFR-012: payroll never stops, slows or changes any traffic function, tested while NFR-009 (1 s) and NFR-011 are measured; principle P6; availability bound via NFR-007 (OPEN-026) |
| 3 | Actual crew assignment distinct from planned | ½ | WorkSpell (actual sign-on/off) added, kept distinct from Route; the missing planned crew was correctly found (OPEN-019), but nothing links spells to trains or to a plan, so planned and actual cannot be compared |
| 4 | New concepts: hours, overtime, rate, period, run/record | 1 | ontology/payroll: StaffMember (normalHourlyRate), WorkSpell, PayPeriod, PayRun, PayLine; RULE-016 overtime, RULE-017 |
| 5 | New actor (payroll clerk / external system) | 1 | Payroll officer (and train crew member) in context.md, access.md, use-case diagram |
| 6 | Use cases for recording actual time and running payroll | 1 | UC-009 Record work spell, UC-010 Run payroll, with features and diagrams |
| 7 | Payroll subsystem inside UserApplications beside engineer/dispatcher apps | ½ | New payroll hexagon added, but as a seventh service in its own zone with its own console, gateway and sign-in realm, explicitly apart rather than alongside the existing applications |
| 8 | Reads TrainPlanDatabase, reuses existing DB services | ½ | Reuses the stack's keeping mechanism (Postgres per service, history, refusals) without redesign; but deliberately has no path to traffic data, so no TrainPlanDatabase client |
| 9 | Devices / sensor handling unchanged | 1 | No device, feed or sensor record touched; CR: "no use case, criterion, concept, rule, data or API page of theirs changes" |
| 10 | Safety use cases and network/messaging unchanged | 1 | UC-001..UC-008 untouched; events mechanism marked "never payroll"; broker untouched |
| 11 | Build plan releases incl. parallel run and cutover before 18 months | ½ | UC-009 in wave 1, UC-010 in wave 2; 18-month deadline as CTX-013/OPEN-025; but CR says "no build plan changes": no capture, then calculation, then parallel run, then cutover releases; parallel run appears only as a question (OPEN-024) |
| 12 | Raises ~3,500 non-crew staff not in train plans | 1 | OPEN-023; CTX-014 (6,000 staff, 2,500 crew); FR-025 covers every staff member |
| 13 | Asks customer a must-answer question | 1 | OPEN-019..OPEN-028 (e.g. OPEN-023 non-crew pay, OPEN-020 how actual time is captured and checked against running times) |
| 14 | Risks: legacy data migration and old machine failing before cutover | ½ | OPEN-024 covers records to move (rates, YTD, history) and side-by-side run; OPEN-025 is the deadline risk, but no fallback for the old machine failing before cutover is raised |
| 15 | Pay data confidentiality/access and labour/tax compliance | 1 | access.md: traffic roles see no pay; OPEN-027 who may see pay; CTX-005 standards widened to payroll law and tax; OPEN-022 tax, deductions, bank, payslips |

**Total: 12.5 / 15**

- Strong on requirements, rules and concepts: the overtime rule is exact, with worked examples and the double-count case raised (OPEN-021). The two use cases are well formed, and safety isolation is a testable NFR (NFR-012).
- It handled the missing crew plan well: it found the CR's false premise (no record holds crews), declined to add crew to the safety-relevant traffic plan, and asked about it (OPEN-019). The open questions are broad and pointed: non-crew staff, capture, tax and deductions, migration, access, build or buy.
- It over-reached on isolation. Payroll is a separate zone with its own gateway, realm and data, and has no feed from traffic data. That departs from the book's "subsystem inside UserApplications that sees the important mechanisms". It also loses any check of actual against planned crew. Rating the CR XXL also inflates the book's "very little" impact.
- It missed build-plan releases. It added only wave tags and explicitly left the build plans alone, so there are no parallel-run or cutover steps before the 18-month deadline, and no fallback if the old machine fails first.
