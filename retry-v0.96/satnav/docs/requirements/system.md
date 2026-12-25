# System-wide requirements

Qualities every feature must meet. A quality of one feature belongs in the NFR table of its capability file. Numbers
marked **(assumed)** are suggestions, not given by the customer; each has an open item.

| ID | Quality | Fit criterion | How to check | Priority | Why, and who asked | Status |
|---|---|---|---|---|---|---|
| NFR-007 | Service availability | At least 4 usable satellites are in view above 5° elevation at 99.5% of the time at every point of the coverage area (assumed, OPEN-002) | constellation simulation over a repeat cycle; then monitoring-station records over 30 days | Must | REQ-008, REQ-001; CTX-002, CTX-003 | Draft |
| NFR-008 | Functional redundancy | No single failure of a control centre, uplink station, monitoring station, power supply or communications link stops the navigation service | failure modes analysis, then a failover test of each | Must | REQ-008 | Draft |
| NFR-009 | Around-the-clock control | The control capability is available 99.9% of each month, with no planned downtime (assumed, OPEN-002) | control-centre logs, monthly | Must | REQ-002; CTX-004 | Draft |
| NFR-010 | Automation | The upload cycle, signal monitoring and power and link failover complete with no operator action in a simulated week with no anomalies | simulated week, counting operator actions on routine work: 0 | Must | REQ-002 | Draft |
| NFR-011 | Transmission compliance | Every satellite transmits only in its allocated bands, within its allocated power | conformance test against the frequency filing, before each satellite is commissioned | Must | CTX-012 | Draft |
| NFR-012 | Standard interfaces | The signal and navigation message are published in an interface control document; power and communications interfaces follow their services' standards | design review against the named standards | Must | CTX-010, CTX-013 | Draft |
| NFR-013 | Off-the-shelf first | Every ground hardware and software part is commercial off-the-shelf unless a decision record says why not | review of the parts list against the decision records | Should | CTX-011 | Draft |
| NFR-014 | Extensible service | A new signal or message type can be added without making any existing receiver lose its position | compatibility test with receivers built to the previous interface control document | Should | REQ-009 | Draft |
| NFR-015 | Long service life | Each satellite is designed for at least 12 years in orbit (assumed, OPEN-010) | satellite design review; reliability analysis | Should | REQ-009, CTX-003 | Draft |
| NFR-016 | Command security | Every command and upload to a satellite is authenticated; an unauthenticated one is rejected by the satellite | penetration test of the uplink; on-board rejection test | Must | REQ-002; security score 3 | Draft |
| NFR-017 | Audit trail | Every command, upload and operator decision is kept with who, when and why for the life of the system | audit sample of 50 records each quarter: all three fields present | Must | REQ-002 | Draft |
| NFR-018 | Ground data backup | Operational data (orbits, clocks, configuration, logs) lost at most 5 minutes old when a control centre is lost (assumed) | takeover rehearsal: compare the last record at each centre | Must | REQ-008, CTX-005 | Draft |
