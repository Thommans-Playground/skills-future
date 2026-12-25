Feature: UC-007 Manage leave categories, sites and rules
  As the hr clerk
  I want hR keeps the leave categories, sites and the rules that check requests up to date

  Requirements: REQ-002

  @AC-007-01 @FR-016
  Scenario: A rule is added
    Given the vacation category has no notice rule
    When Hal adds "5 working days' notice" with its explanation
    Then a vacation request 2 days ahead is refused with that explanation

  @AC-007-02 @FR-016
  Scenario: A rule needs an explanation
    Given Hal adds a rule
    When he leaves the explanation empty
    Then he is asked for one and nothing is saved

  @AC-007-03 @FR-016
  Scenario: A new site
    Given there is no site called Leeds
    When Hal adds the site Leeds
    Then Leeds is listed with no rules
