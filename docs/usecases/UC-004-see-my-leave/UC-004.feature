Feature: UC-004 See my leave
  As the employee
  I want an employee sees their balances and their requests over time

  Requirements: REQ-004

  @AC-004-01 @FR-006
  Scenario: Balances and requests are shown
    Given Ana has 56 hours of vacation and a request from last March
    When she opens her leave
    Then she sees 56 hours of vacation and last March's request with its status

  @AC-004-02 @FR-006
  Scenario: Older requests are not shown
    Given Ana has a request from two years ago
    When she opens her leave
    Then it is not listed

  @AC-004-03 @FR-006
  Scenario: No requests yet
    Given Ana has never made a request
    When she opens her leave
    Then she sees her balances and that there are no requests yet
