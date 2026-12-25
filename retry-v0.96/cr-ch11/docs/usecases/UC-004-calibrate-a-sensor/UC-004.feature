Feature: UC-004 Calibrate a sensor
  As the maintainer
  I want to correct a sensor against a known value
  So that its readings can be trusted

  Requirements: REQ-004, REQ-011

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

  @AC-004-08 @FR-009
  Scenario: The rain gauge is calibrated against a known amount of water
    Given the rain gauge Sensor is Working with no Calibration
    When the maintainer presses "MODE", "ENTER", "RAIN"
    And pours water through the gauge so that it tips 40 times, and the message line shows "CAL RAIN 10.2 MM"
    And the maintainer presses "UP" 8 times, to 11.0 mm, then "ENTER"
    Then the message line shows "CAL RAIN DONE"
    And the rain gauge's Calibration factor is 1.083
    And each later tip counts as 0.275 mm of rain

  @AC-004-09 @FR-009
  Scenario: A rain gauge calibration with no tip is refused
    Given the maintainer is calibrating the rain gauge and it has not tipped
    When the maintainer presses "ENTER"
    Then the message line shows "CAL RAIN NO TIPS"
    And the KeypadMode is still Calibrating
    And the rain gauge's Calibration is unchanged

  @AC-004-10 @FR-009
  Scenario Outline: A rain gauge factor outside its limits is refused
    Given the maintainer is calibrating the rain gauge and it has tipped 40 times
    When the maintainer sets the value to <amount> and presses "ENTER"
    Then the message line shows "OUT OF RANGE"
    And the KeypadMode is still Calibrating
    And the rain gauge's Calibration is unchanged

    Examples:
      | amount |
      | 13.0 mm |
      | 8.0 mm |

  @AC-004-11 @FR-009
  Scenario: A slow pour does not time out
    Given the maintainer is calibrating the rain gauge and it has not tipped
    When the gauge tips once every 20 seconds for 2 minutes and no key is pressed
    Then the KeypadMode is still Calibrating
    And the message line shows "CAL RAIN 1.5 MM"
