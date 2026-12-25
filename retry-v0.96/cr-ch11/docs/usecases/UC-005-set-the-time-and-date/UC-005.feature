Feature: UC-005 Set the time and date
  As the maintainer
  I want to set the station's clock
  So that every reading and extreme carries the right time

  Requirements: REQ-004, REQ-002, REQ-011

  @AC-005-01 @FR-010 @FR-005
  Scenario: The time and date are set
    Given the clock reads 2026-12-25 14:32
    When the maintainer presses "MODE", "DOWN", "ENTER", then "ENTER" for the year, month and day, then "UP" once and "ENTER" for the hour, then "ENTER" for the minute
    Then the message line shows "CLOCK SET"
    And within 1 second the display shows "2026-12-25 15:32"

  @AC-005-02 @FR-010
  Scenario Outline: An impossible date is refused
    Given the maintainer is setting the clock
    When the maintainer enters <date> 10:00 and presses "ENTER" on the minute field
    Then the message line shows "INVALID DATE"
    And the day field flashes
    And the clock is unchanged

    Examples:
      | date |
      | 2027-04-31 |
      | 2027-02-29 |
      | 2026-11-31 |

  @AC-005-03 @FR-010
  Scenario Outline: An abandoned clock setting changes nothing
    Given the maintainer is setting the clock and has moved the hour up 2
    When <event>
    Then the KeypadMode is Normal
    And the clock is unchanged

    Examples:
      | event |
      | the maintainer presses "CANCEL" |
      | 30 seconds pass with no key |

  @AC-005-04 @FR-006 @FR-010
  Scenario Outline: The 24-hour window follows the new time
    Given DailyExtremes holds a temperature low of -3.2 °C at 05:10 on 2026-12-25
    And the clock reads 2026-12-25 14:32
    When the maintainer sets the clock to <new time>
    Then the 24-hour temperature low is <low>

    Examples:
      | new time | low |
      | 2026-12-26 04:00 | -3.2 °C at 05:10 on 2026-12-25 |
      | 2026-12-26 06:00 | the lowest Reading after 06:00 on 2026-12-25 |
      | 2026-12-25 05:00 | the lowest Reading before 05:00 on 2026-12-25 |

  @AC-005-05 @FR-017 @FR-010
  Scenario: The rainfall window follows the new time
    Given 3.0 mm of rain fell at 05:00 on 2026-12-25 and none since
    And the clock reads 2026-12-25 14:32
    When the maintainer sets the clock to 2026-12-26 06:00
    Then the rainfall over the previous 24 hours is 0.0 mm
