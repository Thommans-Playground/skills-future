Feature: UC-014 Keep the system running through a node failure
  As a system operator
  I want the system to keep running through any single failure, and to see and repair it
  So that trains are never left without traffic control

  Requirements: REQ-010, REQ-011

  @AC-014-01 @FR-039 @NFR-007
  Scenario: the standby takes over within 1 second without loss
    Given "protection-A" is Active and "protection-B" Standby, with 3 orders in force
    When "protection-A" stops sending heartbeats at 10:00:00.0
    Then by 10:00:01.0 "protection-A" is Failed and "protection-B" Active
    And "protection-B" holds the same 3 orders in force
    And "NodeFailed" is published

  @AC-014-02 @FR-041
  Scenario Outline: a failure alerts the system operator
    Given system operator "Ola" is signed in
    When <part> fails at 10:00
    Then "Ola" is alerted "<alert>"
    
    Examples:
      | part | alert |
      | node "protection-A" | protection-A failed at 10:00; protection-B active |
      | the GPS feed | GPS feed lost at 10:00 |
      | the link to the neighbour at "Dale" | Neighbour link Dale lost at 10:00 |

  @AC-014-03 @FR-040
  Scenario: the operator sees every node and link
    Given 7 node pairs and their links
    When "Ola" opens the node display
    Then she sees each node as active, standby, failed or out of service, and each link as up or down

  @AC-014-04 @FR-042
  Scenario: a standby taken out and returned
    Given "tracking-B" is Standby and "tracking-A" Active
    When "Ola" takes "tracking-B" out of service and later returns it
    Then "tracking-B" was OutOfService while "tracking-A" stayed Active
    And after its return it is in step and Standby

  @AC-014-05 @FR-042
  Scenario: an active node cannot be taken out
    Given "tracking-A" is Active
    When "Ola" takes it out of service
    Then she is told "Take out only a standby node"

  @AC-014-06 @FR-053 @NFR-023
  Scenario Outline: a lost store is restored with nothing accepted lost
    Given the <store> store was backed up at 02:00 and <after> were accepted after it
    When the store is lost at 09:00 and "Ola" restores the 02:00 backup
    Then the store holds everything of 02:00 and the <after> accepted after it
    And "Ola" is told "restored to 09:00; nothing accepted lost"

    Examples:
      | store    | after                              |
      | planning | 40 routes                          |
      | payroll  | 300 crew duties and one released pay run |

  @AC-014-07 @FR-041
  Scenario: a failed standby leaves the pair not redundant
    Given "planning-B" is Standby
    When it stops sending heartbeats
    Then it is Failed and "Ola" is alerted
    And the node display shows the planning pair "not redundant"

  @AC-014-08 @FR-044
  Scenario: the log holds system events and operator actions, unchangeable
    Given "protection-A" failed at 10:00 and "Ola" returned it at 11:00
    When "Ola" reads the log from 09:00 to 12:00
    Then it holds both, in time order, with who and when
    And an attempt to change or remove an entry is refused and itself logged

  @AC-014-10 @FR-053
  Scenario: a scheduled backup is kept off the node pair
    Given backups are scheduled at 02:00
    When it is 02:00
    Then a backup of plans, routes, orders, maintenance records, the log, crew duties, staff pay details and pay runs is kept in the backup store
    And it is not on either node of any pair

  @AC-014-09 @NFR-011 @NFR-010
  Scenario: no single failure removes a capability
    Given the system under peak load on the test rig
    When each node, link and power supply is failed in turn
    Then every capability still answers within its time budget
