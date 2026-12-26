Feature: UC-009 Record work spell
  As a train crew member
  I want to sign on and off
  So that I am paid for the hours I actually worked

  Requirements: REQ-018

  @AC-009-01 @FR-023
  Scenario: Signing on opens a work spell
    Given train crew member "C1" has no open work spell
    When "C1" signs on at 06:02 on 2027-03-01
    Then "C1" has an open work spell starting 06:02 on 2027-03-01
    And the system confirms "Signed on at 06:02."

  @AC-009-02 @FR-023
  Scenario: Signing off closes the spell and shows its hours
    Given "C1" has an open work spell starting 06:00 on 2027-03-01
    When "C1" signs off at 16:30 on 2027-03-01
    Then the spell is closed, ending 16:30 on 2027-03-01
    And the system shows "10.5 hours"

  @AC-009-03 @FR-023
  Scenario Outline: A payroll officer closes a spell left open
    Given "C1" has an open work spell starting 06:00 on 2027-03-01
    When payroll officer "P1" closes it with the end <end>
    Then <result>

    Examples:
      | end | result |
      | 15:00 on 2027-03-01 | the spell is closed, ending 15:00, noted as closed by "P1" |
      | 05:00 on 2027-03-01 | the system refuses with "The end must be after the start." and the spell stays open |

  @AC-009-04 @FR-023
  Scenario: A sign-on sent twice counts once
    Given "C1" has no open work spell
    When the same sign-on of "C1" at 06:02 arrives twice
    Then "C1" has one open work spell starting 06:02

  @AC-009-05 @FR-023
  Scenario Outline: Signing on or off at the wrong time, or by someone not train crew, is refused
    Given <given>
    When <person> <action>
    Then the system refuses with <message>
    And nothing changes

    Examples:
      | given | person | action | message |
      | "C1" has an open work spell starting 06:02 | "C1" | signs on | "You are already signed on since 06:02." |
      | "C1" has no open work spell | "C1" | signs off | "You are not signed on." |
      | dispatcher "D1" is not train crew | "D1" | signs on | "Only train crew sign on here." |
