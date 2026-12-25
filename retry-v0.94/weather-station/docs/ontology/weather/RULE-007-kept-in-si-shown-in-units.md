---
id: RULE-007
name: Values are kept in SI units and converted only to be shown
context: weather
status: approved
statement: "Every Reading, Extreme and derived value is kept in SI units; only the WeatherReport and the lookup convert to the chosen Units."
applies_to: [Reading, Extreme, WeatherReport, Units]
satisfies: [FR-011]
enforced_in: []
proved_by: []
open_questions: ["OPEN-012: the keypad keys are assumed"]
---

# RULE-007: Values are kept in SI units and converted only to be shown

Changing units never changes what is stored or the extremes.
