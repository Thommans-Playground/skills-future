Feature: UC-008 Set allowances and balances
  As the hr clerk
  I want hR sets each employee's yearly allowances, corrects balances, and sets managers' award limits

  Requirements: REQ-011, REQ-008

  @AC-008-01 @FR-015
  Scenario: An allowance is set
    Given Ana has no vacation allowance for 2027
    When Hal sets it to 200 hours
    Then Ana's 2027 vacation balance is 200 hours

  @AC-008-02 @FR-015
  Scenario: An award limit is set
    Given Ben has no award limit
    When Hal sets it to 16 hours
    Then Ben can award up to 16 hours a year to each report

  @AC-008-03 @FR-015
  Scenario: Below what is booked needs confirming
    Given Ana has 40 hours booked
    When Hal sets her allowance to 24 hours
    Then he is warned and it is saved only when he confirms
