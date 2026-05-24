# Project Memory Structure

Use this when creating or reorganizing project memory.

Do not wait for a project note to become too large before splitting it. Start with a stable project skeleton so agents know where each kind of context belongs from the beginning.

## Standard Shape

```text
projects/<project>.md              Project entrypoint and current state
projects/<project>/context.md      Background, goal, scope, boundaries
projects/<project>/decisions.md    Project-specific decisions
projects/<project>/progress.md     Milestones, status changes, current progress
projects/<project>/todos.md        Project-specific follow-up actions
projects/<project>/references.md   Sources, links, research notes
projects/<project>/pitfalls.md     Constraints, traps, failure modes
projects/<project>/archive.md      Inactive but preserved history
```

Small projects do not need every file immediately, but the responsibilities should be fixed from the start.

## Project Entrypoint

`projects/<project>.md` should stay short and include:

- One-sentence purpose
- Repo, working directory, or live URL
- Current state
- 3-5 current facts
- Key decision links
- Blockers
- Next actions
- Links to project subdocs

## Write Rules

- Current truth belongs in the project entrypoint or `progress.md`.
- Rationale belongs in `decisions.md`, not in logs.
- Reusable process belongs in `workflows/`, not in the project folder.
- Historical detail belongs in `archive.md` or `logs/`.
- Cross-project action belongs in root `TODO.md`; project-only action belongs in `todos.md`.
