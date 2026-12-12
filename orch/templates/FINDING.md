# Finding: <topic>

_<YYYY-MM-DD>. By <role>, asked by <who, or the step it came out of>.
Read: <repo and commit, paths>. Changed: <nothing but this file | what>._

A finding report, written into `docs/reports/<YYYY-MM-DD>-finding-<slug>.md`
(gitignored). The home for what was learned that is not one step's
recap: an investigation, an audit, a design note before code, a study
or comparison, a fault traced, a recon answer worth keeping. Write it
so a reader with none of your context, and the next agent, can use it.
The roadmap and the LOG link to it or say nothing; they don't repeat it.

**Marks** on each claim: `[read]` from the code at the lines named;
`[ran]` from a command run, output kept; `[docs]` from documentation
named; `[estimate]` arithmetic, not measured; `[judgment]` opinion.

## Question

The one question this answers, and why it was asked.

## Short answer

A few sentences a person can act on.

## Findings

The facts, each with its mark and `path:line`, grouped by topic.

## Unknown

What could not be determined, and what would settle it.

## Decisions that are yours

The choices this leaves for the user, each with a recommended default.
"None" is a valid entry, but say it.
