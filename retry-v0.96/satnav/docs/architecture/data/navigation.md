---
uid: 01a2adcd-6823-72f8-a207-e9d830818c21
type: architecture
context: navigation
service: navigation
database: not chosen (Choices still open in hexagons.md)
updated: 2026-12-25
status: draft
---

# Navigation: data

How this context keeps its data. What the words mean is in the [ontology](../../ontology/navigation/README.md); this page says how they are stored. Only this context reads or writes these tables. Diagram: [data model](diagrams/navigation.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `nav_` | the context can move out with its tables |
| D2 | Keys are made by the application before the row is saved. | UUID v7 `id`; satellite numbers and issue of data as separate unique columns | a row has its ID before it is saved |
| D3 | Across contexts, keep only the other row's ID, with no foreign key. | satellite, slot and site IDs held by identity | contexts stay separable |
| D8 | The store holds the truth, replicated to the standby centre. | NFR-018 | one place to back up and restore |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | | who changed what |
| D11 | Time is UTC, with time zone. | system time offset kept apart (SystemTime) | no daylight-saving gaps |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `nav_navigation_message` | `NavigationMessage` | `id` | no | unknown | internal |
| `nav_service_notice` | `ServiceNotice` | `id` | no | unknown | internal |

## Columns

### `nav_navigation_message`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `satellite` | Satellite id | no | | no |
| `issue_of_data` | integer | no | | no |
| `valid_from` | time | no | | no |
| `valid_until` | time | no | | no |
| `orbit_clock` | OrbitClockSolution | no | | no |
| `system_time` | SystemTime | no | | no |
| `health` | usable | unusable | no | | no |
| `status` | text | no | one of the states of [NavigationMessage](../../ontology/navigation/navigation-message.md): `Computed`, `Checked`, `Rejected`, `Uploaded`, `Broadcasting`, `Superseded`, `Expired` | no |

### `nav_service_notice`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `satellites` | list of Satellite id | no | | no |
| `outage_start` | time | no | | no |
| `outage_end` | time | no | | no |
| `reason` | text | no | | no |
| `published_at` | time | no | | no |
| `status` | text | no | one of the states of [ServiceNotice](../../ontology/navigation/service-notice.md): `Published`, `Cancelled`, `Expired` | no |

