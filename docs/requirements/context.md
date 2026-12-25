# Context

```mermaid
flowchart LR
  E["Employee"] --> V["Leave system"]
  M["Manager"] --> V
  H["HR clerk"] --> V
  V -- "signs in through" --> P["Intranet portal (single sign-on)"]
  V -- "reads employees from" --> L["HR legacy systems"]
  V -- "sends" --> X["E-mail"]
  S["Other internal systems"] -- "ask for summaries" --> V
```

- **In scope:** requesting, checking, approving and recording leave; awards; overrides; e-mail; a log; a summary service ([brief](../notes/2026-12-25-vacation-tracking-brief.md)).
- **Constraints:** part of the existing intranet portal, signing in through its single sign-on; existing hardware and middleware.
- **Data:** personal employee data and leave, including sick leave: handle as confidential personnel data.
- **External systems:** intranet portal, HR legacy systems, e-mail, other internal systems.
- Open: OPEN-001 to OPEN-006.
