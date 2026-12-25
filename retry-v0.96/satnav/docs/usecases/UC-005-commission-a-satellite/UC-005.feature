Feature: UC-005 Check out and commission a satellite
  As a supervisor
  I want to check a newly placed satellite and bring it into service
  So that users get its signal within 168 hours of launch preparation starting

  Requirements: REQ-003

  @AC-005-01 @FR-015
  Scenario: Each checkout test result is recorded
    Given satellite 31 is InCheckout
    When the clock test runs and passes
    Then the clock test shows "passed" with its time

  @AC-005-02 @FR-015
  Scenario: The supervisor sees every test and its result
    Given satellite 31's platform and clock tests passed
    And its signal test has not run
    When supervisor Ng opens satellite 31's checkout
    Then Ng sees platform "passed", clock "passed", signal "not run"

  @AC-005-03 @FR-016
  Scenario: Declaring operational starts the service
    Given every checkout test of satellite 31 has passed
    And its campaign started 130 hours ago
    When supervisor Ng declares satellite 31 operational
    Then satellite 31 is Operational
    And slot B3 is Occupied
    And the campaign is Completed after 130 hours
    And the event constellation.satellite_status_changed is published

  @AC-005-04 @FR-016
  Scenario: Declaring operational with a test not passed is refused
    Given satellite 31's signal test failed
    When supervisor Ng declares it operational
    Then the system refuses with "Checkout test signal has not passed"
    And satellite 31 stays InCheckout

  @AC-005-05 @NFR-011
  Scenario: Transmission compliance is a checkout test
    Given satellite 31 is InCheckout
    When its transmission test measures power and band
    Then the test passes only if both are within the frequency filing

  @AC-005-06 @NFR-019
  Scenario: The satellite transmits within 168 hours of launch preparation starting
    Given the campaign clock for satellite 31 started at 08:00 on day 1
    When its first navigation message is broadcast
    Then the broadcast starts before 08:00 on day 8, and the campaign records the elapsed hours

  @AC-005-07 @FR-016
  Scenario: Only a supervisor may declare operational
    Given operator Kim is signed in without the supervisor role
    When Kim declares satellite 31 operational
    Then the system refuses with "Your role cannot do this."

  @AC-005-08 @FR-015
  Scenario: A failed test can be re-run after a recovery
    Given satellite 31's clock test failed
    When an operator sends a recovery command and re-runs the test, which passes
    Then the clock test shows "passed" and the earlier failure stays on record

  @AC-005-09 @NFR-019
  Scenario: A late commissioning is marked late
    Given the campaign clock for satellite 31 passed 168 hours
    When satellite 31 starts transmitting
    Then the campaign is Completed and marked late
    And the supervisor is alerted
