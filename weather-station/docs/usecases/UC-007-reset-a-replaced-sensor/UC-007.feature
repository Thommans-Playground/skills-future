Feature: UC-007 Reset a replaced sensor
  As the maintainer
  I want a new sensor starts with no correction meant for the old one

  Requirements: REQ-009

  @AC-007-01 @FR-016
  Scenario: A replaced sensor is reset
    Given the temperature sensor was calibrated by -0.5 °C and has been replaced
    When the maintainer resets its calibration and confirms
    Then readings are no longer corrected

  @AC-007-02 @FR-016
  Scenario: Not confirmed, nothing changes
    Given the temperature sensor is calibrated by -0.5 °C
    When the maintainer starts a reset and does not confirm
    Then readings are still corrected by -0.5 °C
