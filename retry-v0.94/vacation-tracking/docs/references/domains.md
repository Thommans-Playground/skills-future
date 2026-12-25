# Domain references

How the same or similar industries model this project's domain. Read with VBench's own list in its
`reference/domains/README.md`; this file comes first. VBench lists no human-resources model, so these rows were added
from general knowledge. No link has been opened: every row is `unverified`.

| Domain | Reference | What it models | Link | Added by | Added | Status | Used in | Notes |
|---|---|---|---|---|---|---|---|---|
| Human resources | HR Open Standards (formerly HR-XML) | exchange formats for people, employment and absence between HR systems | link not checked | Claude | 2026-12-25 | unverified | staff, LeaveSummary | an exchange format: evidence for the boundary, mapped in an adapter |
| Human resources | SAP HCM time management (absence types and quotas) | absence records against yearly quotas per absence type | link not checked | Claude | 2026-12-25 | unverified | LeaveRequest, LeaveBalance, LeaveType | a vendor model; quotas are written by bookings there, counted here |
| Government (rules) | OMG DMN | decisions as tables of rules, kept apart from processes | link not checked | Claude | 2026-12-25 | unverified | leave-policy | listed in VBench's government page |
| Government (rules) | Rules as Code | legislation and policy written as code that can be tested | link not checked | Claude | 2026-12-25 | unverified | leave-policy | listed in VBench's government page |
