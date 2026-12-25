Feature: UC-007 Maintain the leave rules
  As an HR clerk
  I want to add, change and retire the leave rules of the company or a site
  So that the rules follow what HR agreed without a release

  Requirements: REQ-006, REQ-009

  @AC-007-01 @FR-020
  Scenario: List a site's rules by state
    Given Lisbon has 2 rules "InForce", 1 "Scheduled" and 1 "Retired"
    When Hana opens "Leave rules" for Lisbon with state "InForce"
    Then Hana sees the 2 rules in force, each with its kind, values and in-force date

  @AC-007-02 @FR-020
  Scenario: A rule added for a later date is scheduled
    Given today is 2027-03-01
    When Hana adds for Lisbon a rule "notice", vacation, 10 working days, in force from 2027-04-01, with the words "Vacation must be asked for at least 10 working days ahead."
    Then the rule is "Scheduled" from 2027-04-01
    And a vacation request submitted on 2027-03-15 for 2027-03-22 is not refused by it

  @AC-007-03 @FR-020
  Scenario: A rule added for today is in force at once
    Given today is 2027-03-01
    When Hana adds for Lisbon a rule "closed period", vacation, 2027-12-20 to 2027-12-31, in force from 2027-03-01
    Then the rule is "InForce"
    And a vacation request for 2027-12-27 submitted afterwards is refused with the rule's words

  @AC-007-04 @FR-020
  Scenario: A rule clashing with one in force is refused
    Given Lisbon has an "InForce" rule "yearly entitlement", vacation, 22 days, from 2027-01-01
    When Hana adds for Lisbon a rule "yearly entitlement", vacation, 23 days, from 2027-06-01
    Then Hana sees "This clashes with yearly entitlement 22 days, in force from 2027-01-01. Retire it first, from the day before."
    And no rule is added

  @AC-007-05 @FR-020
  Scenario Outline: Wrong values or dates are refused
    Given today is 2027-03-01
    When Hana adds a rule with <input>
    Then Hana sees "<message>"
    And no rule is added

    Examples:
      | input | message |
      | in force from 2027-02-28 | A rule cannot start in the past. |
      | kind "yearly entitlement" with -2 days | Enter 0 days or more. |
      | kind "closed period" from 2027-12-31 to 2027-12-20 | The period cannot end before it starts. |
      | no words for the employee | Write the words an employee sees when this rule refuses. |

  @AC-007-06 @FR-020
  Scenario: A scheduled rule can be changed
    Given Lisbon's rule "notice" of 10 working days is "Scheduled" from 2027-04-01
    When Hana changes it to 5 working days
    Then the rule is "Scheduled" with 5 working days

  @AC-007-07 @FR-020
  Scenario Outline: A rule in force or retired cannot be changed
    Given Lisbon's rule "notice" is "<state>"
    When Hana tries to <action> it
    Then Hana sees "<message>"
    And the rule stays "<state>"

    Examples:
      | state | action | message |
      | InForce | change | A rule in force cannot be changed. Retire it and add a new one from the date you want. |
      | Retired | change | This rule is retired. |
      | Retired | retire | This rule is retired. |

  @AC-007-08 @FR-020
  Scenario: Retire a rule in force
    Given today is 2027-03-01 and Lisbon's rule "notice" is "InForce"
    When Hana retires it from 2027-03-31
    Then the rule is "Retired" from 2027-03-31
    And a request submitted on 2027-04-01 is not checked against it
    And a request refused by it on 2027-03-10 still shows its words

  @AC-007-09 @FR-021
  Scenario: Every rule change is logged with before and after
    When Hana adds, changes or retires a rule
    Then the activity log holds one entry naming Hana, the action, the rule, its values and state before and after

  @AC-007-10 @FR-020
  Scenario: Scheduled rules come into force on their date
    Given Lisbon's rule "notice" is "Scheduled" from 2027-04-01
    When the daily activation runs on 2027-04-01
    Then the rule is "InForce"
    And running the activation again that day changes nothing

  @AC-007-11 @FR-020 @NFR-007
  Scenario: Only HR clerks maintain rules
    When Bruno, a manager without the HR clerk role, tries to add a rule
    Then Bruno sees "You cannot do this."
    And no rule is added
