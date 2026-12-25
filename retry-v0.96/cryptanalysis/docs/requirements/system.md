# System-wide requirements

Qualities every feature must meet. A quality of one feature belongs in the NFR table of its capability file, `docs/requirements/<capability>.md`.

| ID | Quality | Fit criterion | How to check | Priority | Why, and who asked | Status |
|---|---|---|---|---|---|---|
| NFR-005 | Harmless: no action outside producing text | The solver reads only the cryptogram, its hints and its own knowledge, and writes only its result: no file, network or other outside effect | review of every interface the solver has, and a run under a sandbox that logs file and network access | Must | the brief: never actively dangerous; CTX-006, OPEN-006 | Draft |
