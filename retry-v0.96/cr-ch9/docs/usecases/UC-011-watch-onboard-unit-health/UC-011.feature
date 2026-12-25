Feature: UC-011 Watch onboard units' health
  As the system, for engineers, dispatchers and maintenance crews
  I want each unit's health read, alarmed and foreseen
  So that failures are caught before they stop a train or endanger it

  Requirements: REQ-007, REQ-008

  @AC-011-01 @FR-031 @FR-033
  Scenario: a reading is kept as the unit's history
    Given brake unit "B1" of "T101" is read once a second
    When a reading "temperature 180 °F" arrives at 10:00:00
    Then it is in the history of "B1" at 10:00:00

  @AC-011-02 @FR-032 @NFR-006
  Scenario: an out-of-range reading alarms the cab within 1 second and the dispatcher
    Given "B1" has a safe range for temperature up to 400 °F
    When a reading "temperature 450 °F" is taken at 10:00:00.0
    Then the cab of "T101" shows "B1 temperature 450 °F" in amber with a tone by 10:00:01.0
    And "Dana", controlling the region of "T101", sees the alarm
    And "B1" is Alarm

  @AC-011-03 @FR-032
  Scenario: readings back in range end the alarm
    Given "B1" is Alarm
    When its readings return within its safe range
    Then "B1" is Normal and the alarm is no longer listed as active

  @AC-011-04 @FR-034
  Scenario: the prediction uses readings since the last maintenance and the route ahead
    Given bearing "W3" of "T101" was last maintained on 1 March
    And "T101" has 180 miles of route ahead
    When the prediction runs
    Then it uses only readings of "W3" from 1 March onward and the 180 miles ahead

  @AC-011-05 @FR-035
  Scenario: a likely failure alerts the dispatcher and the maintenance crew with the depot
    Given the threshold is 0.2
    When the likelihood that "W3" fails before the end of the route of "T101" is 0.35
    Then "W3" is AtRisk
    And "Dana" and the maintenance crew are alerted "T101 W3: 35% likely to fail before Bree; nearest depot Cole"
    And "FailureRiskRaised" is published

  @AC-011-06 @FR-034
  Scenario Outline: no prediction is shown as such
    Given <situation>
    When the prediction would run for "W3"
    Then the unit's history shows "<shown>"
    
    Examples:
      | situation | shown |
      | "T101" has no route | no route: no prediction |
      | "W3" has no maintenance on record | prediction marked: no maintenance on record |

  @AC-011-07 @FR-031
  Scenario: readings that stop are shown missing
    Given "B1" is read once a second
    When no reading arrives for 3 seconds
    Then "B1" shows "data missing" on the display and in the cab

  @AC-011-08 @NFR-006
  Scenario: each unit is read at least once a second
    Given "T101" runs for an hour on a test run
    When its readings are counted
    Then every monitored unit has at least one reading in every second, but for radio gaps shown as missing
