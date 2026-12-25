Feature: UC-002 Update the navigation data on the satellites
  As the operator on duty
  I want every satellite to get checked navigation data on time without my help
  So that the service stays accurate around the clock at a low operating cost

  Requirements: REQ-001, REQ-002, REQ-008

  @AC-002-01 @FR-003 @FR-030 @NFR-010
  Scenario: A cycle makes a new message for every satellite in automatic mode
    Given satellites 1 to 30 are Operational and in automatic mode
    And measurements for the last 3 hours have arrived
    When the upload cycle starts at 09:00
    Then a NavigationMessage is Computed for each of the 30 satellites
    And no operator action was needed

  @AC-002-02 @FR-002 @NFR-004
  Scenario: Orbit and clock come from the stations' ranging measurements
    Given each of 20 stations delivered a measurement for each satellite in view every 30 s or less
    When the system determines orbit and clock for satellite 7
    Then the OrbitClockSolution for satellite 7 names the measurements it used and its expected error

  @AC-002-03 @FR-006
  Scenario: System time is steered to UTC
    Given the time laboratory's bulletin gives system time 6 ns ahead of UTC
    When the cycle steers the system time
    Then the new messages carry a UTC offset of 6 ns, and the steering correction is recorded

  @AC-002-04 @FR-004
  Scenario: A message that passes the independent check is ready to upload
    Given message issue 43 for satellite 7 is Computed
    When it is checked against monitoring data not used to compute it
    Then issue 43 is Checked

  @AC-002-05 @FR-005 @NFR-002 @NFR-016
  Scenario: A checked message is uploaded before the current one expires
    Given satellite 7 broadcasts issue 42, valid until 12:00
    And issue 43 is Checked at 09:10
    When the system uploads issue 43 through an uplink station in view
    Then the satellite confirms issue 43 at 09:12
    And issue 43 is Uploaded
    And an audit record names the station, the satellite and issue 43

  @AC-002-06 @FR-004
  Scenario: A message that fails the check is never uploaded
    Given message issue 43 for satellite 7 is Computed
    When its predicted ranges differ from independent monitoring by more than the check limit
    Then issue 43 is Rejected
    And the event navigation.message_rejected is published
    And the operator sees "Satellite 7: new navigation message failed its check"
    And satellite 7 keeps broadcasting issue 42

  @AC-002-07 @FR-030
  Scenario: No upload to a satellite in manual mode
    Given satellite 7 is in manual mode, held by operator Lee
    And issue 43 is Checked
    When the cycle reaches the upload step for satellite 7
    Then nothing is sent to satellite 7
    And issue 43 stays Checked
    And the operator sees "Satellite 7 is in manual mode (Lee): upload held"

  @AC-002-08 @FR-005
  Scenario: An unconfirmed upload is retried through the next station
    Given the upload of issue 43 through station A is not confirmed within 60 s
    When the system retries
    Then the upload is sent through the next station in view
    And after three failed stations the operator sees "Satellite 7: upload failed at 3 stations"

  @AC-002-09 @FR-002
  Scenario: Too few measurements skips the satellite this cycle
    Given satellite 7 has measurements from only 2 stations since the last cycle
    When the cycle computes orbits
    Then no message is computed for satellite 7 this cycle
    And the operator sees "Satellite 7: too few measurements"
    And satellite 7 keeps its current message

  @AC-002-10 @FR-006
  Scenario: A missing UTC bulletin is alerted after 24 hours
    Given no bulletin has arrived from the time laboratory for 24 hours
    When a cycle starts
    Then the system time is steered with the last offset and its predicted drift
    And the operator sees "No UTC bulletin for 24 hours"

  @AC-002-11 @FR-005
  Scenario: No station in view before expiry is alerted
    Given no uplink station will see satellite 7 before its current message expires at 12:00
    When the cycle plans uploads
    Then the operator sees "Satellite 7: no uplink before 12:00"

  @AC-002-12 @NFR-003
  Scenario: The whole constellation is computed within 15 minutes
    Given a data set of 30 satellites and 24 hours of measurements
    When a cycle runs
    Then every message is Computed within 15 minutes of the cycle starting

  @AC-002-13 @NFR-003
  Scenario: A late computation uploads what is ready
    Given the cycle started at 09:00 and 25 of 30 messages are Checked at 09:15
    When the computation is still running
    Then the 25 checked messages are uploaded
    And the operator sees the 5 satellites still being computed

  @AC-002-14 @FR-005
  Scenario: Losing control mid-cycle does not double-upload
    Given the prime centre loses control after uploading issue 43 to satellite 7
    When the standby centre takes over and starts a cycle
    Then satellite 7 is not sent a different message with issue 43
