Feature: UC-010 Give a leave summary
  As an authorised internal system
  I want an employee's balances and approved leave
  So that I do not keep my own copy of leave data

  Requirements: REQ-010

  @AC-010-01 @FR-025
  Scenario: A summary of balances and approved leave
    Given today is 2027-03-01 and Ana, number 1042, has 16 vacation days and 3 personal days left in 2027
    And Ana has approved vacation from 2027-04-05 to 2027-04-09 and a "Pending" request for 2027-05-03
    When the payroll system asks for the summary of 1042
    Then it receives vacation 16 left, personal 3 left, and the approved vacation from 2027-04-05 to 2027-04-09
    And it does not receive the request for 2027-05-03

  @AC-010-02 @FR-025 @NFR-013
  Scenario: Sick leave is shown as absent
    Given Ana has approved sick leave on 2027-02-10
    When the payroll system asks for the summary of 1042
    Then it receives 2027-02-10 as "absent", with no leave type

  @AC-010-03 @FR-025
  Scenario Outline: Refused calls
    When <caller> asks for the summary of <number> for <year>
    Then it receives "<answer>"
    And no leave data

    Examples:
      | caller | number | year | answer |
      | a system with no credential | 1042 | 2027 | unauthorised |
      | a system whose credential was revoked | 1042 | 2027 | unauthorised |
      | the payroll system | 9999 | 2027 | not found |
      | the payroll system | 1042 | 2024 | bad request: year outside 2026 to 2028 |

  @AC-010-04 @NFR-005
  Scenario: The summary answers quickly
    Given the expected call rate (OPEN-009, OPEN-012)
    When internal systems ask for summaries
    Then 95% are answered within 1 second

  @AC-010-05 @FR-025
  Scenario: Approved leave is given from the first day of last year
    Given today is 2027-03-01 and Ana had approved vacation in December 2025 and in March 2026
    When the payroll system asks for the summary of 1042
    Then it receives the March 2026 vacation and not the December 2025 one

  @AC-010-06 @FR-025
  Scenario: A leaver's summary is marked
    Given Eva left on 2027-01-31
    When the payroll system asks for Eva's summary
    Then it receives her summary marked "left on 2027-01-31"
