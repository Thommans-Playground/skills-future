---
context: leave-policy
kind: core
status: approved
---

# Leave policy

The company's and each site's leave rules, and the check that judges a request against them.

**Not responsible for:** the requests themselves (leave), or who works at which site (staff).

## Why this boundary

Rules change for policy reasons, on HR's schedule, and must be testable on their own: replaying last quarter's
requests through new rules is the plan's riskiest test. Rules as Code and DMN keep rules apart from the cases they
judge in the same way (unverified, see [domain references](../../references/domains.md)). It is core, not supporting:
"rules check each request instead of HR" is what sets this product apart (discovery).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [LeavePolicy](leave-policy.md) | aggregate-root | |
| [LeaveRule](leave-rule.md) | entity of LeavePolicy | Scheduled → InForce → Retired |
| [RulesCheck](rules-check.md) | domain-service | |
| [RuleBreach](rule-breach.md) | value-object | |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| rules check | call | leave |
| award limit | query | leave |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| audit | the activity log | conformist | rule changes are logged |

## Model

```mermaid
classDiagram
  direction LR
  class LeavePolicy { <<aggregate-root>> }
  LeavePolicy "1" *-- "0..*" LeaveRule : holds
  RulesCheck ..> LeavePolicy : reads
  RulesCheck --> RuleBreach : returns
```

## Rules

[RULE-009](RULE-009-rules-in-force-on-submit.md).

## Built as

Data: [leave policy data](../../architecture/data/leave-policy.md). Endpoints: [vacation-tracking API](../../architecture/api/vacation-tracking.md). Hexagon: [leave-policy](../../architecture/hexagons.md#leave-policy).
