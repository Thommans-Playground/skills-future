Feature: UC-002 Watch regional traffic
  As a dispatcher
  I want to see every train and section in my regions live
  So that I notice trouble while there is still time to act

  Requirements: REQ-004

  @AC-002-01 @FR-014 @FR-016
  Scenario: the display shows every train and every section
    Given dispatcher "Dana" controls region "North" with trains "T101" and "T102" and sections "S10" to "S20"
    And section "S15" is out of service
    When "Dana" opens the display for "North"
    Then she sees "T101" and "T102", each with identity, position, speed, route and lateness
    And she sees each of "S10" to "S20" with its state, "S15" shown "out of service"

  @AC-002-02 @NFR-003
  Scenario: a change is drawn within 2 seconds
    Given "Dana" has the display for "North" open
    When a new position for "T101" is kept at 10:00:00.0
    Then the display shows the new position of "T101" by 10:00:02.0

  @AC-002-03 @FR-015
  Scenario Outline: lateness beyond the margin alerts the dispatcher
    Given region "North" has a lateness margin of 2 minutes
    And train "T101" was due at section "S12" at 10:00
    When "T101" reaches "S12" at <arrival>
    Then <alert>
    
    Examples:
      | arrival | alert |
      | 10:03 | "Dana" is alerted "T101 is 3 min late at S12" |
      | 10:01 | no alert is raised |
      | 09:57 | "Dana" is alerted "T101 is 3 min early at S12" |

  @AC-002-04 @FR-015
  Scenario: an acknowledged alert stays until the train is back within the margin
    Given "Dana" has an alert "T101 is 3 min late at S12"
    When she selects "T101" and acknowledges the alert
    Then she sees the route of "T101" with planned and actual times
    And the alert stays listed as acknowledged until "T101" is within 2 minutes of its planned times

  @AC-002-05 @FR-014
  Scenario: a region the dispatcher does not control is read-only
    Given "Dana" does not control region "South"
    When she opens the display for "South"
    Then she sees it with "You do not control this region" above it
    And no command is offered on it

  @AC-002-06 @FR-014
  Scenario Outline: a doubtful position is shown as such
    Given train "T101" is <state>
    When "Dana" looks at "North"
    Then "T101" is shown <how>
    
    Examples:
      | state | how |
      | Degraded with accuracy 25 yards | with a degraded mark and "±25 yd" |
      | Silent since 10:00:04 | flashing at its last position with "last report 10:00:04" |

  @AC-002-07 @FR-015
  Scenario: a train with no route raises no lateness alert
    Given train "T300" is in "North" with no route
    When 10 minutes pass
    Then no lateness alert is raised for "T300"

  @AC-002-08 @NFR-003
  Scenario: a lost link greys the display
    Given "Dana" has the display for "North" open
    When the display receives nothing for 2 seconds
    Then every train and section is greyed
    And "Display out of date since <time>" is shown until the link returns

  @AC-002-09 @NFR-014
  Scenario: opening a region answers within 1 second
    Given region "North" carries its peak number of trains
    When "Dana" opens the display for "North" 100 times
    Then at least 95 of the openings show the full picture within 1 second
