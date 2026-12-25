Feature: UC-011 Remind approvers
  As the system, on the daily timer
  I want to remind a manager of requests waiting two working days
  So that employees are not left waiting

  Requirements: REQ-014

  @AC-011-01 @FR-015
  Scenario Outline: A request is due a reminder after two working days
    Given Ana's request became "Pending" with Bruno as approver on <submitted>
    When the reminder runs at 08:00 on <today>
    Then Bruno <reminded>

    Examples:
      | submitted | today | reminded |
      | Monday 2027-03-01 | Wednesday 2027-03-03 | is reminded |
      | Tuesday 2027-03-02 | Wednesday 2027-03-03 | is not reminded |
      | Thursday 2027-03-04 | Monday 2027-03-08 | is reminded |

  @AC-011-02 @FR-015
  Scenario: One e-mail per approver, listing the requests
    Given Ana's and Eva's requests have waited three working days for Bruno
    When the reminder runs
    Then Bruno's one e-mail listing both requests, each with a link, is handed to the company e-mail service

  @AC-011-03 @FR-015
  Scenario: At most once each working day
    Given Bruno was reminded at 08:00 today
    When the reminder runs again today
    Then no further e-mail is sent to Bruno

  @AC-011-04 @FR-015
  Scenario Outline: No reminder for decided or taken-back requests, or on days off
    Given Ana's request with Bruno as approver <situation>
    When the reminder runs
    Then Bruno is not reminded about it

    Examples:
      | situation |
      | was approved yesterday |
      | was withdrawn at 07:59 today |
      | waited three working days, and today is Saturday |

  @AC-011-05 @FR-015
  Scenario: Reminded again the next working day
    Given Bruno was reminded about Ana's request on Wednesday and has not decided it
    When the reminder runs on Thursday
    Then Bruno is reminded again
