Feature: UC-005 Override a refusal
  As the hr clerk
  I want an HR clerk sets aside a rule that wrongly refused a request, with the reason on record

  Requirements: REQ-007, REQ-006

  @AC-005-01 @FR-011
  Scenario: An override moves the request on
    Given Ana's request was refused by the balance rule
    When clerk Hal overrides it saying "carry-over agreed"
    Then it is Pending and Ben is e-mailed

  @AC-005-02 @FR-011
  Scenario: An override needs a reason
    Given Ana's request was refused by a rule
    When Hal overrides it without a reason
    Then he is asked for one and it stays Refused

  @AC-005-03 @FR-011
  Scenario: Only HR overrides
    Given Ana's request was refused by a rule
    When Ben, her manager, tries to override it
    Then he is refused and it stays Refused

  @AC-005-04 @FR-011
  Scenario: A manager's refusal is not overridden
    Given Ben refused Ana's request
    When Hal tries to override it
    Then he is told only rule refusals can be overridden

  @AC-005-05 @FR-010
  Scenario: The override is logged
    Given Hal overrides a refusal
    When it is recorded
    Then the log shows Hal, the rule, the reason and the time

  @AC-005-06 @NFR-005
  Scenario: The log cannot be changed
    Given the override is in the log
    When anyone tries to edit or remove that entry
    Then they are refused
