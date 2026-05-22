# Project Splitting Workflow

Use this when `projects/<project>.md` becomes too large.

## Recommended Shape

Keep `projects/<project>.md` as an index:

- Purpose
- Repo / working directory / live URL
- Current state
- 3-5 current facts
- Links to subdocs
- Current tasks

Move details into `projects/<project>/`:

- `environment.md`
- `release-log.md`
- `decisions.md`
- `pitfalls.md`
- `research.md`
- `archive.md`

## Split Signals

- One project file exceeds roughly 150 lines.
- One file mixes deployment, product, content, decisions, and todos.
- Agents repeatedly need to read long history to find current state.
- Old paragraphs are useful only for audit, not active work.
