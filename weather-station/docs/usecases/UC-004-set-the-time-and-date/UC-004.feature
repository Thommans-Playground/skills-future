Feature: UC-004 Set the time and date
  As the weather watcher
  I want the clock shows the right time, so the extremes carry the right times

  Requirements: REQ-007

  @AC-004-01 @FR-011
  Scenario: The clock is set
    Given the clock says 08:00 on 1 March
    When the watcher sets 09:15 on 2 March
    Then the display shows 09:15 on 2 March

  @AC-004-02 @FR-011
  Scenario: An impossible date is refused
    Given the clock says 1 April
    When the watcher enters 31 April
    Then it is refused and the clock is unchanged

  @AC-004-03 @FR-011
  Scenario: A big jump moves the window
    Given a low of 2 °C was taken at 05:00 on 1 March
    When the watcher sets the clock to 10:00 on 3 March
    Then the 2 °C low no longer counts
