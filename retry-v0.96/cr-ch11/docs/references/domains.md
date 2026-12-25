# Domain references

How the same or similar industries model this project's domain. Read with VBench's own list in
`${CLAUDE_PLUGIN_ROOT}/reference/domains/README.md`; this file comes first. VBench lists no weather or sensing model,
so these were added from knowledge; no link has been opened.

| Domain | Reference | What it models | Link | Added by | Added | Status | Used in | Notes |
|---|---|---|---|---|---|---|---|---|
| Sensing and observation | W3C/OGC SOSA and SSN ontology | Sensor, Observation, ObservableProperty, Platform, Actuator | not checked | Claude | 2026-12-25 | unverified | ontology/weather | Sensor, Reading and MeasurementKind follow it |
| Sensing and observation | OGC Observations and Measurements (ISO 19156) | An observation's result, phenomenon time, observed property and procedure | not checked | Claude | 2026-12-25 | unverified | ontology/weather | Reading follows it |
| Meteorology | WMO WIGOS Metadata Standard | Station, instrument and calibration metadata for observing stations | not checked | Claude | 2026-12-25 | unverified | ontology/weather | Calibration kept with the Sensor, as WIGOS keeps it with the instrument |
