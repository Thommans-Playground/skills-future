---
name: LeavePolicy
context: leave-policy
type: aggregate-root
status: approved
definition: "The leave rules of the whole company or of one site, kept by HR, each rule with the date it takes effect."
aliases: [policy, site policy]
relations:
  - { verb: holds, to: LeaveRule, from_count: "1", to_count: "0..*", kind: composition }
  - { verb: applies at, to: Site, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: scope, type: "company | site", required: true }
  - { name: site, type: Site, required: false }
  - { name: version, type: integer, required: true }
sources: [FR-002, FR-019, FR-020]
open_questions:
  - "OPEN-007: who keeps the leave rules, and when a change applies"
---

# LeavePolicy

One company policy and one per site. A site's rule of the same kind takes the place of the company's; a site with no
rule of a kind uses the company's. This is how "without having to know company or local site leave policy" becomes
something a machine checks.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | HR changes it on its own; requests only read it | rules hard-coded: the brief asks for flexible rules HR can change | OMG DMN decision tables and Rules as Code (from VBench's government models), unverified |
| Aggregate root | LeavePolicy per scope | two rules of one site must not contradict each other after a save | one aggregate per rule: a contradiction between two rules could be saved | DMN: one decision table per decision, unverified |
| Context | its own, apart from leave | the rules change for policy reasons, on HR's schedule, not with requests | inside the leave context: every rule change would touch the request code | Rules as Code: rules kept apart from the cases they judge, unverified |

## Built as

Stored in table `lp_leave_policy` of the [leave-policy data](../../architecture/data/leave-policy.md); served by the [vacation-tracking API](../../architecture/api/vacation-tracking.md).

## Lifecycle

A policy has no lifecycle of its own: its rules do (LeaveRule).
