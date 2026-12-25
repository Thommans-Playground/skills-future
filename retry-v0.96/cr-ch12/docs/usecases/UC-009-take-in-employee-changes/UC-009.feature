Feature: UC-009 Take in employee changes from HR
  As the system, on the nightly timer
  I want to take in joiners, leavers and changes from HR's legacy systems
  So that requests go to the right manager without anyone typing employee data

  Requirements: REQ-011, REQ-015

  @AC-009-01 @FR-023
  Scenario: A joiner is taken in
    Given HR's systems hold a joiner Jo, number 2001, site "Lisbon", approving manager Bruno, from 2027-03-01
    When the nightly run of 2027-03-01 runs
    Then Jo is an "Active" employee at Lisbon with Bruno as approving manager

  @AC-009-02 @FR-023
  Scenario: A change of site is taken in
    Given Ana works at Lisbon and HR's systems now say "Porto"
    When the nightly run runs
    Then Ana works at Porto
    And her next request is checked against Porto's rules

  @AC-009-03 @FR-023
  Scenario: A leaver is set Left
    Given HR's systems say Eva left on 2027-03-31
    When the nightly run of 2027-03-31 runs
    Then Eva is "Left"
    And the portal session of Eva names no active employee

  @AC-009-04 @FR-024 @NFR-010
  Scenario Outline: A record that cannot be used changes nothing and alerts
    Given HR's systems hold a record for Ana that <problem>
    When the nightly run runs
    Then Ana is unchanged
    And the run log keeps the record with "<reason>"
    And the system administrator is alerted within 15 minutes

    Examples:
      | problem | reason |
      | names the site "Atlantis", unknown here | unknown site |
      | names an approving manager with number 9999, unknown here | unknown manager |
      | names Ana as her own approving manager | own manager |
      | cannot be read | unreadable record |

  @AC-009-05 @FR-024
  Scenario: The other records are still taken in
    Given the night's changes hold one unusable record for Ana and a usable change for Eva
    When the nightly run runs
    Then Eva's change is taken in
    And the run is recorded with "1 taken in, 1 refused"

  @AC-009-06 @NFR-004
  Scenario: Changes are in by 07:00
    Given HR changed Ana's approving manager to Gil on 2027-03-01
    When it is 07:00 on 2027-03-02, the next working day
    Then Ana's approving manager is Gil

  @AC-009-07 @NFR-010
  Scenario Outline: The administrator is alerted when the run fails
    Given <situation>
    When <time> comes
    Then the system administrator is alerted within 15 minutes

    Examples:
      | situation | time |
      | HR's systems have not answered since 02:00 | 06:00 |
      | the run has not finished | 07:00 |

  @AC-009-08 @FR-023
  Scenario: A joiner gets a balance of each leave type
    Given Lisbon's yearly entitlement rules give 22 vacation days and 3 personal days
    When Jo joins at Lisbon
    Then Jo has a 2027 balance of vacation and of personal time

  @AC-009-09 @FR-004 @FR-013
  Scenario: Waiting requests move to the new approving manager
    Given Ana has a "Pending" request with Bruno as approver
    When the nightly run takes in Gil as Ana's approving manager
    Then the request is "Pending" with Gil as approver
    And it is no longer in Bruno's "Waiting for me"
    And Gil's e-mail with a link to decide it is handed to the company e-mail service

  @AC-009-10 @FR-023 @FR-021
  Scenario: Running the same night again changes nothing more
    Given the nightly run of 2027-03-01 stopped after taking in 10 of 20 records
    When it is started again for 2027-03-01
    Then the remaining 10 records are taken in
    And each employee has one log entry for the night's change

  @AC-009-11 @FR-023
  Scenario: A leaver's waiting requests are withdrawn
    Given Eva has a "Pending" request
    When the nightly run sets Eva "Left"
    Then the request is "Withdrawn"
