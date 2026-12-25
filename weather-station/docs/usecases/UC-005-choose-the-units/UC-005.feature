Feature: UC-005 Choose the units
  As the weather watcher
  I want the figures show in units the watcher reads easily

  Requirements: REQ-004

  @AC-005-01 @FR-012
  Scenario: Fahrenheit
    Given the temperature is 20.0 °C
    When the watcher chooses Fahrenheit
    Then the display shows 68.0 °F

  @AC-005-02 @FR-012
  Scenario: Extremes follow the units
    Given the pressure high was 1013 hPa and the watcher chose inches of mercury
    When they ask for the pressure high
    Then it shows 29.91 inHg

  @AC-005-03 @FR-014
  Scenario: The choice survives power loss
    Given the watcher chose mph
    When power is lost and comes back
    Then wind speed still shows in mph
