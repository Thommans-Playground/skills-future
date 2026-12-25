Feature: UC-006 Start the station
  As the maintainer
  I want the station comes up knowing which devices work, with what it kept before

  Requirements: REQ-009, REQ-010

  @AC-006-01 @FR-015
  Scenario: A device that does not answer is shown
    Given the wind vane is unplugged
    When the station starts
    Then the display says the wind vane does not answer, then shows the weather with wind direction missing

  @AC-006-02 @FR-015
  Scenario: All devices answer
    Given every device is connected
    When the station starts
    Then the usual display appears with no message

  @AC-006-03 @FR-014
  Scenario: Kept data comes back
    Given the temperature calibration was -0.5 °C and the low was 3 °C at 05:10
    When power is lost at 06:00 and back at 06:05
    Then the calibration is -0.5 °C and the low is 3 °C at 05:10

  @AC-006-04 @FR-014
  Scenario: Nothing kept
    Given the store is empty
    When the station starts
    Then it says it starts fresh, with no calibrations and default units
