---
uid: 01a2abc9-201b-7694-8a5e-75b2b529957e
type: product
updated: 2026-12-25
status: approved
---

# Plan

Planned from the requests REQ-001 to REQ-012, before requirements exist. The first slice is one leave request that
goes all the way: checked, decided, and seen by the employee.

## Story map

| | Set up | Ask for leave | Decide | Follow and change | Administer | Share |
|---|---|---|---|---|---|---|
| First slice | Employees and their managers come from the HR systems (REQ-011) | Ask for vacation days (REQ-001)<br>The rules check the request at once (REQ-002) | The manager approves or refuses, asked by e-mail (REQ-003, REQ-005) | See my requests and their status (REQ-004)<br>E-mail when my request changes (REQ-005) | Every change is logged (REQ-009) | |
| Next | HR enters and corrects balances (REQ-006) | Ask for sick leave and personal time (REQ-001)<br>No approval for staff who need none (REQ-003) | HR or an administrator overrides a refusal (REQ-007) | Withdraw or cancel my request (new) | Managers award personal leave (REQ-008)<br>HR keeps the leave rules (REQ-002) | Other systems ask for a leave summary (REQ-010) |
| Later | | | Remind a manager who has not answered (new) | | | |

## What breaks without each part

| Part | Without it, the user | First slice, later or drop |
|---|---|---|
| Employee data from HR (REQ-011) | cannot start: no employee, no manager to ask | first slice |
| Rules check (REQ-002) | is answered by nobody: HR left the chain | first slice, with one rule (enough balance) |
| Manager decision (REQ-003) | stays pending | first slice |
| E-mail (REQ-005) | the manager never hears of it; the employee must keep looking | first slice |
| Seeing my requests (REQ-004) | cannot tell whether to book the trip | first slice |
| Activity log (REQ-009) | notices nothing at once; HR loses the audit later | first slice, because the log is cheapest written from the start |
| Override (REQ-007) | a wrongly refused request waits for a rule change | next |
| Award (REQ-008), summary (REQ-010) | notices nothing in the first path | next |

## What comes before what

The first slices in order: employee data from the HR systems, then asking for leave with the rules check, then the
manager's decision with its e-mails, then seeing my leave. The use case order is in the
[dependency graph](../usecases/diagrams/dependency-graph.puml): UC-007 and UC-009 first, then UC-001, UC-006 and
UC-008, then UC-002, UC-003, UC-004, UC-005, UC-010 and UC-012, then UC-011.

## Priorities

| Item | ID | Must, Should, Could, Won't | Why |
|---|---|---|---|
| Manage my own leave | REQ-001 | Must | the core of the vision |
| Rules check each request | REQ-002 | Must | HR leaves the chain only if rules check |
| At most one manual approval | REQ-003 | Must | the speed promise |
| How far back and ahead | REQ-004 | Must | employees must see their leave |
| E-mail on approval and status change | REQ-005 | Must | nobody keeps checking the app |
| HR keeps leave data | REQ-006 | Must | rules need right balances |
| Override a rule refusal | REQ-007 | Should | a safety valve; rare at first |
| Award personal leave | REQ-008 | Should | asked for, not on the first path |
| Activity log | REQ-009 | Must | every transaction, and the obligations score is 3 |
| Leave summary for other systems | REQ-010 | Should | no consumer is named yet (OPEN-009) |
| Employee data from HR legacy systems | REQ-011 | Must | no employees without it |
| Easy to use | REQ-012 | Must | the overriding goal |
| Withdraw or cancel my request | new | Must | an employee's plans change; part of managing one's own leave |
| Remind a manager who has not answered | new | Could | depends on OPEN-006 |
| A mobile app | new | Won't | the brief says intranet portal |

## Riskiest assumptions

| Assumption | Cheapest test, and its kind | What would change the plan |
|---|---|---|
| Company and site policy can be written as rules (REQ-002) | proof of concept: write last quarter's refusals as rules and replay the requests | if many need judgement, keep a person in the chain for those leave types |
| HR legacy data is right enough to check balances (REQ-011, REQ-006) | proof of value: compare a sample of balances with HR's records | if wrong, HR cleans data before go-live, and the pilot slips |
| Every employee has one approving manager on record (REQ-003, OPEN-001) | ask HR for the share of employees with one line manager in the legacy data | if not, the approver must be chosen per request |
| Managers act on an e-mail (REQ-005) | prototype: a click-through of the e-mail and approval page with three managers | if not, add reminders sooner |

## Hypotheses

> We believe **checking each request with rules and keeping at most one approval** for **employees on several
> projects** will lead to **answers within a working day**. We will know we are right when **the share of requests
> answered within one working day** reaches **a threshold HR sets before the pilot** by **the end of the pilot**. We
> will check it by **the activity log against a baseline measured first**.

| # | Hypothesis | Risk if wrong, and why that level | Threshold | Test | Compared with |
|---|---|---|---|---|---|
| H1 | Rules can decide most requests without HR | high: the whole case for removing HR from the chain rests on it | unknown: set by the HR lead before the test | replay last quarter's requests through the rules | the clerk's decisions on the same requests |
| H2 | Managers decide within a working day when asked by e-mail | medium: a slow manager only slows their own team | unknown: set before the pilot | pilot, activity log | baseline only: today's times, measured first |

## Releases and gates

| Release | What it proves | In it | Exit criteria | If missed |
|---|---|---|---|---|
| Pilot | rules and one approval give fast, right answers | the first slice, for one site | H1 and H2 thresholds met; no balance error found by HR | fix the rules or the data, run the pilot again |
| Company-wide | it works for every site's policy | the Next row | each site's rules replay its last quarter without a wrong answer | the site stays on the old process |

**What each release needs inside:**

| Promise to users | Engineering | Compliance and data | Support and sales | People |
|---|---|---|---|---|
| A fast answer on leave | rules engine, HR feed, e-mail, portal page | data protection for sick leave (OPEN-009); log retention (OPEN-010) | a help page in the portal | HR writes the pilot site's rules |
| Other systems can ask for leave | the summary service | which systems may ask (OPEN-009) | the contract published for system owners | none |

## Service blueprint

| | Ask | Check | Decide | Tell |
|---|---|---|---|---|
| User does | the employee fills in dates and type | waits seconds | the manager approves or refuses | the employee reads the e-mail |
| Frontstage | the request page in the portal | the result and its reason | the approval page, from the e-mail | the request's new status |
| Backstage | the request is saved and logged | the rules read balances and policy | the decision is saved and logged | the e-mail is sent |
| Support | single sign-on, HR feed | rules kept by HR | e-mail middleware | e-mail middleware |

## Suggested changes

- New request for `/vbench:requirements`: an employee withdraws a pending request or cancels an approved one (story
  map, Follow and change).
- New request for `/vbench:requirements`: remind a manager who has not answered, once OPEN-006 is settled.
- REQ-002: say who keeps the rules (OPEN-007), since the story map needs a "HR keeps the leave rules" story.
