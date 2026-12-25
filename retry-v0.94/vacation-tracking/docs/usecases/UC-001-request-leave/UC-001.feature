Feature: UC-001 Request leave
  As an employee
  I want to ask for leave and learn at once whether the rules accept it
  So that I know whether I can go without waiting for HR

  Requirements: REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-012

  @AC-001-01 @FR-002 @FR-004
  Scenario: An accepted request waits for the approving manager
    Given today is 2027-03-01 and Ana works at site "Lisbon" with Bruno as approving manager
    And Ana needs approval and has 20 vacation days left
    When Ana asks for vacation from 2027-04-05 to 2027-04-09
    Then the request is saved as "Pending" for 5 days with Bruno as approver
    And Ana sees "Sent to Bruno for approval" and "15 vacation days left after this request"

  @AC-001-02 @FR-013 @NFR-003
  Scenario: The approving manager is e-mailed a link to decide
    Given Ana's request for 2027-04-05 to 2027-04-09 has just become "Pending" with Bruno as approver
    When 5 minutes have passed
    Then Bruno's e-mail has been handed to the company e-mail service
    And it names Ana, "vacation", "2027-04-05 to 2027-04-09" and holds a link to decide the request

  @AC-001-03 @FR-005
  Scenario: A request from an employee who needs no approval is approved at once
    Given Carla is marked as needing no approval and has 10 personal days left
    When Carla asks for personal time on 2027-03-15
    Then the request is saved as "Approved"
    And Carla sees "Approved"

  @AC-001-04 @FR-014
  Scenario: An employee approved at once is e-mailed
    Given Carla's request for 2027-03-15 has just been saved as "Approved" at once
    When 5 minutes have passed
    Then Carla's e-mail saying "Your personal time on 2027-03-15 is approved" has been handed to the company e-mail service

  @AC-001-05 @FR-002 @FR-003 @FR-008
  Scenario Outline: The rules refuse a request and say why
    Given today is 2027-03-01 and Ana works at site "Lisbon", where <setting>
    When Ana asks for <leave type> from <first day> to <last day>
    Then the request is saved as "RuleRefused"
    And Ana sees "<message>"

    Examples:
      | setting | leave type | first day | last day | message |
      | Ana has 6 vacation days left | vacation | 2027-04-05 | 2027-04-16 | You have 6 vacation days left; this request needs 10. |
      | Ana already has approved vacation on 2027-04-07 | vacation | 2027-04-05 | 2027-04-09 | You already have leave on 2027-04-07. |
      | nothing else applies | vacation | 2028-09-04 | 2028-09-08 | Leave can be asked for at most eighteen months ahead, up to 2028-09-01. |
      | nothing else applies | vacation | 2025-12-29 | 2025-12-30 | Leave before 2026-01-01 cannot be asked for. |
      | vacation needs 10 working days' notice | vacation | 2027-03-08 | 2027-03-09 | Vacation must be asked for at least 10 working days ahead. |
      | the site is closed for leave from 2027-12-20 to 2027-12-31 | vacation | 2027-12-27 | 2027-12-28 | No vacation can be taken from 2027-12-20 to 2027-12-31 at Lisbon. |
      | at most 15 vacation days may be taken in one request | vacation | 2027-06-01 | 2027-06-30 | At most 15 vacation days can be asked for in one request. |

  @AC-001-06 @FR-003
  Scenario: A refused request is kept, and no manager is e-mailed
    Given Ana has 6 vacation days left
    When Ana asks for 10 vacation days and the rules refuse it
    Then the request is listed in Ana's requests as "Refused by the rules" with its reason
    And Ana sees "You can ask HR to override this."
    And no e-mail is sent to Bruno

  @AC-001-07 @FR-001
  Scenario Outline: A wrong field is shown beside the field and nothing is saved
    Given Ana is on "Ask for leave"
    When Ana submits with <input>
    Then Ana sees "<message>" beside <field>
    And no request is saved

    Examples:
      | input | message | field |
      | no leave type | Choose a leave type. | the leave type |
      | first day 2027-04-09 and last day 2027-04-05 | The last day cannot be before the first day. | the last day |
      | no first day | Choose a first day. | the first day |

  @AC-001-08 @FR-001
  Scenario Outline: Half days count as half
    Given Ana works Monday to Friday at site "Lisbon"
    When Ana asks for personal time from <first day> to <last day> with <half days>
    Then the request is for <days> days

    Examples:
      | first day | last day | half days | days |
      | 2027-03-12 | 2027-03-12 | the afternoon only | 0.5 |
      | 2027-03-11 | 2027-03-12 | the first day from the afternoon | 1.5 |
      | 2027-03-12 | 2027-03-15 | none | 2 |

  @AC-001-09 @FR-004
  Scenario: No approving manager on record
    Given Dina needs approval and has no approving manager on record
    When Dina asks for vacation from 2027-04-05 to 2027-04-06
    Then no request is saved
    And Dina sees "We cannot find your approving manager. Please contact HR."

  @AC-001-10 @NFR-006
  Scenario: The session has ended
    Given Ana's portal session has expired
    When Ana submits a request
    Then Ana is sent to the portal's sign-in
    And no request is saved

  @AC-001-11 @FR-001
  Scenario: Submitting twice makes one request
    Given Ana submits a request for vacation from 2027-04-05 to 2027-04-09
    When the same submit arrives again with the same submit key
    Then Ana has one request for those days
    And the second submit shows the first result

  @AC-001-12 @FR-013 @NFR-010
  Scenario: The e-mail service is down
    Given the company e-mail service does not answer
    When Ana's request becomes "Pending" with Bruno as approver
    Then the request is saved and shown as "Sent to Bruno for approval"
    And Bruno's e-mail is handed over once the service answers again
    And if it still cannot be handed over after 1 hour the system administrator is alerted within 15 minutes

  @AC-001-13 @NFR-002
  Scenario: The rules answer quickly
    Given the expected peak load (OPEN-012)
    When employees submit requests
    Then 95% of them see the rules' result within 2 seconds

  @AC-001-14 @NFR-001 @FR-010
  Scenario: First-time employees ask without help
    Given 10 employees who have never seen the application
    When each is asked to request a week of vacation, with no help
    Then at least 9 submit it within 3 minutes
    And each saw their vacation days left on the form before submitting

  @AC-001-15 @FR-002
  Scenario: Two submits at once cannot spend the same days
    Given Ana has 5 vacation days left
    When two requests of 5 vacation days each, for different weeks, arrive at the same moment
    Then one is saved as "Pending"
    And the other is saved as "RuleRefused" with "You have 0 vacation days left; this request needs 5."

  @AC-001-16 @FR-021
  Scenario: Every submit is logged
    When Ana's request is saved as "Pending", "Approved" or "RuleRefused"
    Then the activity log holds one entry naming Ana, "leave-request.submit", the request, its new status and the time
