Feature: UC-009 Order a train to slow, stop or hold
  As a dispatcher
  I want to order a train to slow, stop or hold
  So that I can act on danger myself, at once

  Requirements: REQ-006

  @AC-009-01 @FR-027
  Scenario Outline: an order is sent to the cab
    Given "Dana" controls region "North" and "T101" runs in it
    When "Dana" orders "T101" to <order>
    Then the order is Issued and sent to the cab of "T101"
    And the cab flashes "<cab text>" with a tone
    
    Examples:
      | order | cab text |
      | slow to 40 mph | SLOW TO 40 |
      | stop | STOP |
      | hold where it stands | HOLD |

  @AC-009-02 @FR-027
  Scenario: the acknowledge key puts the order in force
    Given an order "slow to 40 mph" for "T101" is Issued
    When the engineer presses the acknowledge key
    Then the order is InForce
    And "Dana" sees "SLOW 40" beside "T101" on the display

  @AC-009-03 @FR-027
  Scenario: no acknowledgement in 15 seconds alerts the dispatcher
    Given an order for "T101" was Issued at 10:00:00
    When no acknowledgement arrives by 10:00:15
    Then "Dana" is alerted "T101 has not acknowledged the order"
    And the alert repeats every 15 seconds while the order stays Issued

  @AC-009-04 @FR-027
  Scenario: a speed above the section's limit is refused
    Given "T101" is on section "S12" with a limit of 125 mph
    When "Dana" orders "T101" to slow to 150 mph
    Then she is asked "Give a speed up to 125 mph"
    And no order is made

  @AC-009-05 @FR-027
  Scenario: a dispatcher not in control cannot order
    Given "Eli" does not control region "North"
    When "Eli" orders "T101" to stop
    Then he is told "You do not control this region"

  @AC-009-06 @FR-027
  Scenario: a wrong key leaves the order flashing
    Given an order for "T101" is flashing in its cab
    When the engineer presses any key but acknowledge
    Then the order keeps flashing and stays Issued

  @AC-009-07 @FR-027
  Scenario Outline: an order when one is already in force
    Given an order <old> is InForce for "T101"
    When "Dana" orders "T101" to <new>
    Then <outcome>
    
    Examples:
      | old | new | outcome |
      | slow to 40 mph | stop | the stop replaces the slow order |
      | stop | slow to 40 mph | she is asked "Release the stop first" |

  @AC-009-08 @FR-030
  Scenario: the order and its acknowledgement are logged
    Given "Dana" ordered "T101" to stop at 10:00:00 and it was acknowledged at 10:00:04
    When the system operator reads the log
    Then it holds both, with times, "T101", its positions and who acted

  @AC-009-09 @NFR-017
  Scenario: an order the cab rejects as unauthenticated is reported
    Given the cab of "T101" rejects an order as unauthenticated
    When "Dana" orders "T101" to stop
    Then "Dana" is alerted "T101 refused the order as unauthenticated"
    And it is logged

  @AC-009-10 @FR-027
  Scenario: a train that does not comply is reported
    Given "T101" acknowledged an order to stop at 10:00:04 with a braking distance of 900 yards
    When it has run 900 yards since and is still moving
    Then "Dana" is alerted "T101 is not complying with its stop order"

  @AC-009-11 @NFR-014
  Scenario: an order answers within 1 second
    Given region "North" at its peak load
    When "Dana" gives 100 orders
    Then at least 95 show as issued within 1 second
