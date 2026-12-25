Feature: UC-008 Clear a replaced sensor's calibration
  As the maintainer
  I want to start a replaced sensor without the old one's correction
  So that its readings are not skewed by a correction meant for another sensor

  Requirements: REQ-010, REQ-011

  @AC-008-01 @FR-015
  Scenario: A replaced sensor's calibration is cleared
    Given the temperature Sensor's Calibration offset is -0.5 °C
    When the maintainer presses "MODE", "ENTER", "TEMP", "MODE", then "ENTER"
    Then the message line shows "CAL TEMP CLEARED"
    And the temperature Sensor has no Calibration
    And when its SensorHardware next gives 22.0 °C the temperature shown is 22.0 °C

  @AC-008-02 @FR-015
  Scenario Outline: An abandoned clear changes nothing
    Given the message line shows "CLEAR CAL TEMP? ENTER"
    When <event>
    Then the KeypadMode is Normal
    And the temperature Sensor's Calibration offset is still -0.5 °C

    Examples:
      | event |
      | the maintainer presses "CANCEL" |
      | 30 seconds pass with no key |

  @AC-008-03 @FR-015
  Scenario: A failed sensor's calibration can be cleared
    Given the humidity Sensor is Failed with a Calibration offset of 3 %
    When the maintainer presses "MODE", "ENTER", "HUM", "MODE", then "ENTER"
    Then the humidity Sensor has no Calibration
    And the humidity Sensor is Unchecked until its next sample

  @AC-008-04 @FR-015 @FR-013
  Scenario: A cleared calibration stays cleared after a power cut
    Given the temperature Sensor's Calibration was cleared
    When the power is cut and comes back
    Then the temperature Sensor has no Calibration

  @AC-008-05 @FR-015
  Scenario: A replaced rain gauge's calibration is cleared
    Given the rain gauge's Calibration factor is 1.10
    When the maintainer presses "MODE", "ENTER", "RAIN", "MODE", then "ENTER"
    Then the message line shows "CAL RAIN CLEARED"
    And the rain gauge has no Calibration
    And each later tip counts as 0.254 mm of rain
