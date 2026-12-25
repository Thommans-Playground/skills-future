---
uid: 01a2adbf-846e-7c6a-9612-ab13afe0a36d
type: product
updated: 2026-12-25
confirmed_by: nobody yet (no one could be asked; pain 1 assumed)
---

# Discovery: a cryptogram solver that reasons like a person

Built from the brief's note ([2026-12-25-cryptanalysis-brief](../notes/2026-12-25-cryptanalysis-brief.md)) and
REQ-001 to REQ-005 only: no interviews, no web research (none approved). Every reading of the pain is unconfirmed.

## At a glance

| | |
|---|---|
| The idea | A program that takes a simple substitution cryptogram, with any hints, and returns the English plaintext, by guessing letter substitutions, following their consequences and backing out of wrong guesses as a skilled solver does (REQ-001, REQ-003). |
| The pain | A person solving by hand loses track of which guesses rest on which, so one wrong guess costs a restart; trying every key is hopeless (REQ-003). |
| What is special | Unproven: it keeps a record of every assumption and what rests on it, so it retracts only what a wrong guess touched, and reasons with many kinds of English knowledge rather than statistics alone (REQ-003, REQ-004). |
| Quick win | Settle what a hint means when it clashes with another hint or the one-to-one rule (OPEN-007), so hints can be applied first (REQ-002). |
| Biggest potential | A solver whose English knowledge grows by adding experts' recorded heuristics one at a time; true only if recorded heuristics alone, without exhaustive search, solve typical cryptograms (REQ-004, REQ-005; guess). |
| Question to take forward | How might we let a person with a cryptogram reach its plaintext without losing track of guesses that turn out wrong? |

## The problem

A **person with a cryptogram** cannot read the message because finding the substitution by hand means chains of
guesses whose consequences spread across the whole message, which costs them time and restarts whenever an early guess
proves wrong (REQ-001, REQ-003; the cost is a guess).

**Opportunity:** we can turn a cryptogram into its plaintext for a person who has one, by reasoning as a skilled solver
does while keeping a record of every assumption, leading to a solution without starting over after a wrong guess
(REQ-003).

**Why chain:** cannot read the message ← the substitution is unknown and 26! keys rule out trying them all (REQ-003) ←
each guess fixes letters everywhere in the message and later guesses build on it (REQ-003) ← a wrong early guess
poisons everything built on it, and by hand nobody records what rests on what (guess)

**One cause behind:** the restart pain and the "stuck" pain (REQ-001: report that no further progress can be made)
both come from not knowing which conclusions depend on which assumptions.

**Who feels it most:** people solving longer or hint-free cryptograms, where more guesses are needed (guess).

```mermaid
flowchart LR
  A["Gets a cryptogram"] --> B["Spots short words, frequent letters"]
  B --> C["Guesses a letter"]
  C --> D["Fills it in everywhere"]
  D --> E["Hits nonsense: which guess was wrong?"]
  E -->|"starts over"| B
  D --> F["Reads the plaintext"]
```

## People

| | Person with a cryptogram | Expert solver |
|---|---|---|
| Who | someone who has a cryptogram to solve and may know a few letters (note item 1, REQ-002) | a domain expert whose solving heuristics the system records (REQ-005) |
| Today | solves by hand, by trial and error (guess) | solves by hand, using heuristics they may never have written down (guess) |
| Practical job | read the hidden message (REQ-001) | pass on how they solve (REQ-005) |
| Emotional job | not feel stuck or lost among guesses (guess) | see their method respected and used faithfully (guess) |
| Social job | none found | be recognised as the source of the know-how (guess) |
| Pains | wrong guesses force a restart (REQ-003); stuck with no way forward (REQ-001) | know-how is tacit and hard to explain (guess) |
| Gains | the plaintext, starting from the hints they already have (REQ-001, REQ-002) | their heuristics work on cryptograms they never saw (guess) |
| In their words | none yet | none yet |

## Who has a say

