Feature: UC-002 Show the weather
  As a weather watcher, reading the station at a glance
  I want all nine measurements, the rainfall included, and the time and date on the display at all times
  So that one glance tells me the weather now

  Requirements: REQ-001, REQ-002, REQ-011

  @AC-002-01 @FR-018
  Scenario: The nine measurements and the time are shown together
    Given every Sensor is Working and the chosen Units are metric
    And the clock reads 2026-12-25 14:32
    When a second passes
    Then the display shows temperature, pressure, humidity, wind speed with direction, wind chill, dew point, temperature trend, pressure trend and rainfall
    And the display shows "2026-12-25 14:32"

  @AC-002-02 @FR-002 @NFR-003
  Scenario Outline: Wind chill in cold and wind
    Given the temperature Reading is <temperature> °C and the wind speed Reading is <wind> km/h
    When a second passes
    Then the wind chill shown is <wind chill> °C, within 0.5 °C

    Examples:
      | temperature | wind | wind chill |
      | -10.0 | 20 | -17.9 |
      | 0.0 | 30 | -6.5 |
      | 5.0 | 10 | 2.7 |
      | -20.0 | 40 | -34.1 |

  @AC-002-03 @FR-002
  Scenario Outline: Wind chill equals the temperature when warm or calm
    Given the temperature Reading is <temperature> °C and the wind speed Reading is <wind> km/h
    When a second passes
    Then the wind chill shown is <temperature> °C

    Examples:
      | temperature | wind |
      | 15.0 | 30 |
      | 2.0 | 3 |

  @AC-002-04 @FR-003 @NFR-003
  Scenario Outline: Dew point from temperature and humidity
    Given the temperature Reading is <temperature> °C and the humidity Reading is <humidity> %
    When a second passes
    Then the dew point shown is <dew point> °C, within 0.5 °C

    Examples:
      | temperature | humidity | dew point |
      | 20.0 | 50 | 9.3 |
      | 10.0 | 80 | 6.7 |
      | 25.0 | 90 | 23.2 |
      | 0.0 | 60 | -6.8 |

  @AC-002-05 @FR-004
  Scenario Outline: A trend compares now with 3 hours ago
    Given the <kind> Reading 3 hours ago was <then>
    And the <kind> Reading now is <now>
    When a second passes
    Then the <kind> trend shown is "<trend>"

    Examples:
      | kind | then | now | trend |
      | pressure | 1015.0 hPa | 1012.5 hPa | falling |
      | pressure | 1015.0 hPa | 1015.4 hPa | steady |
      | pressure | 1015.0 hPa | 1016.6 hPa | rising |
      | temperature | 12.0 °C | 14.5 °C | rising |
      | temperature | 12.0 °C | 12.6 °C | steady |
      | temperature | 12.0 °C | 9.0 °C | falling |

  @AC-002-06 @FR-004
  Scenario: No trend before 3 hours of history
    Given the station started 2 hours ago
    When a second passes
    Then the temperature trend and the pressure trend are shown as "--"

  @AC-002-07 @FR-012
  Scenario Outline: A missing input makes the derived value missing
    Given the <sensor> Sensor is Failed
    When a second passes
    Then <shown> are shown as "---"
    And every other value is shown as usual

    Examples:
      | sensor | shown |
      | humidity | humidity and dew point |
      | wind speed | wind speed and wind chill |
      | temperature | temperature, wind chill and dew point |
      | rain gauge | rainfall |

  @AC-002-08 @NFR-001
  Scenario: A changed value is on the display within 2 seconds
    Given the temperature SensorHardware gives 18.0 °C and the display shows 18.0 °C
    When the temperature SensorHardware starts giving 19.0 °C
    Then within 2 seconds the display shows 19.0 °C

  @AC-002-09 @FR-005
  Scenario: The time shown follows the clock
    Given the clock reads 2026-12-25 23:59:59
    When 2 seconds pass
    Then the display shows "2026-12-26 00:00"

  @AC-002-10 @FR-017 @FR-018
  Scenario Outline: The rainfall shown is the last 24 hours' total
    Given the chosen Units are metric
    And <rain> of rain fell in the previous 24 hours
    When a second passes
    Then the display shows rainfall "<shown>"

    Examples:
      | rain | shown |
      | 12.7 mm | 12.7 mm |
      | no rain | 0.0 mm |
