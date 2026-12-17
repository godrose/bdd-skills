import { Given, Then } from "@cucumber/cucumber";
import assert from "node:assert";
import fs from "node:fs";
import path from "node:path";
import { ROOT, type World } from "./support";
import { MESSAGES, copyHarness, flow } from "./flow-support";

const NOTE = "Generated 2 scenarios from your 2 examples, now building and checking.";
const QUESTION = "What should a loan that is due today show?";
const CHANGED = `E3. A loan due today shows no notice.

Do you approve these changed examples?`;

Given("the harness runs deliver on fixture {string}", function (this: World, fixture: string) {
  const f = flow(this);
  f.command = "deliver";
  f.fixture = fixture;
  f.story = "1";
});
Given("the assistant says the checklist and then the note", function (this: World) { flow(this).messages.push(MESSAGES.checklist, NOTE); });
Given("the assistant asks a question about the behavior", function (this: World) { flow(this).messages.push(QUESTION); });
Given("the assistant shows changed examples and asks for approval", function (this: World) { flow(this).messages.push(CHANGED); });

Then("the file {string} is the same as {string}", function (this: World, a: string, b: string) {
  assert.ok(fs.readFileSync(path.join(ROOT, a)).equals(fs.readFileSync(path.join(ROOT, b))), `${a} differs from ${b}`);
});

// Fixture e's config in a copy of the harness, with one row changed.
function editFixtureConfig(world: World, name: string, edit: (text: string) => string): void {
  const file = path.join(copyHarness(world, name), "fixtures/e/project/.claude/bdd-config.md");
  fs.writeFileSync(file, edit(fs.readFileSync(file, "utf8")));
}
Given("the spec_source row of fixture e in a copy of the harness is empty", function (this: World) {
  editFixtureConfig(this, "empty", (t) => t.replace("| spec_source | `examples` |", "| spec_source | `` |"));
});
Given("the examples_guard row of fixture e in a copy of the harness is taken out", function (this: World) {
  editFixtureConfig(this, "noguard", (t) => t.replace(/^\| examples_guard \|[^\n]*\n/m, ""));
});
