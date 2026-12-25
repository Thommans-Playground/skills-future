Feature: UC-005 Override a rule refusal
  As an HR clerk or system administrator
  I want to let through a request the rules refused, with a reason
  So that a justified exception does not wait for a rule change

  Requirements: REQ-007, REQ-009

  @AC-005-01 @FR-018
  Scenario: List refused requests for one employee
    Given Ana has two "RuleRefused" requests and one "Pending" request, and Eva has one "RuleRefused" request
    When Hana, an HR clerk, opens "Refused by the rules" for Ana
    Then Hana sees Ana's two refused requests, newest first, each with its reason

  @AC-005-02 @FR-018 @FR-004
  Scenario: An override sends the request to the manager
    Given Ana's vacation request was refused with "You have 6 vacation days left; this request needs 8."
    When Hana overrides it with the reason "Family emergency; agreed with HR lead"
    Then the request is "Pending" with Bruno as approver and carries Hana's override
    And Hana sees "Overridden. Sent to Bruno for approval."

  @AC-005-03 @FR-018 @FR-005
  Scenario: An override for an employee who needs no approval approves it
    Given Carla needs no approval and her request is "RuleRefused"
    When Hana overrides it with the reason "Carry-over confirmed by HR lead"
    Then the request is "Approved"

  @AC-005-04 @FR-018
  Scenario Outline: A reason of at least 10 characters is needed
    Given Ana's request is "RuleRefused"
    When Hana overrides it with the reason "<reason>"
    Then Hana sees "Give a reason of at least 10 characters."
    And the request stays "RuleRefused"

    Examples:
      | reason |
      | |
      | ok |
      | approved |

  @AC-005-05 @FR-018
  Scenario Outline: Only a request the rules refused can be overridden
    Given Ana's request is "<status>"
    When Hana tries to override it
    Then Hana sees "Only a request the rules refused can be overridden."
    And the request stays "<status>"

    Examples:
      | status |
      | Pending |
      | Approved |
      | Withdrawn |

  @AC-005-06 @FR-018 @NFR-007
  Scenario Outline: Who may override
    Given <requester>'s request is "RuleRefused"
    When <actor> tries to override it
    Then <actor> sees "You cannot do this."
    And the request stays "RuleRefused"

    Examples:
      | requester | actor |
      | Hana | Hana, an HR clerk, on her own request |
      | Ana | Bruno, a manager without the HR clerk role |
      | Ana | Ana herself |

  @AC-005-07 @FR-021
  Scenario: Each override is logged with its reason
    When Hana overrides Ana's request with the reason "Family emergency; agreed with HR lead"
    Then the activity log holds one entry naming Hana, her role "HR clerk", "leave-request.override", the request, "RuleRefused" before, "Pending" after, and the reason

  @AC-005-08 @FR-013
  Scenario: The manager is e-mailed after an override
    When Hana's override makes Ana's request "Pending" with Bruno as approver
    Then within 5 minutes Bruno's e-mail with a link to decide it has been handed to the company e-mail service

  @AC-005-09 @FR-018
  Scenario: A system administrator may override too
    Given Ana's request is "RuleRefused"
    When Ivo, a system administrator, overrides it with the reason "Rule set wrongly for Lisbon"
    Then the request is "Pending" with Bruno as approver
