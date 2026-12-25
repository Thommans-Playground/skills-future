Feature: UC-004 Launch a satellite into its orbital slot
  As a supervisor
  I want to take a stored satellite into its orbital slot against the clock
  So that it can be checked out and transmitting within 168 hours

  Requirements: REQ-003, REQ-002

  @AC-004-01 @FR-027
  Scenario: Slots and satellites are shown with their states
    Given slot B3 is Vacant
    And satellite 31 is Stored
    When the supervisor views the constellation
    Then slot B3 is listed as Vacant and satellite 31 as Stored

  @AC-004-02 @FR-011
  Scenario: Opening a campaign reserves the slot and starts the clock
    Given satellite 31 is Stored
    And slot B3 is Vacant
    When supervisor Ng opens a campaign for satellite 31 into slot B3 at 08:00 on day 1
    Then the campaign is Preparing with its clock started at 08:00 on day 1
    And slot B3 is Reserved
    And satellite 31 is InPreparation
    And the deadline shown is 08:00 on day 8

  @AC-004-03 @FR-012
  Scenario: Each preparation step is recorded against the clock
    Given the campaign for satellite 31 is Preparing, started 10 hours ago
    When supervisor Ng records "fuelling done"
    Then the step "fuelling done" shows its time, Ng, and 10 hours used

  @AC-004-04 @FR-013
  Scenario: Lift-off marks the campaign and satellite launched
    Given every preparation step for satellite 31 is done
    When the launch provider reports lift-off
    Then the campaign is Launched
    And satellite 31 is Launched

  @AC-004-05 @FR-013
  Scenario: After separation the system acquires and commands the satellite
    Given the launch provider reports separation of satellite 31
    When an uplink station receives its telemetry
    Then satellite 31 is Placing
    And the first command to it is authenticated and recorded

  @AC-004-06 @FR-014
  Scenario: Placement manoeuvres bring the satellite into its slot
    Given satellite 31 is Placing
    When its placement manoeuvres complete and its orbit is inside slot B3's tolerance
    Then satellite 31 is InCheckout
    And the campaign shows the hours used

  @AC-004-07 @NFR-019
  Scenario: Preparation to slot leaves time for checkout within 168 hours
    Given a rehearsal campaign starts its clock
    When the satellite reaches InCheckout
    Then at least 24 hours of the 168 remain for checkout

  @AC-004-08 @FR-011
  Scenario Outline: A campaign for an occupied slot or an unstored satellite is refused
    Given <state of the request>
    When supervisor Ng opens a campaign
    Then the system refuses with "<message>"
    And nothing changes

    Examples:
      | state of the request | message |
      | slot B3 is Occupied | Slot is occupied |
      | satellite 31 is Operational | Satellite is not in storage |

  @AC-004-09 @FR-011
  Scenario: Only a supervisor may open or abort a campaign
    Given operator Kim is signed in without the supervisor role
    When Kim opens a campaign
    Then the system refuses with "Your role cannot do this."

  @AC-004-10 @FR-011
  Scenario: Aborting before launch returns the satellite and frees the slot
    Given the campaign for satellite 31 is Preparing
    When supervisor Ng aborts it with the reason "launcher fault"
    Then the campaign is Aborted with "launcher fault"
    And satellite 31 is Stored
    And slot B3 is Vacant

  @AC-004-11 @FR-017
  Scenario: A delayed campaign warns at its warning time
    Given the campaign for satellite 31 started 120 hours ago and the satellite is not transmitting
    When the clock passes its warning time
    Then the supervisor sees "Campaign for satellite 31: 48 hours left"

  @AC-004-12 @FR-026
  Scenario: A failed launch frees the slot
    Given the campaign for satellite 31 is Launched
    When the launch provider reports a launch failure
    Then the campaign is Failed
    And satellite 31 is Lost
    And slot B3 is Vacant
    And the supervisor is alerted

  @AC-004-13 @FR-013
  Scenario: No telemetry after separation is searched for and alerted
    Given separation of satellite 31 was reported 2 hours ago
    When no station has received its telemetry
    Then every station keeps searching
    And the supervisor sees "Satellite 31: no contact 2 hours after separation"

  @AC-004-14 @FR-014
  Scenario: An off-nominal placement burn raises an anomaly
    Given a placement burn of satellite 31 is Executing
    When the burn ends off nominal
    Then the manoeuvre is Failed
    And an anomaly is raised for satellite 31

  @AC-004-15 @FR-011
  Scenario: A completed campaign cannot be aborted
    Given the campaign for satellite 31 is Completed
    When supervisor Ng aborts it
    Then the system refuses with "The campaign is complete"
