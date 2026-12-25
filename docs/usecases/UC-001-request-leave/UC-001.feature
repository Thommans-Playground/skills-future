Feature: UC-001 Request leave
  As the employee
  I want an employee asks for leave and learns at once whether the rules allow it, and whether their manager must approve

  Requirements: REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-015

  @AC-001-01 @FR-001
  Scenario: A request is recorded
    Given Ana has 80 hours of vacation and needs approval
    When she requests vacation for 3 days next month
    Then her request is Pending and her manager Ben is e-mailed

  @AC-001-02 @FR-019
  Scenario: The verdict shows before submitting
    Given Ana has 8 hours of vacation
    When she chooses 3 days of vacation
    Then she sees her balance of 8 hours and that the balance rule fails, with its reason

  @AC-001-03 @FR-002
  Scenario: A failed rule is named
    Given Ana's site Leeds requires 5 working days' notice for vacation
    When she submits vacation starting in 2 working days
    Then the request is Refused with the explanation "5 working days' notice"

  @AC-001-04 @FR-003
  Scenario: A request the balance does not cover is refused
    Given Ana has 8 hours of vacation
    When she submits 3 days of vacation
    Then the request is Refused, naming the balance rule, and she is e-mailed

  @AC-001-05 @FR-004
  Scenario: No approval needed
    Given Cara needs no approval and has 80 hours
    When she requests 2 days of vacation
    Then the request is Approved and her balance is 64 hours

  @AC-001-06 @FR-007
  Scenario: Too far ahead is refused
    Given today is 1 March 2027
    When Ana requests leave starting 1 October 2028
    Then the request is Refused, saying it starts more than 18 months ahead

  @AC-001-07 @FR-008
  Scenario: The manager is e-mailed
    Given Ana's manager is Ben
    When Ana submits a request that passes the rules
    Then Ben receives an e-mail asking him to approve it

  @AC-001-08 @FR-010
  Scenario: The request is logged
    Given Ana submits a request
    When it is recorded
    Then the log shows Ana, the request and the time

  @AC-001-09 @NFR-001
  Scenario: A first request takes under 2 minutes
    Given 10 employees who have never used the system
    When each requests vacation without help
    Then at least 9 submit in under 2 minutes

  @AC-001-10 @NFR-002
  Scenario: No page without the portal
    Given a browser with no portal session
    When it opens the request page
    Then it is sent to the portal's sign-in
