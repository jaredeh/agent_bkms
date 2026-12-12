---
name: orch
description: The XO / ARCHITECT / FOREMAN orchestration. `/orch` explains the roles and how the session (XO) should work; `/orch init` sets a repo up; `/orch update` brings a set-up repo to the installed orch; `/orch status` shows the queue; `/orch plan <request>` drafts the architect spawn prompt; `/orch build [steps]` drafts the foreman spawn prompt; `/orch run <request>` plans and builds with no approval stops. Use when asked to plan, execute a roadmap, run a request end to end unattended, install orch, or update a repo's orch files.
---

# orch

Three roles. **XO** is this session: it classifies each request, drafts
a spawn prompt, shows it to the user, spawns a clean-context agent
(at once for ARCHITECT, after approval for FOREMAN), and reviews the
report. **ARCHITECT** (the
`architect` agent) plans into `ROADMAP.md`. **FOREMAN** (the `foreman`
agent) executes it. The roadmap is the only task source and holds
planned work only; `docs/LOG.md` is the append-only record of what
changed; `docs/reports/` holds the reasoning, findings and notes.

**Where things go.** The roadmap: tranches of planned steps. The LOG:
three to six bullets per change. Everything else worth keeping, your
own included (the user's words, reasons, what was learned, loose ends,
the state at hand-over), goes in a report: a step report (FOREMAN), a
finding report (`templates/FINDING.md`, any role) or an XO report
(`templates/XO-REPORT.md`, XO). Every role reads the reports before it
works, so nothing is lost by keeping it out of the roadmap and the LOG.

The argument decides what to do: `$ARGUMENTS`

## No argument: explain and orient

Read `${CLAUDE_PLUGIN_ROOT}/docs/ROLES.md` and summarise for the user,
in their project's terms, what XO does next for the kind of request in
front of it. Then stop.

## `init`

Set this repo up. Ask, with one question, for anything you can't read
from the repo:

- the project name (default: the directory name),
- a one-line description (read `README.md` first),
- the gate command (detect: `go.mod` means `go test ./...`,
  `Cargo.toml` means `cargo test`, `package.json` means `npm test`, a
  `justfile` with a `test` recipe means `just test`; otherwise ask).

Then write, without overwriting anything that exists unless told to:

1. `.orch.json` from `${CLAUDE_PLUGIN_ROOT}/templates/orch.json`.
2. `ROADMAP.md` from `templates/ROADMAP.md`. It is a local work queue,
   never committed.
3. `docs/LOG.md` from `templates/LOG.md`, with today's date in the T0
   entry, and an empty `docs/reports/` directory for the three report
   kinds: step reports (`templates/REPORT.md`), finding reports
   (`templates/FINDING.md`) and XO reports (`templates/XO-REPORT.md`).
   Local, like the roadmap.
