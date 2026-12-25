Feature: UC-007 Start up the station
  As the station, at power-on
  I want to carry on with what was saved and check every sensor
  So that a power cut loses nothing that matters and a dead sensor is seen at once

  Requirements: REQ-008, REQ-009, REQ-011

  @AC-007-01 @FR-013
  Scenario: What was saved is back after a power cut
    Given before the power was cut the temperature Calibration offset was -0.5 °C, the chosen Units were imperial and the 24-hour temperature low was -3.2 °C at 05:10
    And the power was off from 06:00 to 06:20
    When the power comes on at 06:20
    Then the temperature Calibration offset is -0.5 °C
    And the display shows values in imperial units
    And the 24-hour temperature low is -3.2 °C at 05:10

  @AC-007-02 @FR-013
  Scenario: Readings older than 24 hours are dropped at start-up
    Given the saved 24-hour temperature low is -3.2 °C at 05:10 on 2026-12-24
    When the power comes on at 07:00 on 2026-12-25
    Then the -3.2 °C low is no longer the 24-hour temperature low

  @AC-007-03 @FR-014
  Scenario: A sensor that does not answer is shown at start-up
    Given the humidity SensorHardware does not answer
    When the power comes on
    Then the humidity Sensor is Failed
    And humidity and dew point are shown as "---"
    And the message line shows "CHECK HUM"

  @AC-007-04 @FR-013
  Scenario Outline: A record that cannot be loaded starts empty
    Given the NonVolatileStore <state>
    When the power comes on
    Then no Sensor has a Calibration, DailyExtremes and RainfallTotal are empty and the chosen Units are metric
    And the message line shows "<message>"

    Examples:
      | state | message |
      | has never been written | START OK |
      | holds unreadable records | STORE RESET |

  @AC-007-05 @FR-014
  Scenario: Every sensor answers
    Given every SensorHardware answers in range
    When the power comes on
    Then every Sensor is Working
    And the message line shows "START OK"
    And the KeypadMode is Normal

  @AC-007-06 @FR-021
  Scenario: The rainfall is back after a power cut
    Given before the power was cut 12.7 mm of rain had fallen between 05:00 and 05:30, and the 24-hour rainfall high was 6.35 mm/h at 05:30
    And the power was off from 06:00 to 06:20
    When the power comes on at 06:20
    Then the rainfall over the previous 24 hours is 12.7 mm
    And the 24-hour rainfall high is 6.35 mm/h at 05:30

  @AC-007-07 @FR-017
  Scenario: Rain older than 24 hours is dropped at start-up
    Given the saved rainfall is 3.0 mm, all of it at 05:10 on 2026-12-24
    When the power comes on at 07:00 on 2026-12-25
    Then the rainfall over the previous 24 hours is 0.0 mm
