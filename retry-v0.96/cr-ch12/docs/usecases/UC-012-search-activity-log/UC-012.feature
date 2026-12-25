Feature: UC-012 Search the activity log
  As an HR clerk or system administrator
  I want to find who changed what and when
  So that I can answer questions and audits with a record no one has altered

  Requirements: REQ-009

  @AC-012-01 @FR-022
  Scenario Outline: Find entries by employee, request or dates
    Given the log holds entries for Ana's request R-1, Ana's balance and Eva's request R-2, from 2027-01-10 to 2027-03-01
    When Hana searches by <filter>
    Then Hana sees <entries>, newest first

    Examples:
      | filter | entries |
      | employee Ana | the entries for R-1 and Ana's balance |
      | request R-2 | the entries for R-2 |
      | dates 2027-02-01 to 2027-02-28 | the entries made in February 2027 |

  @AC-012-02 @FR-022
  Scenario: Each entry shows who, when, what, before and after
    Given Bruno approved R-1 on 2027-02-12 at 10:15
    When Hana searches for request R-1
    Then Hana sees "Bruno, manager, 2027-02-12 10:15, leave-request.decide, R-1, Pending, Approved"

  @AC-012-03 @FR-022
  Scenario Outline: Searches that are refused
    When Hana searches with <filter>
    Then Hana sees "<message>"

    Examples:
      | filter | message |
      | no filter | Give an employee, a request or dates. |
      | dates 2026-01-01 to 2027-03-01 | Search at most one year at a time. |
      | dates 2027-03-01 to 2027-02-01 | The range cannot end before it starts. |

  @AC-012-04 @NFR-008
  Scenario Outline: No one can change or delete an entry
    When <actor> tries to <action> an activity log entry through the application
    Then it is refused
    And the log's entries are unchanged

    Examples:
      | actor | action |
      | Hana, an HR clerk | change |
      | Ivo, a system administrator | delete |

  @AC-012-05 @NFR-007
  Scenario: Only HR clerks and administrators may search
    When Bruno, a manager, opens "Activity log"
    Then Bruno sees "You cannot do this."

  @AC-012-06 @NFR-013
  Scenario: Sick leave is hidden from administrators who are not HR
    Given Ana's sick leave request is in the log
    When Ivo, a system administrator without the HR clerk role, searches for Ana
    Then Ivo sees the entry with "absence" instead of "sick leave"

  @AC-012-07 @FR-022
  Scenario: Results come 50 to a page
    Given 120 entries match
    When Hana searches
    Then Hana sees 50 entries and can page to the next 50
