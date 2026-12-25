Feature: UC-013 Hand a train over at the boundary
  As a dispatcher
  I want to agree each train crossing with the neighbouring operator
  So that no train crosses unexpected, and everyone knows who is responsible

  Requirements: REQ-005

  @AC-013-01 @FR-020
  Scenario: a neighbour's offer is shown to the controlling dispatcher
    Given "Dana" controls entry region "North"
    When the neighbour offers train "N55", consist "8 cars", at boundary point "Dale" expected at 11:40
    Then "Dana" sees the offer with those details
    And the handover is Offered

  @AC-013-02 @FR-020
  Scenario: accepting tells the neighbour and adds the train
    Given the handover of "N55" is Offered
    When "Dana" accepts
    Then it is Accepted and the neighbour is told
    And "N55" is known to tracking, so a route can be drawn for it

  @AC-013-03 @FR-020
  Scenario: refusing needs a reason and tells the neighbour
    Given the handover of "N55" is Offered
    When "Dana" refuses with "entry line closed"
    Then it is Refused and the neighbour is told "entry line closed"

  @AC-013-04 @FR-019
  Scenario: an outgoing train is offered 30 minutes ahead
    Given the route of "T101" reaches boundary point "Dale" at 12:00
    When it is 11:30
    Then the neighbour is offered "T101" with its identity, consist, "Dale" and 12:00
    And the handover is Offered

  @AC-013-05 @FR-021
  Scenario Outline: at the boundary point
    Given the handover of <train> is <state>
    When <train> passes boundary point "Dale" at 12:01
    Then <outcome>
    
    Examples:
      | train | state | outcome |
      | "T101" | Accepted | it is Completed, responsibility moves to the neighbour, and 12:01 is logged |
      | "N55" | Accepted | it is Completed, responsibility moves to this network, and 12:01 is logged |

  @AC-013-06 @NFR-017
  Scenario: a forged exchange is refused and logged
    Given an offer arrives that fails the authentication check
    When the system receives it
    Then no handover is made
    And it is logged and the system operator is alerted

  @AC-013-07 @FR-021
  Scenario: a train not accepted approaching the boundary
    Given the handover of "T101" is Refused
    When "T101" is within its braking distance plus margin of "Dale"
    Then "Dana" is warned "T101 is not accepted at Dale"
    And the boundary is treated as an obstruction for protection

  @AC-013-09 @FR-021
  Scenario: a position for a train handed to the neighbour is ignored
    Given "T101" was handed to the neighbour at "Dale" at 12:01
    When a position fix for "T101" arrives at 12:03
    Then it is ignored and logged
    And "T101" is not shown as in this network

  @AC-013-08 @FR-020
  Scenario: an unanswered offer reminds the dispatcher
    Given the handover of "N55" was Offered at 11:00
    When no answer is given by 11:05
    Then "Dana" is reminded
    And the neighbour is told "answer pending"
