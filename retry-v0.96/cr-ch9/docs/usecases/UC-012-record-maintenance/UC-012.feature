Feature: UC-012 Record maintenance on a train
  As a maintenance crew member
  I want to record the work I did on a train, and correct a mistake by adding to it
  So that the train's history is trustworthy and prediction starts from fact

  Requirements: REQ-009

  @AC-012-01 @FR-038
  Scenario: the history is newest first with alarms
    Given "T101" has a record on 1 March and an alarm on "B1" on 5 March
    When maintenance crew member "Mo" opens the history of "T101"
    Then she sees the 5 March alarm first, then the 1 March record, each with its unit

  @AC-012-02 @FR-036
  Scenario: recording work
    Given "Mo" is signed in with the maintenance role
    When she records "replaced pads" with part "pad set 22" on unit "B1" of "T101"
    Then a Recorded record is kept with "Mo" and the time
    And "MaintenanceRecorded" is published

  @AC-012-03 @FR-036
  Scenario: maintenance returns an at-risk unit to normal
    Given unit "W3" of "T101" is AtRisk
    When "Mo" records work on "W3"
    Then "W3" is Normal
    And its next prediction uses readings from this record onward

  @AC-012-04 @FR-037
  Scenario: a correction is added; the original is kept
    Given record "M-14" says part "pad set 22"
    When "Mo" adds a correction to "M-14" saying part "pad set 24"
    Then a new record naming "M-14" is kept
    And "M-14" is Corrected and still reads "pad set 22", shown struck through beside its correction

  @AC-012-05 @FR-036
  Scenario: a missing field is asked for
    Given "Mo" records work with no unit
    When she submits
    Then she is asked "Name the unit"
    And nothing is kept

  @AC-012-06 @FR-037 @NFR-018
  Scenario Outline: a record cannot be changed
    Given record "M-14" is kept
    When "Mo" tries to <action> "M-14"
    Then she is told "Maintenance records cannot be changed; add a correction"
    And "M-14" is unchanged
    
    Examples:
      | action |
      | edit |
      | delete |

  @AC-012-07 @FR-036
  Scenario: a new unit is fitted before work is recorded on it
    Given "T101" has no unit "B5"
    When "Mo" fits brake unit "B5" with its safe ranges and records its fitting
    Then "B5" is a monitored unit of "T101", Normal
    And a record of the fitting is kept

  @AC-012-08 @FR-036
  Scenario: only the maintenance crew records maintenance
    Given "Dana" has the dispatcher role only
    When she records work on "T101"
    Then she is told "Only the maintenance crew records maintenance"
