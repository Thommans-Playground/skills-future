Feature: UC-006 Award personal time
  As the manager
  I want a manager gives a direct report extra personal time, within their limit

  Requirements: REQ-008

  @AC-006-01 @FR-012
  Scenario: An award is added
    Given Ben's limit is 16 hours and he has awarded Ana nothing this year
    When he awards her 8 hours
    Then her personal time balance rises by 8 hours

  @AC-006-02 @FR-012
  Scenario: An award past the limit is refused
    Given Ben has awarded Ana 12 of his 16 hours
    When he awards her 8 more
    Then he is refused and told 4 hours are left

  @AC-006-03 @FR-012
  Scenario: Only for a direct report
    Given Fay does not report to Ben
    When Ben awards her 4 hours
    Then he is refused
