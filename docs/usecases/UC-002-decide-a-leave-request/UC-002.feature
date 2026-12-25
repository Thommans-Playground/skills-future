Feature: UC-002 Decide a leave request
  As the manager
  I want a manager approves or refuses a direct report's pending request, knowing who else is away

  Requirements: REQ-003, REQ-005, REQ-016

  @AC-002-01 @FR-005
  Scenario: A manager approves
    Given Ana's request for 3 days is Pending and Ben is her manager
    When Ben approves it
    Then it is Approved and Ana's balance falls by 24 hours

  @AC-002-02 @FR-005
  Scenario: A manager refuses with a reason
    Given Ana's request is Pending
    When Ben refuses it saying "release week"
    Then it is Refused and Ana's e-mail gives the reason "release week"

  @AC-002-03 @FR-009
  Scenario: The employee is told
    Given Ben approves Ana's request
    When it is recorded
    Then Ana receives an e-mail that it is Approved

  @AC-002-04 @FR-020
  Scenario: Who else is away
    Given Dev, also Ben's report, is on approved leave on the same dates
    When Ben opens Ana's pending request
    Then he sees that Dev is away on those dates

  @AC-002-05 @NFR-003
  Scenario: Sick leave stays private
    Given Dev is on sick leave on the same dates
    When Ben opens Ana's request
    Then he sees Dev is away, not that it is sick leave

  @AC-002-06 @FR-005
  Scenario: Only the immediate manager decides
    Given Ana reports to Ben
    When Eve tries to approve Ana's request
    Then she is told it is not hers to decide and it stays Pending

  @AC-002-07 @FR-005
  Scenario: A withdrawn request cannot be decided
    Given Ana withdrew her request
    When Ben tries to approve it
    Then he is told it is no longer pending
