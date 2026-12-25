---
id: RULE-002
name: A failed sensor gives a missing value, and so does all that depends on it
context: weather
status: approved
statement: "A Reading with no value, or a value outside its Sensor's possible range, is missing; every derived value that needs a missing Reading is missing too."
applies_to: [Sensor, Reading, WeatherCalculator, WeatherReport]
satisfies: [FR-012, FR-014]
enforced_in: []
proved_by: []
open_questions: ["OPEN-013: the Sensors' ranges are assumed"]
---

# RULE-002: A failed sensor gives a missing value, and so does all that depends on it

A wrong value shown as right is worse than a blank: the watcher acts on it.
