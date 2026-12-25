---
id: RULE-006
name: A trend compares now with 3 hours ago
context: weather
status: approved
statement: "A Trend is rising when the value now exceeds the value 3 hours ago by more than its threshold, falling when it is lower by more than the threshold, steady otherwise, and not yet known with under 3 hours of Readings."
applies_to: [Trend, WeatherCalculator]
satisfies: [FR-004]
enforced_in: []
proved_by: []
open_questions: ["OPEN-003: trend period and how a trend is shown"]
---

# RULE-006: A trend compares now with 3 hours ago

The threshold for each kind is unknown (OPEN-003).
