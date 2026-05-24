# Projects

Store active or recurring project context.

## Standard Project Skeleton

Project memory should start with a stable skeleton. Do not wait for a project file to grow too large before splitting it.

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

Each project index should include:

- One-sentence purpose
- Repo or working directory
- Current status
- Key decisions
- Blockers
- Next actions
- Links to project subdocs

The project entrypoint should stay short. Details belong in the project subfolder.
