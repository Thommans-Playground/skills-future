---
updated: 2026-12-25
status: approved
---

# Who may do what

One matrix for the station. Read with [context](context.md) for the actors. The station has no sign-in: it cannot tell
the two roles apart, so every cell is open to whoever is at the keypad (CTX-001). OPEN-011 asks whether the
maintainer's actions should be guarded.

## Roles

| Role | Who holds it | How they get it | How the system knows | From |
|---|---|---|---|---|
| Weather watcher | anyone who reads the display or presses keys | standing at the station | it does not | REQ-002, REQ-003 |
| Maintainer | the person who installs, calibrates and repairs the station; may be the same person as a watcher | by looking after it | it does not | REQ-004, REQ-010 |

One person may hold both roles. Nobody acts for anyone else: there is nothing personal to delegate.

## What each role may do

| Use case or action | Weather watcher | Maintainer | Criterion |
|---|---|---|---|
| Read the display | all | all | in the use case |
| Look up a 24-hour high or low | all | all | in the use case |
| Choose units | all | all | in the use case |
| Calibrate a sensor, clear a calibration | all (unguarded, OPEN-011) | all | in the use case |
| Set the time and date | all (unguarded, OPEN-011) | all | in the use case |

## Refusals

- None: no action is refused for who is pressing. A key that means nothing in the current mode is ignored.

## Open questions

- OPEN-011: should calibrating and setting the clock be guarded
