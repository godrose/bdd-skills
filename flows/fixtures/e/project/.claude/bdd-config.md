# BDD Project Configuration

## Tooling

| Role | Command |
|------|---------|
| prepare | `` |
| generate | `_(not needed: the framework reads .feature files directly)_` |
| test | `npm test` |
| typecheck | `` |

## Conventions

| Convention | Value |
|-----------|-------|
| features_dir | `features` |
| steps_dir | `steps` |
| config_file | `cucumber.js` |
| unautomated_tag | `@pending` |
| decisions_dir | `docs/decisions` |

## Workflow

| Setting | Value |
|---------|-------|
| workflow_mode | `specify-and-implement` |
| decision_log | `on` |
| spec_source | `examples` |
| examples_guard | `scripts/bdd/examples.sh` |