| Who | Influence | Interest | What we do |
|---|---|---|---|
| Brief author (sets the scope) | high | high | work closely: settle OPEN-001 to OPEN-008 |
| Person with a cryptogram | low | high | keep informed; test the first slice with them |
| Expert solvers | medium | medium | keep satisfied: record their heuristics without asking them to program (OPEN-005) |

## What is good and unique

| Strength | Verdict | Evidence |
|---|---|---|
| Returns the plaintext automatically | ordinary | REQ-001; general knowledge: automatic solvers for simple substitution exist |
| Record of assumptions with retraction of only what rests on a wrong one | unproven | REQ-003; whether it beats restarting is a guess |
| Many kinds of English knowledge working together (short words, patterns, letter combinations, grammar) | better | REQ-004; general knowledge: common solvers lean on letter statistics alone |
| Hints applied directly | ordinary | REQ-002 |
| Knowledge recorded from expert solvers | unproven | REQ-005; no expert named yet (OPEN-005) |

"Unique" is a judgement from general knowledge, not market research: no web search was approved.

## Top 5 possibilities

From a fix this week to solving the problem another way, each labelled by value and effort.

| Idea | What it would open up | Value | Effort (guess) | Evidence | Think about |
|---|---|---|---|---|---|
| Quick win: decide how hints behave when they clash (OPEN-007) and apply them before any guess | a defined start state every solve begins from | medium | small | REQ-002, OPEN-007 | Is a hint certain, or only a strong assumption that can be retracted? |
| Pattern-word lookup: candidate words for a pattern of known and unknown letters (S?ALL) | most guesses become checkable against a word list | high | small | REQ-004 example | Which word list, and how big? |
| An assumption record that a person can read: each guess, what it rested on, why it was dropped | trust in the answer, and a way to see where it got stuck | high | medium | REQ-003 | Does the person want to watch, or only the answer? |
| Ask the person for a hint when stuck, instead of only reporting it | fewer dead ends on hard cryptograms | medium | medium | REQ-001, OPEN-002; guess that people would answer | Is "report no further progress" the end, or a turn in a dialogue? |
| Bigger move: knowledge that grows by adding experts' recorded heuristics one at a time | the solver gets better without being redesigned | high | large | REQ-005; guess | How is a heuristic written so an expert can check it? |

## Top 3 issues

| Issue | What we claim, and where | Why it may not hold | Cheapest check |
|---|---|---|---|
| Reasoning alone may not solve enough cryptograms | heuristics with backtracking solve without exhaustive search (REQ-003) | no accuracy target exists (OPEN-001); short or unusual messages may defeat the heuristics | solve five published cryptograms by hand using only the brief's heuristics, noting where they run out |
| Nobody has said what "solved" means | the system stops when the cryptogram is solved (REQ-001) | without a test for "solved" it cannot stop, or stops on nonsense (OPEN-008) | agree a rule, such as every letter assigned and every word found in the word list |
| The experts behind the knowledge are not named | heuristics come from recording experts (REQ-005) | the heuristics may end up as the builders' guesses (OPEN-005) | one think-aloud session with one solver on two cryptograms |

## What to find out

| Guess | Method | Whom to ask |
|---|---|---|
| The brief's heuristics, with backtracking, solve typical cryptograms without exhaustive search | proof of concept on the risky part, plus immersion: solve a few cryptograms by hand thinking aloud | the brief author; one experienced cryptogram solver (OPEN-005) |

## How might we

1. **How might we let a person with a cryptogram reach its plaintext without losing track of guesses that turn out
   wrong?** — it names the person and the outcome, and covers both the restart and the stuck pain.
2. How might we let a person see why each letter was decided, so they can trust or correct the solution?
3. How might we put an expert solver's know-how about English to work on cryptograms they never saw?

## Set aside

- Pain reading "the builder cannot brute-force 26! keys": a design constraint (REQ-003), not a user's pain.
- Other cipher types: out of scope in the brief.
- Sceptic pass and the four widening lenses were done in this conversation, not by separate agents (none available);
  agreement between them is not evidence.
