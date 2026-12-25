---
uid: 01a2abd3-8ff0-7d92-b5a9-04dc41712068
type: architecture
updated: 2026-12-25
status: approved
---

# Interfaces

Every connection, grouped by zone. Endpoint detail is in the [API page](api/vacation-tracking.md).

## Into the system: internet to edge

The application is intranet only; "internet" here is the company network.

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I1 | browser, in the portal | portal edge | HTTPS | HTML, JSON | the user, the portal's single sign-on session (protocol: OPEN-013) | no | every person's request |
| I2 | internal system | portal edge | HTTPS | JSON | the system, its service credential (scheme: OPEN-013) | no | leave summaries (UC-010) |

## Inside: layer to layer

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I3 | portal edge | vacation-tracking web and summary adapters | HTTP on the internal network | JSON | the session or credential, passed on and checked again | no | route to the service |
| I4 | each module's core | its `db` adapter | in process | aggregate | none: one process | yes: a mapper per aggregate | save and load |
| I5 | leave | leave-policy, staff, audit | in process | the ports' types | none: one process | no | the context map's edges |
| I6 | staff, leave outbox dispatcher | leave's event handler, e-mail sender | in process | `employee.changed` v1, `leave-request.status-changed` v1 | none: one process | no | react after commit |

## Out to providers: internal to external

| # | From | To | Protocol | Format | Who proves identity, how | Changes shape? | Why |
|---|---|---|---|---|---|---|---|
| I7 | staff `hr-feed` adapter | HrLegacySystem | not chosen (OPEN-013, OPEN-003) | legacy records | a service account | yes: `HrRecordTranslator` | employee changes, nightly |
| I8 | staff `portal-sso` adapter | PortalSignOn | not chosen (OPEN-013) | the portal's token | the application's registration with the portal | yes: token to `Actor` | who is signed in |
| I9 | leave `email` adapter | CompanyEmail via middleware | not chosen (OPEN-013) | e-mail message | a service account | yes: event to message | approval asks, status news, reminders |
| I10 | staff `alerts` adapter | operations alert channel | not chosen (OPEN-013) | alert | a service account | yes | NFR-010 |

## Checks

- Every row crossing a zone uses TLS where the existing middleware allows; I7, I9 and I10 wait for OPEN-013.
- Only an integration adapter calls outside, with a timeout of 10 seconds and three retries (assumed).

## Open questions

- OPEN-013: protocols and credentials of the existing middleware
