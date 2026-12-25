Feature: UC-002 Decide a leave request
  As an approving manager
  I want to approve or refuse a request waiting for me
  So that my employee knows quickly whether they can go

  Requirements: REQ-003, REQ-005

  @AC-002-01 @FR-006
  Scenario: The waiting list shows only my waiting requests, oldest first
    Given Bruno approves for Ana and Eva, and Ana's request of 2027-03-01 and Eva's of 2027-03-02 are "Pending"
    And Ana has an "Approved" request and Fred, who Bruno does not approve for, has a "Pending" request
    When Bruno opens "Waiting for me"
    Then Bruno sees Ana's request of 2027-03-01 first, then Eva's of 2027-03-02, and nothing else

  @AC-002-02 @FR-006
  Scenario: The request shows the balance after it
    Given Ana has 20 vacation days left and a "Pending" request for 5 vacation days
    When Bruno opens that request
    Then Bruno sees "Ana, vacation, 2027-04-05 to 2027-04-09, 5 days" and "15 days left after this request"

  @AC-002-03 @FR-007
  Scenario: The manager approves
    Given Ana's request is "Pending" with Bruno as approver
    When Bruno approves it
    Then the request is "Approved" with Bruno's decision and the time
    And Bruno sees "Approved. Ana has been told."

  @AC-002-04 @FR-007 @FR-014
  Scenario: The manager refuses with a comment, and the employee is told
    Given Ana's request is "Pending" with Bruno as approver
    When Bruno refuses it with the comment "Release week; please move it a week later"
    Then the request is "Refused"
    And within 5 minutes Ana's e-mail saying it was refused, with "Release week; please move it a week later", is handed to the company e-mail service

  @AC-002-05 @FR-007
  Scenario Outline: A request no longer waiting cannot be decided
    Given Ana's request with Bruno as approver is "<status>"
    When Bruno tries to approve it
    Then Bruno sees "This request is no longer waiting for a decision."
    And the request stays "<status>"

    Examples:
      | status |
      | Approved |
      | Refused |
      | Withdrawn |
      | Cancelled |

  @AC-002-06 @FR-007 @NFR-007
  Scenario Outline: Only the request's approver can open or decide it
    Given Ana's request is "Pending" with Bruno as approver
    When <who> opens it through a forwarded link
    Then <who> sees "We could not find that request."

    Examples:
      | who |
      | Gil, another manager |
      | Ana herself |

  @AC-002-07 @FR-014 @NFR-003
  Scenario: The employee is e-mailed the approval
    Given Bruno has just approved Ana's request for 2027-04-05 to 2027-04-09
    When 5 minutes have passed
    Then Ana's e-mail saying "Your vacation from 2027-04-05 to 2027-04-09 is approved" has been handed to the company e-mail service

  @AC-002-08 @FR-021
  Scenario: Every decision is logged
    When Bruno approves or refuses Ana's request
    Then the activity log holds one entry naming Bruno, "leave-request.decide", the request, "Pending" before, the new status after, and the comment

  @AC-002-09 @FR-007
  Scenario: The same decision twice has no further effect
    Given Bruno has approved Ana's request
    When the same approval arrives again
    Then the request stays "Approved" with one decision
    And Ana gets one e-mail

  @AC-002-10 @NFR-006
  Scenario: The session has ended
    Given Bruno's portal session has expired
    When Bruno follows the link to Ana's request
    Then Bruno is sent to the portal's sign-in and then back to Ana's request

  @AC-002-11 @FR-007
  Scenario: A comment longer than 500 characters is refused
    When Bruno refuses Ana's request with a comment of 501 characters
    Then Bruno sees "Keep the comment to 500 characters."
    And the request stays "Pending"

  @AC-002-12 @FR-006
  Scenario: Nothing waiting
    Given no request is "Pending" with Bruno as approver
    When Bruno opens "Waiting for me"
    Then Bruno sees "Nothing is waiting for you."
