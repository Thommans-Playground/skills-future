---
name: Region
context: railway
type: aggregate-root
status: approved
definition: "An area of the railway whose traffic one set of dispatchers runs and one traffic plan covers."
aliases: []
not_to_be_confused_with: []
relations:
  - { verb: "contains", to: TrackSection, from_count: "1", to_count: "1..*", kind: composition }
attributes:
  - { name: regionId, type: "id", required: true }
  - { name: name, type: "text", required: true }
sources: [FR-001, FR-010, FR-011]
open_questions:
  - "OPEN-008: whether one dispatcher may run more than one region"
life_out: [see, change, remove]
---

# Region

An area of the railway whose traffic one set of dispatchers runs and one traffic plan covers. Regions decide who is told: every alert goes to the dispatchers of the train's region (RULE-008).

Rules: RULE-008.

**Out of its life here:** see, change, remove, because regions are set up with the network layout, which no requirement asks this system to manage (assumed).

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | It has its own identity and holds its track sections together, so a section's region is always known. | value-object: a region is named, planned and staffed for years | RailTopoModel (UIC IRS 30100), railML 3 infrastructure |
| Aggregate root | Region | It is its own root: what must stay consistent is inside it. | | RailTopoModel (UIC IRS 30100), railML 3 infrastructure |

The industry model is named from knowledge and not yet opened: see [domain references](../../references/domains.md).

## Built as

Stored in table `rw_region` of the [railway data](../../architecture/data/railway.md); served by the [railway-service API](../../architecture/api/railway-service.md).
