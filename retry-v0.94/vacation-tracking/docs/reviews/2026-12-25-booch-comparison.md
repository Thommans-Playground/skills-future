---
uid: 01a2abef-b55c-7181-9cf0-3ed4b1f6a15d
type: review
---

# Retry on v0.94.0 compared with the book's chapter 12

A blind run: a fresh agent ran VBench v0.94.0's Plan from the brief alone, without the book, the answer key or the
first trial. Graded afterwards against the same 37-item key as the first trial (`docs/reviews/` at the repo root).
The grader had read the key; the author of the plan had not. Different authors, so part of the change may be the
author, not VBench. Everything is still draft: nothing here is approved.

## Score: 28 of 37 (76%), up from 25 (68%)

| # | Item (short) | First | Retry | Why it moved |
|---|---|---|---|---|
| 1 | Four actors incl. System Admin | ½ | 1 | who runs it: system administrators run the application |
| 2 | Manager is an Employee | ½ | 1 | roles: every manager and HR clerk is also an employee |
| 3 | Two roles, two logins | 0 | ½ | roles: one person may hold two roles, never acting on their own request |
| 7 | Hours, title, calendar | 0 | ½ | whole or half days |
| 10 | Refusal needs a reason | 1 | ½ | the retry made the manager's comment optional |
| 12 | Withdraw, manager told | 1 | ½ | the retry assumed no e-mail to the manager |
| 14 | Edit a pending request | 0 | ½ | asked and ruled out: withdraw and ask again |
| 24 | Location plus company rules | ½ | 1 | a company LeavePolicy and each Site's LeaveRules |
| 26 | Several approving managers | 0 | ½ | asked (OPEN-008, delegation); one approver assumed |
| 28 | A rule per kind | ½ | 1 | entitlement, lowest balance, notice, most days in one request, closed period, award limit |

Still missed or partial: a log backup use case, the calendar picker and the request's title and description, a
second approving manager, browser testing and the shared home page, and the J2EE design detail.
