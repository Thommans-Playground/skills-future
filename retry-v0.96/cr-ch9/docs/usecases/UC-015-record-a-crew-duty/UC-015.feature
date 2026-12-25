Feature: UC-015 Record a crew duty
  As a train crew member
  I want to sign on and off duty, naming the trains I crew
  So that I am paid for the time I actually work, without a paper timesheet

  Requirements: REQ-015

  @AC-015-01 @FR-045
  Scenario: signing on keeps an open duty
    Given "Ana" is train crew, Active on the payroll, with no open duty
    And tracking knows train "T101"
    When "Ana" signs on duty at 06:10 naming "T101"
    Then a duty for "Ana" is kept as OnDuty from 06:10 naming "T101"
    And she sees "On duty since 06:10"

  @AC-015-02 @FR-045
  Scenario: signing off closes the duty and shows the hours
    Given "Ana" has a duty OnDuty since 06:10
    When she signs off at 15:30
    Then the duty is SignedOff at 15:30
    And she sees "Off duty: 9 h 20 min"

  @AC-015-03 @FR-045
  Scenario: a second sign-on is refused
    Given "Ana" has a duty OnDuty since 06:10
    When she signs on again at 07:00
    Then she sees "You are already on duty since 06:10"
    And no second duty is kept

  @AC-015-04 @FR-048 @NFR-019
  Scenario Outline: a train tracking does not confirm is flagged, never waited for
    Given tracking <answer> for train "T999"
    When "Ana" signs on duty naming "T999"
    Then a duty is kept as OnDuty, flagged "train not checked"
    And she sees "On duty since" within 1 s

    Examples:
      | answer                         |
      | answers that it does not know it |
      | does not answer within 200 ms  |

  @AC-015-05 @FR-048
  Scenario: a duty left open past the limit is flagged
    Given "Ben" signed on at 05:00 and has not signed off
    When the timer runs at 19:01, past the 14-hour limit
    Then the duty is flagged "open too long" for the payroll clerk
    And it stays OnDuty

  @AC-015-06 @FR-046
  Scenario Outline: a payroll clerk corrects or adds a duty; the original is kept
    Given <before>
    When payroll clerk "Pat" adds a duty for "Ben" from 05:00 to 13:30 with reason "forgot to sign off" <naming>
    Then a new SignedOff duty from 05:00 to 13:30 is kept with the reason
    And <after>

    Examples:
      | before                                       | naming          | after                                                                  |
      | "Ben" has duty "D-7" OnDuty since 05:00      | naming "D-7"    | "D-7" is Corrected, still reads 05:00 with no sign-off, and its flags are settled |
      | "Ben" has no duty on that day                | naming no duty  | no other duty changes                                                  |

  @AC-015-07 @FR-046
  Scenario Outline: a duty is never edited or deleted
    Given duty "D-7" is <state>
    When payroll clerk "Pat" tries to <action> it
    Then she sees "Duties cannot be changed; add a correction"
    And "D-7" is unchanged

    Examples:
      | state     | action |
      | SignedOff | edit   |
      | SignedOff | delete |
      | Corrected | edit   |

  @AC-015-08 @FR-045 @FR-046
  Scenario Outline: steps refused to the wrong person
    Given <who> is signed in
    When they <action>
    Then they see "<message>"
    And nothing is kept
    And the refusal is logged with who and when

    Examples:
      | who                                | action                    | message                                            |
      | dispatcher "Dee", not train crew   | sign on duty              | Only train crew sign on duty                       |
      | crew member "Cy", Left the payroll | sign on duty              | You are not on the payroll; ask the payroll office |
      | crew member "Ana"                  | correct duty "D-7"        | Only a payroll clerk corrects duties               |

  @AC-015-09 @NFR-019
  Scenario: payroll down at sign-on stops no train
    Given the payroll service does not answer
    When "Ana" signs on duty naming "T101"
    Then the crew terminal shows "Duty sign-on is not available; tell your depot"
    And train "T101" can be routed, tracked and protected as normal

  @AC-015-10 @NFR-021 @FR-045
  Scenario Outline: who may see duties
    Given "Ana" and "Ben" each have duties this pay period
    When <who> asks for "Ben"'s duties
    Then <result>

    Examples:
      | who                   | result                                           |
      | payroll clerk "Pat"   | she sees them                                    |
      | crew member "Ben"     | he sees them                                     |
      | crew member "Ana"     | she sees "You may see only your own duties"      |

  @AC-015-11 @NFR-021
  Scenario: every step on a duty is logged
    Given "Ana" signs on, signs off, and "Pat" corrects the duty and views it
    When the system operator reads the log
    Then each of the four is there with who and when
