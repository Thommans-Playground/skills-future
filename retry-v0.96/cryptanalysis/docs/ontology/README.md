# Ontology

One name for each concept, and how they relate. The YAML in each file is the record. Everything here is draft.

## Context map

```mermaid
flowchart LR
  subgraph Ours["Cryptogram solver"]
    A["Solving (core)"]
    B["English knowledge (supporting)"]
  end
  B -- "suggestions, conclusions, contradictions · customer-supplier" --> A
  A -. "shared kernel: Substitution, CipherWord" .- B
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| English knowledge | Solving | customer-supplier | suggestions, conclusions and contradictions about a cryptogram as it stands | Solving's port to the heuristics (`/vbench:architecture`) |
| Solving | English knowledge | shared kernel | Substitution and CipherWord, and a read-only view of a cryptogram | not translated: both own the small common model |

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [Cryptogram](solving/cryptogram.md) | solving | aggregate-root | one enciphered message with its hints and the state of its solving |
| [Ciphertext](solving/ciphertext.md) | solving | value-object | the message as handed over |
| [Plaintext](solving/plaintext.md) | solving | value-object | the message read back under the key |
| [CipherWord](solving/cipher-word.md) | solving (shared kernel) | value-object | a run of ciphertext letters with its pattern |
| [Substitution](solving/substitution.md) | solving (shared kernel) | value-object | one ciphertext letter paired with one plaintext letter |
| [Key](solving/key.md) | solving | value-object | the substitutions in force, one to one |
| [Hint](solving/hint.md) | solving | value-object | a substitution given by the person, taken as fact |
| [Assumption](solving/assumption.md) | solving | entity | a substitution the solver chooses to believe, retractable |
| [Conclusion](solving/conclusion.md) | solving | entity | a substitution worked out from assumptions in force |
| [WordHypothesis](solving/word-hypothesis.md) | solving | value-object | a guess that a cipher word is an English word, checked first |
| [Contradiction](solving/contradiction.md) | solving | value-object | a finding that what is in force cannot all hold |
| [Reasoner](solving/reasoner.md) | solving | domain-service | the control that decides what to believe next |
| [Heuristic](english-knowledge/heuristic.md) | english-knowledge | aggregate-root | one piece of a skilled solver's know-how about English |
| [Lexicon](english-knowledge/lexicon.md) | english-knowledge | aggregate-root | the English words the solver knows |
| [LetterStatistics](english-knowledge/letter-statistics.md) | english-knowledge | value-object | letter and pair frequencies, vowels |
| [Suggestion](english-knowledge/suggestion.md) | english-knowledge | value-object | what a heuristic proposes, with its strength |
| [HeuristicSource](english-knowledge/heuristic-source.md) | english-knowledge | value-object | where a heuristic came from |

## Events

None: no domain event crosses a context boundary. English knowledge answers when asked; nothing listens for a change
in a cryptogram.

## Rules

| Rule | Context | Statement |
|---|---|---|
| [RULE-001](solving/RULE-001-one-to-one-key.md) | solving | The key is one to one |
| [RULE-002](solving/RULE-002-hints-first-never-retracted.md) | solving | Hints come first and are never retracted |
| [RULE-003](solving/RULE-003-retract-what-rests-on-it.md) | solving | Retraction takes exactly what rests on it |
| [RULE-004](solving/RULE-004-assumption-names-its-heuristic.md) | solving | Every assumption names its heuristic |
| [RULE-005](solving/RULE-005-solved-test.md) | solving | Solved means fully keyed and all English |
| [RULE-006](solving/RULE-006-no-repeat-on-same-basis.md) | solving | No assumption is made again on the same basis |
| [RULE-007](solving/RULE-007-impossible-word-is-contradiction.md) | solving | A word that can be no English word is a contradiction |
| [RULE-008](english-knowledge/RULE-008-heuristic-has-source.md) | english-knowledge | Every heuristic has a source |
| [RULE-009](solving/RULE-009-plaintext-keeps-non-letters.md) | solving | The plaintext keeps everything but letters |
| [RULE-010](solving/RULE-010-only-reasoner-decides.md) | solving | Only the Reasoner changes what is believed |
| [RULE-011](english-knowledge/RULE-011-heuristic-names-unique.md) | english-knowledge | Heuristic names are unique |
