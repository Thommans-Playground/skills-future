---
uid: 01a2adcd-6823-7cc3-9441-3304ea44a2f3
type: architecture
context: ground
service: ground
database: not chosen (Choices still open in hexagons.md)
updated: 2026-12-25
status: draft
---

# Ground: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/ground/README.md); this page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/ground.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `gnd_` | the context can move out with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id`; satellite numbers and issue of data as separate unique columns | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | satellite, slot and site IDs held by identity | contexts stay separable |
| D8 | The store holds the truth, replicated to the standby centre. | NFR-018 | one place to back up and restore |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, with time zone. | system time offset kept apart (SystemTime) | no daylight-saving gaps |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `gnd_ground_site` | `GroundSite` | `id` | no | unknown | internal |
| `gnd_ground_equipment` | `GroundEquipment` | `id` | no | unknown | internal |
| `gnd_communication_link` | `CommunicationLink` | `id` | no | unknown | internal |
| `gnd_control_centre` | `ControlCentre` | `id` | no | unknown | internal |
| `gnd_work_order` | `WorkOrder` | `id` | no | unknown | internal |

## Columns

### `gnd_ground_site`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `name` | text | no | | no |
| `kind` | control centre | monitoring | uplink | no | | no |
| `backup_fuel_hours` | hours | no | | no |
| `status` | text | no | one of the states of [GroundSite](../../ontology/ground/ground-site.md): `OnPurchasedPower`, `OnBackupPower`, `Unpowered` | no |

### `gnd_ground_equipment`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `site` | GroundSite id | no | | no |
| `kind` | text | no | | no |
| `redundant_with` | GroundEquipment id | yes | | no |
| `software` | release version | yes | | no |
| `status` | text | no | one of the states of [GroundEquipment](../../ontology/ground/ground-equipment.md): `InService`, `Standby`, `OutOfService`, `UnderRepair` | no |

### `gnd_communication_link`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `from` | GroundSite id | no | | no |
| `to` | GroundSite id or Satellite id | no | | no |
| `primary_path` | own | purchased | no | | no |
| `backup_path` | own | purchased | no | | no |
| `status` | text | no | one of the states of [CommunicationLink](../../ontology/ground/communication-link.md): `OnPrimary`, `OnBackup`, `Down` | no |

### `gnd_control_centre`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `site` | GroundSite id | no | | no |
| `data_in_step_until` | time | no | | no |
| `status` | text | no | one of the states of [ControlCentre](../../ontology/ground/control-centre.md): `Prime`, `Standby`, `TakingOver`, `Lost` | no |

### `gnd_work_order`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `equipment` | GroundEquipment id | no | | no |
| `fault` | text | no | | no |
| `opened_at` | time | no | | no |
| `maintainer` | person | yes | | yes |
| `closed_at` | time | yes | | no |
| `status` | text | no | one of the states of [WorkOrder](../../ontology/ground/work-order.md): `Open`, `InProgress`, `Closed`, `Cancelled` | no |

