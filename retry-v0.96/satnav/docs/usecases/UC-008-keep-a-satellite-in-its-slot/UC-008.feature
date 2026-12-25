Feature: UC-008 Keep a satellite in its orbital slot
  As an operator
  I want satellites kept in their slots with planned burns
  So that the constellation stays in shape without users being misled

  Requirements: REQ-010, REQ-002

  @AC-008-01 @FR-023
  Scenario: Drift prediction lists satellites due to leave their tolerance
    Given satellite 7 will leave slot B3's tolerance in 9 days
    When the weekly drift prediction runs
    Then satellite 7 is listed with the date it leaves tolerance

  @AC-008-02 @FR-024
  Scenario: A manoeuvre is planned for a due satellite
    Given satellite 7 is listed as due
    When the system plans a manoeuvre
    Then a Manoeuvre is Planned with its burn time, size and fuel

  @AC-008-03 @FR-024
  Scenario: A supervisor approves the plan
    Given the manoeuvre for satellite 7 is Planned
    When supervisor Ng approves it
    Then the manoeuvre is Approved
    And an audit record names Ng

  @AC-008-04 @FR-024
  Scenario: The satellite is marked unusable before the burn
    Given the manoeuvre for satellite 7 is Approved for 03:00
    When the time reaches 03:00
    Then satellite 7's signal carries "unusable"
    And the burn command is then sent
    And the manoeuvre is Executing

  @AC-008-05 @FR-032
  Scenario: Every burn command is recorded
    Given the manoeuvre for satellite 7 is Executing
    When the burn commands are sent
    Then each is in the audit records with its time

  @AC-008-06 @FR-024
  Scenario: A successful burn returns the satellite to use
    Given the burn of satellite 7 has ended
    When tracking shows it within slot B3's tolerance
    Then the manoeuvre is Completed
    And a new navigation message is uploaded
    And satellite 7 is Operational

  @AC-008-07 @NFR-021
  Scenario: The satellite is unusable for no more than 12 hours
    Given a rehearsed station-keeping manoeuvre
    When the satellite is marked unusable and usable again
    Then the time between is 12 hours or less

  @AC-008-08 @FR-024
  Scenario: Only a supervisor may approve a burn
    Given the manoeuvre for satellite 7 is Planned
    When operator Kim approves it
    Then the system refuses with "Your role cannot do this."
    And the manoeuvre stays Planned

  @AC-008-09 @FR-024
  Scenario: The operator can change the burn time before approval
    Given the manoeuvre for satellite 7 is Planned for 03:00
    When Kim changes it to 05:00
    Then the manoeuvre is Planned for 05:00 and checked again

  @AC-008-10 @FR-024
  Scenario: A manoeuvre can be cancelled before the burn
    Given the manoeuvre for satellite 7 is Approved
    When supervisor Ng cancels it with the reason "drift smaller than predicted"
    Then the manoeuvre is Cancelled with that reason

  @AC-008-11 @FR-030
  Scenario Outline: A burn is held in manual mode or with an open anomaly
    Given satellite 7 is <condition>
    When its burn time arrives
    Then nothing is sent
    And the operator sees "Burn held: <condition>"

    Examples:
      | condition |
      | in manual mode |
      | under an open anomaly |

  @AC-008-12 @FR-024
  Scenario: A burn that misses the tolerance raises an anomaly
    Given the burn of satellite 7 has ended
    When tracking shows it outside slot B3's tolerance
    Then the manoeuvre is Failed
    And an anomaly is raised for satellite 7
    And satellite 7 stays Unusable

  @AC-008-13 @FR-024
  Scenario: A burn under way cannot be cancelled
    Given the manoeuvre for satellite 7 is Executing
    When Kim cancels it
    Then the system refuses with "The burn is under way"

  @AC-008-14 @FR-009 @FR-010 @NFR-006
  Scenario: Approving a burn tells users 48 hours ahead, and changes follow
    Given the manoeuvre for satellite 7 is Planned for 03:00 on day 5
    When supervisor Ng approves it on day 1, and operator Kim then changes the burn to 05:00
    Then a service notice was Published on day 1 for satellite 7 from 03:00 on day 5
    And the notice now says 05:00 on day 5

  @AC-008-15 @FR-010
  Scenario: An expired notice cannot be changed
    Given the service notice for satellite 7's last burn has Expired
    When Kim changes it
    Then the system refuses with "This notice has expired; publish a new one"

  @AC-008-16 @FR-009
  Scenario: Published notices can be read
    Given a notice is Published for satellite 7 from 03:00 on day 5
    When a user or operator views the notices
    Then the notice is listed with satellite 7 and its times
