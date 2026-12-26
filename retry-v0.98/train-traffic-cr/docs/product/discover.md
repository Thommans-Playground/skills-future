---
uid: 01a2afe6-ef7a-7316-8389-d3f7f828a60e
type: product
updated: 2026-12-26
confirmed_by: nobody yet
---

# Discovery: computer-assisted train traffic management

Built from the brief alone ([note](../notes/2026-12-26-train-traffic-brief.md)) and the requests REQ-001 to REQ-016:
nobody has been talked to, and web research was off, so every reading here is unconfirmed and nothing is called unique.

## At a glance

| | |
|---|---|
| The idea | One system that plans a region's traffic, routes each train within that plan, knows where every train is and how its equipment is doing, and steps in before trains collide (REQ-001 to REQ-008). |
| The pain | Dispatchers (guess) must keep many fast trains moving on shared track, safely and on time, from a picture of positions and train health that is partial and late; cost and safety pull against each other (note: vision). |
| What is special | Routing, tracking, health and collision protection share one live picture of the network, so each decision uses the others' facts (guess; nothing found yet to compare). |
| Quick win | Track every train first (REQ-005, REQ-014): every other function reads positions. |
| Biggest potential | Plan-aware failure prediction: route around a train whose equipment is likely to fail before its journey ends (REQ-004, REQ-001); needs onboard data good enough to predict from (OPEN-011). |
| Question to take forward | How might we let a dispatcher keep every train in a region moving safely and on plan without piecing the picture together by hand? |

## The problem

Dispatchers **(guess)** have to keep many trains moving through a region, some at up to 250 mph (REQ-010), because
the railway must carry more traffic profitably (note: vision); but they work from a picture of where trains are and
what state they are in that is partial and late **(guess)**, which costs delays, wasted capacity and, at worst, safety
(REQ-009).

**Opportunity:** we can improve how trains are planned, routed and protected, for the operator and its dispatchers, by
keeping one live, accurate picture of every train and drawing routes from it, leading to lower operating costs, better
use of track and rolling stock, and safety as a by-product (note: vision).

**Why chain:** delays and wasted capacity ← routes drawn without the whole picture **(guess)** ← positions and train
health not known live and accurately **(guess)** ← tracking, monitoring and planning are separate tools or manual
**(guess)**.

**One cause behind:** no shared, live picture of the network explains three faces: poor routing (REQ-001), late
reaction to faults (REQ-002, REQ-004) and collision risk (REQ-007) **(guess)**.

**Who feels it most:** whoever routes and watches trains in a region in real time **(guess)**; the brief names no user
(OPEN-008).

```mermaid
flowchart LR
  A["Plan the period's traffic"] --> B["Draw each train's route"]
  B --> C["Watch trains move"]
  C --> D["Spot a conflict or fault late"]
  D --> E["Re-route or stop by hand"]
```

The hurt is at "spot late" and "re-route by hand" **(guess)**.

## People

No one was interviewed: each card is a **guess** from the brief, to be checked (OPEN-008).

| | Dispatcher | Traffic planner |
|---|---|---|
| Who | Runs the live traffic of a region, on shift (guess) | Draws up the region's traffic plan for a period ahead (guess; REQ-003) |
| Today | Watches positions and acts on conflicts and faults (guess) | Builds plans from timetables and constraints (guess) |
| Practical job | Keep every train safe and on route (REQ-001, REQ-006, REQ-007) | A plan that routes can be drawn within (REQ-003) |
| Emotional job | Feel in control, never surprised (guess) | Trust the plan will hold on the day (guess) |
| Social job | Be the one who kept the line running (guess) | Be seen to use the network well (guess) |
| Pains | Late or wrong positions; faults found on the line (guess) | Plans broken by failures nobody foresaw (guess; REQ-004) |
| Gains | A response within a second (REQ-015); true positions (REQ-014) | Fewer plan breaks (guess) |
| In their words | none yet | none yet |

## Who has a say

