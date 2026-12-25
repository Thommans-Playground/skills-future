Feature: UC-004 See my leave
  As an employee
  I want to see my balances and my requests
  So that I can plan without knowing the policy

  Requirements: REQ-001, REQ-004

  @AC-004-01 @FR-010
  Scenario: Balances per leave type
    Given today is 2027-03-01 and Lisbon gives 22 vacation days a year
    And HR added 2 vacation days for Ana in 2027, Ana has 5 days approved and 3 days waiting for a decision
    When Ana opens "My leave"
    Then Ana sees for vacation "22 given, 2 added, 5 used, 3 waiting, 16 left"

  @AC-004-02 @FR-009
  Scenario Outline: Requests are shown from the first day of last year
    Given today is 2027-03-01 and Ana has a request starting <first day>
    When Ana opens "My leave" with no filter
    Then the request is <shown>

    Examples:
      | first day | shown |
      | 2025-12-29 | not shown |
      | 2026-01-02 | shown |
      | 2027-03-15 | shown |
      | 2028-08-30 | shown |

  @AC-004-03 @FR-009
  Scenario: Filter by leave type and status
    Given Ana has an "Approved" vacation request, a "Pending" vacation request and an "Approved" sick leave request
    When Ana filters on leave type "vacation" and status "Approved"
    Then Ana sees only the "Approved" vacation request

  @AC-004-04 @FR-009
  Scenario: A request the rules refused shows why
    Given Ana has a "RuleRefused" request refused with "You have 6 vacation days left; this request needs 10."
    When Ana opens "My leave"
    Then the request is shown as "Refused by the rules" with "You have 6 vacation days left; this request needs 10."

  @AC-004-05 @FR-009
  Scenario: No requests yet
    Given Ana has no requests in the window
    When Ana opens "My leave"
    Then Ana sees her balances and "You have no leave requests yet."

  @AC-004-06 @FR-009 @NFR-007
  Scenario: Only one's own leave is shown
    Given Eva has requests
    When Ana opens "My leave" or asks for Eva's leave directly
    Then Ana sees none of Eva's requests or balances

  @AC-004-07 @NFR-006
  Scenario: The session has ended
    Given Ana's portal session has expired
    When Ana opens "My leave"
    Then Ana is sent to the portal's sign-in and then back to "My leave"
