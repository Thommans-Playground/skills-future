# Domain references

How the same or similar fields model this project's domain. No VBench industry page covers cryptanalysis, so these are
the nearest models. Every row was added from knowledge, with no link opened.

| Domain | Reference | What it models | Link | Added by | Added | Status | Used in | Notes |
|---|---|---|---|---|---|---|---|---|
| AI problem solving | Blackboard architecture (Hearsay-II and later blackboard systems) | a shared store of the problem and partial solutions, independent knowledge sources that read and add to it, and a control that picks which acts next | link not checked | Claude | 2026-12-25 | unverified | solving, english-knowledge | followed for the split between Solving (blackboard and control) and English knowledge (knowledge sources) |
| AI reasoning | Truth maintenance systems (justification-based and assumption-based) | beliefs with the justifications they rest on, assumptions that can be retracted, and nogoods (contradictions) that force retraction | link not checked | Claude | 2026-12-25 | unverified | Assumption, Conclusion, Contradiction, RULE-003 | followed for assumptions, conclusions and dependency-directed retraction |
| AI search | Constraint satisfaction with backtracking | variables (ciphertext letters), values (plaintext letters), an all-different constraint, and backtracking search | link not checked | Claude | 2026-12-25 | unverified | Key, RULE-001, RULE-006 | departed from where it would enumerate values blindly: every assumption needs a heuristic (RULE-004) |
| Classical cryptanalysis | Elementary cryptanalysis of simple substitution, as taught in classic textbooks and by puzzle societies (word patterns, frequency, cribs) | ciphertext, plaintext, key, pattern words, letter frequency, hints or cribs | link not checked | Claude | 2026-12-25 | unverified | Ciphertext, CipherWord, Key, Hint, LetterStatistics | |
| Expert systems | Rule-based expert systems and knowledge acquisition | a knowledge base of rules recorded from experts, apart from the inference engine | link not checked | Claude | 2026-12-25 | unverified | Heuristic, HeuristicSource | |
