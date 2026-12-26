Feature: UC-003 Route train
  As a dispatcher
  I want the system to help me route each train
  So that trains move safely and predictably at lower operating cost

  Requirements: REQ-001

  @AC-003-01 @FR-003 @FR-004
  Scenario: A route is drawn over free, available sections and held
    Given dispatcher "D1" runs region "North"
    And train "IC 101" is tracked at "Alton" and due to run to "Bexley" at 07:00
    And sections "S-10", "S-11", "S-12" link "Alton" to "Bexley" and are free and available from 07:00 to 07:30
    When "D1" asks for a route for "IC 101" to "Bexley"
    Then a "proposed" route for "IC 101" over "S-10", "S-11", "S-12" is shown with an entry time for each
    And each of those sections is held for "IC 101" at its times

  @AC-003-02 @FR-003
  Scenario: A route follows the train's planned path
    Given the active plan for "North" has a path for "IC 101" over "S-10", "S-13", "S-12"
    And "S-11" is also free
    When the dispatcher asks for a route for "IC 101" to "Bexley"
    Then the proposed route is over "S-10", "S-13", "S-12"

  @AC-003-03 @FR-004 @FR-003
  Scenario Outline: A section held by another train, or unavailable, is never in the route
    Given section "S-11" is <state of S-11>
    And "S-13" is free and available as another way through
    When the dispatcher asks for a route for "IC 101" entering "S-11" at 07:10
    Then the proposed route <uses or avoids> "S-11"

    Examples:
      | state of S-11 | uses or avoids |
      | held for "IC 205" from 07:05 to 07:15 | avoids |
      | held for "IC 205" from 06:50 to 07:05 | uses |
      | unavailable | avoids |

  @AC-003-04 @FR-005
  Scenario: An approved route is issued to the train and the trackside and announced
    Given a "proposed" route for "IC 101"
    When the dispatcher approves it
    Then the route is "issued"
    And it is sent to the onboard computer of "IC 101" and to the trackside equipment of each of its sections
    And "route.issued" is announced for "IC 101"

  @AC-003-05 @FR-005
  Scenario: A rejected route releases its sections
    Given a "proposed" route for "IC 101" holding "S-10", "S-11", "S-12"
    When the dispatcher rejects it
    Then the route is "rejected"
    And "S-10", "S-11", "S-12" are no longer held for "IC 101"

  @AC-003-06 @FR-005
  Scenario Outline: A route that is not proposed cannot be approved
    Given a route for "IC 101" that is <state>
    When the dispatcher approves it
    Then the system refuses with <message>
    And the route stays <state>

    Examples:
      | state | message |
      | issued | "This route is already issued." |
      | rejected | "This route was rejected; draw up a new one." |

  @AC-003-07 @FR-003
  Scenario: A route is drawn when there is no traffic plan
    Given region "North" has no active traffic plan
    When the dispatcher asks for a route for "IC 101" to "Bexley"
    Then a "proposed" route over free, available sections is shown

  @AC-003-08 @FR-003
  Scenario: No route can be drawn when no free path reaches the destination
    Given every path from "Alton" to "Bexley" has a section held by another train at the times needed
    When the dispatcher asks for a route for "IC 101" to "Bexley"
    Then the system says "No free route to the destination now."
    And no section is held for "IC 101"

  @AC-003-09 @FR-006
  Scenario: When a section on an issued route closes, a new route is proposed around it
    Given an "issued" route for "IC 101" over "S-10", "S-11", "S-12", with "IC 101" on "S-10"
    And "S-13" is a free way round "S-11"
    When "S-11" becomes unavailable
    Then a "proposed" route for "IC 101" from "S-10" over "S-13", "S-12" is shown to the dispatcher
    And when the dispatcher approves it the old route is "superseded" and "S-11" is no longer held for "IC 101"

  @AC-003-10 @FR-003
  Scenario: The route completes when the train arrives
    Given an "issued" route for "IC 101" to "Bexley"
    When a position fix shows "IC 101" at "Bexley"
    Then the route is "completed"
    And none of its sections is held for "IC 101" any longer

  @AC-003-11 @FR-005
  Scenario: A dispatcher cannot route a train in another region
    Given dispatcher "D1" runs region "North" only
    And train "IC 707" is in region "South"
    When "D1" asks for a route for "IC 707"
    Then the system refuses with "You cannot do this for that region."

  @AC-003-12 @FR-005
  Scenario: The dispatcher is told when the train does not confirm its route
    Given an "issued" route for "IC 101" has been sent
    And the onboard computer of "IC 101" has not confirmed it
    When the confirmation time passes
    Then the dispatcher sees "IC 101 has not confirmed its route."
    And the route stays "issued" and is sent again

  @AC-003-13 @NFR-009
  Scenario: The proposed route is shown within a second
    Given the system is at the peak load of the load page
    When the dispatcher asks for a route of 20 sections
    Then the proposed route is shown within 1 second

  @AC-003-14 @NFR-005
  Scenario: A train routed to the boundary is handed over to the neighbouring operator
    Given an "issued" route for "IC 101" that ends at the boundary with neighbouring operator "Westrail"
    When "IC 101" reaches the boundary
    Then "Westrail" receives the identity, position, speed and route of "IC 101" in the format agreed with "Westrail"
    And no dispatcher has typed any of it

  @AC-003-15 @NFR-006
  Scenario: Routes reach the trackside equipment the customer keeps
    Given each item of trackside equipment on the customer's list of equipment to keep
    When a route over its section is issued
    Then the item sets the route without being replaced
