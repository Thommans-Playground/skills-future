---
id: RULE-005
name: One campaign per satellite and slot
context: constellation
status: draft
statement: "A launch campaign is opened only for a stored satellite and a vacant slot, and a satellite or slot has at most one open campaign."
applies_to: [LaunchCampaign, Satellite, OrbitalSlot]
satisfies: [FR-011]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-005: One campaign per satellite and slot

A launch campaign is opened only for a stored satellite and a vacant slot, and a satellite or slot has at most one open campaign. Two campaigns for one slot would put two satellites in the same place.
