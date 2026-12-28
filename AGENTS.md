# AI agent guidelines

## Project

**{{REPO}}**: {{DESCRIPTION}}

## Checks

Run `./check.sh` before you call a change done. CI runs the same script. When you add a lint, test or build command, add it to `check.sh` and add its row to the table of checks in `README.md`.

## CI

- The job `CI` in `.github/workflows/ci.yml` is the required check. When you add a job, add it to `needs` of that job.
- Pin each action to a full commit SHA, with the version in a comment.
- Give each workflow `permissions` and a `concurrency` group. Give each job `timeout-minutes`.
- Set `persist-credentials: false` on each checkout, unless a later step pushes.
- Never use `pull_request_target`.
- When you add a package manager, add an entry to `.github/dependabot.yml`.

## Conventions

- Write Conventional Commits. Use the imperative, at most 50 characters and no trailing period. `.gitmessage` has the format.
- If users receive the change, add an entry to `CHANGELOG.md`. After the first release, also raise `VERSION`.
- `main` changes only through a squash-merged PR. The PR title becomes the commit message.
- Write one line per paragraph and per list item in Markdown. Never wrap a paragraph at a fixed column.
- Never use an em dash. Use a hyphen or two sentences.
- Write comments that explain why, not what.
- The README holds hidden `<!-- Write: ... -->` hints. Replace each hint with real text or delete it, and keep `## Contents` in step with the headings.
