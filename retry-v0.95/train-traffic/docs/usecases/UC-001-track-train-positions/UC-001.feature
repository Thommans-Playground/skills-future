Feature: UC-001 Track train positions
  As the system, on behalf of dispatchers and protection
  I want every running train's position and speed kept current and accurate
  So that routing, protection and the display rest on one trusted picture

  Requirements: REQ-003

  @AC-001-01 @FR-012
  Scenario: GPS and odometry give one trusted position
    Given train "T101" is Reporting on section "S12"
    When a GPS fix with an accuracy of 3 yards and an odometry reading for "T101" arrive in the same second
    Then the system keeps one position for "T101" on a section, with an estimated accuracy within 10 yards
    And the position is not marked degraded
    And "PositionUpdated" is published for "T101"

  @AC-001-02 @FR-013
  Scenario: losing GPS keeps the train tracked, marked degraded
    Given train "T101" is Reporting
    When no GPS fix for "T101" arrives for 3 seconds while odometry readings and a detector passage arrive
    Then a position for "T101" is still published every second
    And each such position is marked degraded with its estimated accuracy
    And "T101" is Degraded

  @AC-001-03 @FR-013
  Scenario: GPS coming back ends the degraded mark
    Given train "T101" is Degraded
    When GPS fixes return and the fused accuracy is 6 yards
    Then "T101" is Reporting
    And its next position is not marked degraded

  @AC-001-04 @NFR-002
  Scenario Outline: a position reaches the ground at least once a second
    Given train "T101" is running with <sources>
    When 60 seconds pass
    Then at least 60 positions for "T101" are published
    And no two follow each other by more than 1 second
    
    Examples:
      | sources |
      | GPS, odometry and detectors |
      | odometry and detectors only |

  @AC-001-05 @NFR-012 @NFR-013
  Scenario: accuracy on a surveyed test run
    Given a test train runs at speeds up to 250 mph past 100 surveyed reference points, including a tunnel
    When its reported positions and speeds are compared with the survey and a reference speed
    Then at least 95% of positions are within 10 yards
    And at least 95% of speeds are within 1.5 mph

  @AC-001-06 @FR-029
  Scenario: a train with no position in time becomes silent
    Given train "T101" last reported 2.1 seconds ago and its staleness limit is 2 seconds
    When the watchdog ticks
    Then "T101" is Silent
    And "TrainWentSilent" is published for "T101" with its last position

  @AC-001-07 @NFR-017
  Scenario: a forged detector message is refused
    Given train "T101" is Reporting at a known position
    When a detector message for "T101" arrives with a signature that does not verify
    Then the message is refused and logged as "authentication failed"
    And the position of "T101" is unchanged

  @AC-001-08 @FR-012
  Scenario: a fix older than the latest position is ignored
    Given train "T101" has a position from 10:00:05
    When a GPS fix for "T101" taken at 10:00:03 arrives
    Then the position of "T101" is unchanged

  @AC-001-09 @FR-012
  Scenario: a fix for an unknown train alerts the dispatcher
    Given no train "T999" is known to tracking
    When a detector passage for "T999" arrives at a point in region "North"
    Then the dispatcher controlling "North" is alerted "Unknown train T999 detected at <point>"
    And the fix is logged

  @AC-001-10 @FR-013
  Scenario: odometry that disagrees with a detector is reset
    Given train "T101" is in a tunnel with no GPS and its odometry places it 40 yards past detector "D7"
    When "T101" passes detector "D7"
    Then the position of "T101" is set to the known point of "D7"
    And the position is marked degraded until GPS agrees

  @AC-001-11 @FR-013
  Scenario: a position off the network is kept degraded and reported
    Given train "T101" is Reporting
    When its fused position lies on no track section
    Then the position is kept marked degraded
    And the dispatcher controlling the nearest region is alerted "T101 is off the mapped track"

  @AC-001-13 @NFR-015
  Scenario Outline: each existing device type connects through its adapter unchanged
    Given an existing <device> of the type in service, with no change to its software or wiring
    When it is connected to the integration rig through its adapter
    Then its <data> reach tracking as fixes with source, time and accuracy
    
    Examples:
      | device | data |
      | wayside detector | passages |
      | onboard computer | odometry distance and speed |
      | GPS receiver | GPS fixes |

  @AC-001-12 @NFR-011
  Scenario: a tracking node failure loses no kept position
    Given the active tracking node holds positions for 20 trains
    When the active tracking node fails
    Then the standby node answers with the same 20 positions
    And positions keep being published every second
