Feature: UC-010 Give a leave summary
  As the other system
  I want another internal system learns an employee's balances and approved leave ahead, without sick leave's category

  Requirements: REQ-009

  @AC-010-01 @FR-013
  Scenario: A summary is given
    Given Ana has 56 hours of vacation and approved leave next week
    When a known system asks for her summary
    Then it gets 56 hours of vacation and next week as away

  @AC-010-02 @FR-013
  Scenario: Sick leave shows only as away
    Given Ana is on sick leave tomorrow
    When a known system asks for her summary
    Then tomorrow shows as away, not as sick leave

  @AC-010-03 @FR-013
  Scenario: An unknown caller is refused
    Given a caller not known to the portal
    When it asks for Ana's summary
    Then it is refused
