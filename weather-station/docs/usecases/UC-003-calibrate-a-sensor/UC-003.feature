Feature: UC-003 Calibrate a sensor
  As the weather watcher
  I want a sensor's readings match a known value from now on

  Requirements: REQ-006

  @AC-003-01 @FR-010
  Scenario: A sensor is calibrated
    Given the temperature sensor reads 21.4 °C and a trusted thermometer says 20.9 °C
    When the watcher calibrates it to 20.9
    Then the display shows 20.9 °C and later readings are 0.5 °C lower than raw

  @AC-003-02 @FR-010
  Scenario: A failed sensor cannot be calibrated
    Given the humidity sensor has failed
    When the watcher chooses to calibrate it
    Then they are told it cannot be calibrated now

  @AC-003-03 @FR-010
  Scenario: Out of range is refused
    Given the pressure sensor's range is 870 to 1085 hPa
    When the watcher enters 1200
    Then it is refused and the calibration is unchanged

  @AC-003-04 @FR-014
  Scenario: Calibration survives power loss
    Given the temperature sensor is calibrated by -0.5 °C
    When power is lost and comes back
    Then readings are still corrected by -0.5 °C
