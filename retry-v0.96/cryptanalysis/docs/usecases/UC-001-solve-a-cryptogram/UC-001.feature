Feature: UC-001 Solve a cryptogram
  As a person with a cryptogram
  I want to hand it over, with any letters I know, and get the plaintext back
  So that I can read the message without working it out by hand

  Requirements: REQ-001, REQ-002, REQ-003, REQ-004

  # The ciphertexts below were made with the key ABCDEFGHIJKLMNOPQRSTUVWXYZ -> QWERTYUIOPASDFGHJKLZXCVBNM.
  # Criteria that look inside a solve read the belief record the solve prints on request.

  @AC-001-01 @FR-001 @FR-002 @FR-004
  Scenario Outline: A cryptogram is solved and its plaintext returned
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "<ciphertext>" with no hints
    Then the solver answers "<plaintext>"
    And the cryptogram ends Solved

    Examples:
      | ciphertext | plaintext |
      | OZ OL Q LDQSS VGKSR QYZTK QSS | IT IS A SMALL WORLD AFTER ALL |
      | ZIT GFSN ZIOFU VT IQCT ZG YTQK OL YTQK OZLTSY | THE ONLY THING WE HAVE TO FEAR IS FEAR ITSELF |

  @AC-001-02 @FR-002
  Scenario: Spaces and punctuation come back where they were
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "VTSS, ZIQZ OL QSS." with no hints
    Then the solver answers "WELL, THAT IS ALL."

  @AC-001-03 @FR-001
  Scenario: Lower-case ciphertext is read as the same letters in upper case
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "oz ol q ldqss vgksr qyztk qss" with no hints
    Then the solver answers "IT IS A SMALL WORLD AFTER ALL"

  @AC-001-04 @FR-002
  Scenario: The same cryptogram gives the same answer every time
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "O LIQSS KTZXKF" twice with no hints
    Then both answers are the same plaintext
    And both belief records list the same assumptions in the same order

  @AC-001-05 @FR-005
  Scenario Outline: A ciphertext with no letter is refused
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "<ciphertext>"
    Then the solver answers "The cryptogram has no letters to solve."
    And the cryptogram ends Refused
    And no assumption is made

    Examples:
      | ciphertext |
      |            |
      | 1234 5678  |
      | ?!, .;     |

  @AC-001-06 @FR-006 @FR-007
  Scenario: Hints are in the key before the first assumption
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "OZ OL Q LDQSS VGKSR QYZTK QSS" with the hints "O=I" and "Z=T"
    Then the belief record shows O=I and Z=T in the key as hints
    And the first assumption in the record comes after both hints

  @AC-001-07 @FR-008
  Scenario Outline: Clashing hints are refused and named
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "OZ OL Q LDQSS" with the hints "<first>" and "<second>"
    Then the solver answers "These hints cannot both be true: <first> and <second>."
    And the cryptogram ends Refused
    And no assumption is made

    Examples:
      | first | second |
      | C=O   | C=E    |
      | C=O   | D=O    |

  @AC-001-08 @FR-006
  Scenario Outline: A hint not written as one letter, =, one letter is refused
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "OZ OL Q LDQSS" with the hint "<hint>"
    Then the solver answers "A hint is written as C=O."
    And no assumption is made

    Examples:
      | hint |
      | CO   |
      | C=   |
      | 1=O  |
      | C=OE |

  @AC-001-09 @FR-009
  Scenario: A wrong hint is never retracted
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "OZ OL Q LDQSS VGKSR QYZTK QSS" with the hint "Q=E"
    Then the cryptogram ends Unsolvable with "No further progress can be made."
    And the belief record shows Q=E in the key at every step
    And no retraction in the record names the hint Q=E

  @AC-001-10 @FR-010 @FR-015
  Scenario: Every assumption names the heuristic that suggested it
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "ZIT GFSN ZIOFU VT IQCT ZG YTQK OL YTQK OZLTSY" with no hints
    Then every assumption in the belief record names one heuristic of the catalogue
    And every assumption pairs one ciphertext letter with one plaintext letter

  @AC-001-11 @FR-011 @FR-012
  Scenario: An assumption's consequences reach the whole cryptogram and are recorded with their basis
    Given the solver has started with the standard heuristics and Lexicon
    And the ciphertext "ZIT GFSN ZIOFU VT IQCT ZG YTQK OL YTQK OZLTSY" has been handed over with no hints
    When the solver makes the assumption Z=T
    Then every Z in the cryptogram as it stands reads T
    And every conclusion drawn after it lists the assumptions it rests on, Z=T among those it used

  @AC-001-12 @FR-013 @FR-012
  Scenario: A contradiction retracts the assumption at fault and what rests on it, and nothing else
    Given a solve in which assumptions A1, A2 and A3 are in force, in that order
    And A3 rests on A2, and A1 rests on nothing
    And conclusion C1 rests on A2
    When a contradiction is found that rests on A1 and A2
    Then A2, A3 and C1 are retracted, each with the contradiction as the reason
    And A1 and every hint stay in force

  @AC-001-13 @FR-014
  Scenario: When stuck, the latest assumption is retracted and another tried
    Given a solve in which assumptions A1 and A2 are in force, in that order, and A2 rests on A1
    And no heuristic has a suggestion that was not already retracted on the same basis
    When the solver looks for its next assumption
    Then A2 is retracted with the reason "stuck"
    And A1 stays in force
    And the next assumption made is not A2's pairing on the same basis

  @AC-001-14 @FR-003
  Scenario: A cryptogram with no possible reading ends with a no-progress report
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "QQQQQ QQQQQ" with no hints
    Then the solver answers "No further progress can be made."
    And the cryptogram ends Unsolvable

  @AC-001-15 @FR-016
  Scenario: A word hypothesis whose evidence fails makes no assumption
    Given a solve of the ciphertext "ZIT ZIZ" with no hints
    And the heuristics suggest that the cipher word "ZIT" is THE
    When the solver checks the evidence for that hypothesis
    Then it drops the hypothesis because "ZIZ" would read "THT", which is no word in the Lexicon
    And no assumption in the record comes from the hypothesis that "ZIT" is THE

  @AC-001-16 @FR-017
  Scenario: A one-letter cipher word is first taken as A or I
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "O LIQSS KTZXKF" with no hints
    Then the first assumption about the cipher letter O pairs it with A or I
    And it names the short-word heuristic

  @AC-001-17 @FR-018
  Scenario: Words fitting a pattern of known and unknown letters are suggested
    Given a solve in which the key holds L=S, Q=A and S=L
    When the heuristics are asked about the cipher word "LDQSS", which reads S?ALL
    Then the suggestions for it include the words SMALL and SHALL
    And no suggestion for it is a word that does not fit S?ALL

  @AC-001-18 @FR-019
  Scenario: Letter frequency ranks the suggestions for a frequent letter
    Given a solve of the ciphertext "ZIT GFSN ZIOFU VT IQCT ZG YTQK OL YTQK OZLTSY" with no hints and no assumption yet
    When the heuristics are asked for suggestions about the cipher letter T, the most frequent in it
    Then the suggestion T=E ranks above the suggestion T=Z

  @AC-001-19 @FR-020
  Scenario: An assumption that makes an unlikely letter pair ranks below one that makes a likely pair
    Given a solve in which the cipher word "LDQSS" reads SMA?? with its doubled cipher letter S still unknown
    When the heuristics rank the suggestions S=L and S=Q
    Then S=L, giving LL, ranks above S=Q, giving QQ

  @AC-001-20 @FR-021
  Scenario: A common suffix is suggested
    Given a solve in which three cipher words end in the same three cipher letters "OFU"
    When the heuristics are asked for suggestions
    Then one suggestion pairs O, F and U with I, N and G, naming the affix heuristic

  @AC-001-21 @FR-022
  Scenario: A word that can become no English word is a contradiction
    Given a solve in which the cipher word "LDQSS" reads SQALL under the assumptions in force
    When the solver checks for contradictions
    Then it finds a contradiction of the kind "impossible word" resting on the assumptions that fixed S, Q, A and L

  @AC-001-22 @FR-023
  Scenario: Grammar prefers a likely sentence
    Given a solve in which the cipher words "OZ OL" read I? IS, with Z still unknown
    When the heuristics rank the suggestions Z=T and Z=F
    Then Z=T, giving IT IS, ranks above Z=F, giving IF IS

  @AC-001-23 @NFR-001
  Scenario: Solving takes no more assumptions than the agreed limit
    Given the agreed test set of cryptograms (OPEN-010) and the assumption limit agreed with the brief author (OPEN-001)
    When every cryptogram of the test set is solved
    Then no solve makes more assumptions than the limit

  @AC-001-24 @NFR-002
  Scenario Outline: Every solve ends, even on nonsense
    Given the solver has started with the standard heuristics and Lexicon
    When the person hands over the ciphertext "<ciphertext>" with no hints
    Then the solver answers with a plaintext or with "No further progress can be made."

    Examples:
      | ciphertext |
      | XJQZV KWPLM RTYNB |
      | QWERTY UIOP ASDF GHJKL ZXCVB NM |
      | Z |

  @AC-001-25 @NFR-003
  Scenario: Enough of the test set is solved correctly
    Given the agreed test set of cryptograms with their known plaintexts (OPEN-010)
    When every cryptogram of the test set is solved
    Then the share answered with the correct plaintext is at least the level agreed with the brief author (OPEN-001)

  @AC-001-26 @FR-003 @NFR-001
  Scenario: Reaching the assumption limit ends the solve with a no-progress report
    Given the solver's assumption limit is set to 3 for this test
    When the person hands over the ciphertext "ZIT GFSN ZIOFU VT IQCT ZG YTQK OL YTQK OZLTSY" with no hints
    Then the solver answers "No further progress can be made."
    And the belief record holds no more than 3 assumptions

  @AC-001-27 @FR-014 @NFR-002
  Scenario: A retracted assumption is not made again on the same basis
    Given a solve in which the assumption T=A was retracted while A1 was in force
    And A1 is still in force
    When the solver chooses its next assumption
    Then it does not choose T=A

  @AC-001-28 @FR-013
  Scenario: An assumption that would use a plaintext letter twice is a contradiction
    Given a solve in which the key holds Z=T
    When an assumption pairs the cipher letter Q with the plaintext letter T
    Then a contradiction of the kind "two cipher letters" is found
    And the key never holds Z=T and Q=T together

  @AC-001-29 @FR-004
  Scenario: A cryptogram is not taken as solved while a word is not in the Lexicon
    Given a solve in which every cipher letter has a plaintext letter
    And one word of the text is not in the Lexicon
    When the solver checks whether the cryptogram is solved
    Then it is not Solved
    And a contradiction of the kind "impossible word" is found

  @AC-001-30 @NFR-005
  Scenario: A solve reads only its input and word list, and writes only its answer
    Given the solver runs in a sandbox that logs every file and network access
    When the person hands over the ciphertext "OZ OL Q LDQSS VGKSR QYZTK QSS" with no hints
    Then the only file read is the solver's word list and its own code
    And nothing is written but the answer on standard output
    And no network connection is opened
