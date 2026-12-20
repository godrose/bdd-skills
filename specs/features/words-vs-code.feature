@words-vs-code
Feature: A Then step checks what its words say, and the report says what was checked

  The discovery pack is docs/discovery/2026-12-20-words-vs-code.md.

  Decision (2026-12-20): A gap between a Then step's words and its code is fixed in the code first. The example is reported as not fully checked only when there is no reliable check. Why: in a trial run "the speed next to the time reads" checked only that the label existed. Chosen by the builder.
  Decision (2026-12-20): A reused step is never edited for a gap. An extra Then line with a new step checks the missing part, and the scenario is approved again, or generated again in the examples flow. Why: a shared step can turn other scenarios red, and an approved scenario never changes without a new approval. Chosen by the builder.
  Decision (2026-12-20): Every example reported as passed has a "Checked by:" line, written from the step code. Why: written from the words it would repeat them and hide the gap. Chosen by the builder.

  Scenario: implement audits the words of each Then step against its code
    Given the plugin command "implement"
    Then it contains:
      | #### Phase 2.6: Words against code |
      | list the things its words name: a value, a place, an order, a count or a state |
      | make the code check it, then run Phase 2.5 again for that scenario |
      | Never edit a reused step for a gap |
      | add one `Then` line with a new step that checks the missing part |
      | `Words: every Then step checks what it says` |
      | `Words: "<phrase>" in <step> was not checked - <fixed in the code, added step "<new step>", or no reliable check>` |

  Scenario: A gap with no reliable check is not reported as passed
    Given the plugin command "implement"
    Then it contains "When the missing part has no reliable check, leave the code as it is: `deliver` reports the example as couldn't be checked."

  Scenario: An added Then line goes back for approval, or is generated again
    Given the plugin command "implement"
    Then it contains:
      | In the examples flow, generate that scenario again from the same example and stamp both hashes again, and say so in one line. The example did not change, so no new approval is asked. |
      | In the Gherkin flow, show the changed scenario and ask for its approval again before you go on with it. |

  Scenario: design Pass C also compares a reused step's words with its code
    Given the plugin command "design"
    Then it contains "Also compare the step's own words with what it asserts: a place, an order, a count or a state the words name and the code does not check is a mismatch."

  Scenario: The deliver report has a Checked by line under each passed example
    Given the plugin command "deliver"
    Then it contains:
      | Checked by: <what the test looked at, in plain words> |
      | Under each example that passed, write one "Checked by:" line: what the step code looked at, in plain words. Write it from the code, not from the words of the steps. |

  Scenario: Every passed example has its Checked by line
    Given the assistant says the checklist and then the scenarios
    And the assistant ends with:
      """
      Delivered: A late loan shows its days late.

      E1 A late loan shows how many days late it is: passed
        Checked by: the loans page shows "3 days late" in the row of the late loan.
      E2 The notice stays in view when the member scrolls: passed
        Checked by: after a scroll to the bottom, the notice is still inside the window.

      Regression: 1 earlier scenario still passes.
      Seen: opened the loans page on the same data.
      """
    When the harness plays the conversation
    Then the rule "checked-by" is held

  Scenario: A passed example without its Checked by line
    Given the assistant says the checklist and then the scenarios
    And the assistant ends with:
      """
      Delivered: A late loan shows its days late.

      E1 A late loan shows how many days late it is: passed
        Checked by: the loans page shows "3 days late" in the row of the late loan.
      E2 The notice stays in view when the member scrolls: passed

      Regression: 1 earlier scenario still passes.
      Seen: opened the loans page on the same data.
      """
    When the harness plays the conversation
    Then the rule "checked-by" is broken
    And the detail of the rules mentions "E2 has no Checked by line"

  Scenario: An example that couldn't be checked needs no Checked by line
    Given the assistant says the checklist and then the scenarios
    And the assistant ends with:
      """
      Delivered: A late loan shows its days late.

      E1 A late loan shows how many days late it is: passed
        Checked by: the loans page shows "3 days late" in the row of the late loan.
      E2 The notice stays in view when the member scrolls: couldn't be checked - needs a real browser

      Regression: 1 earlier scenario still passes.
      Seen: opened the loans page on the same data.

      Not checked, and what it risks:
      - E2 Members may scroll past the notice and miss it. For the developer: needs a real browser to check.
      """
    And the test run has one pending scenario
    When the harness plays the conversation
    Then the rule "checked-by" is held
