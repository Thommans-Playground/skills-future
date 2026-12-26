Feature: UC-004 Monitor traffic
  As a dispatcher
  I want to see every train in my region and be alerted when one strays
  So that I can act before a delay or danger grows

  Requirements: REQ-006, REQ-005

  @AC-004-01 @FR-010
  Scenario: The region picture shows every train with its position, speed and route
    Given dispatcher "D1" runs region "North"
    And trains "IC 101" and "IC 205" are tracked in "North"
    When "D1" opens the picture of "North"
    Then it shows "IC 101" and "IC 205", each with its section, position in yards, speed in mph, tracking status and route

  @AC-004-02 @FR-011
  Scenario Outline: A train off its plan beyond the tolerance raises an alert
    Given the off-plan tolerance is 200 yards
    And "IC 101" is planned at section "S-11", 300 yards in, at 07:10
    When a fix shows "IC 101" <distance> yards from there at 07:10
    Then <outcome>

    Examples:
      | distance | outcome |
      | 250 | an alert "IC 101 is off its plan" is raised for the dispatchers of "North" |
      | 150 | no alert is raised |

  @AC-004-03 @FR-011
  Scenario: The alert clears when the train is back on plan
    Given an alert "IC 101 is off its plan" is raised
    When a fix shows "IC 101" within the tolerance of its plan
    Then the alert is "cleared"

  @AC-004-04 @FR-009
  Scenario: A lost train raises an alert for its region's dispatchers
    Given "IC 101" is in region "North"
    When the position of "IC 101" is lost
    Then an alert "IC 101: position lost" is raised for the dispatchers of "North"
    And the picture shows "IC 101" at its last fix, marked "lost"

  @AC-004-05 @FR-011
  Scenario: An alert goes to the train's region only
    Given dispatcher "D1" runs "North" and "D2" runs "South"
    When an alert is raised for "IC 101" in "North"
    Then "D1" sees it within 1 second
    And "D2" does not see it

  @AC-004-06 @FR-010
  Scenario: A dispatcher cannot see another region
    Given dispatcher "D1" runs region "North" only
    When "D1" opens the picture of "South"
    Then the system refuses with "You cannot do this for that region."

  @AC-004-07 @NFR-009
  Scenario: The picture opens within a second
    Given the system is at the peak load of the load page, with 200 trains
    When the dispatcher opens the region picture
    Then it is shown within 1 second

  @AC-004-08 @FR-011 @NFR-007
  Scenario: An event delivered twice raises one alert
    Given an off-plan fix for "IC 101" has raised one alert
    When the same position event arrives again
    Then there is still one raised alert for "IC 101"
