---
uid: 01a2ac40-da8f-79b2-82c5-dc0314f4ff58
type: architecture
updated: 2026-12-25
status: approved
---

# Design principles

| # | Principle | Because | Shows in |
|---|---|---|---|
| P1 | One hexagon per bounded context; the core imports no adapter | hardware and requirements will change (CTX-012); a new device touches only its adapter (NFR-016) | [hexagons](hexagons.md) |
| P2 | Existing equipment stays the vital safety layer; we ask it, never bypass it | reuse (NFR-015), the standards (CTX-009), OPEN-003 | `interlocking-link`, `onboard-link` |
| P3 | No single failure removes a capability: every service is a pair | NFR-010, NFR-011 | the redundancy mechanism |
| P4 | Fail safe: missing information is treated as danger | FR-029, RULE-006 | tracking's watchdog, protection |
| P5 | Off-the-shelf parts on existing standards; invent nothing | CTX-010, CTX-011 | Choices still open |
| P6 | Decided once: shared mechanisms, never per use case | many teams build it (CTX-013) | Shared mechanisms table |
