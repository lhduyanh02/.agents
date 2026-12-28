---
name: figma-workflow
description: Router for Figma work. Use when the user shares a figma.com URL or asks to turn a Figma design into code, push UI from code into Figma, or build a design system in Figma, to pick the right Figma MCP skill and tool order.
---

# Figma workflow

The Figma MCP server ships and updates its own skills. Load those instead of copying them here.
In Claude Code they are listed as `claude_ai_Figma:<name>`; elsewhere read `skill://figma/<name>/SKILL.md` from the server.

| Task | Load first | Then |
|---|---|---|
| Figma → code | `figma-design-to-code` | `get_design_context`, `get_screenshot` |
| Animation → code | `figma-implement-motion` | `get_motion_context` |
| Code or idea → Figma screen | `figma-use` + `figma-generate-design` | `use_figma` |
| Tokens / component library | `figma-use` + `figma-generate-library` | `use_figma` |
| Map components to code | `figma-code-connect` | Code Connect tools |
| Diagram in FigJam | `figma-generate-diagram` | `generate_diagram` |

1. Parse `fileKey` and `node-id` from the URL (`1-2` → `1:2`). No file yet: load `figma-create-new-file`, then `create_new_file`.
2. Call `create_session` with the file key before other file tools; reuse its session id.
3. Treat generated code as a reference: adapt it to the project's stack, tokens and existing components.
4. Compare the rendered result with the Figma screenshot before calling it done.

If the Figma MCP tools are unavailable, say so and ask the user to connect the server; do not guess the design from its URL.
