# Discovery: a screenshot command for step 5 of deliver

## Story

Fix F10 of the examples-flow trial (`2026-12-17-examples-flow-trial.md`). In two real runs on a browser project, step 5 of `deliver` never looked at the screen. Run 1 lacked a permission, and run 2 chained the screenshot run with a removal and gave up when it was denied. Screenshots taken afterwards found a layout shift that no scenario checks (F11). The text says "take a screenshot during a run of the scenario" but names no way to do it.

## Existing behavior

- Step 5 says to look with the means the project already has, never with a command it writes itself, and to report an example as "couldn't be checked" when it could not look.
- The config has `show-trace` (a viewer, which needs a window) and `test_results_dir` (where the runner leaves its artifacts). Neither takes a picture.
- Playwright has no command-line switch for screenshots. Its config turns them on (`use.screenshot`).
- A picture taken the moment a test ends can catch an animation halfway: in the trial a 0.25 s transition left the old speed button lit.

## Agreed examples

| # | Situation | What happens |
|---|-----------|--------------|
| S1 | The config has a `screenshot` row, and the change touches a screen | Step 5 runs the row's command with `{grep}` replaced by the id tags of the new or changed scenarios, joined with `\|`. It reads the new pictures under `test_results_dir` and compares each with its agreed example and with anything no scenario names. |
| S2 | The `screenshot` row is empty or missing, and the change touches a screen | Every example on a screen is "couldn't be checked - not looked at". A "For the developer:" line names the `screenshot` row and what it needs. Step 5 writes no command of its own. |
| S3 | A picture disagrees with an agreed example | Step 5 runs the command once more for that scenario. If the new picture still disagrees, it is a difference from an agreed example, and the existing stop rules apply. Both pictures go on a developer line. |
| S4 | A picture agrees with every example but shows something no scenario names, such as buttons that wrap to a second row | It is a surprise nobody described, a stop, as step 5 already says. |
| S5 | The change has no screen (an API, stored data, a job) | The row is not used. Step 5 looks as before. |
| S6 | `/bdd:init --detect` in a project whose `package.json` lists `@playwright/test` | It proposes the row, such as `BDD_LOOK=1 npx playwright test -c <config_file> --grep "{grep}"`, and shows the one line the developer adds to the Playwright config: `screenshot: process.env.BDD_LOOK ? 'on' : 'only-on-failure'`. It writes the row only with approval and never edits the Playwright config. |
| S7 | `/bdd:init --detect` in a project with any other runner | It leaves the row empty and says nothing about it. |
| S8 | A config from an earlier version, with no `screenshot` row | Read as empty (S2). |

## Decisions

| # | Decision | Reason |
|---|----------|--------|
| 1 | The command comes from a new optional Tooling row, `screenshot`. Chosen by the builder. | Step 5 looks with the project's own means. A command per runner in the plugin text would grow and drift. |
| 2 | With the row empty, step 5 says so and suggests the row. It writes no command of its own. Chosen by the builder. | A command it writes may need approvals the product manager cannot give. Both trial runs failed that way. |
| 3 | A disagreeing picture is taken once more before it counts. Chosen by the builder. | A half-done animation is not a difference. A second picture that still disagrees is one. |
| 4 | `init --detect` proposes the row and the config line for Playwright, and never edits the Playwright config. Chosen by the builder. | init edits no project file other than its own config. |
| 5 | `{grep}` is the id tags joined with `\|`, a regular expression. My call. | Playwright's `--grep` takes one. Another runner can wrap its own command around it. |
| 6 | The pictures are read from `test_results_dir`, the files the command wrote. My call. | That is where the runner leaves them. No new row for a path. |

## Existing users

A config without the row behaves as S2: what step 5 does today, plus one developer line that names the row. Nothing is written to their files. A project that already takes screenshots on every run can put its own command in the row.

## First run

`/bdd:init --detect` in a Playwright project proposes the row and shows the config line. Without `--detect`, the row is empty in the copied template.

## Exclusions

- No comparison against stored baseline pictures, and no visual diff tool.
- No edit of the runner's config by any command.
- No detection for Cypress, Selenium, .NET or other runners. Their users fill the row by hand.
- No change for changes without a screen.
- Reading a picture relies on the model; this change adds no check of its own on the pixels.
