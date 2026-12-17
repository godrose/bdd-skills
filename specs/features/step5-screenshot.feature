@step5-screenshot
Feature: Step 5 of deliver looks at a screen with the project's screenshot command

  These scenarios read the plugin text and the template. They run nothing.
  The discovery pack is docs/discovery/2026-12-17-step5-screenshot.md.

  Decision (2026-12-17): The command comes from a new optional Tooling row, screenshot. Why: step 5 looks with the project's own means, and a command per runner in the plugin text would drift. Chosen by the builder.
  Decision (2026-12-17): With the row empty, step 5 says so and suggests the row, and writes no command of its own. Why: in two trial runs a command it wrote needed approvals nobody could give. Chosen by the builder.
  Decision (2026-12-17): A picture that disagrees is taken once more before it counts. Why: a half-done animation is not a difference. Chosen by the builder.
  Decision (2026-12-17): init --detect proposes the row and the Playwright config line, and never edits the Playwright config. Why: init edits no project file other than its own config. Chosen by the builder.
  Decision (2026-12-17): {grep} is the id tags joined with |. Why: Playwright's --grep takes a regular expression.

  Rule: The config has the row

    Scenario: The template has an empty screenshot row in the Tooling table
      Given the file "plugin/bdd-config.template.md"
      Then it contains "| screenshot | `` ("

    Scenario: The README lists the row with the optional rows
      Given the file "README.md"
      Then it contains "| `screenshot` | none |"

  Rule: Step 5 uses the row on a screen

    Scenario: Step 5 runs the row with the scenarios' id tags and reads the pictures it wrote
      Given the plugin command "deliver"
      Then it contains:
        | run the **screenshot** command with `{grep}` replaced by the id tags of the new or changed scenarios, joined with `\|` |
        | read the pictures it wrote under **test_results_dir** |

    Scenario: With no row, step 5 says so and writes no command of its own
      Given the plugin command "deliver"
      Then it contains:
        | With no **screenshot** row, do not write a screenshot command of your own |
        | name the **screenshot** row on a "For the developer:" line |

    Scenario: A picture that disagrees is taken once more before it counts
      Given the plugin command "deliver"
      Then it contains "run the command once more for that scenario. If the new picture still disagrees, it is a difference"

    Scenario: The old open instruction to take a screenshot is gone
      Given the plugin command "deliver"
      Then it does not contain:
        | In a browser-driven project, take a screenshot during a run of the scenario, or use the project's own way to start the app |

  Rule: init proposes the row for Playwright only

    Scenario: init proposes the row and shows the config line for Playwright
      Given the plugin command "init"
      Then it contains:
        | BDD_LOOK=1 npx playwright test -c <config_file> --grep "{grep}" |
        | screenshot: process.env.BDD_LOOK ? 'on' : 'only-on-failure' |
        | Never edit the Playwright config |

    Scenario: init proposes nothing for the row with another runner
      Given the plugin command "init"
      Then it contains "For any other runner, leave the **screenshot** row empty and say nothing about it."
