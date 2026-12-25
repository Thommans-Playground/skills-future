---
uid: 01a2ac36-4e4c-77c3-99a5-a13c85c361ff
type: product
updated: 2026-12-25
confirmed_by: nobody yet
---

# Discovery: computer-assisted train traffic management

Built from the brief alone ([note](../notes/2026-12-25-train-traffic-brief.md), REQ-001 to REQ-010). No one who runs
trains was asked, so every pain reading is **unconfirmed**. No web search was approved: "unique" is judged from
general knowledge only.

## At a glance

| | |
|---|---|
| The idea | One distributed system that plans regional traffic, routes each train, knows where every train is, keeps trains apart and watches their health. |
| The pain | Dispatchers decide routes and protect trains from a partial, slow picture, and onboard faults surface only when a train stops on the line (guess). |
| What is special | Routing, tracking, collision avoidance and failure prediction share one live picture of every train, so each decision sees the others' facts (REQ-002, REQ-003, REQ-006, REQ-008). |
| Quick win | One accurate live position for every train, fused from GPS and the railway's own detectors, shown to dispatchers (REQ-003, REQ-004). |
| Biggest potential | Plan, route and protect in one loop: a failure prediction reroutes a train to a depot before it breaks down (REQ-002, REQ-008); a guess until the predictions prove accurate. |
| Question to take forward | How might we let a dispatcher keep every train in a region safe and on plan without piecing the picture together by hand? |

## The problem

Dispatchers in a region have to route trains and keep them apart, but the facts they need (where each train is, how
fast, whether its equipment is healthy, what the plan says) arrive from separate sources, late and imprecise, which
costs delays, wasted track capacity and safety margin (guess, from the brief's goals in REQ-010 and the
[note](../notes/2026-12-25-train-traffic-brief.md)).

**Opportunity:** we can improve how traffic is planned, routed and protected for the railway's dispatchers and
planners by giving them one accurate, live picture of every train and the track, leading to lower operating costs and
better use of track and trains, with safety improved as a by-product.

**Why chain:** routes are drawn with wide margins ← nobody knows exactly where trains are (guess) ← positions come
from coarse track detection only (guess) ← the existing equipment was never joined into one picture (guess).

**One cause behind:** the pains below are faces of one cause: no shared, accurate, live picture of trains and track.

**Who feels it most:** the dispatcher controlling a busy region, who must act within seconds on trains at up to
250 mph (REQ-010).

```mermaid
flowchart LR
  A["Plan drawn up for the period"] --> B["Dispatcher routes a train"]
  B --> C["Positions pieced together from reports"]
  C --> D["Conflict seen late, train held"]
  D --> E["Onboard fault stops a train on the line"]
```

## People

| | Dispatcher | Traffic planner | Train engineer |
|---|---|---|---|
| Who | controls the trains in one region from a control centre (REQ-002, REQ-004) | lays out a region's traffic for a coming period (REQ-001) | drives the train and acts on orders and alarms (REQ-007) |
| Today | routes trains and watches traffic from separate sources (guess) | plans from timetables and capacity rules (guess) | watches the cab instruments alone (guess) |
| Practical job | keep every train safe and on plan | fit the period's services into the network's capacity | run the train to its route and stop when told |
| Emotional job | feel in control, never surprised | feel the plan will hold | trust the orders and the train |
| Social job | be the one who kept the line running | be seen to use the network well | be seen as a safe driver |
| Pains | late, imprecise positions; conflicts seen late (guess) | plans that dispatchers cannot follow (guess) | faults found only when they bite (guess) |
| Gains | one live picture; warnings early; one command to stop a train | conflicts found before the plan is published | early warning of a fault; clear orders |
| In their words | none yet | none yet | none yet |

## Who has a say

| Who | Influence | Interest | What we do |
|---|---|---|---|
| Railway operator (the customer) | high | high | work closely: settle the open items with them |
| National safety regulator (the standards in REQ-010) | high | low | keep satisfied: OPEN-001 names the standards |
| Neighbouring operators (REQ-005) | medium | medium | keep informed; agree the exchange (OPEN-008) |
| Dispatchers, planners, engineers, maintenance crews | low | high | keep informed; test with them |

## What is good and unique

| Strength | Verdict | Evidence |
|---|---|---|
| Fused position from GPS plus the railway's own detectors, to 10 yards (REQ-003, REQ-010) | better | REQ-003; general knowledge: track circuits alone give section-level position |
| Failure prediction against the journey ahead, not just alarms (REQ-008) | unique | REQ-008; guess |
| Automatic and manual collision avoidance on one picture (REQ-006) | ordinary | REQ-006; guess, from general knowledge: train protection systems already do this |
| Interoperation with neighbouring operators (REQ-005) | ordinary | REQ-005; guess |
| Full functional redundancy at 99.99% (REQ-010) | unproven | REQ-010, OPEN-004 |

"Unique" is a judgement from general knowledge, not market research.

## Top 5 possibilities

| Idea | What it would open up | Value | Effort (guess) | Evidence | Think about |
|---|---|---|---|---|---|
| One live position per train, fused from GPS and own detectors, on the dispatcher's display | every other function rests on it | high | medium | REQ-003, REQ-004 | Is 10 yards reachable without new wayside equipment? |
| Plan conflict check before publishing | routes drawn from a plan that is known to fit | high | small | REQ-001 | Do planners already have such a check? |
| Predictive health feeding routing | a train at risk is sent to a depot, not stranded | high | large | REQ-008, REQ-002; guess | How accurate must a prediction be before anyone acts on it? |
| Automatic protection with a dispatcher override | no collision waits on a person | high | large | REQ-006 | Who has the last word: the system or the interlocking (OPEN-003)? |
| Seamless boundary handover with neighbours | a train never unknown at the border | medium | medium | REQ-005 | Will neighbours adopt one exchange format (OPEN-008)? |

## Top 3 issues

| Issue | What we claim, and where | Why it may not hold | Cheapest check |
|---|---|---|---|
| Accuracy | position to 10 yards, speed to 1.5 mph (REQ-010) | GPS is lost in tunnels and cuttings; detectors are sparse | proof of concept: one train, GPS plus odometry plus one detector, measured on a test track |
| Authority | the system avoids collisions automatically (REQ-006) | existing interlockings and onboard protection may have to stay the safety authority | ask the customer and the regulator (OPEN-001, OPEN-003) |
| Redundancy from off-the-shelf parts | 99.99% with full redundancy using COTS (REQ-010) | COTS parts may not pair or fail over cleanly | proof of concept: a hot standby pair failing over under load (OPEN-004) |

## What to find out

| Guess | Method | Whom to ask |
|---|---|---|
| Dispatchers lack an accurate live picture today | interviews and a day observing a control centre | dispatchers, the operator |
| The 10-yard target is reachable with GPS plus own resources | proof of concept on a test track | the operator's signalling engineers |
| Predictions would change a dispatcher's decision | prototype of the alert, shown to dispatchers | dispatchers, maintenance planners |

## How might we

1. **How might we let a dispatcher keep every train in a region safe and on plan without piecing the picture together by hand?** — it names the person at the centre of both primary functions, and the cause behind the pains.
2. How might we make sure no train is stranded by equipment that could have been seen failing?
3. How might we let a planner know a period's plan will hold before dispatchers have to follow it?

## Set aside

- A pain reading centred on maintenance cost alone: the brief puts routing and onboard monitoring first.
- Passenger information and freight booking: not asked for in the brief.
- The four explorer lenses and the sceptic were run here in one pass, not as separate agents: this run has no agent tool.
