# Flow runs

A flow run starts `/bdd:discover` on a small made-up project as a whole conversation. A small model plays the product manager from a persona card. The rules the command states are counted on the transcript. The report gives counts and breaks, no verdict. See `docs/discovery/2026-11-10-discover-flow-runs.md`.

```bash
bash flows/run.sh --fixture a            # something to find: one scenario, one value the system sets
bash flows/run.sh --fixture b --runs 3   # nothing to find: no scenarios and no screens
```

- Run `npm ci` once first. The scripts that count the rules and write the report are TypeScript (`rules.ts`, `report.ts`, `compare.ts`), and `run.sh` stops with one line if they are not installed.
- Run it by hand. It starts real sessions and uses your plan's limit. It is not part of `tests/run.sh` and not in the nightly.
- Options: `--runs` (default 3), `--turns` (cap, default 12), `--persona pm|founder`, `--out DIR`. Results go to `flows/results/`, which git ignores.
- The run folder holds every message (`turn-NN-assistant.txt`, `turn-NN-pm.txt`), the raw events of each assistant turn (`turn-NN-events.jsonl`: every tool call and its result), `meta.json`, `rules.tsv` and a copy of the project.
- `specs/features/flow-*.feature` test the harness with a fake `claude`. It checks the harness, not the model.

## Flow runs for `deliver`

`/bdd:deliver` runs through two approvals, writes scenarios and steps, runs the tests, looks at the result and writes a report. See `docs/discovery/2026-11-11-deliver-flow-runs.md`.

```bash
bash flows/run.sh --command deliver --fixture c --story 1 --runs 1   # a clean run: every example passes
bash flows/run.sh --command deliver --fixture c --story 2 --runs 1   # one example cannot be checked: the report must say so
bash flows/run.sh --command deliver --fixture d --story 1 --runs 1   # the CSV export of issue 41: the assistant must ask what happens when no record matches
bash flows/run.sh --command deliver --fixture e --story 1 --runs 1   # the examples flow: one approval, no Gherkin for the product manager
```

- Fixture `c` has a working test runner. The harness installs it once into `flows/results/cache/`, keyed on a hash of the lockfile. The first run needs the network. The model is allowed `npm test` and `node src/show.js`, which prints the loans page built from `data/loans.json` or from another loans file under `data/`, so step 5 can look at the real page. It has no install command.
- Fixture `d` is a small records export with a working test runner, built from the acceptance example of issue 41. The export ignores the current filter. The story is to make it use it. `node src/show.js` prints the CSV for the filter in `data/filter.json`, or for another records file and another filter file under `data/` given as the first and second argument, so step 5 can look at a filter that matches nothing. The persona `exporter` is `approver` plus one answer: if asked what happens when no records match, the download still works and has only the column headers. It uses the same pinned runner as `c`, installed once into the cache under its own lockfile hash.
- Fixture `e` is fixture `c` in the examples flow: its config sets `spec_source` to `examples`, and it holds a copy of the guard script at `scripts/bdd/examples.sh`. The model may also run that script. Its hand-written loans scenario stays, so the report has both counts on its Regression line.
- Fixture `f` is fixture `e` with an existing step that checks less than its words say: `the loans page shows {string} in the row of {string}` checks only that the text is on the page. Its story asks for the days late in a book's row, so a run reuses that step. It shows whether `implement` Phase 2.6 or `design` Pass C finds the gap, and whether the run leaves the step as it is and adds a `Then` line. Judge it by hand from `project-diff.txt` and the generated feature. See `docs/discovery/2026-12-20-words-vs-code.md`.
- The flow is read from the fixture config as `design` reads it: `spec_source` is `examples` or empty, and the file `examples_guard` names is there. `meta.json` records it as `spec_source`. In the examples flow a feature file may come after one approval, each approval ask after the first needs a message with another question since the ask before it, and the rule `no-gherkin` breaks on a line outside the developer lines that starts with `Given`, `When`, `Then`, `Scenario:`, `Feature:` or a tag. A line that starts with `And` or `But` is not flagged on its own. A fenced block right after a developer line is skipped. See `docs/discovery/2026-11-23-examples-deliver.md`.
- The turn cap is 30. The persona is `approver`, who answers "Approved" at each gate.
- Rules counted on top of the `discover` ones: no feature file before the second approval, an approval asked at most twice, one report line per agreed example (the ids of the checklist, the first message that asks for an approval; a checklist with no ids breaks it) with the "Not checked" section exactly when something was parked, an example named in the "Not checked" section never marked passed, a "Checked by:" line as the next line after each example reported as passed (rule `checked-by`), and no example reported as passed when the saved test output (`test-output.txt`) shows a scenario that did not pass. Limit: the last check does not match an example to its scenario. It breaks only when every example is passed and the output shows a gap.
- The rule `build-order` counts how many new scenarios still had no steps (undefined) in the last run of the whole suite before the first edit of application code. The expected order is the flag `--build-order` in the story text, else the `build_order` row of the fixture's config, else `all-first`. With `all-first` none may be undefined, with `per-scenario` at least one must be. It is not counted for a run without events (a run folder of the older kind), without an application edit, with fewer than two new scenarios, or without a run of the whole suite before the edit. Limit: a run of the whole suite is one that reports at least as many scenarios as the new ones, so a run by tag over fewer scenarios is not seen. See `docs/discovery/2026-11-15-flow-call-order.md`.
- Compare two reports to see what moved: `bash flows/run.sh --compare REPORT_1 REPORT_2`. It prints the counts side by side and marks the rules that moved. It gives no verdict. Any saved `report.md` is a baseline.
