# orch changes, and what `/orch update` does for each

Newest at the bottom. `/orch update` reads the version stamped in a
repo's `AGENTS.md` (`<!-- orch:begin X.Y.Z ... -->`; no markers means
1.1.0 or older) and walks every entry after it. **Refresh** is what the
update does by itself (orch's own text). **Offer** is a migration of the
project's files it proposes and applies only on the user's OK.

## 1.1.0 — step reports, `/orch run`

- Refresh: `.grok/agents/`; the `AGENTS.md` rule that every built step
  leaves a report; `/docs/reports/` in `.gitignore`.

## 1.2.0 — the roadmap is planned work only; every note has a home

- Refresh: `.grok/agents/`; the `AGENTS.md` rules on who edits the
  roadmap and "notes go in reports".
- Offer, roadmap: reshape `ROADMAP.md` to the template, without
  changing what any open step asks for. Each tranche one
  `## Tranche <id> — <title>` section with its intro and steps;
  `[done]` steps that are still there struck (`### ~~…~~ [done]`);
  a tranche whose steps are all done removed, once each step has a LOG
  entry or a report; status lines, dated progress notes, hand-over
  state and lists of finished work moved out (a hand-over into an XO
  report, findings into a finding report, the rest deleted when the
  LOG or a report already holds it). Show the new roadmap and the
  files it moved text into before writing.

## 1.3.0 — no models pinned

- Refresh: `.grok/agents/` (no model names).
- Offer: a model name (Opus, Sonnet, …) in the project's own part of
  `AGENTS.md` or `CLAUDE.md` that tells agents which model to use:
  remove it, or keep it if the user means it.

## 1.4.0 — the small-change lane

- Refresh: the lane in the `AGENTS.md` roles section.
- Offer: if the project's own rules define a small-change lane of their
  own, point out where it differs from orch's; keep whichever the user
  picks.

## 1.5.0 — `/orch update`; orch's part of `AGENTS.md` between markers

- Refresh: write the markers. The first time, there are none: find
  orch's text in `AGENTS.md` (the roles paragraph, the orch rules, the
  orch rows of "Where to look"), put the current template's orch
  section between the markers in its place, and keep every project
  rule, project row and project wording outside them. Where the
  project rewrote an orch rule in its own words (a different role
  name, its own lane), keep the project's version outside the markers
  and say so.
