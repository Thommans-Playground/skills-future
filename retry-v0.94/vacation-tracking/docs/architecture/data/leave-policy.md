---
uid: 01a2abd3-8fee-7350-8ff5-37cf9be7c543
type: architecture
context: leave-policy
service: vacation-tracking
database: not chosen (OPEN-013)
updated: 2026-12-25
status: approved
---

# Leave policy: data

How the leave-policy context keeps its rules. Words: [ontology](../../ontology/leave-policy/README.md). Diagram:
[data model](diagrams/leave-policy.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each table belongs to one context. | tables prefixed `lp_` | |
| D2 | Keys are made by the application. | UUID v7 `id` | a refusal can name its rule |
| D6 | A finished record is written once. | a rule in force is never updated: it is retired and a new one added | old refusals stay explainable (RULE-009) |
| D9 | Deletion | none: rules are retired, never deleted | |
| D10 | Every table has `created_at`, `created_by`, `updated_at`, `updated_by`. | all | |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `lp_leave_policy` | `LeavePolicy` | `id` | no | a few | internal |
| `lp_leave_rule` | `LeaveRule` | `id` | no, until in force | a few | internal |

## Links between tables

| From | To | Kind | Why |
|---|---|---|---|
| `lp_leave_rule.policy_id` | `lp_leave_policy` | foreign key | a rule cannot live without its policy |

## Columns

### `lp_leave_policy`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `scope` | text | no | `company`, `site`; one company policy, one per site | no |
| `site_code` | text | yes | set when scope is `site` | no |
| `version` | integer | no | optimistic lock | no |

### `lp_leave_rule`

| Column | Type | Null? | Rule | Personal? |
|---|---|---|---|---|
| `id` | uuid | no | | no |
| `policy_id` | uuid | no | foreign key | no |
| `kind` | text | no | `yearly entitlement`, `lowest balance`, `notice`, `most days in one request`, `closed period`, `award limit` | no |
| `leave_type` | text | yes | null means all leave types | no |
| `rule_values` | json | no | checked per kind on save | no |
| `plain_words` | text | no | shown when it refuses (FR-003) | no |
| `in_force_from` | date | no | | no |
| `retired_from` | date | yes | | no |
| `status` | text | no | one of the states of [LeaveRule](../../ontology/leave-policy/leave-rule.md): `Scheduled`, `InForce`, `Retired` | no |

## Guards against doing it twice

| Constraint | Guards against | Use case |
|---|---|---|
| `UNIQUE(scope, site_code)` on `lp_leave_policy` | two policies for one site | UC-007 |

## Indexes worth knowing

| Index | Serves |
|---|---|
| `lp_leave_rule (policy_id, status, in_force_from)` | the rules check (NFR-002) |
