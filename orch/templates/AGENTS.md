# <PROJECT>

**<PROJECT>**: <ONE_LINE>.

- Describe the major directories briefly.
- Name the everyday tooling entry points.

<!-- orch:begin <ORCH_VERSION>: written by /orch init and /orch update; edit outside these markers, not inside -->
## Roles (orch)

The default role of a session is **XO**: a request in chat becomes a
`ROADMAP.md` step, not an edit. XO drafts a spawn prompt, shows it, and
spawns **ARCHITECT** (plans into `ROADMAP.md`) at once, or waits for
approval and then spawns **FOREMAN** (builds from it); either runs with
a clean context, and XO reviews the report. When the user asks to run
a request unattended (`/orch run`), the roadmap is accepted in advance
and XO chains the two without stopping. Answer directly only when no
code change is needed and the context is in hand, or when the user
says to just do it. A small change the user asked for (one layer,
under about 50 lines, no contract, secret, deploy setting or roadmap
work touched) XO makes itself, in the session, after a one-line notice:
the small-change lane in the orch plugin's `docs/ROLES.md`.

## Orch rules

These hold alongside the project's rules below.

1. **FOREMAN builds only from `ROADMAP.md`.** No scope from chat.
   The roadmap holds planned work only: ARCHITECT writes it, FOREMAN
   strikes finished steps, XO removes finished tranches.
2. **`docs/LOG.md` is append-only.**
3. **The gate stays green** for packages you touch before a commit.
   The default gate is in `.orch.json`.
4. **Every built step leaves a report** in `docs/reports/`, with its
   assumptions: context, question, decision, alternatives, confidence.
5. **Notes go in reports.** Reasons, findings, the user's words and
   loose ends go in `docs/reports/` (step, finding or XO report), not
   the roadmap or the LOG. Every role reads the reports before it
   works.
6. **Secrets** never go in the repo, the roadmap, the reports or the
   log.

## Where to look (orch)

| Need | Where |
|---|---|
| The queue | `ROADMAP.md` (local, gitignored; `/orch init` makes one) |
| What shipped | `docs/LOG.md` |
| What was done, learned and decided | `docs/reports/` (local, gitignored): step reports (recap plus assumptions), finding reports, XO reports |
| Roles and process | the orch plugin (`/orch`), or `.grok/agents/` for Grok |
| Agent definitions | `architect`, `foreman`, `implementer`, `recon` (plugin); `.grok/agents/` (Grok) |
<!-- orch:end -->

## Project rules

1. Add this project's own here (contracts, style, deploy). The gate
   for this project: `<GATE_CMD>`.

## Where to look

| Need | Where |
|---|---|
| <this project's docs> | <path> |
