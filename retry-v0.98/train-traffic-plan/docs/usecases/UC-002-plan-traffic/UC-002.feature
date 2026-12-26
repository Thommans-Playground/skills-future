Feature: UC-002 Plan traffic
  As a traffic planner
  I want to plan a region's traffic for a coming period
  So that each train's route is drawn up within a plan that uses the network well

  Requirements: REQ-003

  @AC-002-01 @FR-001
  Scenario: A plan with no conflicts becomes active
    Given traffic planner "P1" plans region "North"
    And a draft plan for "North" from 2027-01-04 06:00 to 2027-01-04 22:00
    And it holds a path for "IC 101" over sections "S-10", "S-11" from 07:00 to 07:20
    And a path for "IC 205" over sections "S-11", "S-12" from 07:30 to 07:50
    When "P1" submits the plan
    Then the plan is "active"
    And it lists the paths of "IC 101" and "IC 205" with their sections and times

  @AC-002-02 @FR-002
  Scenario Outline: A plan that puts two trains on one section at once is refused
    Given a draft plan for "North" with a path for "IC 101" on section "S-11" from 07:00 to 07:20
    And a path for "IC 205" on section "S-11" from <from> to <to>
    When the planner submits the plan
    Then <outcome>

    Examples:
      | from | to | outcome |
      | 07:10 | 07:30 | the plan is refused with "Trains IC 101 and IC 205 would both be on section S-11." and stays "draft" |
      | 07:20 | 07:40 | the plan is "active" |

  @AC-002-03 @FR-001
  Scenario: A planner cannot plan another region
    Given traffic planner "P1" plans region "North" only
    When "P1" starts a plan for region "South"
    Then the system refuses with "You cannot do this for that region."
    And no plan is made for "South"

  @AC-002-04 @FR-001
  Scenario Outline: A path naming an unknown section or train is refused
    Given a draft plan for "North"
    When the planner adds a path for <train> over section <section>
    Then the path is refused with <message>
    And the plan keeps its other paths

    Examples:
      | train | section | message |
      | "IC 101" | "Z-99" | "Section Z-99 is not in region North." |
      | "XX 999" | "S-10" | "Train XX 999 is not known." |

  @AC-002-05 @FR-001
  Scenario: A second active plan for an overlapping period is refused
    Given an active plan for "North" from 2027-01-04 06:00 to 22:00
    And a draft plan for "North" from 2027-01-04 20:00 to 2027-01-05 06:00
    When the planner submits the draft
    Then it is refused with "A plan for this region is already active for part of this period."
    And it stays "draft"

  @AC-002-06 @FR-001
  Scenario: A plan ends when its period passes
    Given an active plan for "North" that ends at 22:00
    When the time passes 22:00
    Then the plan is "ended"

  @AC-002-07 @FR-001
  Scenario: Submitting twice has no further effect
    Given the planner has submitted a draft plan and it is "active"
    When the same submit arrives again
    Then there is still one active plan for that period

  @AC-002-08 @NFR-009
  Scenario: The planner gets the answer within a second
    Given the system is at the peak load of the load page
    When a planner submits a plan of 50 paths
    Then the answer is shown within 1 second

  @AC-002-09 @FR-001
  Scenario: The region's plans are listed for a period
    Given region "North" has an active plan for 2027-01-04 and a draft plan for 2027-01-05
    When the planner lists the plans of "North" from 2027-01-04 to 2027-01-05
    Then both plans are shown, each with its period and status
