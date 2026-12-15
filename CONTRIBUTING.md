# Working on VEXA

How each change goes from the roadmap to `main`. IDs (`D-xx`, `R-xx`, `W-xx`, `Q-xx`) are explained in [docs/ANALYSIS.md](docs/ANALYSIS.md).

## One PR per roadmap box

1. Pick the next unticked PR in [docs/ROADMAP.md](docs/ROADMAP.md).
2. Create a branch from `main` named after it: `pr-<number>-<short-name>`, with two digits.
   Examples: `pr-01-scaffold`, `pr-02-nextjs`, `pr-12-jerseys-page`.
3. Make the change. Keep the PR to what its roadmap box says.
4. Open the PR and fill in the template, including the `Covers:` IDs.
5. When it is merged, tick the box in `docs/ROADMAP.md`.

## Commit messages

Format: `<type>(<area>): <what changed>`

| Type | Use for |
| --- | --- |
| `feat` | New behaviour |
| `fix` | A bug fix |
| `chore` | Tooling, config, dependencies |
| `docs` | Docs only |
| `test` | Tests only |
| `refactor` | Code change with no behaviour change |
| `style` | Formatting only |

Areas: `frontend`, `backend`, `shared`, `repo`, `docs`.

Examples:

```
chore(repo): scaffold pnpm workspaces and lint setup
feat(frontend): port the fitting room rail
fix(backend): stop double booking the same nail slot
```

Add the roadmap IDs in the commit body when useful: `Covers: D-02, R-05`.

## Changing a decision

Never delete a row in the decision log. Mark the old one `Replaced by D-yy` and add the new decision with its date.

## Writing style

Docs and comments use plain keyboard characters only: no em dashes, arrows or special symbols (D-19).
