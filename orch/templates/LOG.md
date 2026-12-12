# Work log

Append-only history of what changed: an entry per landed roadmap step
(FOREMAN) and per change XO made outside the roadmap. Newest at the
bottom. Corrections are appended, never edited in; a hook refuses
rewrites.

An entry is three to six bullets: what changed, as behaviour; the gate;
the commits; the report. No quotes, no story of the debugging, no
timings beyond the gate line, no plans. Those go in the report the
entry points to.

```
## YYYY-MM-DD — <step id> <step title>   (XO work: "XO <title>")

- What changed, as behaviour a user or caller would notice
- Gate: <command> green (or: red, and why it landed anyway)
- Commits: <shas>
- Report: docs/reports/<file>
```

A correction is its own entry: `## YYYY-MM-DD — Correction to <date> <id>`,
one or two bullets.

---

## <YYYY-MM-DD> — T0 orch set up

- `/orch init`: `.orch.json`, `docs/LOG.md`, `AGENTS.md`, the
  `CLAUDE.md` lines, `.grok/agents/`; `ROADMAP.md`, `docs/reports/`
  and `tmp/` ignored.
