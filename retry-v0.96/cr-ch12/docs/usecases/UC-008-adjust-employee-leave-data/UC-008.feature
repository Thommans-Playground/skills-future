Feature: UC-008 Adjust an employee's leave data
  As an HR clerk
  I want to correct an employee's balance and set whether they need approval
  So that the application holds what HR knows is right

  Requirements: REQ-006, REQ-003, REQ-009

  @AC-008-01 @FR-016
  Scenario: Find an employee's leave data
    Given Ana, employee number 1042, has 16 vacation days left this year with one adjustment of 2 days
    When Hana searches for "1042"
    Then Hana sees Ana with "vacation: 16 left", the adjustment of 2 days with its reason, and "needs approval: yes"

  @AC-008-02 @FR-016
  Scenario: Add a carry-over
    Given Ana has 16 vacation days left in 2027
    When Hana adjusts Ana's 2027 vacation by +3 days with the reason "Carry-over from 2026 agreed"
    Then Ana has 19 vacation days left in 2027

  @AC-008-03 @FR-016
  Scenario: Take days away, leaving the balance below zero
    Given Ana has 1 vacation day left in 2027
    When Hana adjusts Ana's 2027 vacation by -2 days with the reason "Correction of double entry"
    Then Ana has -1 vacation day left in 2027
    And Hana sees "Ana now has -1 days left."

  @AC-008-04 @FR-016
  Scenario Outline: Wrong days or no reason
    When Hana adjusts Ana's vacation by <days> days with the reason "<reason>"
    Then Hana sees "<message>"
    And Ana's balance is unchanged

    Examples:
      | days | reason | message |
      | 0 | Correction | Enter a number of days other than 0. |
      | 1.25 | Correction | Enter days in half days. |
      | 2 | | Give a reason. |

  @AC-008-05 @FR-021
  Scenario: Every adjustment and mark change is logged
    When Hana adjusts Ana's balance or sets her approval mark
    Then the activity log holds one entry naming Hana, the action, Ana, and the value before and after

  @AC-008-06 @FR-017
  Scenario: Mark an employee as needing no approval
    Given Carla needs approval and has a "Pending" request with Bruno as approver
    When Hana marks Carla as needing no approval
    Then Carla's next request accepted by the rules is "Approved" at once
    And her earlier request stays "Pending" with Bruno

  @AC-008-07 @FR-016 @FR-017 @NFR-007
  Scenario Outline: Who may adjust
    When <actor> tries to <action>
    Then <actor> sees "<message>"
    And nothing changes

    Examples:
      | actor | action | message |
      | Hana | adjust her own vacation balance | You cannot change your own leave data. |
      | Hana | mark herself as needing no approval | You cannot change your own leave data. |
      | Bruno, a manager | adjust Ana's balance | You cannot do this. |

  @AC-008-08 @FR-016
  Scenario: The same adjustment twice is added once
    Given Hana submits an adjustment of +3 days for Ana
    When the same submit arrives again with the same adjust key
    Then Ana's balance has risen by 3 days

  @AC-008-09 @FR-016
  Scenario: The balance changed a moment before
    Given Hana opened Ana's vacation balance showing 16 days left
    And Bruno's award of 1 day to Ana was saved after Hana opened it
    When Hana saves an adjustment of +3 days
    Then Hana sees "This balance has just changed. Look again."
    And Ana has 17 days left
