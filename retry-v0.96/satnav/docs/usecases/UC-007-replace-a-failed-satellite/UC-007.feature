Feature: UC-007 Replace a failed satellite
  As a supervisor
  I want a failed satellite's replacement ordered within a week
  So that the constellation is back to full strength quickly

  Requirements: REQ-004, REQ-011

  @AC-007-01 @FR-021
  Scenario: A failure produces a replacement proposal
    Given satellite 7 in slot B3 is declared Failed at 10:00 on day 1
    And satellite 31 is Stored
    When the system proposes a replacement
    Then the proposal names satellite 31, the next launch slot, and the deadline 10:00 on day 8

  @AC-007-02 @FR-022 @NFR-020
  Scenario: Ordering the replacement opens a campaign
    Given the proposal for slot B3 names satellite 31
    When supervisor Ng orders the replacement on day 3
    Then a launch campaign is Preparing for satellite 31 into slot B3
    And the order is recorded on day 3 against the day-8 deadline

  @AC-007-03 @FR-022
  Scenario: Only a supervisor may order a replacement
    Given operator Kim is signed in without the supervisor role
    When Kim orders the replacement
    Then the system refuses with "Your role cannot do this."

  @AC-007-04 @FR-026
  Scenario: A slot is released once its satellite has left
    Given satellite 7 has been moved out of slot B3
    When the system releases slot B3
    Then slot B3 is Vacant

  @AC-007-05 @FR-026
  Scenario: A slot is not released while the satellite is still in it
    Given failed satellite 7 is still in slot B3
    When the system tries to release slot B3
    Then slot B3 stays Occupied
    And the system proposes retiring satellite 7

  @AC-007-06 @FR-021
  Scenario: No spare in storage is alerted
    Given no satellite is Stored
    When satellite 7 is declared Failed
    Then the proposal says "no spare in storage"
    And the supervisor is alerted

  @AC-007-07 @FR-022
  Scenario: A near deadline is alerted
    Given the deadline for slot B3 is in 20 hours and no order is made
    When the system checks deadlines
    Then the supervisor sees "Replacement for slot B3: 20 hours left"

  @AC-007-08 @FR-022
  Scenario: A missed deadline is marked late
    Given the deadline for slot B3 passed
    When the supervisor orders the replacement
    Then the order is recorded as late
    And the supervisor is alerted
