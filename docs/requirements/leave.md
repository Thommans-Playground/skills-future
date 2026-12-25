# Leave

Employees and managers manage leave; rules check requests.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-001 | The system shall let an employee request leave of a category (vacation, sick leave, personal time) for a range of dates. | Must | Approved | REQ-001 |
| FR-002 | The system shall check each request against the rules of its leave category and the employee's site, and refuse it naming the rule that failed (OPEN-001). | Must | Approved | REQ-002 |
| FR-003 | The system shall refuse a request that the employee's remaining balance in its category does not cover. | Must | Approved | REQ-002 |
| FR-004 | The system shall send a request that passes the rules to the employee's immediate manager to approve, unless the employee needs no approval (OPEN-002). | Must | Approved | REQ-003 |
| FR-005 | The system shall let a manager approve or refuse a pending request of a direct report, giving a reason when refusing. | Must | Approved | REQ-003 |
| FR-006 | The system shall show an employee their requests from the start of the previous calendar year, each with its status, and their balance in each category. | Must | Approved | REQ-004 |
| FR-007 | The system shall accept requests that start up to 18 months ahead. | Must | Approved | REQ-004 |
| FR-008 | The system shall e-mail the manager when a request waits for their approval. | Must | Approved | REQ-005 |
| FR-009 | The system shall e-mail the employee when one of their requests changes status. | Must | Approved | REQ-005 |
| FR-010 | The system shall record each change to a request, allowance, balance, rule or override in an activity log: who, what, when. | Must | Approved | REQ-006 |
| FR-011 | The system shall let an HR clerk override a rule's refusal, giving a reason, recorded in the log (OPEN-005). | Should | Approved | REQ-007 |
| FR-012 | The system shall let a manager award personal time to a direct report, up to a limit HR sets for that manager. | Should | Approved | REQ-008 |
| FR-013 | The system shall give another internal system an employee's leave summary through a web service. | Could | Approved | REQ-009 |
| FR-014 | The system shall take each employee, their site and their immediate manager, and changes to them, from the HR systems. | Must | Approved | REQ-010 |
| FR-015 | The system shall let an HR clerk set and correct an employee's allowances and balances (OPEN-004). | Must | Approved | REQ-011 |
| FR-016 | The system shall let HR manage leave categories and sites, and the rules of each. | Must | Approved | REQ-002 |
| FR-017 | The system shall let an employee withdraw a pending request, or cancel an approved one that has not started. | Should | Approved | REQ-013 |
| FR-018 | The system shall remind a manager when a request has waited for them longer than a set time (OPEN-006). | Should | Approved | REQ-014 |
| FR-019 | The system shall show an employee, before they submit, their balance and whether the rules allow the dates, with the reason. | Could | Approved | REQ-015 |
| FR-020 | The system shall show a manager, when deciding, which of their direct reports are away on the same dates. | Could | Approved | REQ-016 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-001 | Ease of use | 9 of 10 first-time employees submit a vacation request without help in under 2 minutes | usability test with 10 employees | Must | Approved | REQ-012 |
| NFR-002 | Sign-in | every page and the web service are reached only through the portal's single sign-on | try each address without a portal session: refused | Must | Approved | REQ-012 |
| NFR-003 | Confidentiality | an employee's leave is seen only by them, their immediate manager and HR; a sick leave's category is not shown to the manager (guess, OPEN-003) | a test per role on another employee's request | Must | Approved | REQ-001 |
| NFR-004 | Platform | runs on the existing hardware and middleware | IT confirms the deployment target | Must | Approved | REQ-010 |
| NFR-005 | Log keeping | log entries cannot be changed or removed through the system | try to edit a log entry as each role: refused | Must | Approved | REQ-006 |

## Requests

### REQ-001: Manage my own leave

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> Each employee manages their own vacation, sick leave and personal time off, without having to know company or site leave policy.

**Story:** As an employee, I want manage my own leave without learning the policy, so that I am not slowed down by HR or rules I do not know.

**Why:** Managers lose track of leave now that staff work across several projects.

### REQ-002: Check each request by rules

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> A flexible set of rules checks each leave request, in place of the HR clerk.

