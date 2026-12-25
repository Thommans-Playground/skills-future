Feature: UC-012 Repair ground equipment
  As a maintainer
  I want to repair ground equipment while its twin carries the work
  So that the service never depends on a unit that is out

  Requirements: REQ-005, REQ-007

  @AC-012-01 @FR-040
  Scenario: A fault moves the function to the twin and opens a work order
    Given uplink antenna A at site North is InService
    And its twin antenna B is Standby
    When the equipment monitor reports a fault on antenna A
    Then antenna B is InService
    And antenna A is OutOfService
    And a work order is Open for antenna A
    And the event ground.fault_detected is published

  @AC-012-02 @FR-040
  Scenario: Maintainers are alerted to a new work order
    Given a work order was opened for antenna A
    When the alert is raised
    Then the maintainer on duty sees "Work order: antenna A, site North"

  @AC-012-03 @FR-040
  Scenario: Open work orders are listed
    Given work orders are open for antenna A (2 hours) and clock C (30 minutes)
    When maintainer Ray views open work orders
    Then both are listed with their equipment and age

  @AC-012-04 @FR-041
  Scenario: Planned maintenance moves the function to the twin first
    Given antenna A is InService
    And antenna B is Standby and healthy
    When maintainer Ray takes antenna A out of service
    Then antenna B is InService first
    And antenna A is then OutOfService
    And a work order is Open

  @AC-012-05 @FR-041
  Scenario: A unit with no healthy twin cannot be taken out
    Given antenna B is UnderRepair
    When maintainer Ray takes antenna A out of service
    Then the system refuses with "Its twin is not ready to take over"
    And antenna A stays InService

  @AC-012-06 @FR-041
  Scenario: Starting a repair
    Given the work order for antenna A is Open
    When maintainer Ray starts the repair
    Then the work order is InProgress
    And antenna A is UnderRepair

  @AC-012-07 @FR-042 @NFR-027
  Scenario: A passed acceptance test returns the unit as standby
    Given antenna A is UnderRepair since 10:00
    When Ray records a passed acceptance test at 12:30
    Then antenna A is Standby
    And the work order is Closed with a repair time of 2 hours 30 minutes

  @AC-012-08 @FR-042
  Scenario: A failed acceptance test keeps the unit under repair
    Given antenna A is UnderRepair
    When Ray records a failed acceptance test
    Then the system refuses with "Acceptance test failed; the unit stays under repair"
    And antenna A stays UnderRepair

  @AC-012-09 @FR-040
  Scenario: A false fault's work order is cancelled with a reason
    Given the work order for antenna A is Open
    When Ray cancels it with the reason "monitor glitch"
    Then the work order is Cancelled with "monitor glitch"
    And antenna A is Standby

  @AC-012-10 @FR-040
  Scenario: A closed work order cannot be cancelled
    Given the work order for antenna A is Closed
    When Ray cancels it
    Then the system refuses with "The work order is closed"

  @AC-012-11 @FR-041
  Scenario: Only a maintainer may work on equipment
    Given operator Kim is signed in without the maintainer role
    When Kim takes antenna A out of service
    Then the system refuses with "Your role cannot do this."

  @AC-012-12 @NFR-008
  Scenario: A fault with no healthy twin is alerted
    Given antenna B is UnderRepair
    When the equipment monitor reports a fault on antenna A
    Then the operator and supervisor see "Antenna A failed with no twin ready"
