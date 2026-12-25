---
context: audit
kind: generic
status: approved
---

# Audit

The activity log: one entry for every change, kept as written, searched by HR and system administrators.

**Not responsible for:** technical logs of the running system, which system administrators keep apart.

## Why this boundary

Every context logs the same way, and only HR and administrators read it. An append-only audit trail is common
practice; it has nothing specific to leave, so it is generic.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [ActivityLogEntry](activity-log-entry.md) | aggregate-root | |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| append an entry | call | leave, leave-policy, staff |
| search entries | query | HR clerks and system administrators |

## What it depends on

Nothing.

## Rules

[RULE-008](RULE-008-every-change-logged.md).

## Built as

Data: [audit data](../../architecture/data/audit.md). Endpoints: [vacation-tracking API](../../architecture/api/vacation-tracking.md). Hexagon: [audit](../../architecture/hexagons.md#audit).
