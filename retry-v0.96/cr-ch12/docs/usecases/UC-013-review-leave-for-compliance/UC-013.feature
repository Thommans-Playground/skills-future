Feature: UC-013 Review leave for compliance
  As a compliance auditor
  I want to look at any leave request, its decision and any override, seven years back
  So that I can show regulators that leave follows labour law and company policy

  Requirements: REQ-016

  @AC-013-01 @FR-026
  Scenario Outline: Find any employee's requests by employee number, name, site or dates
    Given Ana, employee number 1042, at the Lyon site, has requests R-1 from 2022-07-04 and R-2 from 2027-03-01
    And Eva, employee number 2210, at the Porto site, left in 2024 and has request R-3 from 2023-08-14
    When Petra, a compliance auditor, searches by <filter>
    Then Petra sees <requests>, newest first

    Examples:
      | filter | requests |
      | employee number 1042 | R-2 and R-1 |
      | name "Eva" | R-3 |
      | site Porto | R-3 |
      | dates 2022-01-01 to 2023-12-31 | R-3 and R-1 |

  @AC-013-02 @FR-027
  Scenario: A request shows who decided, when, and any override
    Given Ana, employee number 1042, asked for 12 vacation days from 2026-08-03 and the rules refused it with "You have 10 vacation days left; this request needs 12."
    And Hana, an HR clerk, employee number 0315, overrode it on 2026-06-02 at 09:40 with the reason "Carry-over agreed by the HR lead"
    And Bruno, employee number 0877, approved it on 2026-06-03 at 14:05 with the comment "Fine"
    When Petra, a compliance auditor, opens the request
    Then Petra sees "Ana, 1042, vacation, 2026-08-03 to 2026-08-18, 12 days, Approved"
    And Petra sees the rule broken "You have 10 vacation days left; this request needs 12."
    And Petra sees the override "Hana, 0315, HR clerk, 2026-06-02 09:40, Carry-over agreed by the HR lead"
    And Petra sees the decision "approved by Bruno, 0877, 2026-06-03 14:05, Fine"

  @AC-013-03 @FR-027
  Scenario: A request approved at once shows that no approval was needed
    Given Olga needs no manager approval and her vacation request was approved when she submitted it
    When Petra, a compliance auditor, opens the request
    Then Petra sees "Approved at once: no approval needed."

  @AC-013-04 @NFR-013
  Scenario: Sick leave shows as absent
    Given Ana has an approved sick leave request from 2027-02-08 to 2027-02-10
    When Petra, a compliance auditor, searches for employee number 1042
    Then Petra sees the request with "absent" instead of "sick leave"

  @AC-013-05 @NFR-014
  Scenario: A request is still found seven years after its last day
    Given today is 2034-03-01
    And Ana's vacation request ended on 2027-03-02, seven years less a day ago
    When Petra, a compliance auditor, searches for employee number 1042
    Then Petra sees the request, with its decision

  @AC-013-06 @NFR-007
  Scenario Outline: An auditor cannot change anything
    Given Petra is a compliance auditor and holds no other role but employee
    When Petra tries to <action> through the application
    Then Petra sees "You cannot do this."
    And nothing has changed

    Examples:
      | action |
      | approve Bruno's team member Ana's waiting request |
      | cancel Ana's approved request |
      | override Eva's refused request |
      | award Ana a day of personal time |
      | adjust Ana's vacation balance |
      | change the Lyon site's leave rules |
      | search the activity log |

  @AC-013-07 @NFR-007
  Scenario Outline: Only compliance auditors may review leave
    When <actor> opens "Leave review"
    Then <actor> sees "You cannot do this."

    Examples:
      | actor |
      | Bruno, a manager |
      | Hana, an HR clerk |
      | Ivo, a system administrator |
      | Ana, an employee |

  @AC-013-08 @FR-026
  Scenario Outline: Searches that are refused
    When Petra, a compliance auditor, searches with <filter>
    Then Petra sees "<message>"

    Examples:
      | filter | message |
      | no filter | Give an employee, a site or dates. |
      | dates 2027-03-01 to 2027-02-01 | The range cannot end before it starts. |
      | employee number 9999, which nobody has | No employee has that number. |

  @AC-013-09 @FR-026
  Scenario: No request matches
    Given the Porto site has no requests in 2021
    When Petra, a compliance auditor, searches for site Porto and dates 2021-01-01 to 2021-12-31
    Then Petra sees "No requests match."

  @AC-013-10 @FR-026
  Scenario: Results come 50 to a page
    Given 120 requests match
    When Petra, a compliance auditor, searches
    Then Petra sees 50 requests and can page to the next 50

  @AC-013-11 @NFR-006
  Scenario: An ended session goes to the portal's sign-in
    Given Petra's portal session has ended
    When Petra opens "Leave review"
    Then Petra is sent to the portal's sign-in
