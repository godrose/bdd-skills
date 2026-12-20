# Discovery: a step checks what its words say, and the report says what was checked

## Story

The examples flow drops the product manager's reading of the scenarios. The guard proves that each scenario carries its example's id and values, and red-first proves that a check can fail. Neither proves that a step checks what its words say. In the second trial run the step "the speed next to the time reads '2×'" checked only that an element with that test id read "2×", anywhere on the page. It passed red-first, because the element did not exist before the build. The gap was there in the Gherkin flow too: nobody reads step code against step words in either flow.

Two parts:

1. **The audit.** The step's own words are compared with what its code asserts, and a gap is closed in the code before the example can pass.
2. **The "Checked by" line.** The report says under each passed example what the test actually looked at, in plain words taken from the code, so a person can see a narrower check.

## Existing behavior

- `design` Pass C reads each reused `Then` step's definition and compares its claim (exact count, contains, order, exact text) with the scenario's data. Pass D compares the scenario's title with the claims of its `Then` steps. Neither compares a step's own words with its code, and both skip steps that have no definition yet, which are the steps `implement` writes later.
- `implement` writes new steps and runs the red-first check. It reports one `Red-first:` line per scenario.
- The `deliver` report has one line per example: `passed`, `failed` or `couldn't be checked`.

## Agreed examples

| # | Situation | What happens |
|---|-----------|--------------|
| W1 | A `Then` step that `implement` writes names something its code does not check, such as a place ("next to the time"), an order, a count or a state | `implement` makes the code check it, then runs red-first for the scenario as usual. |
| W2 | The missing part has no reliable check, such as "reads clearly" | The code stays as it is. The example is `couldn't be checked - the scenario passed, but it does not check <the part>`, and it goes under "Not checked, and what it risks". |
| W3 | `design` Pass C finds the gap in a reused `Then` step, before the approval | It is flagged in the audit table like any Pass C mismatch, with a proposed extra `Then` step that checks the missing part. In the Gherkin flow the person chooses at the gate. In the examples flow the scenario is generated with the extra step. |
| W4 | `implement` finds the gap in a reused `Then` step, after the approval | The reused step is not edited. `implement` adds one `Then` line with a new step that checks the missing part. In the examples flow the scenario is generated again from the same example, both hashes are stamped again, and one line says so: no new approval, because the example did not change. In the Gherkin flow the changed scenario is shown and approved again. |
| W5 | The report, an example that passed | Under its line: `Checked by: <one plain sentence of what the code looked at>`. Example: "Checked by: the label next to the time reads 2×." |
| W6 | The report, an example that failed or couldn't be checked | No "Checked by" line. Its own line says why. |
| W7 | `implement` reports | One line per scenario after the red-first line: `Words: every Then step checks what it says`, or `Words: "<phrase>" in <step> was not checked - <fixed in the code / added step "<new step>" / no reliable check>`. |
| W8 | `Given` and `When` steps | Not audited. They set up and act, and the `Then` steps carry the claims, as in Pass C. |

## Decisions

| # | Decision | Reason |
|---|----------|--------|
| 1 | A gap is fixed in the code first. The example is reported as not fully checked only when there is no reliable check. Chosen by the builder. | A report line alone leaves the weak check in place. |
| 2 | A "Checked by" sentence goes under every passed example. Chosen by the builder. | The product manager can see "exists" where they expected "next to the time", without reading code. |
| 3 | New and reused `Then` steps are audited. Chosen by the builder. | The gap in the trial was in a new step, but a reused step can carry the same gap into every scenario that uses it. |
| 4 | A reused step is not edited. An extra `Then` line with a new step checks the missing part, and the scenario goes back for approval in the Gherkin flow, or is generated again in the examples flow. Chosen by the builder. | Editing a shared step can turn other scenarios red in the same run, and an approved scenario never changes without a new approval. |
| 5 | Pass C in `design` also compares a reused step's words with its code, so most gaps in reused steps are found before the approval. My call. | It already reads the definition. A gap found there costs no second approval. |
| 6 | The "Checked by" sentence is written from the step code, not from the step's words. My call. | Written from the words, it would repeat them and hide the gap. |
| 7 | The flow harness gets a rule `checked-by`: every example reported as passed has a "Checked by:" line under it. My call. | In both trial runs a rule only in the text (step 5) was not followed. A count shows whether this one is. |

## Existing users

No config row. Both flows get the audit and the longer report. A project's existing steps are never edited by the audit (decision 4). A run may add a `Then` step that it did not add before, which in the Gherkin flow means one more approval for that scenario.

## First run

The same as any run.

## Exclusions

- `Given` and `When` steps (W8).
- No audit of scenarios outside the run, and no sweep of the project's existing steps.
- No judgment of whether the example itself is right: that stays with the product manager.
- What a person sees on a screen beyond what the steps check stays with step 5.
