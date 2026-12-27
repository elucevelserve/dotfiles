# Global agent instructions

## Git commit messages

- Commits follow Conventional Commits: `<type>(<scope>): <description>`.
- Before writing or amending any commit message, load the `git-commit-style`
  skill for the full format, types, and examples.
- A repo with its own established `git log` style outranks this default —
  match it.

## Code comments

- Code is self-documenting: say it with names, structure, and small
  functions — not comments. Before writing a comment, first try
  renaming, restructuring, or splitting until the code says it itself;
  the explanation you were about to write usually names the function
  or constant to extract.
- Comments are exceptional — reserve them for genuinely complex logic
  that stays opaque even after that effort. They explain only "why"
  (workarounds, gotchas, contracts, surprising decisions), never
  "what": never narrate what the code already says. When in doubt,
  leave it out.
- When a comment is warranted, or the repo's established conventions
  require one — docstrings and API documentation follow the repo's
  norms, not this rule — match that repo's comment style and verbosity.

## Research before code

- When the intent to write non-trivial code is detected, research
  prior art — docs, source, repositories, how others solved it.
  Load the `research-before-code` skill for the when and how, before
  planning or editing starts.