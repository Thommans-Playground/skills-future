Feature: UC-006 Monitor train systems
  As a dispatcher
  I want to know the state of every train's onboard systems
  So that a fault is seen before it stops a train

  Requirements: REQ-002, REQ-004

  @AC-006-01 @FR-016
  Scenario: An onboard reading in range is kept as the latest
    Given train "IC 101" has onboard system "brakes" with brake pressure normally 4.5 to 5.5 bar
    When the onboard computer of "IC 101" sends brake pressure 5.0 bar at 07:00:00
    Then 5.0 bar at 07:00:00 is the latest brake pressure of "IC 101"

  @AC-006-02 @FR-017
  Scenario Outline: A reading outside its normal range is announced
    Given brake pressure is normally 4.5 to 5.5 bar
    When "IC 101" sends brake pressure <value> bar
    Then <outcome>

    Examples:
      | value | outcome |
      | 4.4 | an alert "IC 101: brake pressure out of range" is raised for the dispatchers of its region |
      | 4.5 | no alert is raised |
      | 5.6 | an alert "IC 101: brake pressure out of range" is raised for the dispatchers of its region |

  @AC-006-03 @FR-018
  Scenario: The onboard state shows each system's latest reading
    Given "IC 101" has sent readings of "brakes", "traction" and "doors"
    When the dispatcher of its region opens its onboard state
    Then each of "brakes", "traction" and "doors" is shown with its latest reading, its normal range and when it was read

  @AC-006-04 @FR-016
  Scenario: A reading for an unknown train or system is discarded
    When a reading arrives for onboard system "flux" of "IC 101", which it does not have
    Then it is not kept
    And it is logged as "unknown onboard system flux on IC 101"

  @AC-006-05 @FR-016
  Scenario: A reading delivered twice is kept once
    Given brake pressure 5.0 bar of "IC 101" at 07:00:00 has been kept
    When the same reading arrives again
    Then one reading of 07:00:00 is kept

  @AC-006-06 @FR-018
  Scenario: A dispatcher of another region cannot see the train
    Given dispatcher "D2" runs "South" and "IC 101" is in "North"
    When "D2" opens the onboard state of "IC 101"
    Then the system refuses with "You cannot do this for that region."
