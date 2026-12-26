Feature: UC-007 Predict failure
  As the train traffic management system
  I want to estimate how likely each onboard system is to fail before the end of the route
  So that a train is serviced before it fails on the line

  Requirements: REQ-008

  @AC-007-01 @FR-019
  Scenario: A route issued starts a prediction for each onboard system
    Given train "IC 101" has onboard systems "brakes", "traction" and "doors"
    When a route for "IC 101" ending at 09:00 is issued
    Then a failure prediction up to 09:00 is recorded for each of "brakes", "traction" and "doors"

  @AC-007-02 @FR-020
  Scenario Outline: A likelihood above its threshold warns the dispatcher
    Given the failure threshold of "traction" is 20%
    When the prediction for "traction" of "IC 101" is <likelihood>
    Then <outcome>

    Examples:
      | likelihood | outcome |
      | 21% | an alert "IC 101: traction likely to fail before 09:00" is raised for the dispatchers of its region |
      | 20% | no alert is raised |

  @AC-007-03 @FR-019
  Scenario: The prediction is made again during the journey
    Given "IC 101" is on its route and the prediction interval is 10 minutes
    When 10 minutes pass
    Then a new prediction for each onboard system of "IC 101" is recorded from its latest readings

  @AC-007-04 @FR-019
  Scenario: Too few readings give an unknown prediction
    Given "traction" of "IC 101" has sent no readings
    When a route for "IC 101" is issued
    Then the prediction for "traction" is recorded as unknown
    And the warning list shows "IC 101: traction, too few readings to predict"
