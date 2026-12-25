---
context: operations
kind: generic
status: approved
---

# Operations

Runs the nodes in active and standby pairs, watches their health, backs up and restores, keeps the logs.

**Not responsible for:** Any rail concept.

## Why this boundary

Generic to any distributed system; no rail word belongs here.

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Node](node.md) | aggregate-root | Active → Standby → Failed → OutOfService |
| [LogEntry](log-entry.md) | aggregate-root |  |
| [Backup](backup.md) | aggregate-root |  |
| [NodeFailed](node-failed.md) | domain-event |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `operations.NodeHealth` | query | operator console |
| `NodeFailed` | event | operator console |

## Model

```mermaid
classDiagram
  direction LR
  class Node {
    <<aggregate-root>>
  }
  class LogEntry {
    <<aggregate-root>>
  }
  class Backup {
    <<aggregate-root>>
  }
  Node "1" --> "1" Node : is paired with
  LogEntry "0..*" --> "0..1" Node : concerns
  Backup "0..*" --> "1" Node : is taken from
```

## Built as

Its own service, `operations`, an active and standby pair: [hexagon](../../architecture/hexagons.md), [data](../../architecture/data/operations.md), [operations](../../architecture/api/operations.md).

## Rules

- [RULE-015](RULE-015-log-is-append-only.md): The log is never changed
- [RULE-014](RULE-014-standby-takes-over-without-loss.md): The standby takes over without loss
