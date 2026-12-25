---
uid: 01a2ac35-b4fe-791a-a8f8-eb6c8f9be484
type: note
date: 2026-12-25
with: [customer (via the inception brief)]
about: The inception brief for an automated train traffic management system, filed as a reference, with its asks pulled out
---

# Train traffic management brief

- **Source:** [the brief](../references/2026-12-25-train-traffic-brief.md), received in `docs/inbox/` on 2026-12-25; author `unknown` (it says it paraphrases the customer's inception material). Date: not given, so today's date is used.
- **Summary:** A railway operator wants computer-assisted train routing and monitoring of every element of the rail system, to cut operating costs and use resources better, with safety improved as a by-product. Two primary functions (route trains, monitor onboard systems) and six related ones (plan regional traffic, predict onboard failures against the planned journey, track every train with the system's own resources and Navstar GPS, monitor regional traffic, help avoid collisions automatically and by hand, record maintenance). Hard qualities: 250 mph trains, 99.99% availability with full functional redundancy, position to 10 yards and speed to 1.5 mph, 1 s response to operator input, interoperation with neighbouring operators, reuse of existing equipment. Constraints: national and industry standards, off-the-shelf hardware and software, existing communication, graphics, network and sensor standards. Large, distributed, safety-critical, delivered in increments over years by several teams; requirements and hardware will change.

## As restated

Asks (each filed as a request, for the product steps and then `/vbench:requirements` to shape):

- **Plan regional traffic** over a period of time, so that individual train routes are drawn up within that plan. → REQ-001
- **Route trains** with computer assistance: draw up each train's route through the network. → REQ-002
- **Track every train's position**, using the system's own resources and the Navstar GPS service. → REQ-003
- **Monitor all train traffic** within a region. → REQ-004
- **Interoperate with neighbouring operators'** traffic management systems at the system's boundary. → REQ-005
- **Help avoid collisions**, both automatically and by manual intervention. → REQ-006
- **Monitor the systems on board each train.** → REQ-007
- **Predict the likelihood that onboard equipment fails**, relative to the train's planned journey. → REQ-008
- **Record maintenance** performed on trains. → REQ-009
- **Qualities every function must meet:** carry passengers and cargo safely; trains up to 250 mph; 99.99% availability with complete functional redundancy; position within 10 yards and speed within 1.5 mph; respond to operator input within 1 s; reuse and stay compatible with existing equipment; designed to be maintained and to evolve. → REQ-010

Context (kept here, becomes system context facts in `/vbench:requirements`):

- Goals: lower operating costs and better use of resources; improved safety is an integral by-product.
- Constraints: meet national government and industry standards; use commercial off-the-shelf hardware and software as far as possible; build on existing communication, graphics, networking and sensor standards.
- A very large, safety-critical system spread over many cooperating computers across a wide area.
- Developed over several years by a central architecture and integration group, with much work subcontracted; delivered iteratively and incrementally.
- The requirements are incomplete, somewhat vague and will change; hardware will change during development.

## To check

What would change what gets built, most serious first. Nothing here was answered: each worth chasing is an open item.

1. **Which standards** (certain gap). "Meet national government and industry standards" names none. The safety
   standard decides how collision avoidance must be built and proved. → OPEN-001
2. **Safety-critical, but the project profile says criticality 4** (possible clash). The brief: "a very large,
   safety-critical system"; `vbench.yaml`: `criticality: 4` ("people's data or trust is harmed"), where 5 is "safety
   or the law is breached". Only the owner sets it. → OPEN-002
3. **What the system commands** (possible). "Helping avoid collisions, both automatically" could mean the system
   stops trains itself, or only advises a person. "Reuse existing equipment" suggests existing signalling and
   interlocking stay. Who holds the final safety authority over switches, signals and brakes is not said. → OPEN-003
4. **Off-the-shelf parts against 99.99% and full redundancy** (possible). "Maximum use of commercial off-the-shelf
   hardware and software" and "availability of 99.99%, with complete functional redundancy of all capabilities" can
   both hold, but only if the off-the-shelf parts can be paired or replicated; nothing says they can. → OPEN-004
5. **250 mph against existing equipment** (possible). "Support train speeds up to 250 mph" and "reuse, and stay
   compatible with, existing equipment as far as possible": which existing onboard and wayside equipment is meant, and
   whether it works at that speed, is not said. → OPEN-005
6. **Numbers with no confidence or scope** (vague). "Within 10 yards", "within 1.5 mph", "within 1 second" do not say
   how often (always, 95% of the time) or for which inputs (every keystroke, or a route check too). → OPEN-006
7. **How big** (gap). No count of trains, regions, dispatchers or neighbouring operators; the load turns on it. → OPEN-007
8. **Neighbouring operators** (gap). Which ones, and what they exchange and in what format. → OPEN-008
9. **"Lower operating costs"** (vague). No baseline or target, so no way to tell it worked. → OPEN-009
10. **"Monitoring every element of the rail system"** (vague) against the functions listed, which monitor trains and
    traffic only: track, wayside equipment and stations may or may not be in. Kept in the requests' examples, not
    filed as an ask of its own.

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| Plan regional traffic | ask | [REQ-001](../requirements/traffic-planning.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Route trains | ask | [REQ-002](../requirements/traffic-planning.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Track every train | ask | [REQ-003](../requirements/traffic-monitoring.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Monitor regional traffic | ask | [REQ-004](../requirements/traffic-monitoring.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Interoperate with neighbours | ask | [REQ-005](../requirements/traffic-monitoring.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Help avoid collisions | ask | [REQ-006](../requirements/collision-avoidance.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Monitor onboard systems | ask | [REQ-007](../requirements/onboard-monitoring.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Predict onboard failures | ask | [REQ-008](../requirements/onboard-monitoring.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Record maintenance | ask | [REQ-009](../requirements/onboard-monitoring.md) | nothing found | product-discover, requirements, ontology | capture 2026-12-25 |
| Qualities | ask | [REQ-010](../requirements/system.md) | nothing found | product-discover, requirements | capture 2026-12-25 |
| Which standards | open item | [OPEN-001](../project/open.md) | REQ-010 | decide | capture 2026-12-25 |
| Criticality 4 or 5 | open item | [OPEN-002](../project/open.md) | vbench.yaml | decide | capture 2026-12-25 |
| What the system commands | open item | [OPEN-003](../project/open.md) | REQ-006 | decide | capture 2026-12-25 |
| Off-the-shelf against redundancy | open item | [OPEN-004](../project/open.md) | REQ-010 | decide | capture 2026-12-25 |
| 250 mph against existing equipment | open item | [OPEN-005](../project/open.md) | REQ-010 | decide | capture 2026-12-25 |
| Confidence and scope of the numbers | open item | [OPEN-006](../project/open.md) | REQ-010 | decide | capture 2026-12-25 |
| How big | open item | [OPEN-007](../project/open.md) | REQ-004 | decide | capture 2026-12-25 |
| Neighbouring operators | open item | [OPEN-008](../project/open.md) | REQ-005 | decide | capture 2026-12-25 |
| Cost baseline | open item | [OPEN-009](../project/open.md) | none | decide | capture 2026-12-25 |
| Goals, constraints, context | context | this note | nothing found | requirements | capture 2026-12-25 |

## Asked

No one could be asked during this run, so each question the skill puts was settled with its recommended answer.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Create docs/inbox/.gitignore so the inbox stays out of git? | yes | assumed: yes |
| 2026-12-25 | What is the file? | reference document (an inception brief) | assumed: reference document |
| 2026-12-25 | Name it | 2026-12-25-train-traffic-brief | assumed: 2026-12-25-train-traffic-brief (no date in the file; today's) |
| 2026-12-25 | File it in | docs/references/ | assumed: docs/references/ |
| 2026-12-25 | Then what? | pull out the asks; note questions and actions | assumed: pull out the asks; note questions and actions |
| 2026-12-25 | Depth | L (no requirements yet; a large new product) | assumed: L |
| 2026-12-25 | New capabilities: traffic planning, traffic monitoring, collision avoidance, onboard monitoring | yes | assumed: yes |
| 2026-12-25 | Speaker code for the input log | UNK | assumed: UNK |
| 2026-12-25 | File the filing plan as shown? | yes | assumed: yes |
