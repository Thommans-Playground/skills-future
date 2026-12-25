---
id: RULE-003
name: Extremes cover exactly the previous 24 hours
context: weather
status: approved
statement: "The high and low of a primary are the highest and lowest non-missing Readings taken in the 24 hours before now; of two equal values the later is kept."
applies_to: [DailyExtremes, Extreme, Reading]
satisfies: [FR-006, FR-008]
enforced_in: []
proved_by: []
open_questions: ["OPEN-012: the keypad keys are assumed"]
---

# RULE-003: Extremes cover exactly the previous 24 hours

Defines the window the keypad answers from; missing Readings never count.
