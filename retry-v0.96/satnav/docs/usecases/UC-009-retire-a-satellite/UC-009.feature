Feature: UC-009 Retire a satellite
  As a supervisor
  I want to take a satellite out of service safely
  So that its slot is free for a replacement and it leaves no debris

  Requirements: REQ-011, REQ-012

  @AC-009-01 @FR-009
  Scenario: Retiring a satellite publishes a notice to users
    Given satellite 7 is Operational
    When supervisor Ng retires it from 2027-01-10
    Then a service notice says satellite 7 stops on 2027-01-10

  @AC-009-02 @FR-025
  Scenario: Only a supervisor may retire a satellite
    Given operator Kim is signed in without the supervisor role
    When Kim retires satellite 7
    Then the system refuses with "Your role cannot do this."

  @AC-009-03 @FR-025
  Scenario: The satellite stops broadcasting and is moved to disposal
    Given the retirement time of satellite 7 arrives
    When the system acts
    Then satellite 7 no longer broadcasts as usable
    And its disposal burns are commanded and recorded

  @AC-009-04 @FR-025
  Scenario: The satellite is made safe and retired
    Given satellite 7 is in its disposal orbit
    When its fuel and batteries are emptied and its transmitter is off
    Then satellite 7 is Retired

  @AC-009-05 @FR-026
  Scenario Outline: The slot is released only after the satellite left
    Given <where the satellite is>
    When the system tries to release slot B3
    Then slot B3 is <slot state>

    Examples:
      | where the satellite is | slot state |
      | satellite 7 is in its disposal orbit | Vacant |
      | satellite 7 is still in slot B3 | Occupied |

  @AC-009-06 @FR-009
  Scenario: A failed satellite is retired at once
    Given satellite 7 is Failed
    When supervisor Ng retires it now
    Then the service notice takes effect immediately

  @AC-009-07 @FR-025
  Scenario: An unresponsive satellite is recorded as uncontrolled
    Given satellite 7 does not respond to disposal commands for the agreed time
    When supervisor Ng records it as uncontrolled
    Then satellite 7 is recorded as uncontrolled
    And slot B3 stays Occupied
