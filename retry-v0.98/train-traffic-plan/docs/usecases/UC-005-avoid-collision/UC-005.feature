Feature: UC-005 Avoid collision
  As the train traffic management system
  I want to see a threatened collision within a second and act on it
  So that no two trains collide

  Requirements: REQ-007

  @AC-005-01 @FR-012 @FR-013 @NFR-011
  Scenario: A threatened collision is detected and both dispatchers and drivers are alerted within a second
    Given "IC 101" in region "North" and "IC 205" in region "South" are on section "S-20", 800 yards apart, closing at 100 mph
    And their safe separation is 1000 yards
    When a position fix for "IC 101" is determined
    Then a threatened collision of "IC 101" and "IC 205" is "detected" within 1 second of the fix
    And the dispatchers of "North" and of "South" and the drivers of "IC 101" and "IC 205" are alerted

  @AC-005-02 @FR-012
  Scenario Outline: A collision is threatened only below the safe separation
    Given the safe separation of "IC 101" and "IC 205" is 1000 yards
    When their predicted closest distance is <distance> yards
    Then <outcome>

    Examples:
      | distance | outcome |
      | 999 | a threatened collision is detected |
      | 1000 | no threatened collision is detected |

  @AC-005-03 @FR-014
  Scenario: A train at its braking point is braked automatically
    Given a "detected" threatened collision of "IC 101" and "IC 205"
    When "IC 101" reaches its braking point
    Then a brake command is sent to "IC 101"
    And the threatened collision is "braking"

  @AC-005-04 @FR-015
  Scenario: A dispatcher orders a train in the collision to stop
    Given a "detected" threatened collision of "IC 101" and "IC 205"
    And dispatcher "D1" runs the region of "IC 101"
    When "D1" orders "IC 101" to stop
    Then a stop order is sent to "IC 101"

  @AC-005-05 @FR-014
  Scenario: The collision is resolved when the trains are stopped or apart
    Given a "braking" threatened collision of "IC 101" and "IC 205"
    When both trains are stopped more than their safe separation apart
    Then the threatened collision is "resolved"
    And the brake command is released and the alerts cleared

  @AC-005-06 @FR-012
  Scenario: A lost train is assumed anywhere it could have reached
    Given "IC 205" is lost, its last fix 2 seconds ago at section "S-20", 500 yards in, at 90 mph
    And "IC 101" is 1200 yards behind that fix
    When the system judges their separation
    Then it treats "IC 205" as anywhere from 500 to 590 yards into "S-20"
    And it detects a threatened collision if any of those places is within the safe separation

  @AC-005-07 @FR-013
  Scenario: Separation restored before braking resolves the collision with no brake
    Given a "detected" threatened collision of "IC 101" and "IC 205"
    When a stop order brings "IC 101" to a stop more than the safe separation away
    Then the threatened collision is "resolved"
    And no brake command was sent

  @AC-005-08 @FR-014 @FR-015
  Scenario Outline: Moves the dispatcher may not make are refused
    Given a "braking" threatened collision of "IC 101" and "IC 205"
    When dispatcher "D1" tries to <action>
    Then the system refuses with <message>

    Examples:
      | action | message |
      | cancel the brake command | "Automatic braking stays on until the collision is resolved." |
      | stop "IC 707", which is not in this collision | "We could not find that collision." |

  @AC-005-09 @NFR-003 @NFR-011 @NFR-008
  Scenario: The detector keeps working when one computer fails
    Given the detector runs on two computers
    When the first computer fails while "IC 101" and "IC 205" are closing
    Then the threatened collision is still detected within 1 second of the fix
