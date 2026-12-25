---
name: Employee
context: staff
type: aggregate-root
status: approved
definition: "A member of staff as HR's legacy systems describe them, with their site, approving manager and whether they need approval, plus the roles granted in this application."
aliases: [staff member, person, user]
relations:
  - { verb: works at, to: Site, from_count: "0..*", to_count: "1" }
  - { verb: is approved by, to: Employee, from_count: "0..*", to_count: "0..1" }
attributes:
  - { name: id, type: EmployeeId, required: true }
  - { name: hrNumber, type: text, required: true }
  - { name: name, type: text, required: true }
  - { name: email, type: text, required: true }
  - { name: site, type: Site, required: true }
  - { name: approvingManager, type: EmployeeId, required: false }
  - { name: needsApproval, type: boolean, required: true }
  - { name: roles, type: "set of HR clerk, system administrator", required: true }
  - { name: status, type: "Active | Left", required: true }
sources: [FR-004, FR-005, FR-017, FR-023, FR-024]
life_out: [remove]
open_questions:
  - "OPEN-001: which manager approves when an employee has several"
  - "OPEN-002: who decides which employees need no approval"
  - "OPEN-008: may someone approve for an absent manager"
---

# Employee

Who is who. HR's legacy systems own the person, their site and their approving manager (FR-023); this application
adds only the no-approval mark (FR-017) and the HR clerk and system administrator roles.

Roles and delegation, as assumed answers: one person may hold several roles (every manager and HR clerk is also an
employee); nobody may act for another (OPEN-008); each employee has at most one approving manager, kept in HR's
records, although they work for several project managers (OPEN-001). A manager is not a concept of its own: it is an
Employee whom another Employee is approved by.

Employees are never removed: a leaver is marked `Left` by the HR feed and kept so their history can be shown,
hence `life_out: [remove]`.

## Why modelled this way

| Decision | Chosen | Why | Alternative and why not | Industry model |
|---|---|---|---|---|
| Type | aggregate-root | Its own identity and life, owned by HR's systems | a value copied onto each request: a manager change could not move waiting requests | HR Open Standards person and employment records, unverified |
| Aggregate root | Employee | site, manager and roles change together from one HR record | | |
| Manager | a relation to another Employee, not a Manager concept | anyone can become a manager when HR names them | a Manager type: one person would be two records | common practice in HR models |

## Built as

Stored in table `st_employee` of the [staff data](../../architecture/data/staff.md); served by the [vacation-tracking API](../../architecture/api/vacation-tracking.md).

## Lifecycle

The [state diagram](diagrams/employee-states.puml) draws from this table.

### States

| State | Means | Ends here? |
|---|---|---|
| `Active` | works here; can ask for leave | no |
| `Left` | has left; their history is kept, they cannot sign in | yes |

### Moves

| From | Event | Who | Guard (must be true first) | To | Also happens | Source |
|---|---|---|---|---|---|---|
| (new) | joiner in the HR feed | HR feed | the site and manager are known | `Active` | a LeaveBalance for each leave type this year | FR-023 |
| `Active` | change in the HR feed | HR feed | the site and manager are known | `Active` | EmployeeChanged published | FR-023 |
| `Active` | marked as needing no approval | HR clerk | not their own record | `Active` | logged | FR-017 |
| `Active` | leaver in the HR feed | HR feed | | `Left` | EmployeeChanged published | FR-023 |

### Refused moves

| From | Attempted event | The system | Criterion |
|---|---|---|---|
| `Active` | change naming an unknown site or manager | leaves the employee unchanged and alerts the system administrator | AC-009-04 |
| `Left` | ask for leave | refuses at sign-in: the portal session names no active employee | AC-009-03 |
