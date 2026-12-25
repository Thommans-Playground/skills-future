---
uid: 01a2abc8-581c-7454-a1d1-b04ab6814796
type: product
updated: 2026-12-25
confirmed_by: nobody yet
---

# Discovery: leave that runs itself, with one approval at most

Built from the [brief](../notes/2026-12-25-vacation-tracking-brief.md) and its requests REQ-001 to REQ-012 only. No
employee, manager or HR clerk has been talked to, and no web search was made, so every reading here is unconfirmed.

## At a glance

| | |
|---|---|
| The idea | An intranet application where employees ask for leave, rules check it at once, and at most their manager approves it. |
| The pain | Employees wait days for a two-step approval, and managers who share staff across projects lose track of who is away. |
| What is special | Rules replace the HR clerk's check, so most requests need one person or none (REQ-002, REQ-003). Ordinary otherwise. |
| Quick win | Check a request against the rules the moment it is made, and say why if it is refused (REQ-002). |
| Biggest potential | Leave becomes a company-wide service other systems ask (REQ-010); true only if HR data is reliable (REQ-011). |
| Question to take forward | How might we let an employee know within a day whether they can take their leave, without anyone checking policy by hand? |

## The problem

Employees who work across several projects wait days to learn whether they can take leave, because every request
passes their manager and then an HR clerk who checks it against policy by hand, which costs them certainty about
their plans and costs HR clerk time (REQ-002, REQ-003; brief, background).

**Opportunity:** we can shorten the time from asking to knowing, for employees and their managers, by checking each
request with rules and keeping at most one approval, leading to fewer days of waiting and no clerk time per request.

**Why chain:** the employee waits days ← two people must act in turn ← policy is checked by a person ← the policy is
complex and differs by site (brief) ← nobody has written it as rules (guess).

**One cause behind:** the slow answer (employee), lost track of leave (manager) and clerk workload (HR) all come from
leave living in people's heads and inboxes rather than in one place that knows the rules. A guess, from the brief.

**Who feels it most:** employees who report to several project managers, because no single manager sees all their
leave (brief, background).

```mermaid
flowchart LR
  A["Employee asks manager"] --> B["Manager approves"] --> C["HR clerk checks policy"] --> D["Days later: answer"]
```

## People

| | Employee | Manager | HR clerk |
|---|---|---|---|
| Who | staff who split time across projects (brief) | project or line manager with shared staff (brief) | keeps leave data and today checks every request (brief) |
| Today | asks a manager, waits for two people (brief) | approves, then forgets who is away (brief) | checks each request against policy by hand (brief) |
| Practical job | book time off and know it is confirmed | know who is away and approve quickly | keep balances right; handle exceptions |
| Emotional job | feel sure the trip is on (guess) | feel in control of the team's time (guess) | not be the bottleneck (guess) |
| Social job | not seem to be gaming the rules (guess) | be seen as fair to everyone (guess) | be trusted on policy (guess) |
| Pains | waiting days; not knowing the policy (REQ-001) | losing track (brief); approval e-mails pile up (guess) | manual checking of every request (REQ-002) |
| Gains | an answer within a day (guess) | one place to see the team's leave (guess) | only exceptions reach HR (REQ-007) |
| In their words | none yet | none yet | none yet |

## Who has a say

| Who | Influence | Interest | What we do |
|---|---|---|---|
| HR lead | high | high | work closely: owns the rules and the data (REQ-002, REQ-006) |
| IT lead | high | high | work closely: owns the portal, single sign-on and hardware (brief) |
| Employees | low | high | keep informed; test the request screen with them (REQ-012) |
| Managers | medium | medium | keep satisfied: one e-mail, one click (REQ-005) |
| Owners of other internal systems | low | low | watch; agree the summary contract (REQ-010) |

## What is good and unique

| Strength | Verdict | Evidence |
|---|---|---|
| Rules check every request, so HR leaves the chain | better | REQ-002 |
| At most one approval, none for some senior staff | better | REQ-003 |
| Employees need not know company or site policy | better | REQ-001 |
| Override of any rule refusal, logged | ordinary | REQ-007, REQ-009 |
| Managers award personal leave within limits | ordinary | REQ-008 |
| Leave summary served to other systems | unproven | REQ-010 |
| Lives inside the existing portal with its single sign-on | ordinary | 2026-12-25-vacation-tracking-brief.md, item 13 |

"Unique" is a judgement from general knowledge, not market research. Leave management is a crowded, well-known
product category; nothing here is unique, and the value is in fitting this company's rules, portal and HR systems.

## Top 5 possibilities

| Idea | What it would open up | Value | Effort (guess) | Evidence | Think about |
|---|---|---|---|---|---|
| Check each request at once and say why a refusal happened | most answers in seconds, no clerk | high | medium | REQ-002 | Which rules cause most refusals today? |
| Approve from the e-mail itself, in one step | managers decide without opening the app | high | small | REQ-005, REQ-003 | Is a link in an e-mail safe enough with single sign-on? |
| One team calendar of who is away, across projects | managers stop losing track | high | medium | brief, background; guess | Which managers would see whose leave? |
| Auto-approve within rules for staff marked as not needing approval | zero-touch for senior staff | medium | small | REQ-003 | Who marks them, and can it be abused? |
| Leave as a service for payroll, staffing and project planning | one source of leave for the company | medium | large | REQ-010; guess | Which system would use it first? |

## Top 3 issues

| Issue | What we claim, and where | Why it may not hold | Cheapest check |
|---|---|---|---|
| The rules may not be writable | Policy can be checked by rules (REQ-002) | Site policies may hold judgement calls that no rule captures | Ask HR for last month's refused requests and try to state each refusal as a rule |
| Data may be wrong at the start | Balances come from HR and its legacy systems (REQ-006, REQ-011) | If balances are wrong, rules refuse good requests and trust is lost | Compare a sample of legacy balances with HR's own records |
| "The immediate manager" may not exist | One approver (REQ-003) | Staff report to several project managers (brief) | Ask HR whether every employee has one line manager on record (OPEN-001) |

## What to find out

| Guess | Method | Whom to ask |
|---|---|---|
| Waiting is the pain employees feel most | in-depth interview about their last leave request | five employees on several projects |
| Managers lose track mainly of cross-project staff | shadowing a manager through a week of requests | two project managers |
| Most refusals follow a few rules | read last quarter's requests and refusals | HR clerk |

## How might we

1. **How might we let an employee know within a day whether they can take their leave, without anyone checking
   policy by hand?** — it names the employee's pain and HR's cost, and leaves open how.
2. How might we let a manager who shares staff across projects see who is away without asking each project?
3. How might we let HR spend time only on the exceptions?

## Set aside

- Pain reading "managers are overloaded with approvals": kept as a face of the one cause, not its own pain.
- Idea "a mobile app": the brief says intranet portal; nothing asks for mobile.
- Idea "predict leave clashes on projects": no request asks for it; a guess with large effort.
- The sceptic's strike: "employees will love it because it is easy" rests on no evidence; easy to use stays a
  requirement to test (REQ-012), not a strength.
