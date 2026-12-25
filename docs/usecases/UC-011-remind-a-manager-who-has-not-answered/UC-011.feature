Feature: UC-011 Remind a manager who has not answered
  As the timer
  I want a request does not wait for ever on a manager

  Requirements: REQ-014

  @AC-011-01 @FR-018
  Scenario: A waiting request is reminded
    Given Ana's request has waited 4 working days and the set time is 3
    When the timer runs
    Then Ben receives a reminder

  @AC-011-02 @FR-018
  Scenario: A fresh request is not
    Given Ana's request has waited 1 working day
    When the timer runs
    Then Ben receives nothing

  @AC-011-03 @FR-018
  Scenario: Started leave becomes Taken
    Given Ana's approved leave started yesterday
    When the timer runs
    Then it is Taken
