Feature: UC-004 Calibrate a sensor
  As the maintainer
  I want to correct a sensor against a known value
  So that its readings can be trusted

  Requirements: REQ-004

  @AC-004-01 @FR-009
  Scenario: A sensor is calibrated against a reference value
    Given the temperature Sensor is Working with no Calibration and its SensorHardware gives 21.4 °C
    When the maintainer presses "MODE", "ENTER", "TEMP", then "DOWN" 5 times, then "ENTER"
    Then the message line shows "CAL TEMP DONE"
    And the temperature Sensor's Calibration offset is -0.5 °C
    And when the SensorHardware next gives 22.0 °C the temperature shown is 21.5 °C

  @AC-004-02 @FR-009
  Scenario Outline: A reference value outside the Sensor's range is refused
    Given the maintainer is calibrating the <sensor> Sensor
    When the maintainer sets the value to <value> and presses "ENTER"
    Then the message line shows "OUT OF RANGE"
    And the KeypadMode is still Calibrating
    And the <sensor> Sensor's Calibration is unchanged

    Examples:
      | sensor | value |
      | temperature | 61.0 °C |
      | humidity | 101 % |
      | pressure | 869.9 hPa |

  @AC-004-03 @FR-009
  Scenario Outline: A sensor with no Reading cannot be calibrated
    Given the humidity Sensor is <state>
    When the maintainer presses "MODE", "ENTER", "HUM", then "ENTER"
    Then the message line shows "CAL HUM NO READING"
    And the humidity Sensor's Calibration is unchanged

    Examples:
      | state |
      | Failed |
      | Unchecked |

  @AC-004-04 @FR-009
  Scenario Outline: An abandoned calibration changes nothing
    Given the maintainer is calibrating the pressure Sensor and has pressed "UP" 3 times
    When <event>
    Then the message line is empty
    And the KeypadMode is Normal
    And the pressure Sensor's Calibration is unchanged

    Examples:
      | event |
      | the maintainer presses "CANCEL" |
      | 30 seconds pass with no key |

  @AC-004-05 @FR-009 @FR-013
  Scenario: A calibration survives a power cut
    Given the temperature Sensor's Calibration offset was set to -0.5 °C
    When the power is cut and comes back
    Then the temperature Sensor's Calibration offset is -0.5 °C

  @AC-004-06 @FR-009
  Scenario: Sampling during a calibration uses one Calibration or the other, never half
    Given the temperature Sensor's Calibration offset is 0.0 °C and it is sampled every second
    When the maintainer commits an offset of -0.5 °C
    Then every temperature Reading before the commit is corrected by 0.0 °C
    And every temperature Reading after the commit is corrected by -0.5 °C

  @AC-004-07 @FR-009
  Scenario: The wind vane is calibrated to true north
    Given the wind direction Sensor reads N while the reference says NNE
    When the maintainer presses "MODE", "ENTER", "WIND", "WIND", then "UP" once, then "ENTER"
    Then the message line shows "CAL WDIR DONE"
    And a vane position that read N is shown as NNE