| Who | Influence | Interest | What we do |
|---|---|---|---|
| The railway operator (the customer) | high | high | work closely: every open item goes to them |
| National safety regulator, standards bodies | high | low | keep satisfied: meet the standards (OPEN-001) |
| Neighbouring operators | low | high | keep informed: agree the boundary interface (REQ-011, OPEN-005) |
| Subcontracted development teams | low | high | keep informed through the central architecture group (note: context) |

## What is good and unique

| Strength | Verdict | Evidence |
|---|---|---|
| One live picture shared by routing, tracking, health and collision avoidance | unproven | REQ-001, REQ-005, REQ-002, REQ-007; guess that others keep them apart |
| Failure prediction tied to the train's planned journey, not the train alone | unproven | REQ-004 |
| Positions to 10 yards and speeds to 1.5 mph, from GPS plus own resources | ordinary | REQ-005, REQ-014; guess that this is common practice |
| Automatic and manual collision avoidance together | ordinary | REQ-007; guess that train protection systems already do this |
| Interoperating with neighbours at the boundary | ordinary | REQ-011 |

"Unique" is a judgement from general knowledge, not market research; no search was run, so nothing here is called unique.

## Top 5 possibilities

| Idea | What it would open up | Value | Effort (guess) | Evidence | Think about |
|---|---|---|---|---|---|
| Track every train first, as the base every function reads | Routing, monitoring and collision avoidance can all start from true positions | high | medium | REQ-005, REQ-014, REQ-006 | What locates a train where GPS cannot (OPEN-002)? |
| Settle position age against speed before design | Avoids a tracking design that meets 10 yards on paper but not at 250 mph | high | small | REQ-014, REQ-010, REQ-015, OPEN-003 | Is the 10 yards at the moment of reading, or at the moment of use? |
| Plan-aware failure prediction | Re-route or swap a train before it fails on the line | high | large | REQ-004, REQ-001; guess that onboard data is enough | What data do trains send today (OPEN-011)? |
| Collision avoidance with a clear rule for who wins | Safety case can be argued; dispatchers trust the system | high | medium | REQ-007, OPEN-004 | Which wins: the automatic action or the person? |
| Boundary exchange with neighbours as a first-class interface | Trains cross borders without manual hand-over | medium | large | REQ-011, OPEN-005 | Is there a common standard the neighbours already use? |

## Top 3 issues

| Issue | What we claim, and where | Why it may not hold | Cheapest check |
|---|---|---|---|
| Nobody named is the user | The dispatcher and planner cards (People) | The brief names no user; the cards are guesses (OPEN-008) | Ask the customer who will use each function |
| The accuracy may not be reachable live | Positions to 10 yards (REQ-014) at 250 mph within 1 s (REQ-010, REQ-015) | A position ages about 122 yards a second at full speed (OPEN-003) | Ask the customer how old a position may be when used |
| Prediction may have nothing to predict from | Plan-aware failure prediction (REQ-004) | Which equipment reports what is not known (OPEN-011) | Ask what onboard data exists today |

## What to find out

| Guess | Method | Whom to ask |
|---|---|---|
| Dispatchers and planners are the main users | Interviews, or a walk-through of today's control room | The customer's operations staff |
| Positions and train health are known late today | Observe a shift; ask what they wait for | Dispatchers |
| Onboard equipment reports enough to predict failure | Inventory of onboard data | The customer's rolling-stock engineers |

## How might we

1. **How might we let a dispatcher keep every train in a region moving safely and on plan, without piecing the picture
   together by hand?** — it names the person and the outcome and covers routing, tracking and protection.
2. How might we let a planner draw up a region's traffic so that it still holds when equipment fails?
3. How might we let the operator run more trains on the same track without lowering safety?

## Set aside

- A pain about the cost of maintenance alone (REQ-008): the brief treats maintenance as a record, not a pain.
- Running trains without drivers: not asked for.
- Four separate explorer and sceptic agents were not started: this session has no agent tool, so the lenses were
  worked here, one after another, and the sceptic's pass is the Top 3 issues.
