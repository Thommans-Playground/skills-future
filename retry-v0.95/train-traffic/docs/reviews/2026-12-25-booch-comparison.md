---
uid: 01a2ac94-2b64-7d13-b2c3-7c01a4ecb440
type: review
---

# Blind Plan run on v0.95.0 compared with the book's chapter 9

A fresh agent ran VBench v0.95.0's full Plan from a 40-line brief alone (the chapter's opening, paraphrased), without
the book or the answer key. A separate agent wrote the brief and a 40-item key from the chapter. Graded afterwards by
someone who had read the key. Approved by the user after grading.

## Score: 30 of 40 (75%)

**Full (25):** dispatcher by region; maintainer alerted; GPS external; field devices (wayside detectors,
interlockings, onboard computers); neighbouring systems; plan traffic by period and region; traffic watch with
tracking; collision protection, automatic and manual; maintenance records; every figure (250 mph, 99.99%, 10 yd,
1.5 mph, 1 s); redundancy traced to failover; constraints as context records; evolution through adapters; hazard
stops with a person in the loop; one route per section at a time; no resource in two plans at once; unit states
Normal, AtRisk, Alarm; active and standby nodes; position fused from GPS, odometry and detectors; networking,
store, display and device mechanisms each named; devices behind ports; reliable authenticated messaging.

**Half (10):** the engineer's role in monitoring (alarms, but no overview and drill-down); route fields (sections
and times, no crew or orders); copying a route and finding by search; failure prediction (no maintainer review relayed
back to the engineer); warning thresholds and a fuel log; track profile and grade; message families; onboard
elements (no energy management); trackside network rerouting; layering by subsystem; message content before formats;
the onboard copy of a route; a common sensor framework; the build order (tracking first, by risk, not the book's
three primary flows).

**Missed (2):** crew and their work restrictions; displayable objects drawing themselves.

## What the run found unclear in VBench

1. A card's criticality can disagree with a brief that says safety-critical; only an open item can say so.
2. `life.py` knows only general verbs: issue, order, predict, release and take over read as gaps.
3. With every technology open, most build-plan steps are blocked, and the log template has no `blocked` line.
4. build-plan asks for a service scaffold, but nothing in Plan chooses a stack.
5. The usecase back-fill edits ontology and architecture pages, and regenerating them loses their uid until adopt.
