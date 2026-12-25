Feature: UC-002 Record an expert's heuristic
  As a knowledge engineer
  I want to put a heuristic from an expert solver's session into the solver, with its source
  So that the solver works the way that expert does

  Requirements: REQ-005

  @AC-002-01 @FR-024
  Scenario: The listing shows every heuristic with its kind and sources
    Given the catalogue holds the heuristic "short words" of kind short-word with the source "brief, What the system must do"
    And the heuristic "double letters" of kind letter-pair with the source "expert session, puzzle setter, 2027-01-12"
    When the knowledge engineer asks the solver to list its heuristics
    Then the listing shows "short words | short-word | brief, What the system must do"
    And the listing shows "double letters | letter-pair | expert session, puzzle setter, 2027-01-12"

  @AC-002-02 @FR-024
  Scenario: A heuristic with no source stops the solver from starting
    Given the catalogue holds the heuristic "vowel spread" with no source
    When the solver starts
    Then it says "Heuristic vowel spread names no source."
    And it does not start

  @AC-002-03 @FR-015
  Scenario: Two heuristics with one name stop the solver from starting
    Given the catalogue holds two heuristics named "short words"
    When the solver starts
    Then it says "Two heuristics are named short words."
    And it does not start

  @AC-002-04 @NFR-004
  Scenario: Adding a heuristic changes nothing outside the heuristics package
    Given the solver's code at one commit
    When the knowledge engineer adds the heuristic "double letters" as one new entry in the heuristics package
    Then the change touches only files in the heuristics package
    And the listing shows "double letters"

  @AC-002-05 @FR-015 @FR-024
  Scenario: A solve names the new heuristic by the assumptions it suggested
    Given the catalogue holds the heuristic "double letters" and it suggests S=L for the cipher word "LDQSS"
    When the knowledge engineer solves "OZ OL Q LDQSS VGKSR QYZTK QSS" with no hints
    Then an assumption S=L in the belief record names "double letters"

  @AC-002-06 @NFR-004
  Scenario: A removed heuristic is no longer listed or used
    Given the heuristic "double letters" has been removed from the heuristics package
    When the knowledge engineer lists the heuristics and solves "OZ OL Q LDQSS VGKSR QYZTK QSS"
    Then the listing does not show "double letters"
    And no assumption in the belief record names "double letters"

  @AC-002-07 @FR-024
  Scenario: A changed heuristic keeps its old sources and shows the new one
    Given the heuristic "short words" has the source "brief, What the system must do"
    When the knowledge engineer adds the source "expert session, puzzle setter, 2027-01-12" to it
    Then the listing shows "short words | short-word | brief, What the system must do; expert session, puzzle setter, 2027-01-12"
