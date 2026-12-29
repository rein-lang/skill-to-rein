# skill-to-rein

A [Rein](https://rein-lang.com) program that converts an agent skill to a Rein program. A skill is a manual: a folder with a `SKILL.md` file. A Rein program is an app: it asks the agent one typed question at a time and gives the next step.

The program splits the skill in two parts. The steps and decisions go to the new program. The knowledge stays in the skill. See [Skills are manuals, programs are apps](https://rein-lang.com/docs/rein-vs-skills) for when each one fits.

## Install

```sh
rein install -g "github:rein-lang/skill-to-rein#<commit sha>"
```

The scripts need a POSIX shell and the `rein` CLI. A new program with scripts also needs [Rust](https://rust-lang.org/tools/install), to build and run them.

## Use

```sh
rein step skill-to-rein \
  --input skill=<skill folder> \
  --input folder=<folder for the new program>
```

`skill` is the folder that holds `SKILL.md`. `folder` is an empty folder that gets the new program.

## Graph

```mermaid
flowchart TD
    M["main"] -- "no earlier run" --> P["plan_program"]
    M -- "plan exists" --> W["write_program"]
    P -- "steps and decisions" --> W
    P -- "knowledge only" --> K["keep the skill, stop"]
    P -- "no SKILL.md, or no plan" --> Q["ask the user"]
    W -- "rein check is clean, scripts build" --> R["write_program/after_check/review"]
    W -- "problems or a failed build after three fixes" --> Q
    W -- "no rein CLI" --> I["install rein, start again"]
    W -- "no cargo" --> C["install Rust, start again"]
    R -- "approve" --> S["write_program/after_check/review/save"]
    R -- "change" --> F["write feedback, start again"]
    F -.-> M
    R -- "start over" --> D["delete work files, start again"]
    D -.-> M
    S -- "user wants it" --> T["trim the skill to knowledge"]
    S -- "keep the skill" --> E["done"]
```

| File | Job |
| --- | --- |
| `main.rein` | Entry. Resumes from `.skill-to-rein/plan.md` when an earlier run wrote it. |
| `plan_program.rein` | Reads the skill. Writes the plan: inputs, functions, scripts, and what stays in the skill. Stops when the skill holds only knowledge. |
| `write_program.rein` | A subagent writes the program from the plan. `scripts/check.sh` runs `rein check` and builds the Rust scripts. |
| `write_program/after_check.rein` | Sends a clean program to the review. Else says why the check failed and what to do next. |
| `write_program/after_check/review.rein` | Shows the user `rein graph`. The user approves, asks for changes, or starts over. |
| `write_program/after_check/review/save.rein` | Keeps the program. Trims the skill to its knowledge when the user wants that. |
| `scripts/test.sh` | Self-test for the scripts. |

## Rules the script checks

`scripts/check.sh` decides if the new program is good enough. The prompt does not. Its last line is `clean`, `problems`, `build failed`, `no rein` or `no cargo`. It prints `clean` only when `rein check` reports 0 errors and 0 warnings and `cargo build` passes. A program with no `scripts/Cargo.toml` needs no build.

## Output

The program writes a Rein program to `<folder>/`: the `.rein` files, `scripts/` (one Cargo package, because each script is Rust), `rein.json`, `package.json` and `README.md`. When the user wants it, the program also edits `SKILL.md`: the steps go, the knowledge stays, and one line tells the agent to run the new program.

Work files go to `<folder>/.skill-to-rein/`. The program deletes that folder at the end.

## Develop

Run `git config core.hooksPath .githooks` once. Each push then runs `rein check .` and `scripts/test.sh`. Both must pass. The self-test needs Rust.

## License

MIT
