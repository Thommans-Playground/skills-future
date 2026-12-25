---
uid: 01a2ac40-da8f-7b18-9685-a84cb24d69f0
type: architecture
updated: 2026-12-25
status: draft
system: Train traffic management system
release: none yet
---

# Train traffic management system: solution architecture

Plans, routes, tracks and protects every train, and watches each train's health, across many cooperating computers;
since [CR-001](../changes/CR-001-payroll.md), also pays the operator's staff, apart from every safety function.
Context: [system context](../requirements/context.md). Principles: [design principles](principles.md). Hexagons and
shared mechanisms: [hexagons](hexagons.md).

### Built and not built

| Part | Designed | Built | State | Why not further |
|---|---|---|---|---|
| Eight services, one per hexagon | yes, to the ports | no | designed only | no use case approved; no adapter technology chosen; payroll's use cases are draft |
| Device, console and neighbour adapters | named | no | designed only | Choices still open on the hexagons page |

## Decisions at a glance

None recorded. The choices a reviewer would ask about are open, and `/vbench:adr` was not started for them:

| Area | Options | Proposed | Why, in one line |
|---|---|---|---|
| logical | one service per context; fewer services | one per context | separate safety case, time budgets and subcontracted teams (CTX-013) |
| logical | active and standby pairs; active-active | active and standby | simplest scheme that meets FR-039 and NFR-007 with off-the-shelf parts (OPEN-004) |
| physical | messaging middleware, store, graphics | not chosen | each waits for the customer's off-the-shelf choices (CTX-010) |
| logical | payroll as a hexagon here; an off-the-shelf payroll beside the system | a hexagon here, in its own zone | as the change request asks; the alternative is open (OPEN-019) |

## Logical view

### Tiers and zones

```mermaid
flowchart LR
  subgraph CC["Control centre zone"]
    DC["Dispatcher console"]; PC["Planner console"]; OC["Operator console"]
    PL["planning"]; NW["network"]; PR["protection"]; OPS["operations"]
  end
  subgraph DP["Depot zone"]
    MC["Maintenance console"]; TH["train-health"]
  end
  subgraph FD["Field zone (existing equipment)"]
    IL["Interlockings"]; WD["Wayside detectors"]
  end
  subgraph TR["Train zone (existing equipment)"]
    OB["Onboard computer"]
  end
  subgraph BZ["Boundary zone"]
    IX["interchange"]; NB["Neighbour systems"]
  end
  subgraph OF["Office zone"]
    PYC["Payroll console"]; PY["payroll"]
  end
  CT["Crew terminals"]
  BK["Bank"]
  TK["tracking"]
  GPS["Navstar GPS"]
  DC --> PL & NW & PR
  PC --> PL
  OC --> OPS
  MC --> TH
  OB <--> TK & PR & TH & PL
  WD --> TK
  IL <--> NW & PL
  GPS --> TK
  IX <--> NB
  PYC --> PY
  CT --> PY
  PY -. "is train known? (never waited on)" .-> TK
  PY <--> BK
```

| Field | Control centre | Depot | Field and train | Boundary | Office |
|---|---|---|---|---|---|
| **Purpose** | plan, route, protect, run | maintenance | existing devices | neighbours | payroll |
| **Parts** | planning, network, protection, operations, tracking; consoles | train-health; console | interlockings, detectors, onboard computers | interchange | payroll; payroll console; crew terminals at depots and stations |
| **Accepts from** | signed-in staff; the other zones' services | signed-in crews | authenticated commands only (NFR-017) | authenticated neighbours | signed-in payroll clerks and train crew; the bank, authenticated |
| **Boundary** | staff sign-in; region control (RULE-004) | sign-in | device adapters sign and verify | neighbour adapter translates and verifies | sign-in; no rail service calls in; one rate-limited read out to tracking (NFR-019) |

### Two flows that show how parts talk

| Flow | Kind | Path |
|---|---|---|
| A train's position reaches protection | event | onboard computer, GPS, detector → tracking adapters → `tracking.ReportFix` → `PositionUpdated` → protection, train-health, interchange, display |
| A dispatcher stops a train | request and reply, then event | dispatcher console → `protection.OrderTrain` → `network.Control` → `protection.Onboard` → onboard computer; `operations.Log` |
| A crew member signs on duty | request and reply | crew terminal → `payroll.Duty` → `tracking.Positions` (timeout; flag on no answer) → `payroll.DutyStore`; `operations.Log` |

### Domain

Contexts, concepts, events and the context map: [ontology](../ontology/README.md).

## Process view

What runs at the same time: tracking's fusion for every train once a second (NFR-002); protection's prediction cycle
(NFR-004); train-health's sensor reading once a second (NFR-006) and re-prediction; tracking's watchdog timer; node
heartbeats; payroll's duty watch and pay runs, on payroll's own nodes (NFR-019); and people at consoles. Every connection: [interfaces](interfaces.md).

## Physical view

Every service runs on an active and a standby node (FR-039), on off-the-shelf hardware (CTX-010), in the control
centre or depot, and payroll in the office zone on nodes shared with no rail service; the onboard computers and wayside equipment are existing and reached over existing links. Deployment
diagram: [deployment](diagrams/deployment.puml). Context diagram: [context](diagrams/context.puml).

## Data

Per context: [planning](data/planning.md), [network](data/network.md), [tracking](data/tracking.md),
[protection](data/protection.md), [train-health](data/train-health.md), [interchange](data/interchange.md),
[operations](data/operations.md), [payroll](data/payroll.md).

## Open questions

- OPEN-003: what the system may command
- OPEN-004: redundancy with off-the-shelf parts
- OPEN-008: the neighbours' exchange
- OPEN-019: payroll inside or beside the system
- OPEN-026: payroll's availability
