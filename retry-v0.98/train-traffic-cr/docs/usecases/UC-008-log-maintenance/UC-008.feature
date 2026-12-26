Feature: UC-008 Log maintenance
  As a maintenance engineer
  I want to record each job done on a train and read its history
  So that the train's past informs its upkeep and failure predictions

  Requirements: REQ-008, REQ-002

  @AC-008-01 @FR-021
  Scenario: A maintenance job is recorded
    Given maintenance engineer "M1" is signed in
    When "M1" records "replaced brake pads" on onboard system "brakes" of "IC 101" done on 2027-01-03
    Then a maintenance record of "IC 101", "brakes", "replaced brake pads", by "M1", on 2027-01-03 is kept

  @AC-008-02 @FR-022
  Scenario Outline: The history is shown newest first, whole or for one system
    Given "IC 101" has records on "brakes" on 2026-11-01 and 2027-01-03, and on "doors" on 2026-12-01
    When the maintenance engineer asks for the history of "IC 101" <filter>
    Then the records shown are <records>

    Examples:
      | filter | records |
      | for all systems | 2027-01-03 brakes, 2026-12-01 doors, 2026-11-01 brakes |
      | for "brakes" | 2027-01-03 brakes, 2026-11-01 brakes |

  @AC-008-03 @FR-021
  Scenario Outline: A record with a missing or invalid field is refused
    When the engineer records a job on "IC 101" with <problem>
    Then the system says <message> beside that field
    And nothing is recorded

    Examples:
      | problem | message |
      | no work done | "Say what was done." |
      | a date in the future | "The date cannot be in the future." |

  @AC-008-04 @FR-021
  Scenario: A record for an unknown train is refused
    When the engineer records a job on "XX 999"
    Then the system refuses with "We could not find that train."

  @AC-008-05 @FR-022
  Scenario: A dispatcher of another region cannot read the history
    Given dispatcher "D2" runs "South" and "IC 101" is in "North"
    When "D2" asks for the history of "IC 101"
    Then the system refuses with "You cannot do this for that region."

  @AC-008-06 @FR-021
  Scenario: A record cannot be changed; a correction is a new record
    Given a maintenance record of "IC 101" on "brakes" on 2027-01-03
    When the engineer records a correction naming that record
    Then both records are kept, the correction naming the first
