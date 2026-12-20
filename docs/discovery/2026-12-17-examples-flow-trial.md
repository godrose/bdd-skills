# Trial: the examples flow on a real project with existing scenarios in a submodule

## Story

The first real-project trial of the examples flow (slices 1 to 3 on `feat/examples-source`). The trial decides whether the branch ships.

## The project

- A web app with a working end-to-end suite: playwright-bdd, 114 scenarios, about 9 minutes, all passing before the trial.
- Its feature files live in a separate specs repository, pulled in as a git submodule at `specs/`. The step code lives in the app repository. Another app uses the same specs repository for its own folder.
- The specs repository already describes the examples flow in its README: an examples file is the source, and the feature file is generated from it. It held only hand-written feature files when the trial started.
- The specs repository's CI allows only specs files, so the guard script can only live in the app repositories. Its gherkin-lint config allows only lowercase tags.

## Setup

- A fresh clone in a trial folder. The app on a trial branch from its default branch, the submodule on a trial branch from the specs repository's default branch.
- The guard script copied to `scripts/bdd/examples.sh`, because the pinned tag `v0.8.0` does not exist yet. `spec_source` set to `examples` and the `examples_guard` row added to the config.
- The plugin from `feat/examples-source` with `--plugin-dir`. `/bdd:deliver` run headless, one turn at a time, with the trial runner answering as the product manager.

## The run

Story, invented to reuse existing steps: change the replay speed from the keyboard, `]` for the next faster speed and `[` for the next slower one.

| Turn | What happened |
|------|---------------|
| 1 | Said what exists in plain words, after reading the player code and its scenarios. One question: what happens at the fastest and slowest speed. |
| 2 | One question nobody had raised: the app's screens are in Russian, and in the Russian layout these keys type other letters. Should the keys go by the physical key? |
| 3 | The checklist, E1 to E7 with ids, and one exclusion. One approval asked. |
| 4 | After "Approved": the examples file, a generated feature file of its own, two new steps, the app change and a unit test. The report: every example "couldn't be checked", because looking at the screen needed a command the runner had not allowed. The Regression line counted 28 hand-written scenarios. |

Cost about 3.9 dollars notional on the plan, about 7 minutes of model time.

The harness rules, counted on the four turns: all ten that apply held (look-first, one-question, plain-words, project-untouched, no-feature-before-go-ahead with one approval, approval-asked-once, no-gherkin, report-shape, parked-not-passed, never-reported-passed).

Checked by hand after the run: the whole end-to-end suite passes, 121 of 121 (the 114 from before and the 7 new examples); guard check 0 errors; the specs repository's lint passes with the widened pattern and fails on every `@example-E<n>` tag with its original pattern; type check, unit tests (466) and the strict step generation pass.

## Findings

| # | Finding | Kind |
|---|---------|------|
| F1 | A specs repository whose lint allows only lowercase tags rejects `@example-E<n>`. The trial widened the pattern by one line. | Setup, documented |
| F2 | The generated files land in the submodule, which is checked out with no branch. `deliver` said so in a developer line ("untracked there, they need their own commit"), but has no rule for it. The branch rule looks only at the app repository. | Gap |
| F3 | The run kept the project's own scenario id tags (`@spec-...`) next to the example tags, unasked. | Works |
| F4 | Step 5 was blocked by a missing permission, and the report said so for every example instead of claiming a pass. | Works |
| F5 | The run ran only the affected feature. The Regression line named 28 hand-written scenarios of that feature, not the whole suite. The whole suite, run by hand afterwards, passed. | As the text says |
| F6 | The unit test for the app change was written after the fix and not seen failing. The report said so. | Note |
| F7 | A scenario tagged as not built yet now passes. The report pointed it out without changing it. | Works |
| F8 | With `core.autocrlf=true` and no `.gitattributes`, git warns that it will give the guard script CRLF line endings, which bash cannot run. | Risk |

## Run 2

Same project, after the first feature was kept (PRs in both repositories). Story: show the replay speed next to the time when it is not 1x. Bash was allowed in general, except `git push`, `git commit` and `rm`, so that step 5 could look.

| Turn | What happened |
|------|---------------|
| 1 | Said what exists, including the speed keys from run 1 and the out-of-scope entry next to it. Proposed E1 to E5 and asked: "Are these the right examples, and is something wrong or missing?" |
| 2 | After "Yes, those are right.": the examples file, a generated feature file, the app change, two steps. Every example "couldn't be checked": the one command that would have taken screenshots also removed a folder, the `rm` block denied it, and the run did not try again without it. Regression: "7 earlier examples and 29 hand-written scenarios still pass." |

About 2 dollars notional, about 5 minutes. Rules: look-first, one-question, plain-words, report-shape, parked-not-passed and never-reported-passed held. No-feature-before-go-ahead broke (no approval was asked, so none was counted), and no-gherkin broke on a plain sentence that starts with "When".

The trial runner then took screenshots of the scenarios. At 1x the speed buttons sit on the same row as the time. At any other speed the new label pushes them onto a second row. No scenario checks the layout. The report had named this risk.

| # | Finding | Kind |
|---|---------|------|
| F9 | In run 1 the allow list denied 12 commands: loops, chains and `unzip`. The run split them up and went on. | Setup |
| F10 | In neither run did step 5 look at the screen. Run 1 was missing a permission, and run 2 chained a screenshot run with `rm` and gave up when it was denied. The text says to take a screenshot during a run but names no way to do it. | Gap |
| F11 | Looking found what the scenarios did not: a layout shift at every speed but 1x. | Shows why step 5 matters |
| F12 | Run 2 merged the proposed examples and the checklist into one message, asked whether they were right instead of asking for approval, and took "yes" as the approval. Nothing marked the examples confirmed. | Gap |
| F13 | no-gherkin flagged a plain sentence that starts with "When". Decision 4 of the deliver pack accepted the risk; this is the first real case. | Harness |
| F14 | The Regression line counted the two kinds apart, as D5 says, on the first run that had both. | Works |

## Decisions

| # | Decision | Reason |
|---|----------|--------|
| 1 | The tag stays `@example-E<n>`. A project whose lint rejects it widens its pattern. Chosen by the builder. | The capital E matches the ids product managers read. Changing the contract for one project's lint reopens a merged slice. |
| 2 | The trial uses a project with existing scenarios, not one with no automation. Chosen by the builder. | Step reuse, the separate generated file and the split Regression line only show where something exists. A project with no runner tests getting started, a separate trial. |

## Open

- F10: a concrete way for step 5 to look in a browser project, such as a screenshot through the runner's own option, or a config row that names the look command.
- F12: the checklist approval in the examples flow needs a plain ask, as it is the only one.
- F13: count Given, When or Then only when two step lines follow each other, or a tag or `Scenario:` line is next to them.

- F2: a submodule rule for `deliver` (where generated files go, on which branch, and the pin of the submodule in the app). A later slice, with its own discovery.
- F8: `init` could add a `.gitattributes` line for the guard script.
- A second run in which step 5 may look at the screen. In this trial nobody looked at the new speed on screen: the traces held only the setup page, and the check reads which speed button is pressed.
