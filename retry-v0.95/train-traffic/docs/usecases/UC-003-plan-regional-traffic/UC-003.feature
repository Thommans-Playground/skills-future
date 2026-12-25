Feature: UC-003 Plan regional traffic
  As a traffic planner
  I want to publish a conflict-free plan for a region's coming period
  So that each train's route fits a plan that uses the network's capacity well

  Requirements: REQ-001

  @AC-003-01 @FR-001
  Scenario: a planner builds a plan with its services
    Given traffic planner "Pat" is signed in
    When she creates a plan for region "North" for 1 to 7 March and adds service "S-801" from "Alton" to "Bree" stopping at "Cole" at 08:20
    Then the plan is Draft with service "S-801"
    And "S-801" claims each section between "Alton" and "Bree" with its time window

  @AC-003-02 @FR-002
  Scenario: a plan with no conflict becomes Checked
    Given a Draft plan for "North" whose services never share a section at the same time
    When "Pat" asks for it to be checked
    Then the plan is Checked

  @AC-003-03 @FR-002
  Scenario: conflicts are listed and the plan stays Draft
    Given a Draft plan where "S-801" and "S-905" both claim single-track section "S14" from 08:30 to 08:34
    When "Pat" asks for it to be checked
    Then the check lists "S-801 and S-905 both claim S14, 08:30 to 08:34"
    And the plan stays Draft

  @AC-003-04 @FR-003
  Scenario: publishing a checked plan makes it the plan to route from
    Given a Checked plan for "North" for 1 to 7 March
    When "Pat" publishes it
    Then it is Published
    And dispatchers controlling "North" see it as the plan for 1 to 7 March
    And "TrafficPlanPublished" is published

  @AC-003-05 @FR-003
  Scenario Outline: a publish is refused
    Given a plan for "North" that is <state>
    When "Pat" publishes it
    Then she is told "<message>"
    And the plan stays <state>
    
    Examples:
      | state | message |
      | Draft | Check the plan before publishing it |
      | Checked, overlapping a published plan | A plan for North is already published for part of this period; withdraw it first |
      | Withdrawn | A withdrawn plan cannot be published again; copy it |

  @AC-003-06 @FR-001
  Scenario: changing a checked plan sends it back to Draft
    Given a Checked plan
    When "Pat" adds a service
    Then the plan is Draft

  @AC-003-07 @FR-005
  Scenario: a plan starts as a copy of an earlier one
    Given a withdrawn plan for "North" for 1 to 7 March with 40 services
    When "Pat" creates a plan for "North" for 8 to 14 March as a copy of it
    Then the new plan is Draft with the same 40 services, their times moved to 8 to 14 March
    And the earlier plan is unchanged

  @AC-003-08 @FR-004
  Scenario: a withdrawn plan gives no new routes
    Given a Published plan for "North" with service "S-801"
    When "Pat" withdraws it
    Then it is Withdrawn
    And a dispatcher drawing a route can no longer start from "S-801"
    But routes already issued from it are unchanged

  @AC-003-09 @FR-001
  Scenario: a stale save is refused
    Given "Pat" and "Quinn" both opened the same Draft plan
    When "Quinn" saves a change and then "Pat" saves hers
    Then "Pat" is told "This plan was changed by someone else; reload it"
    And the stored plan holds "Quinn"'s change

  @AC-003-11 @FR-001
  Scenario: plans are found by region and period
    Given plans for "North" for 1 to 7 March (Published) and 8 to 14 March (Draft)
    When "Pat" looks for plans of "North" in March
    Then she sees both, each with its period and state

  @AC-003-12 @FR-004
  Scenario: a published plan cannot be changed
    Given a Published plan for "North"
    When "Pat" adds a service to it
    Then she is told "A published plan cannot be changed; withdraw it and publish a corrected copy"
    And the plan is unchanged

  @AC-003-10 @FR-001
  Scenario: a service over a closed section is warned, not refused
    Given section "S14" is out of service for 1 to 7 March
    When "Pat" adds a service crossing "S14" on 3 March
    Then she is warned "S14 is out of service on 3 March"
    And the service is added
