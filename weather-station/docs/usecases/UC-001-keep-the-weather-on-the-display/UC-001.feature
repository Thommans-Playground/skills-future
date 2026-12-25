Feature: UC-001 Keep the weather on the display
  As the timer
  I want the display always shows the weather now: all eight figures and the time, each right or marked missing

  Requirements: REQ-001, REQ-002, REQ-003, REQ-004, REQ-010

  @AC-001-01 @FR-001
  Scenario: Readings are taken and shown
    Given the temperature sensor reads 12.0 °C, the clock says 09:00
    When a second of beats passes
    Then the display shows 12.0 °C and 09:00

  @AC-001-02 @FR-002
  Scenario: Wind direction has 16 points
    Given the vane is at position 5 of 16
    When the wind direction is read
    Then the display shows ENE

  @AC-001-03 @FR-003
  Scenario: Wind speed from the cups
    Given the cups turned 30 times in 3 seconds and one turn is 0.5 m
    When the wind speed is worked out
    Then the display shows 18 km/h

  @AC-001-04 @FR-004
  Scenario: Wind chill where it applies
    Given it is -5 °C with wind at 30 km/h
    When the wind chill is worked out
    Then the display shows -13 °C, within 0.5 °C

  @AC-001-05 @FR-005
  Scenario: Dew point
    Given it is 20 °C with 50% humidity
    When the dew point is worked out
    Then the display shows 9.3 °C, within 0.5 °C

  @AC-001-06 @FR-006
  Scenario: A rising trend
    Given the pressure rose from 1010 to 1014 hPa over 3 hours
    When the trend is worked out
    Then the display shows the pressure rising

  @AC-001-07 @FR-007
  Scenario: Extremes kept for a day
    Given the temperature was 3 °C at 05:10 and 14 °C at 14:30 today
    When the extremes are read at 20:00
    Then the low is 3 °C at 05:10 and the high 14 °C at 14:30

  @AC-001-08 @FR-007
  Scenario: A day-old reading drops out
    Given the low of 1 °C was at 05:00 yesterday
    When it is 05:01 today
    Then the low is no longer 1 °C

  @AC-001-09 @FR-008
  Scenario: All eight figures at once
    Given every sensor answers
    When the display is redrawn
    Then it shows temperature, pressure, humidity, wind speed and direction, wind chill, dew point, both trends, and the time and date

  @AC-001-10 @FR-013
  Scenario: A failed sensor shows missing
    Given the humidity sensor stops answering
    When the display is redrawn
    Then humidity and dew point show as missing; the others still show

  @AC-001-11 @FR-013
  Scenario: Out of range is missing
    Given the pressure sensor reads 2000 hPa, outside its range
    When it is read
    Then pressure and its trend show as missing

  @AC-001-12 @NFR-002
  Scenario: Readings are fresh
    Given a fixed clock and a fake display
    When two seconds of beats pass
    Then every figure shown was read in the last 2 seconds

  @AC-001-13 @NFR-003
  Scenario: Warm wind chill equals the temperature
    Given it is 15 °C with wind at 20 km/h
    When the wind chill is worked out
    Then the display shows 15 °C
