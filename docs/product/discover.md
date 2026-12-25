---
uid: 01a2ab0d-2bd7-7e05-9112-027cedb0563a
type: product
updated: 2026-12-25
confirmed_by: nobody yet
---

# Discovery: vacation tracking in the intranet

## At a glance

| | |
|---|---|
| The idea | Employees ask for leave in the intranet; rules check it, and at most the immediate manager approves (REQ-001 to REQ-003). |
| The pain | Employees wait days for an answer, through a clerk's check and two approvals (REQ-002, REQ-003). Unconfirmed. |
| What is special | Nothing unique found; an instant rule answer and one approval are better than today, not new. |
| Quick win | Say why before submitting: the balance and the rule verdict, in plain words. |
| Biggest potential | Show the manager who else is away when approving; needs team or project membership, which the HR data may lack. |
| Question to take forward | How might we give employees a trustworthy answer to a leave request the same day, without HR checking it? |

## The problem

Employees asking for leave wait days for an answer, because a clerk checks each request against policy after the
manager approves it (REQ-002, REQ-003), which delays their plans (guess).

**Opportunity:** we can shorten the wait for employees by having rules check each request and at most one person
approve, leading to answers the same day where no approval is needed.

**Why chain:** waiting days ← an HR clerk checks each request ← the policy is held by people, not written as rules (guess) ← it varies by site and leave type (guess, OPEN-001)

**Who feels it most:** employees whose plans depend on the answer: travel booked ahead (guess).

```mermaid
flowchart LR
  A["Employee asks"] --> B["Manager approves"] --> C["HR clerk checks policy"] --> D["Days later: answer"]
```

## People

| | Employee | Manager |
|---|---|---|
| Who | staff on several projects (REQ-001) | immediate manager, approving direct reports (REQ-003) |
| Today | asks, then waits for two approvals | approves without seeing the policy check |
| Practical job | get leave decided and planned | keep the team covered |
| Emotional job | not to chase anyone (guess) | not to be the bottleneck (guess) |
| Pains | waiting; not knowing the balance (guess) | losing track of who is away (REQ-001 Why) |
| Gains | a clear answer, soon | one decision, with what it needs to know |
| In their words | none yet | none yet |

All guesses about people are from the HR and IT leads' brief only; no employee or manager has been asked.

## Who has a say

| Who | Influence | Interest | What we do |
|---|---|---|---|
| HR lead | high | high | owns the rules and balances: decide OPEN-001, OPEN-004 |
| IT lead | high | medium | portal, single sign-on, middleware: confirm the constraints |
| HR clerks | low | high | leave the request chain; still keep the data (REQ-011) |
| Employees, managers | low | high | the users: ask a few about their last request |

## What is good and unique

| Strength | Verdict | Evidence |
|---|---|---|
| a rule check instead of a clerk | better | REQ-002; only if the policy can be written as rules (OPEN-001) |
| at most one approval, none for some senior staff | better | REQ-003; still waits on the manager (OPEN-006) |
| e-mail, log, history, data feeds, summary service | ordinary | REQ-004 to REQ-006, REQ-009, REQ-010 |
| easy to use | unproven | REQ-012 has no measure yet |

## Top 5 possibilities

| Idea | What it would open up | Value | Effort (guess) | Evidence | Think about |
|---|---|---|---|---|---|
| Say why before submitting: balance and rule verdict | self-service without knowing policy | high | small | REQ-001, REQ-002, REQ-012 | can every rule explain itself? |
| No request left hanging: cancel, change, remind, fall back | trust that a request ends | medium | small | OPEN-006 | who decides the timeout? |
| Team availability when approving | the brief's own reason, which no request serves | medium | medium | REQ-001 Why | is project membership known anywhere? |
| Decide from the e-mail | managers answer in one step | medium | small | REQ-003, REQ-005 | does single sign-on carry through a link? |
| Check an existing HR module or product first | avoid a second set of balances | medium | unknown | REQ-010, OPEN-004 | has anyone looked? |

## Top 3 issues

| Issue | What we claim, and where | Why it may not hold | Cheapest check |
|---|---|---|---|
| The days are the clerk's fault | the problem above | the wait may be the manager, or a queue | ask the clerk where the days go |
| Policy can be written as rules | REQ-002 | much may need judgement | HR writes the rule behind a sample of recent requests |
| Employees do not know what they may take | REQ-001 | one brief from two leads stands for all staff | ask a few employees about their last request |

## What to find out

| Guess | Method | Whom to ask |
|---|---|---|
| policy can be written as rules | walk through a sample of recent requests, rule by rule | HR lead and a clerk |
| where the days go | request timestamps, or the clerk's account | HR clerk |
| managers want a team view | short interviews | three managers |

## How might we

1. **How might we give employees a trustworthy answer to a leave request the same day, without HR checking it?** — names the person and the outcome, and the brief's two facts support it.
2. How might we let an employee know what they may take before they ask?
3. How might we let a manager see who else is away when deciding?

## Set aside

- One cause behind waiting and not knowing: struck by the sceptic; no record links them.
- Approve by exception: struck; it goes beyond REQ-003 and nobody asked.
- Which pain is right: unconfirmed; the HR lead was not available to choose.
