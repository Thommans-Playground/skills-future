---
updated: 2026-12-25
status: draft
---

# System context

What every requirement is read against. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md); nothing
here has been checked with the HR or IT leads yet.

## Purpose

Employees ask for and follow their own vacation, sick leave and personal time off, and rules check each request so
that at most the employee's manager has to approve it. HR keeps the leave data and the rules, and handles only the
exceptions.

## Scope and boundary

Every arrow crossing the box needs requirements.

```mermaid
flowchart LR
  EM["Employee"]
  MG["Manager"]
  HR["HR clerk"]
  SA["System administrator"]
  AU["Compliance auditor"]
  subgraph S["Vacation tracking (what we build)"]
    LR["Leave requests"]
    LA["Leave administration"]
    HI["HR integration"]
  end
  P["Intranet portal and single sign-on"]
  L["HR legacy systems"]
  M["Company e-mail"]
  O["Other internal systems"]
  EM -- "asks, withdraws, cancels, follows" --> LR
  MG -- "approves or refuses; awards" --> LR
  HR -- "balances, rules, overrides" --> LA
  SA -- "overrides; runs it; is alerted" --> LA
  AU -- "looks at every request, read only" --> LA
  P -- "who is signed in" --> S
  L -- "employees and changes" --> HI
  LR -- "approval asks, status news" --> M
  O -- "asks for a leave summary" --> HI
```

- **In scope:** leave requests and their rules check, the manager's decision, balances, awards, overrides, the
  activity log, the e-mails, the HR feed in, the summary service out, and the compliance auditors' read-only view.
- **Out of scope:** payroll; time sheets; the employee master record itself, which HR's legacy systems keep; editing
  the portal or its single sign-on.
- **External systems:** the intranet portal and its single sign-on; HR's legacy systems; the company e-mail service;
  other internal systems that ask for summaries.

## Operating environment

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-001 | The users are the company's employees, their managers, HR clerks, system administrators and about 5 compliance auditors; how many of the others is unknown (OPEN-012) | all | brief; the auditors from the change request (CR-001) | assumed |
| CTX-002 | The company has several sites, and leave policy differs by site as well as by company rule | all | brief | assumed |
| CTX-003 | Employees split their time across several projects and report to several project managers | all | brief | assumed |
| CTX-004 | Sick leave is health-related personal data, which data protection law treats with extra care | all | general knowledge, not checked | assumed |
| CTX-005 | Real employees and real personal data from the pilot on, so the proof-of-concept load profile does not apply | pilot, production | VBench load reference | assumed |
| CTX-013 | Regulators can ask the company about leave taken up to seven years back, and the compliance team must show that it followed labour law and company policy | production | change request (IN-UNK-014, CR-001) | assumed |

## Constraints

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-006 | The application is part of the existing intranet portal | all | brief | assumed |
| CTX-007 | People sign in only through the portal's single sign-on | all | brief | assumed |
| CTX-008 | It runs on the company's existing hardware and middleware | all | brief | assumed |

## Assumptions and dependencies

| ID | Statement | Stage | Source | Status |
|---|---|---|---|---|
| CTX-009 | HR's legacy systems hold employee information (site, approving manager, start and leave dates) and its changes | all | brief | assumed |
| CTX-010 | The company e-mail service, reached through the existing middleware, sends the application's e-mails | all | brief; the middleware part is assumed | assumed |
| CTX-011 | Other internal systems will call a web service for an employee's leave summary; which ones is unknown (OPEN-009) | production | brief | assumed |
| CTX-012 | System administrators in IT run the application: they start and stop it, back it up and restore it, keep its logs, and are told when it fails | all | assumed answer to "who runs it" | assumed |

## Open questions

- OPEN-012: how many employees, managers and sites will use it
- OPEN-009: which internal systems may ask for a summary
