Feature: UC-009 Keep employees in step with HR
  As the hr systems
  I want each employee's details, site and manager match HR's systems

  Requirements: REQ-010

  @AC-009-01 @FR-014
  Scenario: A new employee arrives
    Given HR's systems list Gil, new, at site Leeds, reporting to Ben
    When the feed runs
    Then Gil exists at Leeds with manager Ben

  @AC-009-02 @FR-014
  Scenario: A manager changes
    Given Ana has a pending request and moves from Ben to Ivy
    When the feed runs
    Then Ivy is Ana's manager and is e-mailed about the pending request

  @AC-009-03 @FR-014
  Scenario: A leaver's pending requests are withdrawn
    Given Ana leaves with a pending request
    When the feed runs
    Then Ana is marked as left and her request is Withdrawn

  @AC-009-04 @FR-014
  Scenario: HR's systems are down
    Given HR's systems cannot be read
    When the feed runs
    Then employees are unchanged and the failure is recorded
