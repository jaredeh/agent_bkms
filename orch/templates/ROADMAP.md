# ROADMAP

The local work queue for this project: gitignored, never committed.
**Planned work only.** No status, journal, hand-over, session notes or
list of finished work: what shipped is in `docs/LOG.md`, and the
reasoning, findings and notes are in `docs/reports/`. Text here about
finished work is stale: delete it, don't build on it.

**ARCHITECT** writes it. **FOREMAN** builds from it and only strikes the
title of a step it finished. **XO** removes a tranche once all its steps
are struck, and may rewrite up to 15 lines of a step or tranche to fold
in the user's answers or fix what misled FOREMAN; more than that is
ARCHITECT's. How we work (test-first, gates, tags) is the orch plugin's
`docs/DEVELOPMENT.md`; `/orch` explains the roles.

## Context

_(Standing rules that outlast any one tranche, one line each, and links.
Nothing else.)_

## Tranche A — <what this tranche delivers>

_(A short plain-language intro for a person: what is being built and
why. Written once, at planning; not a status line.)_

### A1 — <what is true once this step is done> [todo]

**Touches:** `path/to/package/…`, tests under …
**Must:** what done looks like, as checks
**Gate:** `go test ./path/...`
**Depends on:** none

## Out of scope

## Deferred
