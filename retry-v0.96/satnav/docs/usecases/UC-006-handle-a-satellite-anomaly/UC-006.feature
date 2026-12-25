Feature: UC-006 Handle a satellite anomaly
  As an operator on duty
  I want to take a misbehaving satellite under manual control and recover it
  So that users are protected and the satellite comes back into service

  Requirements: REQ-004, REQ-002, REQ-006

  @AC-006-01 @FR-018 @NFR-021 @NFR-022
  Scenario: A broken telemetry limit marks the satellite unusable within 10 s
    Given satellite 7 is Operational
    And its battery voltage limit is 26 V
    When telemetry read at 10:00:00 shows 24 V
    Then an anomaly is Detected for satellite 7 by 10:00:01
    And satellite 7 is Unusable
    And its signal carries the health flag "unusable" by 10:00:10

  @AC-006-02 @FR-028 @NFR-023
  Scenario: The operator on duty is alerted within 5 s
    Given an anomaly is Detected for satellite 7 at 10:00:00
    When the alert is raised
    Then operator Kim, on duty, sees "Satellite 7: battery voltage 24 V" by 10:00:05

  @AC-006-03 @FR-031
  Scenario: The operator takes manual control
    Given satellite 7 is in automatic mode
    When operator Kim takes manual control
    Then satellite 7 is in manual mode held by Kim
    And routine commands to satellite 7 stop

  @AC-006-04 @FR-019 @FR-032 @NFR-016
  Scenario: A recovery command is authenticated, sent and recorded
    Given satellite 7 is in manual mode held by Kim
    When Kim sends the command "switch to battery B"
    Then the command is authenticated and sent through a station in view
    And an audit record names Kim, the command and the time
    And the anomaly is Recovering

  @AC-006-05 @FR-019
  Scenario: Only the operator holding manual control may command
    Given satellite 7 is in manual mode held by Kim
    When operator Lee sends a recovery command
    Then the system refuses with "Satellite 7 is held by Kim"

  @AC-006-06 @FR-019
  Scenario: A recovered satellite returns to service
    Given the anomaly for satellite 7 is Recovering
    And its telemetry is within limits
    When Kim marks the anomaly resolved
    Then the anomaly is Resolved
    And satellite 7 is Operational
    And its signal carries "usable"
    And satellite 7 is in automatic mode

  @AC-006-07 @FR-020
  Scenario: A supervisor declares an unrecoverable satellite failed
    Given the anomaly for satellite 7 is Recovering
    When supervisor Ng declares satellite 7 failed
    Then the anomaly is Unrecoverable
    And satellite 7 is Failed
    And a replacement is proposed for slot B3

  @AC-006-08 @FR-020
  Scenario: Only a supervisor may declare a satellite failed
    Given the anomaly for satellite 7 is Recovering
    When operator Kim declares satellite 7 failed
    Then the system refuses with "Your role cannot do this."

  @AC-006-09 @FR-031
  Scenario: No automatic command reaches a satellite in manual mode
    Given satellite 7 is in manual mode
    When the upload cycle or station-keeping tries to command satellite 7
    Then nothing is sent
    And the operator sees the held command

  @AC-006-10 @FR-029 @NFR-023
  Scenario: An unacknowledged anomaly alert is escalated
    Given the anomaly alert for satellite 7 was raised at 10:00:05
    When nobody acknowledges by 10:05:05
    Then the supervisor on duty sees the alert marked escalated

  @AC-006-11 @NFR-017
  Scenario: Every command and decision is kept for the life of the system
    Given Kim sent a command to satellite 7 on 2026-12-25
    When an auditor searches records for satellite 7 ten years later
    Then the record is found with Kim, the command and the time

  @AC-006-12 @FR-031
  Scenario: Manual control passes on at shift end
    Given Kim holds manual control of satellite 7 and her shift ends at 18:00
    When the shift ends
    Then manual control passes to Lee, the next operator on duty
    And the handover is recorded

  @AC-006-13 @FR-007
  Scenario: An open integrity alert keeps the satellite unusable after recovery
    Given the anomaly for satellite 7 is Resolved
    And an integrity alert for satellite 7 is Broadcast
    When the system returns satellite 7
    Then satellite 7 stays Unusable until the integrity alert is cleared

  @AC-006-14 @FR-020
  Scenario: A resolved anomaly cannot be declared failed
    Given the anomaly for satellite 7 is Resolved
    When supervisor Ng declares it failed
    Then the system refuses with "The anomaly is resolved; open a new one"
    And satellite 7 stays Operational

  @AC-006-15 @FR-028
  Scenario: A resolved alert cannot be acknowledged
    Given the alert for satellite 7's anomaly is Resolved
    When operator Lee acknowledges it
    Then the system refuses with "Alert already resolved"

  @AC-006-16 @FR-018
  Scenario: Open anomalies are listed
    Given anomalies are open for satellite 7 (20 minutes) and satellite 12 (2 hours)
    When operator Kim views open anomalies
    Then both are listed with their satellite, limit and age
