Feature: UC-003 Withdraw or cancel a request
  As the employee
  I want an employee takes back a pending request, or cancels approved leave that has not started

  Requirements: REQ-013

  @AC-003-01 @FR-017
  Scenario: A pending request is withdrawn
    Given Ana's request is Pending
    When she withdraws it
    Then it is Withdrawn and Ben is told

  @AC-003-02 @FR-017
  Scenario: Approved leave is cancelled before it starts
    Given Ana has approved leave next week and a balance of 56 hours
    When she cancels it
    Then it is Cancelled and her balance is 80 hours

  @AC-003-03 @FR-017
  Scenario: Started leave cannot be cancelled
    Given Ana's approved leave started yesterday
    When she tries to cancel it
    Then she is told it can no longer be cancelled
