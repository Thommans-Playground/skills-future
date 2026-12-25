Feature: UC-003 Look up a 24-hour high or low
  As a weather watcher
  I want to call up the day's high or low of a measurement and when it happened
  So that I know how cold, windy or humid it got overnight

  Requirements: REQ-003, REQ-011

  @AC-003-01 @FR-008
  Scenario Outline: The high or low is shown with its time
    Given the chosen Units are metric
    And the 24-hour <kind> <which> is <value> at <time>
    When the watcher presses "<which key>" and then "<measurement key>"
    Then the message line shows "<line>"
    And the nine values are still shown

    Examples:
      | kind | which | value | time | which key | measurement key | line |
      | temperature | high | 24.1 °C | 14:32 | HIGH | TEMP | TEMP HIGH 24.1 C 14:32 |
      | temperature | low | -3.2 °C | 05:10 | LOW | TEMP | TEMP LOW -3.2 C 05:10 |
      | pressure | low | 998.4 hPa | 02:00 | LOW | PRES | PRES LOW 998.4 HPA 02:00 |
      | humidity | high | 96 % | 06:45 | HIGH | HUM | HUM HIGH 96 % 06:45 |

  @AC-003-02 @FR-008
  Scenario: A wind extreme shows its direction
    Given the chosen Units are metric
    And the 24-hour wind high is 52 km/h from NW at 03:15
    When the watcher presses "HIGH" and then "WIND"
    Then the message line shows "WIND HIGH 52 KMH NW 03:15"

  @AC-003-03 @FR-008
  Scenario: No Reading in the window
    Given the humidity Sensor has been Failed for the whole of the last 24 hours
    When the watcher presses "LOW" and then "HUM"
    Then the message line shows "HUM LOW NO DATA"

  @AC-003-04 @FR-008
  Scenario Outline: A key with no meaning is ignored
    Given the watcher has pressed "HIGH" and the message line shows "HIGH: PICK"
    When the watcher presses "<key>"
    Then the message line still shows "HIGH: PICK"
    And nothing is changed

    Examples:
      | key |
      | UP |
      | DOWN |
      | ENTER |

  @AC-003-05 @NFR-004 @FR-020
  Scenario Outline: Each high and low is reached in at most 3 key presses
    Given the display is in its normal state
    When the watcher asks for the <which> of <kind>
    Then it is on the message line after 2 key presses

    Examples:
      | which | kind |
      | high | temperature |
      | low | temperature |
      | high | pressure |
      | low | pressure |
      | high | humidity |
      | low | humidity |
      | high | wind |
      | low | wind |
      | high | rainfall |

  @AC-003-06 @FR-008
  Scenario Outline: The shown extreme is cleared
    Given the message line shows "TEMP HIGH 24.1 C 14:32"
    When <event>
    Then the message line is empty
    And the next "HIGH" starts a new lookup

    Examples:
      | event |
      | 10 seconds pass with no key |
      | the watcher presses "CANCEL" |

  @AC-003-07 @FR-008
  Scenario: The prompt is cleared when no measurement key follows
    Given the watcher has pressed "LOW" and the message line shows "LOW: PICK"
    When 5 seconds pass with no key
    Then the message line is empty

  @AC-003-08 @FR-008
  Scenario: A new extreme replaces the one shown
    Given the message line shows "TEMP HIGH 24.1 C 14:32"
    When a temperature Reading of 24.6 °C is taken at 14:40
    Then within 1 second the message line shows "TEMP HIGH 24.6 C 14:40"

  @AC-003-09 @FR-020
  Scenario Outline: The rainfall high is the highest rain rate, with its time
    Given the chosen Units are <units>
    And the 24-hour rainfall high is 6.35 mm/h at 03:59
    When the watcher presses "HIGH" and then "RAIN"
    Then the message line shows "<line>"
    And the nine values are still shown

    Examples:
      | units | line |
      | metric | RAIN HIGH 6.4 MM/H 03:59 |
      | imperial | RAIN HIGH 0.25 IN/H 03:59 |

  @AC-003-10 @FR-020
  Scenario: Rainfall has no low
    Given the watcher has pressed "LOW" and the message line shows "LOW: PICK"
    When the watcher presses "RAIN"
    Then the message line still shows "LOW: PICK"
    And nothing is changed

  @AC-003-11 @FR-020
  Scenario Outline: No rain, or no Reading, in the window
    Given <state>
    When the watcher presses "HIGH" and then "RAIN"
    Then the message line shows "<line>"

    Examples:
      | state | line |
      | no rain has fallen in the previous 24 hours | RAIN HIGH 0.0 MM/H |
      | the rain gauge Sensor has been Failed for the whole of the last 24 hours | RAIN HIGH NO DATA |
