Feature: UC-004 Route a train
  As a dispatcher
  I want to draw up and issue a checked route for a train
  So that it runs safely and on time without my working every path out by hand

  Requirements: REQ-002

  @AC-004-01 @FR-006
  Scenario: a route starts from the planned service
    Given dispatcher "Dana" controls region "North"
    And train "T101" runs planned service "S-801" from "Alton" to "Bree"
    When "Dana" starts a route for "T101"
    Then a Proposed route is shown with each section from "Alton" to "Bree" and a planned time at each

  @AC-004-02 @FR-006
  Scenario: a route ends at the region's boundary
    Given service "S-801" continues beyond the boundary of "North" at "Dale"
    When "Dana" starts a route for "T101"
    Then the Proposed route ends at boundary point "Dale"

  @AC-004-03 @FR-007 @FR-008
  Scenario: a feasible route is issued to the cab
    Given a Proposed route for "T101" whose sections are connected, in service and unclaimed
    When "Dana" submits it
    Then the route is Issued and its sections are claimed for their time windows
    And the route is sent to the onboard computer of "T101"
    And "RouteIssued" is published

  @AC-004-04 @FR-007
  Scenario Outline: an unavailable section refuses the route
    Given a Proposed route for "T101" that includes section "S14"
    And "S14" <problem>
    When "Dana" submits the route
    Then she is told "<message>"
    And the route stays Proposed and claims nothing
    
    Examples:
      | problem | message |
      | is out of service | Section S14 is not available: out of service |
      | is claimed by "T205" from 08:30 to 08:34 | Section S14 is not available: claimed by T205 08:30 to 08:34 |
      | does not connect to the section before it | Section S14 is not available: not connected to S13 |

  @AC-004-05 @NFR-001
  Scenario: a route check answers within 1 second
    Given region "North" at its peak number of routes
    When 100 routes are submitted
    Then at least 95 are accepted or refused within 1 second

  @AC-004-06 @FR-008 @FR-011
  Scenario: acknowledging makes the route active and sets sections ahead
    Given route of "T101" is Issued
    When the engineer of "T101" presses the acknowledge key
    Then the route is Active
    And the interlocking is asked to set the first sections ahead of "T101"

  @AC-004-07 @FR-008
  Scenario: no acknowledgement in 60 seconds tells the dispatcher
    Given route of "T101" was Issued at 08:00:00
    When no acknowledgement arrives by 08:01:00
    Then "Dana" is told "T101 has not acknowledged its route"
    And no section is set for "T101"

  @AC-004-08 @FR-011
  Scenario: a section shows as set only once the interlocking confirms
    Given route of "T101" is Active and section "S12" was requested
    When the interlocking confirms "S12" set
    Then the display shows "S12" set for "T101"
    But before the confirmation "S12" is shown as requested, not set

  @AC-004-09 @FR-011
  Scenario: an interlocking that refuses a section alerts the dispatcher
    Given route of "T101" is Active and section "S13" was requested
    When the interlocking refuses "S13" or does not confirm it within 10 seconds
    Then "S13" is shown "not set"
    And "Dana" is alerted "S13 could not be set for T101"

  @AC-004-10 @FR-007
  Scenario: submitting the same route twice has no further effect
    Given "Dana" submitted route "R-77" and it was Issued
    When the same submission of "R-77" arrives again
    Then "R-77" is sent to the cab once
    And its sections are claimed once

  @AC-004-11 @FR-006
  Scenario: a dispatcher not in control cannot route
    Given "Dana" does not control region "South"
    When she starts a route for a train in "South"
    Then she is told "You do not control this region"
    And no route is made

  @AC-004-12 @FR-008
  Scenario: a cab that does not answer leaves the route issued
    Given the onboard computer of "T101" does not answer
    When "Dana" submits a feasible route for "T101"
    Then the system retries for 10 seconds
    And then "Dana" is told "T101 did not receive its route"
    And no section is set

  @AC-004-13 @NFR-017
  Scenario: a command that fails authentication is refused by the device and logged
    Given the interlocking rejects a set request as unauthenticated
    When the system asks it to set section "S12"
    Then the refusal is logged
    And "Dana" is alerted "S12: command refused as unauthenticated"
