Feature: UC-010 Run payroll
  As a payroll officer
  I want to work out and release every staff member's pay for a pay period
  So that everyone is paid right and once

  Requirements: REQ-017, REQ-018

  @AC-010-01 @FR-025
  Scenario: A pay run works out every staff member's pay once and pays nobody yet
    Given the pay period 2027-03-01 to 2027-03-14 has ended
    And staff "C1" and "C2" are train crew and "O1" is other staff, each with pay terms
    When payroll officer "P1" starts the pay run for that period
    Then the pay run is calculated with one pay line each for "C1", "C2" and "O1"
    And nobody is paid until it is released

  @AC-010-02 @FR-024
  Scenario Outline: Train crew pay counts overtime beyond 8 hours a day or 40 a week, once
    Given train crew member "C1" has a normal hourly rate of 20.00
    And "C1"'s closed work spells in one pay week are <hours>
    When the pay run for the period is worked out
    Then "C1"'s pay line shows <normal> normal hours, <overtime> overtime hours and pay of <pay> for that week

    Examples:
      | hours | normal | overtime | pay |
      | Monday 10 | 8 | 2 | 220.00 |
      | Monday to Friday 8 each, Saturday 6 | 40 | 6 | 980.00 |
      | Monday 10, Tuesday to Friday 8 each, Saturday 2 | 40 | 4 | 920.00 |

  @AC-010-03 @FR-025
  Scenario Outline: A pay run is refused before the period ends or without pay terms
    Given <given>
    When payroll officer "P1" starts the pay run for the period 2027-03-01 to 2027-03-14
    Then the system refuses with <message>
    And no pay run is made

    Examples:
      | given | message |
      | today is 2027-03-10 | "This pay period has not ended yet." |
      | staff "10234" has no pay terms | "No pay terms for staff 10234." |

  @AC-010-04 @FR-025
  Scenario: A second pay run for the same period is refused
    Given a calculated pay run for the period 2027-03-01 to 2027-03-14
    When payroll officer "P1" starts the pay run for that period again
    Then the system refuses with "Payroll for this period has already been run."
    And there is still one pay run for the period

  @AC-010-05 @FR-025
  Scenario: Releasing a pay run fixes it
    Given a calculated pay run for the period 2027-03-01 to 2027-03-14
    When payroll officer "P1" releases it
    Then the pay run is released, by "P1"

  @AC-010-06 @FR-024
  Scenario: Open work spells block the pay run
    Given train crew members "C1" and "C7" have open work spells that started in the period 2027-03-01 to 2027-03-14
    When payroll officer "P1" starts the pay run for that period
    Then the system refuses with "Close the open work spells first: C1, C7."
    And no pay run is made

  @AC-010-07 @FR-025
  Scenario: Only a payroll officer can run payroll
    Given dispatcher "D1" is not a payroll officer
    When "D1" starts the pay run for the period 2027-03-01 to 2027-03-14
    Then the system refuses with "Only payroll officers can run payroll."

  @AC-010-08 @FR-025
  Scenario: A calculated pay run is discarded and run again
    Given a calculated pay run for the period 2027-03-01 to 2027-03-14
    When payroll officer "P1" discards it and starts the pay run for that period again
    Then the first pay run is discarded and a new one is calculated

  @AC-010-09 @NFR-013
  Scenario: A full pay run is worked out within an hour
    Given 6,000 staff, 2,500 of them train crew with 14 days of closed work spells each
    When payroll officer "P1" starts the pay run for the period
    Then the pay run is calculated within 1 hour

  @AC-010-10 @FR-025
  Scenario Outline: A released pay run cannot change
    Given a released pay run for the period 2027-03-01 to 2027-03-14
    When payroll officer "P1" tries to <action> it
    Then the system refuses with "This pay run has already been released."
    And it stays released

    Examples:
      | action |
      | release |
      | discard |

  @AC-010-11 @NFR-012
  Scenario Outline: Payroll never slows or stops traffic
    Given the traffic system is at its peak load
    And payroll is <payroll state>
    When a dispatcher approves a route and a threatened collision is detected
    Then the dispatcher is answered within 1 second and the collision is detected within 1 second

    Examples:
      | payroll state |
      | working out a full pay run for 6,000 staff |
      | stopped |
      | overloaded with sign-ons |
