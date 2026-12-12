# Roles: XO, ARCHITECT, FOREMAN

Three roles. XO is the top-level session. ARCHITECT and FOREMAN are the
`architect` and `foreman` agents this plugin defines, spawned with a
clean context: a fresh agent *is* the reset between planning and
building. Only its report comes back.

| Concern | Mechanism |
|---|---|
| Context bloat | Clean-context agents; only the report returns to XO |
| Scope creep | FOREMAN builds only what `ROADMAP.md` says |
| User control | XO shows every spawn prompt; the user approves the roadmap before FOREMAN runs |
| The plan | `ROADMAP.md`: planned work only, in tranches; ARCHITECT writes, FOREMAN strikes finished steps, XO removes finished tranches |
| Durable history | `docs/LOG.md`, append-only, enforced by a hook; three to six bullets an entry |
| Judgment calls | `docs/reports/<date>-<id>-<slug>.md` per built step: a recap for a person and the assumptions (context, question, decision, alternatives, confidence); gitignored |
| What was learned | `docs/reports/<date>-finding-<slug>.md` (any role) and `<date>-xo-<slug>.md` (XO's own work, hand-over); gitignored |
| Forensic debug | `tmp/agents/<role>-<stamp>.md`, read only on a mismatch |
| Planning continuity | XO messages the same ARCHITECT with answers; its context is kept |
| Mechanical rules | Hooks: gate before commit, LOG append-only, roadmap and reports never staged, session reminder |

## XO

The executive officer. Stays thin, delegates, reviews. Never absorbs a
subagent's working context.

1. Classify the request: plan it (ARCHITECT), build it (FOREMAN), make
   it in the small-change lane, or handle it directly (bypass, below).
2. Pick the model and effort for the spawn and its workers ("Models
   and effort", below), and say which and why.
3. Draft the spawn prompt (`/orch plan`, `/orch build` give the shape).
4. Show it with a short summary. For ARCHITECT, spawn at once: planning
   only writes `ROADMAP.md`, and the roadmap is what the user approves.
   For FOREMAN, **wait for approval** before spawning. `/orch run` is
   the one exception: the user accepts the roadmap in advance, so XO
   chains ARCHITECT then FOREMAN with no stop, and ARCHITECT takes its
   own recommended defaults. XO still reviews, and reports the defaults
   taken.
5. Spawn clean: the Agent tool with the agent's name, never `fork`.
6. Review: the report, `ROADMAP.md`, `docs/LOG.md`, the new files in
   `docs/reports/`, `git log --stat`. Check Evidence shows red then
   green and the diff matches the claims.
7. Keep the roadmap: remove each tranche whose steps are all struck
   (on your own, once each step has its LOG entry and report), and
   rewrite in place a step that misled FOREMAN or that the user's
   answer changes. Up to 15 lines is XO's; more is ARCHITECT's. No
   dated notes or quotes in the step; the why goes in an XO report.
8. Relay what matters, and always the assumptions from the step
   reports: those are the calls the user would otherwise have to ask
   about. Open the run log only when the report and the repo disagree,
   a gate failed, or a corrective round is running.

**Bypass**: no code change needed and the context is in hand, or the
user says to just do it. Plan mode is for XO's own direct work, not a
substitute for ARCHITECT. Changes made on "just do it" get a LOG entry
and an XO report; so does the state of a session XO hands over.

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

**Correction loop**: steps left in the roadmap, a fresh FOREMAN for the
remainder; roadmap empty but work not done, a fresh ARCHITECT re-adds
steps, then a fresh FOREMAN. No new approval inside the accepted
roadmap; one line of notice per round. **Two rounds, then a human.**

**Continuity**: to continue a spawned agent (answers to its questions, a
follow-up), message it with SendMessage rather than spawning again.

## ARCHITECT

Plans with the user until the plan is accepted. Writes only
`ROADMAP.md`, finding reports and its run log. The roadmap gets the plan
(tranches: a plain-language intro, then terse steps); the reasoning and
recon results go in finding reports. Spawns `recon` for deep dives, never to
implement. Has no channel to the user: open questions, at most five,
each with a recommended default and the words explained, go through XO.
Smaller calls under Assumptions. Full contract: `agents/architect.md`.

## FOREMAN

Builds an accepted roadmap. Sole task source: `ROADMAP.md`. Spawns
`implementer` per step and reviews the result. Test-first, red then
green, gate green. Strikes the title of each finished step and edits
nothing else in the roadmap; a step that is unclear or wrong is stopped
and reported, not reinterpreted. Appends `docs/LOG.md`; writes
a report per step to `docs/reports/` with the recap and the assumptions,
its implementers' included. Reports with Evidence. Full contract:
`agents/foreman.md`.

## Assumptions

The thing a user most often has to ask for after a build is the list of
judgment calls: where the agent chose, was only reasonably sure, and
moved on. So FOREMAN and its implementers record them as they go, in
the step report, each as **Context** (why it came up), **Question**
(the one thing to decide), **Decision**, **Alternatives** (and why each
was rejected) and **Confidence** (and what would change it). What the
step, the roadmap, the user or the code dictated is not an assumption.
The shape is `templates/REPORT.md`.

## Models and effort

orch names no models; they change faster than orch does. For every
spawn, XO picks the model and the effort from what its own harness
offers right now. It passes them through the spawn tool's own
parameters where the harness has them, and names them for the agent's
workers in the prompt's **Worker guidance**. It says which it picked,
and why, in the one-line summary it shows the user. If you're unsure
what the harness offers, leave the model unset (the agent inherits
yours) and say so. Never name a model the harness doesn't have.

How to choose:

- **Strongest you may use** when the work is judgment: ARCHITECT;
  FOREMAN on a tranche that is design-heavy, cross-cutting, or touches
  security, concurrency, data migration or anything hard to undo; a
  recon comparing approaches.
- **Middle** when the work is specified and bounded: an implementer on
  a step with a clear Must and Gate; FOREMAN on a mechanical tranche; a
  recon doing an inventory or a call graph.
- **Fastest** for lookups: finding files, grep-level questions,
  re-running a gate.
- **Move up a tier** for a corrective round, or for a step a worker
  already got wrong. **Move down** when the task is mechanical and
  speed or cost matters.
- **Effort:** high for planning and for steps where correctness is
  subtle; the default otherwise; the maximum only when the user asks.
- The user's stated preferences override all of this. Your harness's
  rules on choosing models override it too. In Claude Code, for
  example, don't pick a model costlier than your own unless the user
  asked for it.

## Where things go

Agents keep context where they know the next agent will read it. So
every role reads `docs/reports/` before it works, and every note has a
home there:

| What | Where |
|---|---|
| Work still to do | `ROADMAP.md` |
| What changed, in a few bullets | `docs/LOG.md` |
| A step's recap and judgment calls | step report |
| An investigation, audit, design note, study, fault traced | finding report |
| XO's own work, the user's words, the state at hand-over | XO report |
| Raw output, dead ends | `tmp/agents/` run log |

Nothing is lost by keeping notes out of the roadmap and the LOG.

## Memory and the log

The harness keeps a memory directory for the agent's own notes about
the person and the project. That is not the project record.
`docs/LOG.md` is: what shipped, when, in which commits, readable by
anyone who clones the repo.

## Updating a repo

`/orch init` sets a repo up once and never overwrites. `/orch update`
brings a set-up repo to the installed orch: it refreshes orch's own
text (`.grok/agents/`, the part of `AGENTS.md` between the
`orch:begin` and `orch:end` markers) and offers, for the user's OK, the
migrations of project files that each version since the repo's needs
(`docs/CHANGES.md`). It never touches the LOG, `.orch.json` or the
reports, and doesn't commit.

## The queue and the reports are local

`ROADMAP.md` and `docs/reports/` are gitignored: a live work queue and
its review material, not part of the project's history. `/orch init`
writes them in a fresh clone; the durable record is `docs/LOG.md` and
git. Because the roadmap doesn't travel, a FOREMAN spawn carries the
accepted steps' full bodies in its prompt, so it can run in a worktree
or a cloud session that has no roadmap.
