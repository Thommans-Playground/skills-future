Feature: UC-016 Pay staff for a pay period
  As a payroll clerk
  I want every member of staff paid once and correctly each pay period, train crew from the hours they were on duty
  So that pay does not depend on the old payroll machine or on paper timesheets

  Requirements: REQ-014, REQ-015

  @AC-016-01 @FR-050 @NFR-020
  Scenario: a pay run is worked out for every member of staff
    Given the pay period 1 to 14 March has ended
    And 6,000 staff are Active on the payroll
    When payroll clerk "Pat" starts the pay run for it
    Then within 2 hours a Calculated run holds one payslip for each of the 6,000 staff

  @AC-016-02 @FR-047 @FR-050 @NFR-022
  Scenario Outline: hours and overtime from duties
    Given train crew member "Ana" is paid 20.00 an hour
    And her duties in the week of 2 March are <duties>
    When the pay run is worked out
    Then her payslip shows <normal> normal hours, <overtime> overtime hours and gross pay <gross> for that week

    Examples:
      | duties                                           | normal | overtime | gross   |
      | Monday 06:00 to 16:00, and nothing else           | 8      | 2        | 220.00  |
      | Monday to Friday, 06:00 to 14:30 each day         | 40     | 2.5      | 875.00  |
      | Monday to Saturday, 06:00 to 14:00 each day       | 40     | 8        | 1040.00 |
      | Tuesday 22:00 to Wednesday 07:00, and nothing else | 8      | 1        | 190.00  |

  @AC-016-03 @FR-051 @FR-048
  Scenario: release is refused while flagged duties are unsettled
    Given the run for 1 to 14 March is Calculated
    And 3 duties of the period are flagged and not settled
    When "Pat" releases the run
    Then she sees "Settle the flagged duties first: 3 left"
    And the run stays Calculated and nothing is sent to the bank

  @AC-016-04 @FR-051
  Scenario: releasing sends the payments and issues the payslips
    Given the run "PR-0314" is Calculated with no flagged duty unsettled
    When "Pat" releases it
    Then the run is Released by "Pat"
    And one payment instruction under "PR-0314" is sent to the bank
    And each staff member is issued a payslip showing hours, overtime, gross pay, deductions and net pay

  @AC-016-05 @FR-051
  Scenario: the bank's confirmation marks the run paid
    Given the run "PR-0314" is Released
    When the bank confirms the payments of "PR-0314"
    Then the run is Paid

  @AC-016-06 @FR-051
  Scenario: a second run for a released period is refused
    Given the run for 1 to 14 March is Released
    When "Pat" starts a pay run for 1 to 14 March
    Then she sees "Pay for this period is already released"
    And no run is added

  @AC-016-07 @FR-050
  Scenario: a change after calculation means recalculating
    Given the run "PR-0314" is Calculated
    And duty "D-7" of the period is then corrected from 9 to 8 hours
    When "Pat" recalculates
    Then "PR-0314" is Discarded
    And a new Calculated run pays the 8 hours

  @AC-016-08 @FR-051
  Scenario: no confirmation by the cut-off; a resend pays once
    Given the run "PR-0314" is Released and the bank has not confirmed by its cut-off
    When the cut-off passes
    Then "Pat" is alerted "The bank has not confirmed PR-0314"
    And when she resends, the instruction carries "PR-0314" again and the bank pays each person once

  @AC-016-09 @FR-052
  Scenario Outline: a released run is never changed; pay is corrected later
    Given the run "PR-0314" is <state> and paid "Ben" 40.00 too little
    When "Pat" <action>
    Then <result>

    Examples:
      | state    | action                                                     | result                                                                                         |
      | Released | tries to change Ben's payslip in "PR-0314"                  | she sees "A released pay run cannot be changed; add an adjustment to the next pay run"         |
      | Paid     | tries to change Ben's payslip in "PR-0314"                  | she sees "A released pay run cannot be changed; add an adjustment to the next pay run"         |
      | Paid     | adds an adjustment of 40.00 for "Ben" naming "PR-0314"      | the next run's payslip for "Ben" shows 40.00 naming "PR-0314", and "PR-0314" is unchanged      |

  @AC-016-10 @NFR-021
  Scenario Outline: only a payroll clerk runs payroll
    Given <who> is signed in
    When they <action>
    Then they see "Only a payroll clerk runs payroll"
    And the refusal is logged with who and when

    Examples:
      | who                   | action                          |
      | dispatcher "Dee"      | start a pay run                 |
      | crew member "Ana"     | release a pay run               |
      | system operator "Sam" | change a staff member's rate    |

  @AC-016-11 @NFR-019
  Scenario: a pay run never slows the trains
    Given a region at its peak load
    When a pay run for 6,000 staff is worked out and released, and again when the payroll service is stopped
    Then every time budget NFR-001 to NFR-007 and NFR-014 is still met

  @AC-016-12 @NFR-021
  Scenario: bank accounts are masked and every view is logged
    Given "Ben"'s bank account ends in 4821
    When "Pat" opens Ben's pay details, and Ben's payslip in the run for 1 to 14 March
    Then she sees the account as "•••• 4821" in both
    And the view is logged with "Pat" and the time

  @AC-016-13 @FR-049 @FR-050
  Scenario: a salaried staff member is paid their salary for the period
    Given "Cara" is salaried at 2,400.00 a pay period, with no deductions
    When the pay run is worked out
    Then her payslip shows gross pay 2,400.00 and no hours

  @AC-016-14 @FR-049
  Scenario: a change of pay details applies to runs not yet released
    Given "Ana" is paid 20.00 an hour and the run for 1 to 14 March is Released
    When "Pat" changes her rate to 21.00 on 16 March
    Then the run for 15 to 28 March pays her 21.00 an hour
    And the run for 1 to 14 March is unchanged
    And the change is logged with "Pat" and the time
