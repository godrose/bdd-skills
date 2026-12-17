@submodule-branch
Feature: Commands that write into a feature folder in a submodule make a branch there first

  These scenarios read the plugin text. They run nothing.
  The discovery pack is docs/discovery/2026-12-17-submodule-branch.md.

  Decision (2026-12-17): Before the first write into a feature folder in a submodule with no branch or on its default branch, create bdd/<story-slug> there and say so. Nothing is committed. Why: in the trial, files written into a submodule with no branch belonged to no branch. Chosen by the builder.
  Decision (2026-12-17): The rule lives in design, and implement and triage point to it. Why: one wording for every command that writes into the feature folder.

  Scenario: design has the rule, with how to find a submodule and its default branch
    Given the plugin command "design"
    Then it contains:
      | ### Feature folder in a submodule |
      | git -C <features_dir> rev-parse --show-superproject-working-tree |
      | create `bdd/<story-slug>` in the submodule from where it is checked out |
      | On any other branch of the submodule, stay on it and say nothing about branches |
      | Commit nothing |

  Scenario: An existing branch of that name is checked out
    Given the plugin command "design"
    Then it contains "If `bdd/<story-slug>` already exists in the submodule, check it out and say so in the same line."

  Scenario: implement and triage follow the same rule
    Given the plugin command "implement"
    Then it contains "follow Feature folder in a submodule in `bdd:design`"
    Given the plugin command "triage"
    Then it contains "follow Feature folder in a submodule in `bdd:design`"

  Scenario: The deliver report names both repositories and the pin
    Given the plugin command "deliver"
    Then it contains "name both repositories in the developer note, and say that the app's pin to the submodule moves only after the change in the submodule is committed and merged"
