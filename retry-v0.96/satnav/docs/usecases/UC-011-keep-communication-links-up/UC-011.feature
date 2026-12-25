Feature: UC-011 Keep communication links up
  As the operator on duty
  I want links to fail over without my help
  So that centres and sites keep talking

  Requirements: REQ-007

  @AC-011-01 @FR-036 @NFR-025
  Scenario: A failed primary path moves traffic to backup within 30 s
    Given link Centre-North is OnPrimary
    When its primary path fails at 04:00:00
    Then traffic flows on the backup path by 04:00:30
    And link Centre-North is OnBackup

  @AC-011-02 @FR-036
  Scenario: The operator is told of the failover
    Given link Centre-North moved to backup
    When the failover completes
    Then the operator on duty sees "Link Centre-North on backup path"

  @AC-011-03 @FR-037
  Scenario: Traffic returns to the primary once it is stable
    Given link Centre-North is OnBackup
    When its primary path is restored at 05:00 and stays stable until 05:10
    Then link Centre-North is OnPrimary at 05:10

  @AC-011-04 @FR-036 @NFR-008
  Scenario: Both paths down is alerted to operator and supervisor
    Given link Centre-North is OnBackup
    When its backup path fails
    Then link Centre-North is Down
    And the operator and supervisor see "Link Centre-North down"

  @AC-011-05 @FR-037
  Scenario: A down link comes back on the backup path
    Given link Centre-North is Down
    When its backup path is restored
    Then link Centre-North is OnBackup at once
