Feature: UC-003 Warn users of an untrustworthy signal
  As a user relying on the position
  I want to be told at once when a satellite cannot be trusted
  So that I never follow a bad position unknowingly

  Requirements: REQ-008, REQ-002

  @AC-003-01 @FR-007 @NFR-001
  Scenario: A breach marks the satellite unusable in the broadcast within 10 s
    Given satellite 7 is Operational
    And the integrity threshold is 7.5 m
    When a station observes an error of 12 m on satellite 7 at 10:00:00
    Then an integrity alert is Raised for satellite 7
    And satellite 7's signal carries the health flag "unusable" by 10:00:10
    And the alert is Broadcast

  @AC-003-02 @FR-028 @NFR-023
  Scenario: The operator on duty is alerted within 5 s
    Given an integrity alert is Broadcast for satellite 7 at 10:00:08
    When the alert is raised to operations
    Then operator Kim, on duty, sees "Satellite 7 unusable: signal error 12 m" by 10:00:13

  @AC-003-03 @FR-007
  Scenario: The satellite is marked unusable in Constellation
    Given an integrity alert is Broadcast for satellite 7
    When Constellation receives integrity.alert_raised
    Then satellite 7 is Unusable

  @AC-003-04 @FR-008
  Scenario: A recovered signal waits for a supervisor
    Given satellite 7's error has been within 7.5 m for 15 minutes
    When the system checks the alert
    Then the alert is AwaitingConfirmation
    And the supervisor sees "Satellite 7 back within threshold: confirm?"

  @AC-003-05 @FR-008
  Scenario: A supervisor's confirmation returns the satellite to use
    Given the alert for satellite 7 is AwaitingConfirmation
    When supervisor Ng confirms
    Then satellite 7's signal carries "usable"
    And the alert is Cleared
    And satellite 7 is Operational
    And an audit record names Ng

  @AC-003-06 @FR-008
  Scenario: Only a supervisor may confirm
    Given the alert for satellite 7 is AwaitingConfirmation
    When operator Kim, not a supervisor, confirms
    Then the system refuses with "Your role cannot do this."
    And the alert stays AwaitingConfirmation

  @AC-003-07 @FR-007
  Scenario: A new breach while waiting sends it back
    Given the alert for satellite 7 is AwaitingConfirmation
    When a station observes an error of 9 m
    Then the alert is Broadcast
    And the supervisor's request is withdrawn

  @AC-003-08 @FR-008
  Scenario: Confirming while still out of threshold is refused
    Given the alert for satellite 7 is Broadcast with the error at 12 m
    When supervisor Ng confirms
    Then the system refuses with "The signal is still outside its threshold"
    And the alert stays Broadcast

  @AC-003-09 @FR-029 @NFR-023
  Scenario: An unacknowledged alert is escalated after 5 minutes
    Given the alert for satellite 7 was raised to operator Kim at 10:00:13
    When nobody acknowledges it by 10:05:13
    Then the supervisor on duty sees the alert marked escalated

  @AC-003-10 @FR-007
  Scenario: No station in view alerts the supervisor at once
    Given no uplink station sees satellite 7
    When an integrity alert is Raised for it
    Then the supervisor sees "Satellite 7 unusable but out of uplink view until 10:42"

  @AC-003-11 @NFR-001
  Scenario: A flag not seen in time is sent again
    Given the flag for satellite 7 was sent through station A at 10:00:02
    When stations do not see it in the signal by 10:00:10
    Then the flag is sent through station B
    And the supervisor is alerted

  @AC-003-12 @FR-007
  Scenario: One station alone is enough to alert
    Given only station A of three in view sees an error of 12 m on satellite 7
    When the observation is compared
    Then an integrity alert is Raised
    And the operator sees that two stations disagree
