Feature: UC-010 Keep a ground site powered
  As the operator on duty
  I want ground sites to keep running through a power cut without my help
  So that the service never stops because of the grid

  Requirements: REQ-007

  @AC-010-01 @FR-033 @NFR-024
  Scenario: A power cut causes no interruption
    Given site North is on purchased power
    When the purchased power fails at 02:00:00
    Then the critical equipment at site North sees no interruption
    And backup generation carries the load by 02:01:00
    And site North is OnBackupPower

  @AC-010-02 @FR-033 @NFR-010
  Scenario: The operator is told, but need do nothing
    Given site North switched to backup power at 02:00:30
    When the switch completes
    Then the operator on duty sees "Site North on backup power"
    And no operator action was needed

  @AC-010-03 @FR-034
  Scenario: The site returns to purchased power once it is stable
    Given site North is OnBackupPower
    When purchased power is restored at 03:00 and stays stable until 03:15
    Then site North is OnPurchasedPower at 03:15
    And backup generation stops

  @AC-010-04 @FR-035
  Scenario: Low backup fuel is alerted
    Given site North is OnBackupPower with fuel for 6 hours
    When the fuel falls below its alert level
    Then the operator sees "Site North: 6 hours of backup fuel left"

  @AC-010-05 @FR-035 @NFR-008
  Scenario: Exhausted fuel leaves the functions with their twins
    Given site North is OnBackupPower
    When its backup fuel runs out
    Then site North is Unpowered
    And the twins of its equipment at other sites carry its functions
    And the operator and supervisor are alerted

  @AC-010-06 @FR-033
  Scenario: A generator that does not start is alerted at once
    Given the purchased power at site North fails
    When the backup generation does not start
    Then the operator sees "Site North: generator did not start; 40 minutes of battery left"

  @AC-010-07 @FR-034
  Scenario: A second failure in the stable period keeps the site on backup
    Given purchased power at site North was restored at 03:00
    When it fails again at 03:05
    Then site North stays OnBackupPower
    And the stable period starts again when power returns
