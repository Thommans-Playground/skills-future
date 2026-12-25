Feature: UC-006 Take a track section out of service
  As a dispatcher
  I want to close a section for works or an obstruction, and reopen it
  So that no train is routed onto closed track

  Requirements: REQ-012

  @AC-006-01 @FR-017 @FR-018
  Scenario: closing a section lists the trains routed over it
    Given dispatcher "Dana" controls region "North"
    And routes of "T101" (due 10:20) and "T205" (due 10:45) cross section "S14"
    When "Dana" takes "S14" out of service with the reason "rail break"
    Then "S14" is OutOfService with the reason "rail break"
    And "Dana" sees "T101 due 10:20" and "T205 due 10:45" listed for rerouting
    And "SectionClosed" is published

  @AC-006-02 @FR-017
  Scenario: a reason is required
    Given "S14" is InService
    When "Dana" takes it out of service without a reason
    Then she is asked "Give a reason for closing S14"
    And "S14" stays InService

  @AC-006-03 @FR-017
  Scenario: closing a closed section is refused
    Given "S14" is OutOfService
    When "Dana" takes it out of service
    Then she is told "Section S14 is already out of service"

  @AC-006-04 @FR-018
  Scenario: a train on the section now is listed first
    Given "T101" is on "S14" now
    When "Dana" takes "S14" out of service with a reason
    Then "T101" is listed first, marked "on the section now"
    But "T101" is not stopped

  @AC-006-05 @FR-017
  Scenario: returning a section to service
    Given "S14" is OutOfService
    When "Dana" returns it to service
    Then "S14" is InService
    And a route over "S14" can be issued again

  @AC-006-06 @FR-017
  Scenario: only the controlling dispatcher may close track
    Given "Eli" does not control region "North"
    When "Eli" takes "S14" out of service
    Then he is told "You do not control this region"
    And "S14" stays InService

  @AC-006-07 @NFR-018
  Scenario: each closing and return is logged
    Given "Dana" took "S14" out of service at 10:02 with the reason "rail break" and returned it at 14:30
    When the system operator reads the log
    Then it holds both, each with "Dana", the time and, for the closing, the reason
