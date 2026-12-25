---
uid: 01a2ab0d-b46e-7e6b-aaf9-75d1aef08373
type: product
updated: 2026-12-25
status: draft
---

# Plan

From the requests (REQ-), before requirements. Drafts on an unconfirmed discovery.

## Story map

| | Ask for leave | Rules check it | Manager decides | Be told | See and plan | Keep the data right | Other systems ask |
|---|---|---|---|---|---|---|---|
| First slice | request vacation for dates (REQ-001) | check the balance (REQ-002) | approve or refuse (REQ-003) | e-mail on a decision (REQ-005) | see my requests and balance (REQ-004) | employees and managers from HR systems (REQ-010); HR sets allowances (REQ-011) | |
| Next | sick leave and personal time (REQ-001); cancel or change a pending request (**new**) | site and leave-type rules (REQ-002); no approval for some (REQ-003) | e-mail asking for approval (REQ-005); a reminder when unanswered (**new**) | | history back to last year; 18 months ahead (REQ-004) | override a refusal, logged (REQ-007); activity log (REQ-006) | |
| Later | say why before submitting (**new**) | | award personal time within limits (REQ-008); who else is away (**new**) | | | | leave summary service (REQ-009) |

## Priorities

| Item | ID | Must, Should, Could, Won't | Why |
|---|---|---|---|
| request and track my own leave | REQ-001 | Must | the core |
| rule check | REQ-002 | Must | replaces the clerk |
| optional manager approval | REQ-003 | Must | at most one approval |
| see past and future requests | REQ-004 | Must | the balance and status |
| e-mail | REQ-005 | Must | nobody keeps checking |
| activity log | REQ-006 | Must | personal data; overrides need it |
| override a refusal | REQ-007 | Should | exceptions without a new rule |
| award personal time | REQ-008 | Should | stated feature, not the pain |
| summary service | REQ-009 | Could | no consumer named yet |
| employee data from HR systems | REQ-010 | Must | who reports to whom |
| HR maintains leave data | REQ-011 | Must | allowances and balances |
| easy to use | REQ-012 | Must | the overriding goal; needs a measure |
| cancel or change a pending request | new | Should | OPEN-006 |
| reminder when a manager does not answer | new | Should | OPEN-006 |
| say why before submitting | new | Could | discovery's quick win |
| who else is away, when approving | new | Could | the brief's own reason, unconfirmed |

## Riskiest assumptions

| Assumption | Cheapest test, and its kind | What would change the plan |
|---|---|---|
| the policy can be written as rules | HR writes the rule behind a sample of recent requests (concierge) | many need judgement: keep a clerk for those |
| HR systems give who reports to whom | ask IT for the feed's fields (desk research) | no manager link: HR keeps it in this system |

## Suggested changes

- New requests for `/vbench:requirements`: cancel or change a pending request; a reminder and fallback when a manager does not answer; say why before submitting; who else is away when approving.
