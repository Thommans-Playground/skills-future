Feature: UC-006 Choose units
  As a weather watcher
  I want the values in the units I think in
  So that I read them without converting

  Requirements: REQ-006, REQ-008, REQ-011

  @AC-006-01 @FR-011
  Scenario Outline: Values are shown in the chosen Units
    Given the temperature Reading is 20.0 °C, the pressure Reading is 1013.2 hPa, the wind speed Reading is 36 km/h and the rainfall over the previous 24 hours is 12.7 mm
    And the chosen Units are <from>
    When the watcher presses "MODE", "DOWN", "DOWN", "ENTER", "UP", then "ENTER"
    Then within 1 second the display shows temperature <temperature>, pressure <pressure>, wind speed <wind> and rainfall <rain>

    Examples:
      | from | temperature | pressure | wind | rain |
      | metric | 68.0 °F | 29.92 inHg | 22 mph | 0.50 in |
      | imperial | 20.0 °C | 1013.2 hPa | 36 km/h | 12.7 mm |

  @AC-006-02 @FR-011
  Scenario Outline: An abandoned choice changes nothing
    Given the chosen Units are metric and the watcher has pressed "MODE", "DOWN", "DOWN", "ENTER", "UP"
    When <event>
    Then the KeypadMode is Normal
    And the chosen Units are metric

    Examples:
      | event |
      | the watcher presses "CANCEL" |
      | 30 seconds pass with no key |

  @AC-006-03 @FR-011
  Scenario: Changing units never changes what is kept
    Given the 24-hour temperature low is -3.2 °C at 05:10 and the chosen Units are metric
    When the watcher chooses imperial and then metric again
    Then the 24-hour temperature low is -3.2 °C at 05:10

  @AC-006-04 @FR-013
  Scenario: The chosen Units survive a power cut
    Given the chosen Units are imperial
    When the power is cut and comes back
    Then the display shows values in imperial units
