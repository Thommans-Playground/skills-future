---
uid: 01a2abc9-201f-73cf-a507-c17fe6afb4da
type: product
updated: 2026-12-25
status: approved
---

# Strategy

A draft built from the brief and the [discovery](discover.md), with no market page: market research was skipped
because no web searches are approved. Every figure nobody has given is `unknown`.

## Vision

Every employee knows within a day whether they can take their leave, and nobody checks leave policy by hand.

## Positioning

For employees and managers who share staff across projects and need a quick, sure answer on leave, the vacation
tracking application is an intranet leave service that checks each request against company and site rules at once
and needs at most one approval. Unlike today's manager-then-HR-clerk chain, it takes HR out of the routine path and
leaves only exceptions to people (REQ-002, REQ-003, REQ-007).

## Who first

| Segment | Why first | What they gain | What it costs them |
|---|---|---|---|
| Employees on several projects, and their managers | they feel the wait and the lost track most (discover.md, The problem) | a fast answer; one view of leave | learning a new screen; trusting the rules |
| HR clerks | the routine check leaves their desk (REQ-002) | time for exceptions only | moving the policy into rules; keeping data right |

**Unit economics:** an internal tool, so there is no customer to win. Lifetime value and cost of winning one do not
apply; the cost to compare with is HR clerk time per request, `unknown`.

## Strengths, weaknesses, opportunities, threats

| | Item | What we do about it |
|---|---|---|
| Strength | Rules replace a manual check (REQ-002) | build the rule check first, with the reason for each refusal |
| Strength | Fits the portal and its single sign-on (brief) | no new sign-in to learn |
| Weakness | Depends on HR legacy data being right (REQ-011) | compare a sample before go-live (plan, riskiest assumptions) |
| Weakness | Policy may not all be rules (discover.md, issue 1) | keep the logged override (REQ-007) as the safety valve |
| Opportunity | Other systems could use leave as a service (REQ-010) | publish a small, versioned summary |
| Threat | Managers ignore approval e-mails (guess) | reminders, if OPEN-006 says so |
| Threat | Sick leave is sensitive data (OPEN-009) | show it only to those who need it |

## North Star

**Share of leave requests with a final answer within one working day**: the employee's real gain is knowing soon.

| Input measure | Kind | Leading or lagging | Read from | Baseline | Target | Worked out as | Why this level |
|---|---|---|---|---|---|---|---|
| Requests decided by rules alone (no person) | efficiency | leading | activity log (REQ-009) | unknown | unknown | measured in the pilot | shows how much of policy became rules |
| Median time a manager takes to decide | efficiency | leading | activity log | unknown | unknown | measured in the pilot | the one manual step left |
| Overrides per hundred requests | depth | lagging | activity log | unknown | unknown | measured in the pilot | many overrides mean the rules are wrong |
| Employees who use it at least once a quarter | breadth | lagging | activity log | unknown | unknown | measured in the pilot | whether people use it rather than e-mail |

**Balancing measure:** employee satisfaction with the answer they got, asked in a short survey, so that speed is not
bought by refusing more.

## Objectives

| Objective | Key result | Baseline | Target | By |
|---|---|---|---|---|
| Employees get a fast, sure answer on leave | share of requests answered within one working day | unknown | unknown | unknown |
| HR handles only exceptions | HR clerk minutes per request | unknown | unknown | unknown |

## Open questions

- OPEN-011: measure today's time from request to answer, and HR minutes per request, before the pilot.
- OPEN-001: which manager approves, needed before the north star can be read per team.
