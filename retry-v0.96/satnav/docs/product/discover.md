---
uid: 01a2adbf-5f0c-7542-8871-2dd24a783449
type: product
updated: 2026-12-25
confirmed_by: nobody yet (assumed: the customer's pain is "service that stays up and accurate at a cost it can afford to run"; not asked)
---

# Discovery: a new satellite navigation system

Worked from the brief's note and its nine requests only; nobody could be asked, so every pain reading is
unconfirmed. The four lenses (pain, spark, alternatives, potential) were run in this conversation one after the other,
not as separate agents, and no web search was approved.

## At a glance

| | |
|---|---|
| The idea | A satellite navigation system that broadcasts position information worldwide, around the clock, for general use, run and kept in service at low cost. |
| The pain | The customer must offer users a positioning service it can guarantee, but running and refilling a constellation is costly and slow when people do most of the work. |
| What is special | Nothing unique in the service itself (GPS, GLONASS and Galileo exist); what could set it apart is cost to run: heavy automation and a one-week satellite replacement. |
| Quick win | Settle the two start points of the replacement week (REQ-003, REQ-004) before anything is sized on them. |
| Biggest potential | Operations so automated that a small crew runs the whole system, with operators called only for exceptions (REQ-002); must be true: the automation can be trusted near safety-of-life users. |
| Question to take forward | How might we keep every user's position service up and accurate, day and night, while operators step in only when something unusual happens? |

## The problem

The **customer** has to give users a position service it can stand behind with guarantees (REQ-008), because users on
land, at sea and in the air depend on it (REQ-001), but a constellation's satellites fail and wear out and a
round-the-clock operation is expensive (REQ-002, REQ-005), which costs it money and its users' trust whenever service
drops or degrades.

**Opportunity:** we can lower the cost of keeping the service up for the customer by automating routine operation and
making satellite replacement fast and routine (REQ-002, REQ-004), leading to service guarantees it can afford to give.

**Why chain:** users lose or doubt their position ← a satellite or ground part fails or drifts and is not corrected in
time ← correction and replacement need people and long lead times (guess) ← operating staff and spares are costly, so
they are kept thin (guess).

**One cause behind:** the slow, people-heavy reaction to failure explains both the outage pain (users) and the cost pain
(customer).

**Who feels it most:** users with safety-of-life needs (aviation, shipping), who need integrity as much as accuracy
(guess, general domain knowledge).

```mermaid
flowchart LR
  A["Satellite fails"] --> B["Noticed by an operator"] --> C["Replacement prepared"] --> D["Launched and placed"] --> E["Checked out"] --> F["Transmitting again"]
  B -. "hurts: slow, manual" .-> C
```

## People

| | User with a receiver | Operator | Maintainer |
|---|---|---|---|
| Who | military or civilian, on land, at sea or in the air (REQ-001) | runs the system around the clock, outside it (REQ-002) | keeps it in service, outside it (REQ-005) |
| Today | uses an existing system such as GPS (brief, Vision) | unknown: the system does not exist yet | unknown |
| Practical job | know where they are, now | keep every satellite healthy and the broadcast right | find and fix faults; replace what fails |
| Emotional job | trust the position (guess) | not be surprised at 3 a.m. (guess) | not be the reason service dropped (guess) |
| Social job | none found | be seen to keep the guarantee (guess) | none found |
| Pains | outages, poor accuracy (REQ-008) | many routine tasks, high cost (REQ-002) | hard-to-reach equipment, especially in space (REQ-009) |
| Gains | position anywhere, any weather (REQ-001) | automation handles the routine (REQ-002) | easy diagnosis and replacement (REQ-005) |
| In their words | none yet | none yet | none yet |

## Who has a say

| Who | Influence | Interest | What we do |
|---|---|---|---|
| Customer | high | high | decides coverage, targets and guarantees (OPEN-001, OPEN-002) |
| Regulators and treaty bodies | high | medium | transmissions and spectrum must comply (brief, Constraints) |
| Subcontractors | medium | high | build most of it to the central team's architecture (brief, Context) |
| Users | low | high | served through the signal and its published performance |

## What is good and unique

| Strength | Verdict | Evidence |
|---|---|---|
| Worldwide position, any time, any weather | ordinary | REQ-001; existing systems do this (2026-12-25-satnav-brief.md) |
| Replacement operational within a week | better | REQ-004, REQ-003; guess that existing systems take longer |
| Extensive automation of operation | unproven | REQ-002 |
| Easy, cheap maintenance; long life; extensible | unproven | REQ-005, REQ-009 |
| Uses international standards and COTS | ordinary | 2026-12-25-satnav-brief.md (Constraints) |

"Unique" is a judgement from general knowledge, not market research.

## Top 5 possibilities

| Idea | What it would open up | Value | Effort (guess) | Evidence | Think about |
|---|---|---|---|---|---|
| Settle when the replacement week starts | sizing of spares, launch contracts and checkout | high | small | REQ-003, REQ-004, OPEN-004 | Is a spare satellite kept ready on the ground? |
| Exceptions-only operation: the system monitors itself and calls an operator | low operating cost, 24-hour cover with a small crew | high | large | REQ-002, OPEN-005 | Which actions must a person confirm? |
| Integrity alerts to users when the signal cannot be trusted | safety-of-life use, service guarantees | high | medium | REQ-008; guess | Is integrity part of "adequate service guarantees"? |
| Replacement as a routine, rehearsed procedure with spares in stock | the one-week target becomes reliable | high | large | REQ-004 | How many spares for which coverage? |
| A published service performance record | guarantees users can check | medium | medium | REQ-008; guess | Who would read it? |

## Top 3 issues

| Issue | What we claim, and where | Why it may not hold | Cheapest check |
|---|---|---|---|
| The one-week replacement may not be possible | REQ-004, REQ-003 | launch vehicles are booked months ahead; only a waiting spare and launcher would do it (guess) | ask the customer whether spares and launch slots are kept on standby |
| Automation may be limited by safety and regulation | REQ-002 | uploading orbit and clock data to satellites serving aviation may need a person's sign-off (guess) | ask the customer and regulator which actions need a person |
| "Adequate" guarantees have no number | REQ-008 | nothing can be designed or proved against it | get numeric reliability and accuracy targets (OPEN-002) |

## What to find out

| Guess | Method | Whom to ask |
|---|---|---|
| Spares and launch slots can be held on standby | interview | customer, launch provider |
| Operators may let the system act alone on routine uploads | interview | customer, regulator |
| Users need integrity alerts, not only accuracy | interview | aviation and maritime user bodies |

## How might we

1. **How might we keep every user's position service up and accurate, day and night, while operators step in only
   when something unusual happens?** — it joins the users' pain (outages) and the customer's (cost), and covers REQ-001,
   REQ-002 and REQ-008.
2. How might we have a failed satellite's place filled within a week of need?
3. How might we let users know at once when they should not trust the position?

## Set aside

- Reading "the customer wants independence from other countries' systems": the brief does not say so.
- Selling premium services (higher accuracy for a fee): not asked; the brief keeps to general use.
- The sceptic step ran in this conversation, not as a separate agent; it downgraded "replacement within a week" from
  unique to better, since nothing was searched.
