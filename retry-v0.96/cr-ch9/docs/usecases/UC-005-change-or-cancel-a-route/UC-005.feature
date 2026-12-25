Feature: UC-005 Change or cancel a train's route
  As a dispatcher
  I want to change a running train's route, or cancel one not started
  So that trains follow the traffic as it is, not as it was planned

  Requirements: REQ-002, REQ-012

  @AC-005-01 @FR-009 @FR-018
  Scenario: a running train's route is changed
    Given train "T101" runs on Active route "R-77" over section "S14", which was just taken out of service
    When "Dana" changes the remaining route to go by "S20" and "S21" and submits
    Then a new route is Issued and sent to the cab of "T101"
    And "R-77" stays Active until the engineer acknowledges

  @AC-005-02 @FR-009
  Scenario: the acknowledgement swaps the routes
    Given a new route for "T101" is Issued beside Active "R-77"
    When the engineer presses the acknowledge key
    Then the new route is Active and "R-77" is Replaced
    And the claims of "R-77" beyond the junction are released

  @AC-005-03 @FR-009
  Scenario Outline: a change that cannot apply leaves the old route
    Given "T101" runs on Active route "R-77"
    When "Dana" submits a change and <what happens>
    Then she is told "<message>"
    And "R-77" stays Active and unchanged
    
    Examples:
      | what happens | message |
      | new section "S20" is out of service | Section S20 is not available: out of service |
      | no acknowledgement arrives in 60 seconds | T101 has not acknowledged its new route |
      | "T101" passes the junction first | T101 has passed the junction; the change cannot apply |

  @AC-005-04 @FR-010
  Scenario: an unstarted route is cancelled
    Given route "R-80" of "T300" is Issued and "T300" has not started it
    When "Dana" cancels "R-80"
    Then "R-80" is Cancelled
    And its claims are released
    And the cab of "T300" is told the route is cancelled

  @AC-005-05 @FR-010
  Scenario: a running route cannot be cancelled
    Given "T101" runs on Active route "R-77"
    When "Dana" cancels "R-77"
    Then she is told "The train is running; change its route instead"
    And "R-77" stays Active

  @AC-005-06 @FR-009
  Scenario: two dispatchers changing one route at once
    Given "Dana" and "Eli" both opened route "R-77"
    When "Eli" submits a change and then "Dana" submits hers
    Then "Dana" is told "This route was changed by someone else; reload it"

  @AC-005-07 @FR-009
  Scenario: a finished route cannot be changed
    Given route "R-60" is Completed
    When "Dana" changes it
    Then she is told "This route is finished"