**Story:** As an HR lead, I want rules to check every request, so that HR is out of the request chain and requests are decided in minutes, not days.

**Why:** The clerk's check can take days.

### REQ-003: Manager approval, optional

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> At most one manual approval, by the immediate manager; some senior staff need none.

**Story:** As a manager, I want to approve my direct reports' requests, when approval is needed, so that I keep control of my team's time without a second approval step.

**Why:** Two approvals today; one at most is wanted.

### REQ-004: See and plan leave over time

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> Employees see requests back to the previous calendar year and request up to a year and a half ahead.

**Story:** As an employee, I want to see my past requests and plan far ahead, so that I can plan long trips and check what I took.

**Why:** Stated as a key feature.

### REQ-005: Tell people by e-mail

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> E-mail asks a manager for approval and tells the employee when a request's status changes.

**Story:** As an employee or manager, I want an e-mail when something needs me or changes, so that I do not have to keep checking.

**Why:** Stated as a key feature.

### REQ-006: Log every transaction

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> The system keeps an activity log of every transaction.

**Story:** As an HR lead, I want a log of everything done, so that we can show who did what and when.

**Why:** Stated as a key feature.

### REQ-007: Override a refusal

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> HR and system administrators can override anything the rules refuse; each override is logged.

**Story:** As an HR clerk, I want to override a refusal the rules got wrong, so that exceptions do not need a new rule.

**Why:** Stated as a key feature.

### REQ-008: Award personal leave

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> Managers award personal leave time directly, within limits the system sets.

**Story:** As a manager, I want to award extra personal time to someone on my team, so that I can reward extra effort.

**Why:** Stated as a key feature.

### REQ-009: Answer other systems

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> A web service lets other internal systems ask for any employee's leave summary.

**Story:** As an internal system, I want an employee's leave summary, so that other systems need not keep their own copy.

**Why:** Stated as a key feature.

### REQ-010: Take employee data from HR systems

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> Employee information and its changes come from HR's legacy systems.

**Story:** As an HR clerk, I want employee details to arrive from our HR systems, so that nobody types them twice.

**Why:** Stated as a key feature.

### REQ-011: HR maintains leave data

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> HR still enters and updates employees' leave data.

**Story:** As an HR clerk, I want to enter and correct an employee's leave data, so that balances and allowances stay right.

**Why:** HR leaves the request chain but keeps the data.

### REQ-012: Easy to use

Asked by the HR and IT leads, 2026-12-25. From the [brief](../notes/2026-12-25-vacation-tracking-brief.md).

> The system must be easy to use: the overriding goal.

**Story:** As an employee, I want to manage leave without training, so that I actually use it.

**Why:** The brief calls it the overriding goal.

### REQ-013: Withdraw or cancel a request

Suggested by the product plan, 2026-12-25, from discovery ([plan](../product/plan.md)).

> An employee can take back a request.

**Story:** As an employee, I want to withdraw a request or cancel approved leave I no longer need, so that my balance is right and my manager is not asked for nothing.

**Why:** a gap the product plan found in the brief's requests.

### REQ-014: Remind a manager who has not answered

Suggested by the product plan, 2026-12-25, from discovery ([plan](../product/plan.md)).

> A request should not wait for ever on a manager.

**Story:** As an employee, I want my manager reminded when my request waits too long, so that I get an answer.

**Why:** a gap the product plan found in the brief's requests.

### REQ-015: Say why before I submit

Suggested by the product plan, 2026-12-25, from discovery ([plan](../product/plan.md)).

> An employee sees whether the rules allow the dates, and why, before submitting.

**Story:** As an employee, I want to know before I ask whether I may take those dates, so that I do not learn the policy by being refused.

**Why:** a gap the product plan found in the brief's requests.

### REQ-016: See who else is away

Suggested by the product plan, 2026-12-25, from discovery ([plan](../product/plan.md)).

> A manager sees who else is away on the dates when deciding.

**Story:** As a manager, I want to see who else in my team is away on those dates, so that I keep the team covered.

**Why:** a gap the product plan found in the brief's requests.
