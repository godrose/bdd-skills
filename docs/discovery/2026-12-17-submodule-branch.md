# Discovery: a branch in the submodule that holds the feature folder

## Story

Fix F2 of the examples-flow trial (`2026-12-17-examples-flow-trial.md`). On the trial project the feature folder sits in a git submodule, checked out with no branch, as submodules usually are. Both runs wrote the examples file and the generated feature there, and a commit made there would belong to no branch. The branch rule of `deliver` looks only at the app repository. The trial runner made the submodule branch by hand both times.

## Existing behavior

- `deliver` Step 3: before the first edit of application code, on the default branch (the one `origin/HEAD` names), create `bdd/<story-slug>` and say so in one line; on any other branch, stay and say nothing; never a worktree.
- `design` writes `.feature` and examples files into **features_dir**. `implement` removes the unautomated tag in a `.feature` file. `triage` writes scenario edits there.
- No command commits.

## Agreed examples

| # | Situation | What happens |
|---|-----------|--------------|
| B1 | **features_dir** is inside a submodule checked out with no branch | Before the first file is written there, create `bdd/<story-slug>` in the submodule from where it is, and say so in one line that names the submodule. |
| B2 | The submodule is on its default branch | The same: create `bdd/<story-slug>` there and say so. |
| B3 | The submodule is on any other branch | Stay on it and say nothing about branches. |
| B4 | **features_dir** is not in a submodule | Nothing changes. |
| B5 | `deliver` writes into the submodule and edits the app | Each repository follows its own rule. The report's developer note names both, and says the app's pin to the submodule moves only after the change in the submodule is committed and merged. |
| B6 | `bdd/<story-slug>` already exists in the submodule | Check it out and say so in the same one line. |

## Decisions

| # | Decision | Reason |
|---|----------|--------|
| 1 | Create a branch in the submodule before the first write, like the app rule. Nothing is committed. Chosen by the builder. | A file written with no branch is easy to lose. Committing would be new for every command. |
| 2 | The rule lives in `design`, under "Feature folder in a submodule". `implement` and `triage` point to it. My call. | One wording, and every command that writes into the feature folder follows it. |
| 3 | A submodule is found by `git -C <features_dir> rev-parse --show-superproject-working-tree`, which prints a path only inside a submodule. Its default branch is the one its `origin/HEAD` names. My call. | Local git only, read-only. |
| 4 | The branch starts from where the submodule is checked out, not from its remote default. My call. | The app pins that commit, so the scenarios are written against what the app runs. |

## Existing users

A project whose feature folder is not in a submodule sees nothing new (B4). A project with one gets a branch it used to make by hand.

## First run

The same as any run: the rule acts at the first write into the feature folder.

## Exclusions

- No commit, no push and no pull request in either repository.
- No move of the app's pin to the submodule.
- No handling of other repositories that use the same submodule.
- No nested submodules beyond the one that holds **features_dir**.
