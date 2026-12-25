---
uid: 01a2adbe-c622-7c08-8259-6f76e3a5a65c
type: note
date: 2026-12-25
with: [customer (via the brief)]
about: The customer's brief for a new satellite navigation system, filed as a reference and its asks pulled out
---

# Satellite navigation system: customer brief

The brief is a reference document from the customer: a highly simplified starting statement of a very large system
with ground-based and space-based assets. It was filed unchanged; its asks were pulled out as requests and its gaps as
open items. Read it as: one new product, three customer functions (provide navigation, operate, maintain), with the
numbers that matter (coverage, reliability, accuracy) still undecided.

- **Source:** [the brief](../references/2026-12-25-satnav-brief.md), from the customer, date unknown (filed 2026-12-25).
- **Summary:** A new satellite navigation system that lets anyone with a receiver know their position anywhere on
  earth, at any time and in any weather, for general use rather than everything for everybody. The customer names
  three functions: provide navigation services to users, operate the system (around the clock, including preparing,
  launching, placing, checking out and commissioning satellites) and maintain it (including replacing a failed
  satellite within a week). Operators and maintainers are outside the system; it serves them. Purchased power and
  communications are used with the system's own as backup. Quality targets: reliability for service guarantees,
  accuracy, redundancy, automation, maintainability, extensibility, long service life, and under 168 hours from the
  start of launch preparation to a new satellite transmitting. Constraints: international standards, COTS, transmission
  regulations, standard power and communications interfaces. Unknown: coverage area (so satellite count), numeric
  reliability and accuracy targets, failure handling.

## As restated

1. Users anywhere on earth, at any time and in any weather, can get their position from what the system broadcasts,
   with a receiver. Users are military and civilian, on land, at sea and in the air. (Ask → REQ-001)
2. The system serves navigation of the most general use, not every possible need. (Context: scope)
3. The system is operated around the clock, 24 hours a day, by operators who are outside the system. (Ask → REQ-002)
4. Operating includes getting a satellite into service: prepare, launch, place in its correct orbit, check out, then
   begin transmitting position information to users; under 168 hours from the start of launch preparation to the
   first transmission. (Ask → REQ-003)
5. When a satellite fails, a replacement can be launched and operational within a week of need. (Ask → REQ-004)
6. The system is maintained by maintainers who are outside the system; it should be easy to maintain, to keep
   maintenance costs down. (Ask → REQ-005)
7. Operation is extensively automated, to keep operating costs down. (Ask → REQ-002)
8. Purchased power is the primary supply; the ground-based parts can generate their own power as a backup. (Ask → REQ-006)
9. Purchased communications services are primary in some cases and a backup to the system's own communications in
   others. (Ask → REQ-007)
10. Reliability high enough to back adequate service guarantees, accuracy sufficient for current and future user
    needs, functional redundancy in critical capabilities. (Ask → REQ-008)
11. Extensible functionality, long service life especially for space-based elements, an architecture that evolves over
    time. (Ask → REQ-009)
12. Constraints: international standards; maximal COTS hardware and software; satellite transmissions comply with
    national and international regulations and treaties; power and communications interfaces follow existing
    standards. (Context: constraints, for `requirements`)
13. The atmosphere and space are the medium between ground and space assets; their state affects communication
    quality, and their use is regulated. (Context: external environment)
14. A small central team sets the architecture; most development is subcontracted. (Context)
15. Coverage area, and so the number of satellites, is not decided. (Open item)
16. Numeric reliability and accuracy targets are not given. (Open item)
17. Failure and exception handling is not specified. (Open item)

## To check

What the check of the brief found, most serious first. Nobody could be asked; each stays open.

1. **Possible: two start points for the replacement time.** "operational within a week of need" (item 5) and "less
   than 7 days (168 hours)" from "the start of launch preparation" (item 4). If "need" is the failure, the week must
   also hold detecting the failure and deciding to replace, so launch preparation would have less than 168 hours, and
   a prepared spare satellite and launcher would have to be waiting. Question: does the week run from the failure or
   from the start of launch preparation? → OPEN-004
2. **Vague: "adequate service guarantees", "sufficient accuracy", "affordable".** Nothing can be built or proved
   against them until numbers are given. → OPEN-002
3. **Assumed: operators and maintainers outside the system, but operation extensively automated.** The line between
   what the system decides alone and what an operator must confirm is not given. → OPEN-005
4. **Loose end: coverage area undecided**, so the constellation size, ground station sites and cost are open. → OPEN-001
5. **Gap: failure and exception handling unspecified**, though most real-time behaviour lies there. → OPEN-003
6. **Gap: who the users' receivers are and whether any service is restricted** (military and civilian users are both
   named; whether military users get a separate, protected signal is not said). → OPEN-006

At depth L step 3 asks for the domain's best practice with cited sources: no web search is approved, so only the
brief and general domain knowledge were used, marked as such where it shapes a record.

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| 1 Position anywhere, any time | Ask | REQ-001 | new product | `/vbench:product-discover` (depth L) | request filed |
| 3, 7 Operate around the clock, automated | Ask | REQ-002 | new product | `/vbench:product-discover` | request filed |
| 4 Satellite into service | Ask | REQ-003 | new product | `/vbench:product-discover` | request filed |
| 5 Replace a failed satellite | Ask | REQ-004 | new product | `/vbench:product-discover` | request filed |
| 6 Maintain the system | Ask | REQ-005 | new product | `/vbench:product-discover` | request filed |
| 8 Power | Ask | REQ-006 | new product | `/vbench:product-discover` | request filed |
| 9 Communications | Ask | REQ-007 | new product | `/vbench:product-discover` | request filed |
| 10 Reliability, accuracy, redundancy | Ask | REQ-008 | new product | `/vbench:product-discover` | request filed |
| 11 Extensible, long-lived | Ask | REQ-009 | new product | `/vbench:product-discover` | request filed |
| 2, 12, 13, 14 Scope, constraints, environment | Context | this note | context.md | `/vbench:requirements` | kept here |
| 15 Coverage area | Open item | OPEN-001 | | decide | filed |
| 16 Numeric targets | Open item | OPEN-002 | | decide | filed |
| 17 Failure handling | Open item | OPEN-003 | | decide | filed |
| Check 1 Replacement start point | Open item | OPEN-004 | REQ-003, REQ-004 | decide | filed |
| Check 3 Automation line | Open item | OPEN-005 | REQ-002 | decide | filed |
| Check 6 Restricted service | Open item | OPEN-006 | REQ-001 | decide | filed |
