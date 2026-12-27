---
name: research-before-code
description: Research-before-code protocol — search documentation, source code, issue trackers, and how other projects solved the problem before writing non-trivial code. Load this the moment the intent to write non-trivial code is detected — stated or inferred, by the user or by you — before planning starts, not at the first edit. Skip mechanical edits (renames, typos, formatting) and questions already researched in this session.
whenToUse: Load the moment the intent to write non-trivial code is detected — stated or inferred, by the user or by you — before planning starts, not only when the first edit is imminent. Skip mechanical edits (renames, typo fixes, formatting) and questions already researched in the session.
---

# Research before code

Before writing non-trivial code, look at how the problem has already
been solved. Writing from memory reproduces stale or wrong
assumptions — the docs usually know the thing memory got wrong.

Load on intent, not on edit: the trigger is any detected intent to
code — an explicit ask, a task that implies coding, or your own
realization that code is coming — so findings shape the plan, not
just the diff.

## When to research

Research first when the task involves:
- An unfamiliar library, API, protocol, or framework feature.
- A design decision with likely prior art (parsers, bars, services).
- An error or behavior you cannot explain.
- Integration with an external system (IPC, daemons, services).

Skip research when:
- The edit is mechanical: renames, typo fixes, formatting, moving code.
- The codebase itself is the authority (house patterns, existing
  components to extend).
- The question was already researched in this session.

Keep research proportional to the task: minutes, not hours.

## How to research

1. State the question the code must answer before searching.
2. Questions about the thing being used — local sources first, they
   match the installed version: man pages, --help, installed package
   docs, on-disk source, READMEs, and type definitions. If local
   sources cannot answer, use web documentation pinned to the
   installed version where possible (docs at its release tag, not
   main); binary strings as a last resort.
3. Prior-art, design, and error or unexplained-behavior questions —
   web sources in this order: official documentation > issue
   trackers and merge requests > blog posts and Q&A sites. Error
   questions walk both ladders: expected behavior from the thing's
   own docs and source, known occurrences from issue trackers.
4. Find 2-3 real projects solving the same problem; prefer how
   mainstream projects do it over exotic ones.
5. Where sources disagree, the source matching the installed
   version is ground truth.
6. Cite the sources that shaped a decision in the final response.

## Applying findings

- Treat findings as reference, not law — adapt them to the repo's
  conventions and constraints.
- If research contradicts the intended plan, surface the conflict
  before writing code, not after.
- Research is an input, not a gate: proceed when it fails or comes
  up empty, and say so if the answer rests on memory alone.