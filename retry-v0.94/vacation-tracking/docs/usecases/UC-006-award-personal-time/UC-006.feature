Feature: UC-006 Award personal time
  As a manager
  I want to give an employee extra personal time directly
  So that I can reward extra effort without asking HR

  Requirements: REQ-008, REQ-009

  @AC-006-01 @FR-019
  Scenario: The manager awards a day of personal time
    Given Bruno approves for Ana, Lisbon's award limit is 3 days a year per employee, and Bruno has awarded Ana nothing this year
    And Ana has 2 personal days left
    When Bruno awards Ana 1 day with the reason "Weekend release work"
    Then Ana has 3 personal days left
    And Bruno sees "Awarded 1 day to Ana."

  @AC-006-02 @FR-019
  Scenario: The form shows how much more may be awarded
    Given Lisbon's award limit is 3 days a year per employee and Bruno has awarded Ana 1 day this year
    When Bruno opens "Award personal time" for Ana
    Then Bruno sees "You can award Ana up to 2 more days this year."

  @AC-006-03 @FR-019
  Scenario: An award past the limit is refused
    Given Lisbon's award limit is 3 days a year per employee and Ana has been awarded 2.5 days this year
    When Bruno awards Ana 1 day
    Then Bruno sees "This award would pass the limit of 3 days a year for this employee."
    And Ana's balance is unchanged

  @AC-006-04 @FR-019
  Scenario Outline: Wrong days or no reason
    When Bruno awards Ana <days> days with the reason "<reason>"
    Then Bruno sees "<message>"
    And Ana's balance is unchanged

    Examples:
      | days | reason | message |
      | 0 | Release work | Award at least half a day. |
      | 0.3 | Release work | Award in half days. |
      | 1 | | Give a reason. |

  @AC-006-05 @FR-019 @NFR-007
  Scenario Outline: Only the approving manager may award
    When <manager> tries to award <employee> 1 day
    Then <manager> sees "We could not find that employee."

    Examples:
      | manager | employee |
      | Gil, who does not approve for Ana | Ana |
      | Bruno | Bruno himself |

  @AC-006-06 @FR-021
  Scenario: Each award is logged
    When Bruno awards Ana 1 day with the reason "Weekend release work"
    Then the activity log holds one entry naming Bruno, "balance.award", Ana's personal-time balance, 1 day and the reason

  @AC-006-07 @FR-019
  Scenario: Submitting the same award twice adds it once
    Given Bruno submits an award of 1 day to Ana
    When the same submit arrives again with the same award key
    Then Ana has been awarded 1 day

  @AC-006-08 @FR-019
  Scenario: No award limit set
    Given no award limit is set for Lisbon or the company
    When Bruno opens "Award personal time" for Ana
    Then Bruno sees "No award limit is set for Lisbon. Ask HR."
