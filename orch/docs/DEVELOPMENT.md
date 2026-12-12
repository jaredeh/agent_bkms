# Development process

Work ships as ordered, independently testable steps, often grouped into
named tranches. The queue is `ROADMAP.md`; this is the discipline for
every step in it. Roles: [ROLES.md](ROLES.md). What shipped:
`docs/LOG.md` in the project.

## Rules

- Each step updates tests, docs and whatever else the change touches.
- After a step, the named gate for the packages it touches is green.
- Changing a public API or shared contract: update the contract source
  first, regenerate consumers, then land handlers, clients and tests
  together.
- The plugin's hook runs the project's default gate (`.orch.json`)
  before every `git commit` and refuses the commit if it fails.
  `ORCH_SKIP_GATE=1` skips it; say why in the report.

## Gates

There is usually no repo-wide mega-test. Each roadmap step names the
gate for the packages it touches: the package's everyday test command.
The project's default is in `.orch.json`.

## Test-first: red then green

1. Write the test asserting the wanted behaviour.
2. Run it; confirm it fails (red). Keep the gate green for unrelated
   packages meanwhile (packages, build tags or skip markers until the
   step lands).
3. Implement until it passes (green); the test joins the package's
   always-on suite.
4. No step is done without its test in that suite.

| Tag | Meaning |
|---|---|
| `[todo]` | Not started |
| `[impl]` | Code present; always-on test still pending |
| `[done]` | Shipped with the gate green; FOREMAN strikes the whole title: `### ~~W1 — …~~ [done]` |

When every step of a tranche is struck, XO removes the tranche's whole
section, intro included, with no "done" note left behind. Detail lives
in git, `docs/LOG.md`, the tests that pin the behaviour, and the local
reports in `docs/reports/`.

## Roadmap shape

Planned work only: no status, journal, hand-over or list of finished
work.

1. The preamble from the template.
2. `## Context`: standing rules that outlast a tranche, one line each;
   links.
3. One `## Tranche <id> — <what it delivers>` section per tranche: a
   plain-language intro for a person (what and why, written once),
   then its steps (`### <id> — <what is true once done> [tag]`, with
   Touches, Must, Gate, Depends on).
4. `## Out of scope`
5. `## Deferred`

ARCHITECT writes it. FOREMAN changes only the title line of a step it
finished. XO removes finished tranches and may rewrite up to 15 lines of
a step or tranche; more is ARCHITECT's.

## LOG shape

Append-only, newest at the bottom, corrections appended rather than
edited in. A hook refuses rewrites.

Three to six bullets; the reasons, quotes, debugging and loose ends go
in the report it points to.

```markdown
## YYYY-MM-DD — W1 A malformed widget is refused with the field that is wrong

- Saving a malformed widget returns 400 naming the field
- Gate: go test ./widgets/... green
- Commits: abc1234
- Report: docs/reports/YYYY-MM-DD-W1-widget-refused.md
```

## Reports

All in `docs/reports/`, gitignored, read by every role before it works.

| Kind | File | Written by | Template |
|---|---|---|---|
| Step | `<date>-<step id>-<slug>.md` | FOREMAN, per step worked | `templates/REPORT.md` |
| Finding | `<date>-finding-<slug>.md` | any role | `templates/FINDING.md` |
| XO | `<date>-xo-<slug>.md` | XO | `templates/XO-REPORT.md` |
