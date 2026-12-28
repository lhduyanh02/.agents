---
name: resume
description: Load context from a saved handoff file and present status. Does not act until user gives a command.
argument-hint: "Path to handoff file (optional — uses latest if omitted)"
---

Resume a previous session from a handoff document. Load all context and present a summary. Do NOT execute any work — wait for user commands.

## Locate the Handoff File

If the user supplied a file path as argument, use that file.

Otherwise, find the latest handoff file, checking directories in this order:

1. `<workspace-root>/handoffs/` — workspace-local handoff
2. `~/.agents/handoffs/` — user-global fallback (Windows: `%USERPROFILE%\.agents\handoffs\`, macOS/Linux: `$HOME/.agents/handoffs/`)

For the first directory that exists:
   a. List files matching `YYYY-MM-DD_HHmmss_*.md`.
   b. Sort by filename descending (filenames are timestamped).
   c. Use the first result (most recent).

If none of the directories exist or all are empty, tell the user no handoff files were found and stop.

If checking only the workspace directory yielded no results, fall through to the user-global directory before giving up.

If multiple handoff files exist, show the 5 most recent with their dates and goal slugs. Ask the user to confirm which one to resume, defaulting to the latest.

## Load and Parse

Read the entire handoff file. Extract every section:

- **Metadata** — workspace path, OS, project type, source model, focus
- **Status** — current state and reason
- **Completed** — tasks already done (do not repeat these)
- **Remaining Work** — ordered task list to execute
- **Active Errors or Blockers** — problems to address first
- **Decisions** — respect these; do not revisit unless user asks
- **Constraints** — hard rules for this session
- **Key Files** — files to read for context
- **External References** — artifacts to consult, not duplicate
- **Context Gaps** — unknowns to flag or resolve
- **Suggested Skills** — skills to invoke
- **First Action** — starting point

## Validate Workspace

1. Check if the current workspace matches the `Workspace` field in Metadata.
   - If different, warn the user: "Handoff was created for `<path>`. Current workspace is `<path>`. Proceed anyway?"
2. Verify key files still exist. Report any missing files.
3. If Active Errors or Blockers section is not `None.`, surface them prominently.

## Bootstrap Context

Read the Key Files listed in the handoff. Do not read all of them sequentially — read in parallel where possible. Focus on files marked with recent actions (created, modified, has errors).

## Report to User

Present a summary and wait for user instructions. Do NOT start any work automatically.

```
## Resuming: <goal from handoff title>

**Status**: <status>
**Workspace**: <path> [✓ match | ⚠ mismatch]
**Focus**: <focus>

### Completed (will not repeat)
<numbered list>

### Remaining Work
<numbered list with complexity>

### Blockers
<any active errors, or "None">

### Context Gaps
<list, or "None">

### Suggested First Action
<First Action from handoff>
```

After presenting the summary, ask: **"What would you like to do?"**

Do NOT execute any task, invoke any skill, or modify any file until the user gives an explicit command.

## Rules

- This skill only loads context and reports status. It does not act.
- Never repeat completed tasks unless the user explicitly asks to redo them.
- If a Context Gap blocks progress, ask the user before assuming.
- If the handoff references External References, consult them when relevant but do not duplicate their content into the conversation.
- Treat the handoff document as authoritative. If current file state contradicts the handoff, trust the files (they are newer) but flag the discrepancy.
