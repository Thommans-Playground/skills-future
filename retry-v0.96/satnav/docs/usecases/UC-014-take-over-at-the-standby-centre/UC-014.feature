Feature: UC-014 Take over control at the standby control centre
  As a supervisor at the standby centre
  I want to take control when the prime centre is lost
  So that the service keeps going around the clock

  Requirements: REQ-007, REQ-002

  @AC-014-01 @FR-038 @NFR-018
  Scenario: The standby is kept in step
    Given the prime centre is in control
    When data changes at the prime
    Then the standby's copy is at most 5 minutes behind

  @AC-014-02 @FR-039
  Scenario: A lost prime is reported to the standby supervisor
    Given centre East is Prime and centre West is Standby
    When the centre monitor reports centre East lost
    Then centre East is Lost
    And supervisor Ng at centre West sees "Centre East lost: start takeover?"

  @AC-014-03 @FR-039
  Scenario: Starting the takeover fences the lost centre
    Given centre East is Lost
    When supervisor Ng starts the takeover
    Then centre West is TakingOver
    And centre East can no longer send commands

  @AC-014-04 @FR-039 @NFR-026
  Scenario: The standby has control within 1 hour
    Given supervisor Ng started the takeover at 09:00
    When every check passes at 09:40
    Then centre West is Prime
    And the takeover is recorded with 40 minutes

  @AC-014-05 @FR-039 @NFR-009
  Scenario: Automatic work resumes at the new prime
    Given centre West became Prime
    When the next upload cycle is due
    Then it runs at centre West

  @AC-014-06 @FR-039
  Scenario: Only a supervisor may start a takeover
    Given operator Kim is signed in at centre West
    When Kim starts the takeover
    Then the system refuses with "Your role cannot do this."

  @AC-014-07 @FR-039
  Scenario: A takeover while the other centre holds control is refused
    Given centre East is Prime and working
    When supervisor Ng at centre West starts a takeover
    Then the system refuses with "The other centre still holds control"
    And centre West stays Standby

  @AC-014-08 @NFR-018
  Scenario: Old standby data is shown before going on
    Given centre West's data is 12 minutes old
    When supervisor Ng starts the takeover
    Then Ng sees "Data is 12 minutes old"
    And Ng's decision to go on is recorded

  @AC-014-09 @FR-038
  Scenario: A returning centre comes back as standby
    Given centre West is Prime and centre East is Lost
    When centre East is restored and in step
    Then centre East is Standby
    And centre West stays Prime
