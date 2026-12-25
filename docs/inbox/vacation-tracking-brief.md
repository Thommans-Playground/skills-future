# Brief: vacation tracking, from the HR and IT leads

Staff now split their time across several projects and report to several project managers, so managers see less of
them and lose track of their leave. We want a web application, part of our existing intranet portal, for employees
and managers to manage leave.

Vision: each employee manages their own vacation, sick leave and personal time off, without having to know company
or local site leave policy. The overriding goal: it must be easy to use.

Today every request is approved by the immediate manager, then checked by an HR clerk, which can take days. The new
system should need at most one manual approval, by the immediate manager, and some senior staff need none. HR
leaves the request chain: rules check each request instead. HR still enters and updates employees' leave data.

Key features:
- a flexible, rules-based check of each leave request
- manager approval, optional
- see requests back to the previous calendar year; request up to a year and a half ahead
- e-mail to ask a manager for approval and to tell employees when a request's status changes
- uses our existing hardware and middleware
- part of the existing intranet portal, signing in through the portal's single sign-on
- an activity log of every transaction
- HR and system administrators can override anything the rules refuse, and each override is logged
- managers can award personal leave time directly, within limits the system sets
- a web service so other internal systems can ask for any employee's leave summary
- reads employee information and changes from HR's legacy systems
