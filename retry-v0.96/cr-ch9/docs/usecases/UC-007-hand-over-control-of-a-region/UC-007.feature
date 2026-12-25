Feature: UC-007 Hand over control of a region
  As a dispatcher
  I want to hand my region to the next dispatcher
  So that someone is always in control and never two at once

  Requirements: REQ-013

  @AC-007-01 @FR-022
  Scenario: an offer keeps the offerer in control
    Given "Dana" controls region "North"
    When she offers "North" to "Eli"
    Then "North" is HandoverOffered to "Eli"
    And "Dana" still controls "North"

  @AC-007-02 @FR-022 @FR-023
  Scenario: accepting moves control in one step
    Given "North" is offered by "Dana" to "Eli"
    When "Eli" accepts
    Then "Eli" controls "North" and "Dana" does not
    And "ControlHandedOver" is published

  @AC-007-03 @FR-022
  Scenario Outline: an offer that is not accepted leaves control where it was
    Given "North" is offered by "Dana" to "Eli"
    When <who> <does>
    Then "Dana" controls "North" and the offer is cleared
    
    Examples:
      | who | does |
      | "Eli" | declines |
      | "Dana" | takes the offer back |

  @AC-007-04 @FR-022
  Scenario: only the dispatcher offered to may accept
    Given "North" is offered to "Eli"
    When "Fay" accepts
    Then she is told "This region was not offered to you"
    And "Dana" still controls "North"

  @AC-007-05 @FR-023
  Scenario: a command from a dispatcher not in control is refused
    Given "Eli" controls "North"
    When "Dana" submits a route in "North"
    Then she is told "You do not control this region"
    And it is logged

  @AC-007-06 @NFR-018
  Scenario: a handover is logged
    Given "Eli" accepted "North" from "Dana" at 14:00
    When the system operator reads the log
    Then it holds "North handed from Dana to Eli at 14:00"

  @AC-007-07 @FR-022
  Scenario: an unanswered offer reminds both
    Given "North" was offered to "Eli" at 14:00
    When no answer arrives by 14:10
    Then "Dana" and "Eli" are both reminded
    And "Dana" still controls "North"
