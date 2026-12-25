# Domain references

How the same or similar industries model this project's domain. Read with VBench's own list; VBench has no rail page,
so every row here was added by Claude from general knowledge and none has been opened.

| Domain | Reference | What it models | Link | Added by | Added | Status | Used in | Notes |
|---|---|---|---|---|---|---|---|---|
| Rail | UIC RailTopoModel and railML (infrastructure, timetable) | network topology as net elements and their connections; timetables and train parts | link not checked | Claude | 2026-12-25 | unverified | network, planning | TrackSection, PlannedService |
| Rail | ERTMS/ETCS (UNISIG subsets) | train position reports, movement authorities, braking curves, onboard and trackside units | link not checked | Claude | 2026-12-25 | unverified | tracking, protection, planning | TrainPosition, SafeSeparation, TrainRoute |
| Rail | EULYNX | standard interfaces between interlockings and field elements | link not checked | Claude | 2026-12-25 | unverified | network | Interlocking kept external |
| Rail | TAF and TAP TSI (EU telematics) | path requests and train running information exchanged between operators | link not checked | Claude | 2026-12-25 | unverified | interchange, planning | TrainHandover |
| Condition monitoring | ISO 13374 and MIMOSA OSA-CBM | data acquisition, health assessment, prognostics, maintenance events | link not checked | Claude | 2026-12-25 | unverified | train-health | MonitoredUnit, FailurePrediction |
| Rail safety | CENELEC EN 50126, 50128, 50129 | the safety lifecycle and integrity levels for railway systems | link not checked | Claude | 2026-12-25 | unverified | protection, NFR-009 | a candidate answer to OPEN-001, not settled |
| Payroll | Payroll packages' employee, time and pay-run model; time and attendance clock records | staff pay details, duties, pay runs, payslips | link not checked | Claude | 2026-12-25 | unverified | payroll | StaffMember, CrewDuty, PayRun, Payslip |
| Payments | ISO 20022 pain.001 and pain.002 | credit transfer instructions to a bank and their status reports | link not checked | Claude | 2026-12-25 | unverified | payroll | Bank, PayRunReleased; a candidate for OPEN-023, not settled |
