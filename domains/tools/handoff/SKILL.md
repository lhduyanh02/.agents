---
name: handoff
description: Compact the current conversation into a handoff document for another agent to pick up.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Produce a handoff document that enables a fresh agent session to continue this work with zero re-exploration of already-known context.

## Storage

Save the handoff document to the first directory that exists from this order:

1. `<workspace-root>/handoffs/` — workspace-local handoff (preferred when working in a project)
2. `~/.agents/handoffs/` — user-global fallback
   - On Windows: `%USERPROFILE%\.agents\handoffs\`
   - On macOS/Linux: `$HOME/.agents/handoffs/`

Create the directory if it does not exist.

Filename format: `YYYY-MM-DD_HHmmss_<slug>.md` where `<slug>` is a 2-4 word kebab-case summary of the goal (e.g. `2026-07-30_143022_auth-refactor.md`).

## Rules

- If the user supplied arguments, treat them as the expected focus of the next session and tailor the handoff accordingly.
- Do not duplicate information already captured in project artifacts (specs, design docs, ADRs, issues, PRs, commits, plans). Reference by path or URL instead.
- Redact sensitive information: API keys, passwords, tokens, secrets, PII.
- Use absolute paths for files. Use workspace-relative paths only when the workspace root is stated in the metadata.
- Every section is required. If a section has no content, write `None.` — do not omit the heading.

## Document Structure

Use the following structure exactly. Each heading is a required section.

```markdown
# Handoff: <one-line goal>

## Metadata

| Field | Value |
|---|---|
| Created | YYYY-MM-DDTHH:MM:SS |
| Workspace | absolute path to workspace root |
| OS | operating system and version |
| Project Type | language, framework, build system |
| Source Model | model name that produced this handoff |
| Focus | next-session focus if user supplied arguments, else `general` |

## Status

One of: `blocked`, `in-progress`, `paused`, `completed-with-remaining-work`.
One sentence explaining why.

## Completed

Numbered list of completed tasks. Each entry: what was done, outcome, and file(s) changed.

1. [task] — [outcome] — [files]

## Remaining Work

Numbered list in recommended execution order. Each entry: task, why it matters, estimated complexity (trivial/small/medium/large).

1. [task] — [reason] — [complexity]

## Active Errors or Blockers

List any errors, failing tests, or blockers present when session ended. Include exact error messages. If none, write `None.`

## Decisions

Numbered list. Each entry: what was decided, why, and what alternatives were rejected.

1. [decision] — [rationale] — [rejected alternatives]

## Constraints

Bullet list of constraints the next agent must respect:
- Coding conventions
- Compatibility requirements
- User preferences
- Architectural boundaries
- Performance or security requirements

## Key Files

Table of files the next agent will likely need. Use absolute paths.

| File | Role | Last Action |
|---|---|---|
| path/to/file | what it does | what was done to it |

## External References

Bullet list of artifacts that contain relevant context. Do not duplicate their content.

- [label](path-or-url) — one-line description

## Context Gaps

Bullet list of unanswered questions, unverified assumptions, or missing information that could affect remaining work.

## Suggested Skills

Bullet list of skills the next agent should invoke before continuing, with one-line reason for each.

- `skill-name` — reason

## First Action

One specific, actionable instruction for the next agent's first step. Not vague ("continue working") — concrete ("run `npm test` to verify test suite still passes, then open `src/auth.ts` and implement the token refresh logic described in Remaining Work #1").

## Resume Prompt

A ready-to-paste prompt for a new chat session. Must include:

1. Invoke the `resume` skill with the full path to this handoff file.
2. If the `resume` skill is unavailable, fall back to these manual instructions:
   a. Read this handoff file first (include full path).
   b. Treat this document as authoritative context.
   c. Do not repeat completed work.
   d. Begin from the First Action section.
   e. The intended focus if one was supplied.

Format the prompt as a fenced code block so it can be copied verbatim.

Example:
~~~
```
/resume <full-path-to-this-handoff-file>
```
If `/resume` is not available:
```
Read the handoff file at <full-path>. Treat it as authoritative context. Do not repeat completed work. Start from the First Action section. Focus: <focus>.
```
~~~
```