Feature: UC-013 Install a software release
  As a maintainer
  I want to install a verified and approved release safely
  So that the system improves without risking the service

  Requirements: REQ-009, REQ-006

  @AC-013-01 @FR-043
  Scenario: A delivered release is verified
    Given release 4.2 for the uplink software is delivered with a valid signature and test report
    When maintainer Ray receives it
    Then release 4.2 is Received
    And then Verified

  @AC-013-02 @FR-043
  Scenario: A release failing verification is rejected
    Given release 4.2 has an invalid signature
    When maintainer Ray receives it
    Then release 4.2 is Rejected with "invalid signature"
    And Ray and the supplier are told

  @AC-013-03 @FR-043
  Scenario: Releases are listed with their state
    Given release 4.2 is Verified and release 4.1 Installed
    When supervisor Ng views releases
    Then both are listed with their state and target

  @AC-013-04 @FR-044
  Scenario: Another supervisor approves a verified release
    Given release 4.2 is Verified
    And supervisor Lin prepared it
    When supervisor Ng approves it
    Then release 4.2 is Approved
    And an audit record names Ng

  @AC-013-05 @FR-044
  Scenario: The preparer cannot approve
    Given release 4.2 is Verified
    And supervisor Lin prepared it
    When Lin approves it
    Then the system refuses with "You prepared this release; another supervisor must approve it"
    And release 4.2 stays Verified

  @AC-013-06 @FR-044
  Scenario: A delegated operator may approve for the shift
    Given supervisor Ng delegated release approval to operator Kim for today's day shift
    When Kim approves release 4.2 during that shift
    Then release 4.2 is Approved
    And the audit record names Kim and the delegation from Ng

  @AC-013-07 @FR-044
  Scenario Outline: Approval needs the role or a delegation
    Given <who approves>
    When they approve release 4.2
    Then the system refuses with "<message>"

    Examples:
      | who approves | message |
      | operator Kim with no delegation | Your role cannot do this. |
      | supervisor Ng, release 4.2 Rejected | The release failed verification |

  @AC-013-08 @FR-044
  Scenario: The release goes on the standby twin first
    Given release 4.2 is Approved
    And uplink server A is in service and B is standby
    When the system installs release 4.2
    Then it is installed on B
    And then B is in service and A standby
    And release 4.2 is Installed

  @AC-013-09 @FR-044 @NFR-017
  Scenario: A passed check keeps the release
    Given release 4.2 is Installed
    When its post-installation tests pass
    Then release 4.2 stays Installed and the result is recorded

  @AC-013-10 @FR-045 @NFR-028
  Scenario: A failed check rolls back within 15 minutes
    Given release 4.2 is Installed at 14:00
    When its post-installation tests fail at 14:05
    Then release 4.1 is back in service by 14:20
    And release 4.2 is RolledBack
    And the navigation service was not interrupted
    And the maintainer and supervisor are alerted
