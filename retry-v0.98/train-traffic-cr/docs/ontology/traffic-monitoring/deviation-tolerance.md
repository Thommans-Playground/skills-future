---
name: DeviationTolerance
context: traffic-monitoring
type: value-object
status: approved
definition: "How far a train may be from its route's planned position before the dispatcher is alerted, set per region."
aliases: []
not_to_be_confused_with: []
relations: []
attributes:
  - { name: region, type: "region id", required: true }
  - { name: distance, type: "yards", required: true }
  - { name: time, type: "seconds", required: true }
sources: [FR-011]
open_questions:
  - "OPEN-013: the tolerance"
---

# DeviationTolerance

How far a train may be from its route's planned position before the dispatcher is alerted, set per region.

Rules: RULE-009.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | value-object | A setting defined by its values. | — | VBench only |

## Built as

Stored in table `tm_deviation_tolerance` of the [traffic-monitoring data](../../architecture/data/traffic-monitoring.md); served by the [monitoring-service API](../../architecture/api/monitoring-service.md).
