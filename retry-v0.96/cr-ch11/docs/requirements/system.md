# System-wide requirements

Qualities every feature must meet. A quality of one feature belongs in the NFR table of its capability file, `docs/requirements/<capability>.md`.

| ID | Quality | Fit criterion | How to check | Priority | Why, and who asked | Status |
|---|---|---|---|---|---|---|
| NFR-006 | Modifiability | Adding or replacing a sensor, the keypad or the display changes only that device's adapter and one line of configuration; no other module's code changes | Review the change set of one sensor swap done as a trial; a test that builds the station with a stub device in place of each real one | Must | The brief asks that sensors and devices be added or replaced without disturbing the rest (REQ-005) | Approved |
| NFR-007 | Portability | The same core runs on a PC and on a handheld; only the device adapters differ | Build and run the core's tests on both targets (OPEN-005) | Should | The brief names a PC or handheld (REQ-005, CTX-002) | Approved |
