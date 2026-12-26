Feature: UC-001 Track train location
  As the train traffic management system
  I want every train's position and speed known to within 10 yards and 1.5 mph
  So that routing, monitoring and collision avoidance act on true positions

  Requirements: REQ-005, REQ-014

  @AC-001-01 @FR-007 @NFR-001 @NFR-002
  Scenario: A fix from GPS and the system's own sensors is recorded and announced
    Given train "IC 101" is tracked
    When a GPS reading and a trackside sensor reading for "IC 101" arrive within one reporting interval
    Then a position fix for "IC 101" is recorded with an estimated position error of at most 10 yards and a speed error of at most 1.5 mph
    And "IC 101" is "tracked"
    And "position.determined" is announced for "IC 101"

  @AC-001-02 @FR-008
  Scenario: Without GPS the train is tracked from its own sensors and marked degraded
    Given train "IC 101" is tracked
    When only trackside sensor readings for "IC 101" arrive, with no GPS reading
    Then a position fix for "IC 101" is recorded from the trackside sensors alone
    And "IC 101" is "degraded"

  @AC-001-03 @FR-007
  Scenario: A degraded train is tracked again when GPS returns
    Given train "IC 101" is degraded
    When a fix for "IC 101" that uses a GPS reading is recorded
    Then "IC 101" is "tracked"

  @AC-001-04 @FR-009
  Scenario: A train with no fix within its reporting interval is lost
    Given train "IC 101" is tracked with a reporting interval of 2 seconds
    And its last fix was 3 seconds ago
    When the reporting timer runs
    Then "IC 101" is "lost"
    And "position.lost" is announced for "IC 101" with its last fix

  @AC-001-05 @FR-009
  Scenario: A lost train is tracked again on its next fix
    Given train "IC 101" is lost
    When a fix for "IC 101" that uses a GPS reading is recorded
    Then "IC 101" is "tracked"
    And "position.determined" is announced for "IC 101"

  @AC-001-06 @NFR-001 @NFR-002
  Scenario Outline: A fix whose estimated error misses the accuracy is not used
    Given train "IC 101" is tracked at section "S-12", 300 yards in
    When a fix arrives for "IC 101" with an estimated position error of <position error> yards and a speed error of <speed error> mph
    Then the fix is <used or not>
    And the position of "IC 101" is <position>

    Examples:
      | position error | speed error | used or not | position |
      | 12 | 1.0 | not used | section "S-12", 300 yards in |
      | 8 | 2.0 | not used | section "S-12", 300 yards in |
      | 8 | 1.0 | used | the new fix's position |

  @AC-001-07 @FR-007
  Scenario: A reading for an unknown train is discarded
    Given no train "XX 999" is known to the railway
    When a GPS reading for "XX 999" arrives
    Then no position fix is recorded
    And the reading is logged as "unknown train XX 999"

  @AC-001-08 @FR-007
  Scenario: A reading delivered twice has no further effect
    Given a GPS reading for "IC 101" taken at 10:00:00.000 has been used
    When the same reading arrives again
    Then no second position fix is recorded for 10:00:00.000

  @AC-001-09 @NFR-004 @NFR-001 @NFR-002
  Scenario Outline: The accuracy holds across the speed range
    Given a test train runs past surveyed reference points at <speed> mph
    When its fixes are compared with the reference points and the calibrated speed
    Then every fix is within 10 yards of the reference position and within 1.5 mph of the calibrated speed

    Examples:
      | speed |
      | 0 |
      | 120 |
      | 250 |

  @AC-001-10 @NFR-010
  Scenario: A new kind of location sensor changes only its adapter
    Given the train-tracking core and its port "tracking.ReceiveReadings"
    When a new kind of location sensor is connected through a new adapter
    Then the layer check finds no change in the train-tracking core
    And AC-001-01 to AC-001-09 still pass with readings from the new sensor
