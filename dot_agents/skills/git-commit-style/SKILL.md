---
name: git-commit-style
description: Git commit message conventions — Conventional Commits format with type and optional scope, subject and body rules, and examples quoted from the specification. Load this before writing, amending, or reviewing any git commit message.
whenToUse: Use whenever composing or amending a git commit message, writing repo commit guidelines, or generating changelogs from commit history.
---

# Git commit message style

Two layered conventions: the classic subject/body rules (Chris Beams) for
*how* a message reads, and Conventional Commits for *how it is structured*.

## Format

```
<type>[optional scope]: <short imperative summary>

[optional body: motivation and what changed, wrapped at 72 chars]

[optional footer: BREAKING CHANGE: <description>, Fixes #<issue>]
```

The whole first line is the "subject": keep it under ~50 chars if possible
(72 is the hard cap), lowercase the summary, no trailing period. Separate
subject and body with one blank line.

## Types

| Type | Use for |
|---|---|
| `feat` | New feature or capability |
| `fix` | Bug fix |
| `docs` | Documentation only |
| `style` | Formatting, whitespace, naming — no logic change |
| `refactor` | Restructure without behavior change |
| `perf` | Performance improvement |
| `test` | Adding or fixing tests |
| `build` | Build system or dependencies |
| `ci` | CI/CD configuration |
| `chore` | Maintenance that touches no src, docs, or tests |
| `revert` | Reverting a previous commit |

`BREAKING CHANGE:` in the footer (or `!` after the type, e.g. `feat!:`)
marks backwards-incompatible changes.

## Rules

1. **Imperative mood** — the subject completes "This commit will ___":
   `add`, not `added` or `adds`.
2. **Subject under ~50 chars** — capitalized type prefix, lowercase
   summary, no trailing period.
3. **Body explains what and why, not how** — the diff already shows how.
4. **Body wrapped at 72 chars** — plain text, no Markdown decorations.
5. **One logical change per commit** — if the subject needs "and", split it.
6. **Scope is optional** — when present it names the area touched; use
   the repo's history as the vocabulary: `fix(quickshell): ...`,
   `feat(niri): ...`, `docs(zsh): ...`.
7. **Consistency beats preference** — before committing in an unfamiliar
   repo, read `git log --oneline`. An established convention outranks this
   skill; use this style as the default when history is absent or mixed.

## Examples

All examples below are quoted verbatim from the Conventional Commits
specification (v1.0.0).

Description with a breaking change footer:

```
feat: allow provided config object to extend other configs

BREAKING CHANGE: `extends` key in config file is now used for extending other config files
```

`!` to draw attention to a breaking change:

```
feat!: send an email to the customer when a product is shipped
```

Scope and `!`:

```
feat(api)!: send an email to the customer when a product is shipped
```

Both `!` and a BREAKING CHANGE footer:

```
feat!: drop support for Node 6

BREAKING CHANGE: use JavaScript features not available in Node 6.
```

No body:

```
docs: correct spelling of CHANGELOG
```

Scope:

```
feat(lang): add Polish language
```

Multi-paragraph body and multiple footers:

```
fix: prevent racing of requests

Introduce a request id and a reference to latest request. Dismiss
incoming responses other than from latest request.

Remove timeouts which were used to mitigate the racing issue but are
obsolete now.

Reviewed-by: Z
Refs: #123
```

The recommended revert form — revert type plus a footer referencing the
reverted commit SHAs:

```
revert: let us never again speak of the noodle incident

Refs: 676104e, a215868
```