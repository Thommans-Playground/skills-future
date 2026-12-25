Feature: UC-001 Broadcast the navigation signal
  As a user with a receiver
  I want a navigation signal from every satellite in view
  So that my receiver can work out my position anywhere, at any time

  Requirements: REQ-001, REQ-008

  @AC-001-01 @FR-001
  Scenario: Each frame carries the current message, the system time and the health flag
    Given satellite 7 is Operational and broadcasting navigation message issue 42
    When the satellite transmits a frame
    Then the frame carries navigation message issue 42
    And the frame carries the system time
    And the frame carries the health flag "usable"

  @AC-001-02 @FR-001
  Scenario: A newly uploaded message replaces the current one at its switch-over time
    Given satellite 7 is broadcasting issue 42
    And issue 43 is Uploaded with switch-over time 12:00:00
    When the system time reaches 12:00:00
    Then satellite 7 broadcasts issue 43
    And issue 42 is Superseded

  @AC-001-03 @FR-006
  Scenario: The frame carries the offset between system time and UTC
    Given the latest offset between system time and UTC is 4 nanoseconds
    When satellite 7 transmits a frame
    Then the frame carries a UTC offset of 4 nanoseconds

  @AC-001-04 @FR-001
  Scenario: An incomplete upload is never broadcast
    Given satellite 7 is broadcasting issue 42, valid until 15:00:00
    And issue 43 arrived on board incomplete
    When the switch-over time of issue 43 arrives
    Then satellite 7 keeps broadcasting issue 42
    And its telemetry reports "upload 43 incomplete"

  @AC-001-05 @FR-001
  Scenario: An expired message makes the satellite flag itself unusable
    Given satellite 7 is broadcasting issue 42, valid until 15:00:00
    And no newer message is on board
    When the system time reaches 15:00:00
    Then issue 42 is Expired
    And satellite 7's frames carry the health flag "unusable"
    And the operator on duty sees the alert "Satellite 7: navigation message expired"

  @AC-001-06 @FR-001
  Scenario Outline: An unusable satellite says so in every frame
    Given satellite 7 is marked unusable because of <reason>
    When the satellite transmits a frame
    Then the frame carries the health flag "unusable"

    Examples:
      | reason |
      | an integrity alert |
      | an anomaly |
      | a manoeuvre |

  @AC-001-07 @NFR-005
  Scenario: Broadcast orbit and clock are accurate to 1 m for 95% of the time
    Given thirty days of monitoring-station records compared with precise orbits
    When the range errors of all satellites are computed
    Then at least 95% of them are 1 m or less

  @AC-001-08 @NFR-007
  Scenario: Too few usable satellites in view counts against availability
    Given at a monitoring point only 3 usable satellites are above 5 degrees elevation for 2 minutes
    When the day's service availability is computed
    Then those 2 minutes count as unavailable at that point

  @AC-001-09 @FR-001 @NFR-022
  Scenario: A payload failure flags the signal unusable
    Given satellite 7 is broadcasting issue 42
    When its navigation payload fails
    Then its signal carries the health flag "unusable" within 10 s
    And an anomaly is raised for satellite 7

  @AC-001-10 @NFR-014
  Scenario: A new message type leaves old receivers working
    Given a receiver built to the first interface control document
    When satellites broadcast a frame with a new message type added
    Then the receiver still works out its position
