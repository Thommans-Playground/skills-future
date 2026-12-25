---
uid: 01a2adcf-83b1-7607-88c9-560fea20e464
type: note
date: 2026-12-25
with: [compliance team]
about: A change request to give compliance auditors read-only access to every leave request, seven years back
---

# Compliance auditors

The customer's change request, filed from `docs/inbox/` on 2026-12-25 (it carries no date of its own, so today's
date is used). The original is kept, unchanged and out of git, in `docs/inbox/filed/2026-12-25-compliance-auditors.md`.

## As restated

Background (context, not an ask): the compliance team must show regulators that the leave people take follows labour
law and company policy. Regulators can ask about leave up to seven years back.

1. **Ask.** A small group of compliance auditors (about 5) can look at every leave request in the company, for every
   employee and every site. → [REQ-016](../requirements/leave-administration.md#req-016-compliance-auditors)
2. **Ask.** For each request they see what was decided, who decided it and when, and any refusal that was overridden.
   → REQ-016
3. **Ask.** They can match each request to the same person in the other HR systems by employee number. → REQ-016
4. **Ask.** Auditors only look: they can never change, approve or cancel anything. → REQ-016, [access](../requirements/access.md)
5. **Ask.** Auditors can see leave up to seven years back. → REQ-016, NFR-014

## To check

| Found | The words | Why it matters | Settles it | Open item |
|---|---|---|---|---|
| Vague | "every vacation request" | The system also keeps sick leave and personal time, and sick leave is shown as "absent" to anyone but the employee, their manager and HR (NFR-013) | Whether auditors see sick leave as sick leave | [OPEN-015](../project/open.md) |
| Loose end | "up to 7 years back" | The system starts empty: leave taken before it goes live is not in it | Whether past leave records are brought in | [OPEN-016](../project/open.md) |
| Loose end | "match ... by employee number" | The staff data notes HR numbers may be reused by the legacy systems; over seven years one number could name two people | Whether an employee number is ever reused | [OPEN-017](../project/open.md) |
| Possible contradiction | "must never be able to change, approve or cancel anything" | Auditors are employees too, and every employee asks for and cancels their own leave | Whether an auditor keeps their own employee rights | [OPEN-018](../project/open.md) |
| Loose end | "show regulators" | Nothing says whether what auditors see leaves the system, or whether their looking is recorded | Export, and a record of what auditors looked at | [OPEN-019](../project/open.md) |

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| 1 to 5 Compliance auditors | change | REQ-016, [CR-001](../changes/CR-001-compliance-auditors.md) | access matrix, system context, data retention, Employee roles, leave data design, API | approval of REQ-016, UC-013 and the changed records | capture, change-request 2026-12-25 |
