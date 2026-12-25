Feature: UC-008 Protect trains from collision
  As the system, on behalf of dispatchers and engineers
  I want every loss of safe separation seen and acted on in time
  So that no two trains meet

  Requirements: REQ-006

  @AC-008-01 @FR-024
  Scenario: converging trains are predicted to lose separation
    Given trains "T101" at 200 mph and "T205" at 60 mph run in the same direction on track through "S12" and "S13"
    And the safe separation of "T101" at 200 mph is 3,000 yards and the look-ahead is 60 seconds
    When the projection puts them 2,400 yards apart within 40 seconds
    Then a Conflict between "T101" and "T205" at "S13" is recorded
    And "ConflictPredicted" is published

  @AC-008-02 @FR-025
  Scenario: the dispatcher and both engineers are warned
    Given a Conflict between "T101" and "T205" at "S13" is recorded
    When the warning is sent
    Then "Dana", controlling "North", sees "Conflict: T101 and T205 at S13"
    And the cabs of "T101" and "T205" show the warning in red with a continuous tone

  @AC-008-03 @FR-024
  Scenario: a removed conflict is cleared
    Given a Conflict between "T101" and "T205" is Warned
    When the engineer of "T101" brakes and the next cycles predict separation kept over the look-ahead
    Then the Conflict is Cleared
    And the warnings end on the display and in both cabs

  @AC-008-04 @FR-026
  Scenario: the follower is stopped automatically at the braking point
    Given a Conflict between "T101" (following) and "T205" is Warned and no order is in force for either
    When "T101" reaches the point where it must start braking to keep its safe separation
    Then the onboard computer of "T101" is commanded to brake to a stop
    And an automatic stop for "T101" is in force
    And "StopCommanded" is published and "Dana" is told "T101 stopped by protection"

  @AC-008-05 @FR-029
  Scenario: a silent train fills its last section and braking distance
    Given "T205" is Silent, last at "S13" offset 400 yards at 80 mph, with a braking distance of 900 yards at 80 mph
    When a prediction cycle runs
    Then "T205" is treated as occupying "S13" from offset 400 yards onward and 900 yards beyond
    And "Dana" is warned "T205 silent since <time>, treated as occupying S13 and beyond"

  @AC-008-06 @FR-024
  Scenario: a degraded position is widened by its accuracy
    Given "T205" is Degraded with an accuracy of 30 yards
    When a prediction cycle runs
    Then "T205" is projected as 30 yards longer at each end

  @AC-008-07 @FR-024
  Scenario: the same pair raises one conflict, not two
    Given a Conflict between "T101" and "T205" is Warned
    When the next cycle predicts the same loss of separation
    Then the same Conflict is updated
    And no second warning tone starts

  @AC-008-08 @FR-026
  Scenario: a cleared conflict does not release an automatic stop
    Given "T101" was stopped automatically and its Conflict is now Cleared
    When no dispatcher has released the stop
    Then "T101" stays stopped and its cab shows "STOPPED BY CONTROL"

  @AC-008-09 @FR-026
  Scenario: an unconfirmed brake command is repeated and reported
    Given a stop was commanded for "T101"
    When the onboard computer does not confirm within 1 second
    Then the command is sent again
    And "Dana" is alerted "T101 has not confirmed the stop"

  @AC-008-10 @FR-030
  Scenario: every warning, stop and clearing is logged
    Given a Conflict was warned at 10:00:01, "T101" stopped at 10:00:20 and the conflict cleared at 10:00:50
    When the system operator reads the log
    Then it holds each, with its time, the trains, their positions and "protection" as who acted

  @AC-008-11 @NFR-004
  Scenario: a cycle covers the region within 1 second
    Given region "North" carries its peak number of trains in a simulation
    When 1,000 cycles run
    Then each ends within 1 second of the positions it used

  @AC-008-12 @NFR-005
  Scenario: the warning comes the look-ahead before braking at 250 mph
    Given a simulation of a train at 250 mph closing on a stopped train
    When the conflict is first predicted
    Then the warning reaches the dispatcher and the engineer at least the look-ahead time before the braking point

  @AC-008-13 @NFR-009
  Scenario: a slow cycle is reported, not hidden
    Given a prediction cycle runs over 1 second
    When it ends
    Then the system operator and "Dana" are alerted "Protection cycle late in North"
    And the next cycle starts from the newest positions
