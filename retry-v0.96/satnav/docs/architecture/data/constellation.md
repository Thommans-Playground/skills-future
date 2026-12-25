---
uid: 01a2adcd-6822-79b4-805f-b51c289d628b
type: architecture
context: constellation
service: constellation
database: not chosen (Choices still open in hexagons.md)
updated: 2026-12-25
status: draft
---

# Constellation: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/constellation/README.md); this page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/constellation.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `con_` | the context can move out with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id`; satellite numbers and issue of data as separate unique columns | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | satellite, slot and site IDs held by identity | contexts stay separable |
| D8 | The store holds the truth, replicated to the standby centre. | NFR-018 | one place to back up and restore |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, with time zone. | system time offset kept apart (SystemTime) | no daylight-saving gaps |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `con_satellite` | `Satellite` | `id` | no | unknown | internal |
| `con_orbital_slot` | `OrbitalSlot` | `id` | no | unknown | internal |
| `con_launch_campaign` | `LaunchCampaign` | `id` | no | unknown | internal |
| `con_anomaly` | `Anomaly` | `id` | no | unknown | internal |
| `con_manoeuvre` | `Manoeuvre` | `id` | no | unknown | internal |
| `con_preparation_step` | `PreparationStep` | `id` | no | unknown | internal |
| `con_checkout_test` | `CheckoutTest` | `id` | no | unknown | internal |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `con_preparation_step.launch_campaign_id` | `con_launch_campaign` | foreign key | it cannot live without its LaunchCampaign |
| `con_checkout_test.satellite_id` | `con_satellite` | foreign key | it cannot live without its Satellite |

## Columns

### `con_satellite`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `slot` | OrbitalSlot id | yes | | no |
| `control_mode` | automatic | manual | no | | no |
| `launched_at` | time | yes | | no |
| `design_life_ends` | date | yes | | no |
| `status` | text | no | one of the states of [Satellite](../../ontology/constellation/satellite.md): `Stored`, `InPreparation`, `Launched`, `Lost`, `Placing`, `InCheckout`, `Operational`, `Unusable`, `Failed`, `Retired` | no |

### `con_orbital_slot`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `plane` | plane id | no | | no |
| `position` | angle in plane | no | | no |
| `tolerance` | box in km | no | | no |
| `status` | text | no | one of the states of [OrbitalSlot](../../ontology/constellation/orbital-slot.md): `Vacant`, `Reserved`, `Occupied` | no |

### `con_launch_campaign`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `satellite` | Satellite id | no | | no |
| `slot` | OrbitalSlot id | no | | no |
| `clock_started_at` | time | no | | no |
| `deadline` | time | no | | no |
| `warning_at` | time | no | | no |
| `reason` | new | replacement | no | | no |
| `replaces` | Satellite id | yes | | no |
| `status` | text | no | one of the states of [LaunchCampaign](../../ontology/constellation/launch-campaign.md): `Preparing`, `Launched`, `Completed`, `Failed`, `Aborted` | no |

### `con_anomaly`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `satellite` | Satellite id | no | | no |
| `detected_at` | time | no | | no |
| `parameter` | telemetry name | no | | no |
| `value` | number | no | | no |
| `limits` | range | no | | no |
| `diagnosis` | text | yes | | no |
| `status` | text | no | one of the states of [Anomaly](../../ontology/constellation/anomaly.md): `Detected`, `Recovering`, `Resolved`, `Unrecoverable` | no |

### `con_manoeuvre`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `satellite` | Satellite id | no | | no |
| `purpose` | placement | station-keeping | disposal | no | | no |
| `burn_at` | time | no | | no |
| `delta_v` | m/s | no | | no |
| `window` | time range | no | | no |
| `status` | text | no | one of the states of [Manoeuvre](../../ontology/constellation/manoeuvre.md): `Planned`, `Approved`, `Executing`, `Completed`, `Cancelled`, `Failed` | no |

### `con_preparation_step`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `name` | text | no | | no |
| `completed_at` | time | yes | | no |
| `recorded_by` | person | yes | | yes |

### `con_checkout_test`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `name` | text | no | | no |
| `result` | not run | passed | failed | no | | no |
| `run_at` | time | yes | | no |