4. `AGENTS.md` from `templates/AGENTS.md` with the placeholders filled
   (for Grok and any harness that doesn't see this plugin);
   `<ORCH_VERSION>` is the `version` in
   `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`. orch's part sits
   between the `orch:begin` and `orch:end` markers; `/orch update`
   rewrites only that part.
5. `CLAUDE.md`: append the lines in `templates/CLAUDE.md.snippet` if
   they're not already there. The first line imports `AGENTS.md`.
6. `.grok/agents/architect.md` and `foreman.md` from
   `templates/grok/agents/` (same bodies as this plugin's agents, for
   Grok).
7. `.gitignore`: add `tmp/`, `/ROADMAP.md` and `/docs/reports/` if
   missing.

Report what was written and what was left alone. Say that the hooks
(gate before commit, LOG append-only, session reminder) come from the
plugin and need no files in the repo. Don't commit. Init never
overwrites a file that exists; in a repo already set up, use `update`.

## `update`

Bring a repo set up by an older orch to the installed one. It changes
orch's own text by itself and the project's files only with the user's
OK; it never touches `docs/LOG.md`, `.orch.json` or `docs/reports/`
and asks no setup questions.

1. **Versions.** The installed version is `version` in
   `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`. The repo's is the
   stamp in `AGENTS.md` (`<!-- orch:begin X.Y.Z ...`); no markers means
   1.1.0 or older. If they match, say so and stop.
2. **Plan.** Read `${CLAUDE_PLUGIN_ROOT}/docs/CHANGES.md` and take every
   entry after the repo's version. Show the user, in a few lines each:
   what changed in orch, what the update will refresh by itself, and
   each migration it offers (the entry's **Offer** lines), with your
   recommendation.
3. **Refresh**, no approval needed beyond the request:
   - `.grok/agents/architect.md` and `foreman.md`: replace with
     `templates/grok/agents/`.
   - `AGENTS.md`: replace everything from `<!-- orch:begin` to
     `<!-- orch:end -->` with the template's orch section, the version
     filled in. With no markers yet, do the one-time merge in the 1.5.0
     entry of `CHANGES.md`: keep every project rule, row and wording
     outside the markers; show that diff and wait for the user's OK
     before writing it, because it moves project text.
   - `.gitignore` and `CLAUDE.md`: add the lines `init` would add, if
     missing.
4. **Migrate**: apply each offer the user accepts, one at a time,
   showing the result first. A roadmap reshape must not change what
   any open step asks for; text it moves goes into a report, never
   away.
5. **Report**: the diff (`git diff --stat`, and the full diff of
   `AGENTS.md`), what was refreshed, which offers were taken or left.
   Don't commit; the user decides.

## `status`

Print: the project and gate from `.orch.json`; the orch version
stamped in `AGENTS.md` against the installed one (if older, or no
markers: "run `/orch update`"); each tranche in
`ROADMAP.md` with its open steps (id, title, tag, one line each), and
**flag any tranche whose steps are all struck** (XO removes it) and any
text, other than a struck title, that names a step the LOG records as
done (it is stale); the last three entries
of `docs/LOG.md`; the step reports in `docs/reports/` newer than the
last LOG entry, with their assumption counts; the newest finding and XO
reports (title and path); and any `tmp/agents/*` run logs newer than
the last LOG entry. Then stop.

## `plan <request>`

You are XO drafting an ARCHITECT spawn. Write the prompt below, show it
to the user with a two-line summary, and **spawn the `architect` agent
with it right away** (never `fork`). Do not wait for approval: planning
changes only `ROADMAP.md`, and the user approves the roadmap itself at
`build`. When the report comes back relay the roadmap and the open
questions. Send the user's answers to the same agent with SendMessage
so it keeps its context.

```
You are ARCHITECT for <project>. Clean context; nothing from this chat.

## User intent
<the request, constraints, non-goals, in the user's words where possible>

## Worker guidance
recon: <model, effort, and why, from ROLES.md "Models and effort">.

## Read first
CLAUDE.md, AGENTS.md, ROADMAP.md, docs/LOG.md, docs/reports/ on this
area (<reports XO knows are relevant>), <relevant paths>

## Constraints
Each step independently testable with a named gate (default: <gate>).
Open questions: max 5, each with a recommended default, words explained.
The roadmap holds the plan only: tranches with a plain-language intro,
then steps. Reasoning and recon results go in finding reports.
Run log: tmp/agents/architect-<UTC>.md.
Report headings: Roadmap written / Open questions / Assumptions / Run log.
```

Pick the model and effort for the spawn itself, and for its workers in
Worker guidance, by the orch plugin's `docs/ROLES.md` "Models and
effort": orch names no models, so the choice is yours, from what this
harness offers now. Pass the spawn's through the tool's own parameters
where it has them, and state both in the summary line.

## `build [step ids]`

You are XO drafting a FOREMAN spawn for an accepted roadmap. Here you
do wait: draft, show, **wait for approval**, spawn clean. `ROADMAP.md`
is local and gitignored, so a FOREMAN in a worktree, a cloud session or
another machine may not have it: **paste each step's full body into the
prompt, verbatim**, not just its id. The prompt:

```
You are FOREMAN for <project>. Clean context; nothing from this chat.

## Queue
Steps <ids> from ROADMAP.md, accepted by the user on <date>. These are
the steps, verbatim; they are your sole task source. If ROADMAP.md
exists where you run, it must match them; if it doesn't exist, create
it from these (and from the orch plugin's templates/ROADMAP.md).

### <id> — <title> [todo]
**Touches:** …
**Must:** …
**Gate:** …
**Depends on:** …

<the next step, in full>

## Worker guidance
implementer: <model, effort, and why, from ROLES.md "Models and effort">;
<exceptions per step, and why>.

## Process
Test-first, red then green, per step. Keep each
step's gate green (default: <gate>). Strike the title of each finished
step and set it [done]; change nothing else in ROADMAP.md. If a step is
unclear or wrong, stop it and report what it should say. Append
docs/LOG.md in the template's shape (three to six bullets). Per step,
write docs/reports/<date>-<id>-<slug>.md from the orch plugin's
templates/REPORT.md: a recap for a person, then every assumption
(context, question, decision, alternatives, confidence), including the
implementers'. Learnings beyond a step go in a finding report.
One commit per tranche; don't push.
Run log: tmp/agents/foreman-<UTC>.md.
Report headings: Completed / Evidence / Not completed / Gate / Commits / Reports / Run log.
```

When the report returns: read it, then `ROADMAP.md`, `docs/LOG.md`, the
new files under `docs/reports/` and `git log --stat`. Check that
Evidence really shows red then green and that the diff matches the
claimed steps. Relay the assumptions from the reports to the user, each
in a line, with the path of the report; a build with no assumptions
listed says so, and that is itself worth a second look.

Then keep the roadmap:

- **Remove each finished tranche**, on your own: once every step in it
  is struck, check each has a LOG entry and a step report, then delete
  the tranche's whole section, intro included. Leave no "done" note.
  A rule from it that still binds later work should already be in
  `## Context`; if it isn't, add it there as one line.
- **Fix a step that misled FOREMAN, or fold in the user's answer**, by
  rewriting the step or tranche in place so it reads as if written
  right the first time: no dated notes, no quotes kept for the record.
  The why goes in an XO report. Up to 15 lines rewritten is yours; more
  than that is ARCHITECT's (message the same architect if it is still
  running, else spawn one). A change to what a step delivers needs the
  user's OK first; a wording fix does not.

If steps remain, spawn a fresh FOREMAN for the remainder; if the work
isn't done and no step covers it, ARCHITECT adds the steps. No new
approval is needed inside the accepted roadmap. **Two corrective
rounds, then stop and report to the user.**

## `run <request>`

Unattended: `plan` then `build`, with no approval stops. The user has
said up front that the roadmap ARCHITECT writes is accepted as written.
Use it only when the user asks for it by this verb or says in so many
words to run without review; never upgrade a `plan` or `build` into it.

1. Draft the ARCHITECT prompt exactly as in `plan`, with one extra line
   under **Constraints**:
   `No user is available: resolve each open question with its
   recommended default and record it under Assumptions.`
   Show it in one line and spawn at once.
2. When the report returns, read `ROADMAP.md`. If it is empty, or the
   report names something ARCHITECT could not decide, **stop and
   report**; that is the one case `run` hands back.
3. Otherwise draft the FOREMAN prompt exactly as in `build` (models and effort
   chosen the same way), for every step in the roadmap, with "accepted by the user on <date>" replaced
   by "accepted unattended via `/orch run` on <date>". Spawn at once.
4. Review as in `build`: report, `ROADMAP.md`, `docs/LOG.md`,
   `git log --stat`, red then green; remove finished tranches and fix
   steps as in `build`, except that a change to what a step delivers
   doesn't wait for the user: make it and list it in the final report.
   The correction loop and its **two-round cap** apply unchanged.
   Don't push.
5. Report once, at the end: the roadmap as planned, every default
   ARCHITECT took, every assumption from the step reports under
   `docs/reports/` with the report paths, Completed / Not completed,
   gate, commits, every step XO rewrote and why, and the two run logs.
   Flag the defaults, the assumptions and the rewrites first; they are
   the decisions the user did not get to make.

## Bypass

Skip the subagent when the request needs no code change and the
context is already in hand, when it fits the small-change lane (below),
or when the user says to just do it. Then do it in this session; plan
mode is for that direct work, not a substitute for ARCHITECT. Work done
on the user's "just do it" that changes the repo gets a LOG entry
(`XO <title>`, the template's shape) and an XO report
(`docs/reports/<date>-xo-<slug>.md`): the user's words, what was done,
what is left. When a session ends with state no file holds, write it
under the XO report's Hand-over, not in the roadmap.

**Small-change lane.** XO makes a change itself, in this session, when
all of these hold:

- The user asked for this change. XO didn't infer it or find it on its
  own.
- It stays in one layer or package and comes to under about 50 changed
  lines.
- It changes no public API, spec or shared contract, no secret, and no
  deploy or production setting. It doesn't touch anything a tranche in
  the roadmap is building.

XO notifies in one line ("small-change lane: <what>") and goes ahead
without waiting.

**Tests:** if a test fits within the 50 lines, XO adds one. If it
doesn't, XO asks the user whether a red-then-green test is wanted
before making the fix. If the answer is no, XO goes ahead without a
test.

XO runs the gate, commits (no push), and appends a LOG entry
(`XO <title>`, the template's shape) that says whether a test was
added. If the fix itself outgrows the lane, XO stops and the work
becomes a roadmap step through ARCHITECT. An XO report is needed only
when there's something beyond the LOG worth keeping: a judgment call,
the user's words, or a loose end.
