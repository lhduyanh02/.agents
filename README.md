# Agent skills

- `domains/<domain>/<skill>/`: the real files. Edit here.
- `skills/<skill>`: flat symlinks into `domains/`, because agents only discover skills one level deep.
- `~/.claude/skills` → `~/.agents/skills`. Gemini CLI reads `~/.agents/skills` directly.

After adding, moving or removing a skill, run `./link.sh`.
On Windows, clone with `git clone -c core.symlinks=true` and Developer Mode on; otherwise the links become text files.

## Domains

| Domain | Contents |
|---|---|
| `ui-ux` | Visual direction, design data, design critique, UI rule audit |
| `frontend` | UI implementation, accessibility, React, browser testing |
| `figma` | Router to the skills served by the Figma MCP server |
| `backend` | Java refactoring |
| `code-quality` | Review, refactoring, bug diagnosis |
| `workflow` | Superpowers: plan, TDD, debug, review, finish. Keep these together; they link to each other |
| `tools` | Caveman, Context7, Edge, handoff/resume |

## Which UI skill to use

| Need | Skill |
|---|---|
| Aesthetic direction for a new page | `frontend-design` |
| Look up palettes, fonts, styles, UX rules | `ui-ux-pro-max` |
| Critique, polish, animate, typeset an existing UI | `impeccable` |
| Audit code against a UI checklist | `web-design-guidelines` |
| Build components and pages | `frontend-ui-engineering` |
| WCAG audit | `accessibility-engineering` |
| React / Next.js | `react-best-practices`, `composition-patterns` |

## Third-party sources (copied 2026-12-28)

| Skill | Source | Commit |
|---|---|---|
| `frontend-design` | anthropics/skills | 719bc4d |
| `ui-ux-pro-max` | nextlevelbuilder/ui-ux-pro-max-skill (MIT) | 336a501 |
| `impeccable` | pbakaus/impeccable (Apache-2.0) | 4216d6b |
| `web-design-guidelines`, `react-best-practices`, `composition-patterns` | vercel-labs/agent-skills (MIT) | 18e8440 |
| `frontend-ui-engineering`, `accessibility-engineering`, `browser-testing-with-devtools` | addyosmani/agent-skills (MIT) | 702dac3 |

Local changes: fixed links in `react-best-practices/REFERENCE.md`; removed a link to a file not included here from `accessibility-engineering/SKILL.md`.
`impeccable` downloads a checksum-verified engine binary the first time its launcher runs.
