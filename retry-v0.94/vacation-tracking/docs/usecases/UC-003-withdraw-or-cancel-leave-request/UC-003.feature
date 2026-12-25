Feature: UC-003 Withdraw or cancel a leave request
  As an employee
  I want to take back a request when my plans change
  So that my balance and my manager's view stay right

  Requirements: REQ-013

  @AC-003-01 @FR-011
  Scenario: Withdraw a waiting request
    Given Ana has a "Pending" request for 5 vacation days with Bruno as approver and 15 days left after it
    When Ana withdraws it and confirms
    Then the request is "Withdrawn"
    And it is no longer in Bruno's "Waiting for me"
    And Ana sees 20 vacation days left

  @AC-003-02 @FR-012
  Scenario: Cancel approved leave before it starts
    Given today is 2027-03-01 and Ana has "Approved" vacation from 2027-04-05 to 2027-04-09
    When Ana cancels it and confirms
    Then the request is "Cancelled"
    And its 5 days count as left again

  @AC-003-03 @FR-011
  Scenario: Withdrawing approved leave is refused
    Given Ana's request is "Approved"
    When Ana asks to withdraw it
    Then Ana sees "This request is already approved. Cancel it instead."
    And the request stays "Approved"

  @AC-003-04 @FR-012
  Scenario Outline: Leave that has started cannot be cancelled
    Given Ana has "Approved" vacation from 2027-04-05 to 2027-04-09
    And today is <today>
    When Ana asks to cancel it
    Then Ana sees "Leave that has started cannot be cancelled. Ask HR to correct it."
    And the request stays "Approved"

    Examples:
      | today |
      | 2027-04-05 |
      | 2027-04-07 |
      | 2027-04-12 |

  @AC-003-05 @FR-014
  Scenario: The employee is e-mailed a confirmation
    When Ana withdraws or cancels a request
    Then within 5 minutes Ana's e-mail confirming the new status has been handed to the company e-mail service

  @AC-003-06 @FR-011
  Scenario: The manager decided a moment before
    Given Ana's request is "Pending" and Bruno approves it
    When Ana's withdrawal arrives after Bruno's approval was saved
    Then Ana sees "This request is no longer waiting for a decision."
    And the request stays "Approved"

  @AC-003-07 @FR-021
  Scenario: Every withdrawal and cancellation is logged
    When Ana withdraws or cancels a request
    Then the activity log holds one entry naming Ana, the action, the request, the status before and after, and the time

  @AC-003-08 @FR-011 @NFR-007
  Scenario: Another employee's request cannot be taken back
    Given Eva has a "Pending" request
    When Ana asks to withdraw it
    Then Ana sees "We could not find that request."
    And Eva's request stays "Pending"
