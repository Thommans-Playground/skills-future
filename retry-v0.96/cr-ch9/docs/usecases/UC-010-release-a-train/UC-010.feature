Feature: UC-010 Release a stopped or slowed train
  As a dispatcher
  I want to release a train once the danger has passed
  So that trains move again only when it is safe

  Requirements: REQ-006

  @AC-010-01 @FR-028
  Scenario: a stop is released once no conflict remains
    Given "T101" was stopped automatically and its Conflict is Cleared
    When "Dana", controlling "North", releases the stop
    Then the stop is Released
    And the cab of "T101" leaves "STOPPED BY CONTROL" and shows its route

  @AC-010-02 @FR-028
  Scenario Outline: a release is refused
    Given an order is InForce for "T101"
    And <situation>
    When <who> releases it
    Then they are told "<message>"
    And the order stays InForce
    
    Examples:
      | situation | who | message |
      | a conflict remains for "T101" | "Dana" | A conflict remains for this train |
      | "Eli" does not control "North" | "Eli" | You do not control this region |

  @AC-010-03 @FR-030
  Scenario: the release is logged
    Given "Dana" released the stop of "T101" at 10:05:00
    When the system operator reads the log
    Then it holds the release with its time, "T101" and "Dana"

  @AC-010-04 @FR-028
  Scenario: an unconfirmed release is repeated and reported
    Given "Dana" released the stop of "T101"
    When the cab does not confirm within 10 seconds
    Then the release is sent again
    And "Dana" is told "T101 has not confirmed the release"
