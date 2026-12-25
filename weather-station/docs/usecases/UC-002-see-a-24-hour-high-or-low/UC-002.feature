Feature: UC-002 See a 24-hour high or low
  As the weather watcher
  I want the watcher sees how high or low one measurement went in the last day, and when

  Requirements: REQ-003, REQ-005

  @AC-002-01 @FR-009
  Scenario: The day's low with its time
    Given the temperature low today was 3 °C at 05:10
    When the watcher presses temperature, then low
    Then the display shows 3 °C at 05:10

  @AC-002-02 @FR-009
  Scenario: Back to the usual display
    Given the display shows the temperature low
    When 5 seconds pass
    Then the usual display is back

  @AC-002-03 @FR-009
  Scenario: No readings yet
    Given the station started a minute ago and the humidity sensor has failed
    When the watcher asks for the humidity high
    Then the display shows it as missing

  @AC-002-04 @NFR-005
  Scenario: Found within 3 key presses
    Given 5 first-time users
    When each is asked to find the pressure high
    Then each does it within 3 key presses
