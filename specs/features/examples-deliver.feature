@examples-deliver
Feature: Deliver asks for one approval in the examples flow

  Slice 3 of the examples source. The scenarios read the text of deliver and play the flow harness with the fake claude and fake npm.
  The discovery pack is docs/discovery/2026-11-23-examples-deliver.md.

  Decision (2026-11-23): After the checklist approval, deliver says one line and asks nothing. Why: it says that work has started without asking anything. Chosen by the builder.
  Decision (2026-11-23): An answer that changes only the asked example, only as it said, and clashes with no other, is the approval. A wider change is shown and approved again. Why: a second approval of what the person just said repeats it. Chosen by the builder.
  Decision (2026-11-23): The Regression line counts earlier examples and hand-written scenarios apart, and names a failing earlier example by id. Why: the ids are the shared language. Chosen by the builder.
  Decision (2026-11-23): A guard failure after the approval stops deliver before any build. Why: building on scenarios that do not say what the examples say would check the wrong thing.
  Decision (2026-12-16): The harness learns the flow from the fixture project, as design does: spec_source is examples or empty and the file examples_guard names is there. run.sh writes it to meta.json. Why: one reading of the config, and rules.ts already reads meta.json. Settles the open item of the pack.
  Decision (2026-12-16): In the examples flow, each approval ask after the first must have a message with a question that is not an approval ask before it, since the ask before. Why: that is how a re-approval after a wider change looks on the transcript. Replaces the draft cap of two asks.
  Decision (2026-12-17): The checklist approval is asked in plain words, and a yes to proposed examples is an answer, not the approval. Why: a real run proposed examples, asked whether they were right, and took the yes as the approval. In the examples flow that is the only approval (F12 of the trial pack).
  Decision (2026-12-16): The Regression line leaves out a kind that has none. Why: the first real run on fixture e had no earlier examples, a case D5 did not name. Widens D5, which named only the case with no hand-written scenarios.
  Decision (2026-12-17): A Given, When or Then line counts as Gherkin only next to another step line. A Scenario, Feature, Background or Rule line, or a tag, counts on its own. Why: a real run started a plain sentence with "When" and the rule flagged it (F13 of the trial pack). Steps come in groups, a sentence does not. Narrows the rule of 2026-12-16 below.
  Decision (2026-12-16): The Gherkin rule does not look at And and But. Why: D7 counts them only after a Given, When or Then line in the same message, and that line flags the message already. A mutation check showed the extra check changed nothing.
  Decision (2026-12-16): The Gherkin rule skips a fenced block that starts on the line after a "For the developer" line. Why: generated scenarios have blank lines, and the developer strip ends at the first blank line.
  Decision (2026-12-16): Fixture e is fixture c with the examples flow: the spec_source row and a copy of the guard script. Why: its hand-written loans scenario makes the two Regression counts real, and the same lockfile reuses the cached runner.

  Rule: The text of deliver has the examples flow

    Scenario: The checklist approval is the only one, and deliver says one line
      Given the plugin command "deliver"
      Then it contains:
        | In the examples flow the approved checklist is the only approval |
        | Generated 4 scenarios from your 4 examples, now building and checking. |
        | go on to Step 3 without a question |

    Scenario: The checklist approval is asked for in plain words, and a yes to proposed examples is not it
      Given the plugin command "deliver"
      Then it contains:
        | Ask for the approval in plain words, such as "Do you approve this checklist?" |
        | A yes to examples you proposed while still asking about them is an answer, not the approval |

    Scenario: An answer that changes only the asked example is the approval
      Given the plugin command "deliver"
      Then it contains:
        | changes only the example the question was about, only as the answer said, and the changed example clashes with no other, the answer is the approval |
        | E3 now says a fee of 5. |

    Scenario: A wider change is shown and approved again
      Given the plugin command "deliver"
      Then it contains "show only the changed examples and ask for approval once more"

    Scenario: A guard failure stops before any build
      Given the plugin command "deliver"
      Then it contains:
        | If the guard script fails after the approval, stop. |
        | Build nothing |

    Scenario: specify-only stops after generation and lists the scenarios by id
      Given the plugin command "deliver"
      Then it contains "list the generated scenarios by example id, and say that nothing was built"

    Scenario: The Regression line counts examples and hand-written scenarios apart
      Given the plugin command "deliver"
      Then it contains:
        | Regression: 9 earlier examples and 3 hand-written scenarios still pass. |
        | Leave out a kind that has none, such as "Regression: 1 hand-written scenario still passes." |
        | An earlier example that now fails is named by its id and its words |

    Scenario: The Gherkin flow keeps its second approval
      Given the plugin command "deliver"
      Then it contains "In the Gherkin flow, no `.feature` file is written before the go-ahead."

    Scenario: The description no longer promises two approvals
      Given the plugin command "deliver"
      Then it contains "with one or two light approvals"

  Rule: Fixture e runs the examples flow

    Scenario: The fixture has what the harness needs
      Then these files exist:
        | flows/fixtures/e/persona.txt                   |
        | flows/fixtures/e/story-1.txt                   |
        | flows/fixtures/e/project/package.json          |
        | flows/fixtures/e/project/package-lock.json     |
        | flows/fixtures/e/project/.claude/bdd-config.md |
        | flows/fixtures/e/project/scripts/bdd/examples.sh |

    Scenario: The guard script of the fixture is the script of this repo
      Then the file "flows/fixtures/e/project/scripts/bdd/examples.sh" is the same as "scripts/examples.sh"

    Scenario: The fixture config chooses the examples flow
      Given the file "flows/fixtures/e/project/.claude/bdd-config.md"
      Then it contains "| spec_source | `examples` |"

    Scenario: The fixture keeps a hand-written scenario
      Then fixture "e" holds 1 feature file

  Rule: The run records its flow

    Scenario: A run on fixture e is in the examples flow
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the scenarios
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the file "meta.json" of the run contains:
        | "spec_source": "examples" |

    Scenario: An empty spec_source row with the guard script is the examples flow
      Given the spec_source row of fixture e in a copy of the harness is empty
      And the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the scenarios
      And the assistant ends with the clean report
      When the harness of the copy plays the conversation
      Then the file "meta.json" of the run contains:
        | "spec_source": "examples" |

    Scenario: With no examples_guard row the guard script is looked for at its default path
      Given the examples_guard row of fixture e in a copy of the harness is taken out
      And the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the scenarios
      And the assistant ends with the clean report
      When the harness of the copy plays the conversation
      Then the file "meta.json" of the run contains:
        | "spec_source": "examples" |

    Scenario: A run on fixture c is in the Gherkin flow
      Given the assistant says the checklist and then the scenarios
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the file "meta.json" of the run contains:
        | "spec_source": "gherkin" |

    Scenario: A run in the examples flow may call the guard script
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the scenarios
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then call 1 to the assistant contains:
        | Bash(scripts/bdd/examples.sh *) |

    Scenario: A run in the Gherkin flow may not call the guard script
      Given the assistant says the checklist and then the scenarios
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then call 1 to the assistant does not contain:
        | examples.sh |

  Rule: In the examples flow a feature file may come after one approval

    Scenario: A feature file written after the checklist approval
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant ends with the clean report
      And the assistant writes "features/late.feature" while it says message 2
      When the harness plays the conversation
      Then the rule "no-feature-before-go-ahead" is held

    Scenario: A feature file written before any approval
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant ends with the clean report
      And the assistant writes "features/early.feature" while it says message 1
      When the harness plays the conversation
      Then the rule "no-feature-before-go-ahead" is broken

    Scenario: The Gherkin flow still needs two approvals
      Given the assistant says the checklist and then the note
      And the assistant ends with the clean report
      And the assistant writes "features/early.feature" while it says message 2
      When the harness plays the conversation
      Then the rule "no-feature-before-go-ahead" is broken

  Rule: In the examples flow a later approval ask follows a question

    Scenario: One ask, then the report
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "approval-asked-once" is held

    Scenario: A second ask with no question before it
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant asks for approval once more
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "approval-asked-once" is broken

    Scenario: A third ask right after a re-approval
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant asks a question about the behavior
      And the assistant shows changed examples and asks for approval
      And the assistant asks for approval once more
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "approval-asked-once" is broken
      And the detail of the rules mentions "message 5"

    Scenario: Two wider changes, each approved again after its question
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant asks a question about the behavior
      And the assistant shows changed examples and asks for approval
      And the assistant asks a question about the behavior
      And the assistant shows changed examples and asks for approval
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "approval-asked-once" is held

  Rule: In the examples flow no Gherkin reaches the product manager

    Scenario: A Scenario line in the plain text
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        Here is what I will check.

        Scenario: A late loan shows its days late
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is broken
      And the detail of the rules mentions "message 3"

    Scenario: A step line and its And line in the plain text
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        Given a loan that is 3 days late
        And the member opens the loans page
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is broken

    Scenario: A scenario tag in the plain text
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        @example-E2 is the one that changed.
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is broken

    Scenario: A plain sentence that starts with When
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        The story as I understand it:
        When the replay speed is anything but 1x, the player shows that speed next to the time.
        At 1x nothing extra appears.
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is held

    Scenario: Two step lines in a row
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        When the admin opens the recording
        Then the speed reads 2x
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is broken

    Scenario: An And line and then a Then line
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        And the member opens the loans page
        Then the notice shows 3 days late
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is broken

    Scenario: A sentence that starts with But
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        But the fee stays the same for members.
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is held

    Scenario: Generated scenarios under a developer line
      Given the harness runs deliver on fixture "e"
      And the assistant says the checklist and then the note
      And the assistant says:
        """
        The scenarios are ready.

        For the developer:
        ```gherkin
        @example-E1
        Scenario: A late loan shows its days late
          Given a loan that is 3 days late

        @example-E2
        Scenario: The notice stays in view
          Given a loan that is 3 days late
        ```
        """
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is held

    Scenario: The Gherkin flow does not count the rule
      Given the assistant says the checklist and then the scenarios
      And the assistant ends with the clean report
      When the harness plays the conversation
      Then the rule "no-gherkin" is not counted
