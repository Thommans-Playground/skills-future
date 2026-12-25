---
uid: 01a2adcd-6822-7ae5-8f4f-7ead2e84579c
type: architecture
service: control-centre (the five hexagon services behind the operator console)
contract: not written yet; the console technology is a choice still open
updated: 2026-12-25
status: draft
---

# Control centre: operations and errors

What the operator console may ask of the five services, and what each refusal means, so the console, the tests and
the use cases agree. One page for the five services while the console is one adapter; it splits per service when the
contracts are written. Data: [navigation](../data/navigation.md), [integrity](../data/integrity.md),
[constellation](../data/constellation.md), [ground](../data/ground.md), [operations](../data/operations.md).

## Operations

| Operation | Service and port | Use case step | Roles | Success | Idempotent? |
|---|---|---|---|---|---|
| `confirmRestore` | integrity, `MonitorSignal` | UC-003 step 7 | supervisor | alert Cleared | yes |
| `listSlotsAndSatellites`, `openCampaign`, `recordStep`, `abortCampaign` | constellation, `RunLaunchCampaign` | UC-004 steps 1 to 3, 3a | supervisor | the campaign and its clock | yes, by campaign ID |
| `runCheckoutTest`, `listCheckoutResults`, `declareOperational` | constellation, `CommissionSatellite` | UC-005 steps 1 to 4 | operator; supervisor declares | the result; the satellite Operational | yes |
| `setControlMode`, `sendRecoveryCommand`, `resolveAnomaly`, `declareFailed` | constellation, `HandleAnomaly` | UC-006 steps 4, 5, 7, 6a | operator; supervisor declares failed | the anomaly and satellite state | no: a command is sent once; resending needs a new request ID |
| `orderReplacement` | constellation, `ReplaceSatellite` | UC-007 step 3 | supervisor | the replacement campaign | yes, by proposal |
| `changeManoeuvre`, `approveManoeuvre`, `cancelManoeuvre` | constellation, `KeepStation` | UC-008 steps 3, 3a, 3b | operator plans and changes; supervisor approves | the manoeuvre and its notice | yes |
| `retireSatellite` | constellation, `RetireSatellite` | UC-009 step 1 | supervisor | the notice published; disposal planned | yes |
| `listWorkOrders`, `takeOutOfService`, `startRepair`, `returnToService`, `cancelWorkOrder` | ground, `RepairEquipment` | UC-012 steps 3 to 6, 2a, 3a | maintainer | the equipment and work order | yes |
| `startTakeover` | ground, `TakeOverControl` | UC-014 step 3 | supervisor at the standby centre | the centre TakingOver | yes |
| `acknowledge`, `resolve` | operations, `ManageAlerts` | UC-006 steps 3, 8 | operator, supervisor | the alert | yes |
| `receiveRelease`, `listReleases`, `approveRelease` | operations, `InstallRelease` | UC-013 steps 1, 3, 4 | maintainer receives; another supervisor, or an operator under delegation, approves | the release | yes |

## Errors

Each refusal reaches the console as a code and the operators' words. Each refusal names the acceptance criterion that proves it.

| Code | Status | When (the use case extension) | The user sees | Logged as | Criterion |
|---|---|---|---|---|---|
| `access.forbidden` | refused | the role may not do this | "Your role cannot do this." | warn, with person and action | AC-003-06, AC-004-09, AC-005-07, AC-006-08, AC-007-03, AC-008-08, AC-009-02, AC-012-11, AC-013-07, AC-014-06 |
| `message.rejected` | refused | upload of a Rejected message | "Message failed its check; it cannot be uploaded" | info | AC-002-06 |
| `integrity.still-out` | refused | confirm while the signal is still out of threshold | "The signal is still outside its threshold" | info | AC-003-08 |
| `campaign.slot-occupied` | refused | open a campaign for an occupied slot | "Slot is occupied" | info | AC-004-08 |
| `campaign.complete` | refused | abort a completed campaign | "The campaign is complete" | info | AC-004-15 |
| `satellite.checkout-incomplete` | refused | declare operational with a test not passed | "Checkout test <name> has not passed" | info | AC-005-04 |
| `satellite.not-stored` | refused | open a campaign for a satellite not in storage | "Satellite is not in storage" | info | AC-004-08 |
| `anomaly.resolved` | refused | declare failed on a resolved anomaly | "The anomaly is resolved; open a new one" | info | AC-006-14 |
| `manoeuvre.under-way` | refused | cancel during the burn | "The burn is under way" | info | AC-008-13 |
| `notice.expired` | refused | change an expired notice | "This notice has expired; publish a new one" | info | AC-008-15 |
| `equipment.test-failed` | refused | return a unit with a failed test | "Acceptance test failed; the unit stays under repair" | info | AC-012-08 |
| `equipment.no-twin` | refused | take a unit out while its twin is not ready | "Its twin is not ready to take over" | info | AC-012-05 |
| `centre.in-control` | refused | start a takeover while the other centre holds control | "The other centre still holds control" | info | AC-014-07 |
| `slot.satellite-present` | refused | release a slot its satellite has not left | slot stays Occupied; retiring the satellite is proposed | info | AC-007-05 |
| `satellite.manual-held` | refused | command a satellite held in manual mode by another operator | "Satellite 7 is held by <operator>" | info | AC-006-05 |
| `workorder.closed` | refused | cancel a closed work order | "The work order is closed" | info | AC-012-10 |
| `alert.resolved` | refused | acknowledge a resolved alert | "Alert already resolved" | info | AC-006-15 |
| `release.rejected` | refused | approve a release that failed verification | "The release failed verification" | info | AC-013-07 |
| `release.own` | refused | approve a release you prepared | "You prepared this release; another supervisor must approve it" | warn | AC-013-05 |
| `internal` | fault | anything unexpected | "Something went wrong. Try again." and the trace ID | error | none |

## Events it publishes

| Event | Topic | When | Version | Consumers |
|---|---|---|---|---|
| `integrity.alert_raised` | integrity | a breach is seen (FR-007) | 1 | Constellation, Navigation, Operations |
| `constellation.anomaly_detected` | constellation | telemetry out of limits (FR-018) | 1 | Navigation, Operations |
| `constellation.satellite_status_changed` | constellation | any satellite state or mode change (UC-005 step 5, UC-006 6a) | 1 | Navigation, Integrity |
| `navigation.message_rejected` | navigation | a message fails its check (FR-004) | 1 | Operations |
| `ground.fault_detected` | ground | power, link or equipment fault | 1 | Operations, Navigation |
