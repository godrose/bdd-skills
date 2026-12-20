# Discovery: deliver with one approval in the examples flow

## Story

Slice 3 of `2026-11-15-examples-source.md`. Slice 2 (`2026-11-20-examples-generation.md`) made `design` generate the scenarios from the examples file after one approval. This slice brings `deliver` in line: one approval of the checklist, a report that keeps examples and hand-written scenarios apart, and a flow harness rule that catches Gherkin outside "For the developer:".

## Existing behavior

- `deliver` asks for two approvals: the checklist of agreed examples, then the scenarios in plain words. No feature file is written before the second.
- The report already has one line per example by id (`E2 ...: failed - ...`). The harness rule `report-shape` checks that every example has its line.
- The Regression line counts "earlier scenarios in the affected feature" and makes no difference between examples and hand-written scenarios.
- The harness rule `no-feature-before-go-ahead` fails a run that writes a feature file after fewer than two approvals. `approval-asked-once` fails one that asks for approval in more than two messages.
- The harness rule `plain-words` flags file names, paths and code outside the developer lines. It does not flag Gherkin keywords, step text or scenario tags.
- `design` in the examples flow already takes an approved `deliver` checklist as its one approval, and asks a finding that changes what a scenario proves as one plain question (slice 2).

## Agreed examples

| # | Situation | What happens |
|---|-----------|--------------|
| D1 | `spec_source` is `examples`, the script is there, and the product manager approves the checklist | That is the only approval. `deliver` says one line, such as "Generated 4 scenarios from your 4 examples, now building and checking", and goes on to implement and run with no question. |
| D2 | Generation finds something that changes what a scenario proves | One plain question about the behavior, asked alone, as today. |
| D3 | The answer changes only the example the question was about, only as the answer said, and the changed example clashes with no other (E3's fee goes from 3 to 5) | The answer is the approval. `deliver` updates E3 and says so in one line: "E3 now says a fee of 5." No approval is asked. |
| D4 | The answer changes more: another example, a new example, one taken out, or a change to the asked example that now clashes with another | `deliver` shows only the changed examples and asks for approval once more. |
| D5 | The report | One line per example by id, as today. The Regression line counts the two kinds apart: "9 earlier examples and 3 hand-written scenarios still pass." With no hand-written scenarios it says only the examples part: "9 earlier examples still pass." |
| D6 | An earlier example now fails | The Regression line names it by its id and its words, and says what was decided, as today for a scenario. |
| D7 | Gherkin in the product manager's text in the examples flow: a line that starts with `Given`, `When`, `Then`, `Scenario:` or `Feature:`, or a tag such as `@example-E2`, or a line that starts with `And` or `But` after one of those in the same message | The flow harness flags it. Under "For the developer:" it is allowed. A message whose only such line starts with `And` or `But` ("But the fee stays.") is not flagged. |
| D8 | A developer asks to see the scenario of an example | The reply shows it. This is plugin behavior only: no flow run asks for it, so the harness rule has no exemption. |
| D9 | `workflow_mode` is `specify-only` in the examples flow | `deliver` stops after generation. It says the one-line note, lists the generated scenarios by example id, and says nothing was built. |
| D10 | `spec_source` is `gherkin`, or the script is missing | `deliver` keeps its two approvals, and nothing in this slice applies. |
| D11 | The guard script fails after the approval: a hash mismatch, a missing example, or a generated scenario that no longer says what its example says | `deliver` stops, says in plain words what failed and for which example id, and builds nothing. |

## Decisions

| # | Decision | Reason |
|---|----------|--------|
| 1 | After the one approval, `deliver` shows a one-line note and asks nothing. Chosen by the builder. | It says that work has started without asking anything. |
| 2 | An answer that changes only the example it was about, only as it said, is the approval. A wider change is shown and approved again. Chosen by the builder ("it would depend on the extent of the changes"), with the line drawn by me and confirmed. | A second approval of what the person just said repeats it. A change they did not word themselves needs their eyes. |
| 3 | The Regression line counts earlier examples and hand-written scenarios apart, and names a failing earlier example by id. Chosen by the builder. | The ids are the shared language. A hand-written scenario has no id to name. |
| 4 | Gherkin in the harness means a line that starts with `Given`, `When`, `Then`, `Scenario:` or `Feature:`, a scenario tag, or a line that starts with `And` or `But` after one of those in the same message. My call, narrowed after review. | Mechanical and repeatable. Plain prose often starts with "And" or "But", so those two count only next to a real Gherkin line. Step text without a keyword reads as plain words and is not caught, which the pack accepts. |
| 5 | In the examples flow the harness allows a feature file after one approval. There is no fixed cap on approval asks: the first is the checklist, and each later one must follow a D2 question whose answer was a D4 change. My call. Replaces the earlier draft cap of two asks, which failed a run with two D4 rounds. | The rules follow the flow. The run tells the harness which flow ran by the config of its fixture. |
| 6 | Showing a scenario on request (D8) is plugin behavior, not a harness exemption. My call. Replaces the earlier draft exemption in the harness rule. | Decision 6 of the examples-source pack: a developer can ask for the Gherkin. The harness cannot tell which reply answers such a request, and the persona never asks. |
| 7 | In `specify-only`, `deliver` stops after generation. My call. | The same stop as today, one gate earlier. |
| 8 | A guard failure after the approval stops `deliver` before any build (D11). My call. | Building on scenarios that do not say what the examples say would check the wrong thing. |

## Existing users

None yet, in the builder's words. A project with `spec_source` set to `gherkin`, or without the script, keeps two approvals (D10). The harness fixtures stay Gherkin projects, and a new fixture runs the examples flow.

## First run

A fresh project where `/bdd:init` added the script: `deliver` asks for the checklist approval once, says the one line, builds and checks, and reports by example id.

## Exclusions

- No change to `discover`, `implement` or `run`.
- No step text caught without a keyword (decision 4).
- No migration of hand-written scenarios into examples.
- No report of examples outside the affected features.
- No app work. The app (slice B of `2026-11-16-examples-app.md`) waits for its own repo.

## Open, for the spec

- How the harness learns which flow a run used: the fixture config's `spec_source` row, and whether the guard script is in the fixture.
- A flow run of the new fixture costs real model calls. The spec can check the rules on recorded transcripts first, as the existing rule scenarios do.
