Feature: UC-001 Sample the sensors
  As the station, with no one acting
  I want a fresh, corrected Reading from every Sensor each second, and the 24-hour extremes kept up to date
  So that the display and the keypad lookups always have the weather now

  Requirements: REQ-001, REQ-002, REQ-007, REQ-008

  @AC-001-01 @FR-001 @NFR-005
  Scenario Outline: Each Sensor is read once a second
    Given the station has been running for 60 seconds with every Sensor answering
    When the reads of each Sensor in those 60 seconds are counted
    Then the <sensor> Sensor has been read 60 times

    Examples:
      | sensor |
      | temperature |
      | pressure |
      | humidity |
      | wind speed |
      | wind direction |

  @AC-001-02 @FR-001
  Scenario: A raw value is corrected by the Sensor's Calibration
    Given the temperature Sensor has a Calibration offset of -0.5 °C
    When the temperature SensorHardware gives 22.0 °C
    Then the temperature Reading kept is 21.5 °C, with the time of the tick

  @AC-001-03 @FR-012
  Scenario Outline: A sensor that fails gives a missing Reading
    Given the humidity Sensor is Working with a Reading of 55 %
    When the humidity SensorHardware gives <answer>
    Then the humidity Reading is missing
    And the humidity Sensor is Failed

    Examples:
      | answer |
      | no answer |
      | 104 % |
      | -3 % |

  @AC-001-04 @FR-012
  Scenario: A failed Sensor that answers again is used again
    Given the humidity Sensor is Failed
    When the humidity SensorHardware gives 61 %
    Then the humidity Reading is 61 %
    And the humidity Sensor is Working

  @AC-001-05 @FR-006
  Scenario: A new high is kept with its time
    Given the 24-hour temperature high is 18.0 °C at 13:05
    When a temperature Reading of 18.4 °C is taken at 14:32
    Then the 24-hour temperature high is 18.4 °C at 14:32

  @AC-001-06 @FR-006
  Scenario: An extreme older than 24 hours drops out
    Given the only Reading below 2.0 °C in the window is a temperature low of -3.2 °C at 05:10 yesterday
    And the next lowest temperature in the window is 2.0 °C at 23:40 yesterday
    When the clock reaches 05:11 today and the temperature is sampled
    Then the 24-hour temperature low is 2.0 °C at 23:40

  @AC-001-07 @FR-006
  Scenario: Of two equal highs the later is kept
    Given the 24-hour pressure high is 1021.4 hPa at 09:00
    When a pressure Reading of 1021.4 hPa is taken at 11:20
    Then the 24-hour pressure high is 1021.4 hPa at 11:20

  @AC-001-08 @FR-006 @FR-012
  Scenario: A missing Reading never becomes an extreme
    Given the 24-hour humidity low is 40 % at 15:00
    When the humidity Sensor gives no answer at 16:00
    Then the 24-hour humidity low is still 40 % at 15:00

  @AC-001-09 @FR-006
  Scenario: A wind extreme keeps the direction at that moment
    Given the 24-hour wind high is 30 km/h at 01:00
    When a wind speed Reading of 52 km/h and a wind direction Reading of NW are taken at 03:15
    Then the 24-hour wind high is 52 km/h from NW at 03:15

  @AC-001-10 @FR-013
  Scenario: A power cut during a save leaves the last whole copy
    Given DailyExtremes was saved whole at 14:00 with a temperature high of 18.4 °C
    When the power is cut halfway through the save at 14:01
    And the station starts again
    Then the temperature high loaded is 18.4 °C, from the 14:00 copy

  @AC-001-11 @NFR-002
  Scenario: No tick is missed in an hour of running
    Given the station runs on the target machine with every device attached
    When it runs for one hour
    Then the count of ticks whose work did not finish before the next tick is 0
