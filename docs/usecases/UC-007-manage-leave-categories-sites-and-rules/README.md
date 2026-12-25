---
id: UC-007
uid: 01a2ab13-3fe5-7bd4-a882-b1a425c00418
type: usecase
title: Manage leave categories, sites and rules
level: user-goal
actor: HR clerk
secondary_actors: []
contexts: [leave]
concepts: [LeaveCategory, Site, Rule]
extends:
needs: [UC-009]
requirement: [REQ-002]
realises: [FR-016]
status: approved
---

# UC-007: Manage leave categories, sites and rules

## Goal

HR keeps the leave categories, sites and the rules that check requests up to date.

**Trigger:** policy changes, or a new site opens.

## Preconditions

- The person is an HR clerk.

## Analysis

LeaveCategory, Site, Rule, as the [ontology](../../ontology/README.md) names them. Diagrams:
[analysis class diagram](diagrams/uc-007-analysis-class.puml) · [robustness](diagrams/uc-007-robustness.puml)

### System operations

| Operation | Step | Preconditions | Postconditions | Proves |
|---|---|---|---|---|
| `saveRule(owner, rule)` | 1, 2, 3, 2a | the person is an HR clerk | the category or site holds the rule; logged; no explanation: nothing changes | AC-007-01, AC-007-02 |
| `addSite(name)` | 1a | the person is an HR clerk | a Site is made with no rules; logged | AC-007-03 |

## Design

In the leave hexagon ([hexagons](../../architecture/hexagons.md)). Diagrams:
[design sequence](diagrams/uc-007-design-sequence.puml) · [design class diagram](diagrams/uc-007-design-class.puml)

### Responsibilities

| Responsibility | Given to | Part | Pattern | Why |
|---|---|---|---|---|
| receive `saveRule`, `addSite` | ManageRulesService | application | controller | the use case's one entry point behind `leave.ManageRules` |
| sign-in | leave.Identity | port | mechanism: sign-in | decided once in the hexagons page |
| keeping | leave.Rules | port | mechanism: keeping | decided once in the hexagons page |
| `putRule(rule)` | LeaveCategory | domain | information expert | it holds the state the step changes or reads |
| logging | leave.AuditLog | port | mechanism: logging | decided once in the hexagons page |
| `create(name)` | Site | domain | creator | it holds the state the step changes or reads |

### Design notes

| Question | Answer |
|---|---|
| What is locked, and for how long? | one request, and its balance when it changes, for one save |
| How consistent is it? | one transaction for the change, its log entry and its outbox event (shared mechanisms: keeping, logging, telling people) |
| What if a part crashes mid-way? | nothing half-saved; an e-mail not yet sent goes when the sender runs again |
| What does the actor see while waiting? | nothing worth noting: each step is quick |
| What does it cost? | nothing worth noting |
| Pattern and decision | transactional outbox; technology waits for OPEN-007 |

## Main success scenario

1. The clerk opens a leave category or a site.
2. The clerk adds or changes a rule, with its explanation.
3. The system saves it; requests from now on are checked by it; the change is logged.

## The flow at a glance

Artifacts: [sequence diagram](diagrams/uc-007-sequence.puml) · [use case overview](../diagrams/use-cases.puml)

```mermaid
flowchart TD
  S1["1. The clerk opens a leave category or a si"] --> S2
  S2["2. The clerk adds or changes a rule, with i"] --> S3
  S3["3. The system saves it; requests from now o"]
```

## Extensions

- **2a.** A rule has no explanation: the system asks for one, since a refusal must say why.
- **1a.** The clerk adds a category or site: the system saves it with no rules yet.

## Postconditions

- On success: the rules apply to every new request.
- On any failure: the rules are as they were.

## Business rules

- none.

## Acceptance criteria

In [UC-007.feature](UC-007.feature).

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Approve this use case? | yes | yes (approved with the ontology and hexagons) |
