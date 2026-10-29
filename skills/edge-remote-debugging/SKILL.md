---
name: edge-browser
description: Guide for browser automation using Edge with chrome-devtools MCP
tags: [browser, edge, automation, mcp]
---

# Edge Browser Automation via chrome-devtools MCP

Use chrome-devtools MCP to control Edge. Config in `~/.claude.json`:

```json
"mcpServers": {
  "chrome-devtools": {
    "command": "npx",
    "args": ["-y", "chrome-devtools-mcp@latest", "--wsEndpoint", "ws://127.0.0.1:9222/devtools/browser/{uuid}"]
  }
}
```

Replace `{uuid}` with actual browser UUID. See "Getting WebSocket UUID" section below.

## Getting WebSocket UUID

Edge assigns a UUID to the browser debugging session. Get it from the `DevToolsActivePort` file:

```powershell
Get-Content "$env:LOCALAPPDATA\Microsoft\Edge\User Data\DevToolsActivePort"
```

Output:
```
9222
/devtools/browser/cb28b167-b6c9-4723-a8c5-1d00c75a0e14
```

Line 1: debugging port. Line 2: browser path with UUID.

**WebSocket URL:** `ws://127.0.0.1:{port}{path}`

Example: `ws://127.0.0.1:9222/devtools/browser/cb28b167-b6c9-4723-a8c5-1d00c75a0e14`

### Auto-update script

Run `~\.claude\scripts\update-edge-mcp-uuid.ps1` to read UUID from `DevToolsActivePort` and update `~/.claude.json` automatically. Reconnect MCP after update.

### When to update UUID

- Edge fully closed (all processes exit) then restarted with debugging
- MCP `list_pages` fails with connection timeout/refused
- After changing Edge profile or debugging port

UUID persists across browser reconnects and window close/reopen - only changes when Edge debugging session fully restarts.

### Why not use `--browserUrl http://127.0.0.1:9222`

Standard CDP exposes HTTP discovery endpoints (`/json/version`, `/json/list`) that return `webSocketDebuggerUrl`. However, some Edge instances don't serve these HTTP endpoints (return 404) while WebSocket connections work. In this case, use `--wsEndpoint` with explicit UUID from `DevToolsActivePort`.

Test HTTP endpoint availability:
```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:9222/json/version"
```

If it returns browser metadata with `webSocketDebuggerUrl`, you can use `--browserUrl http://127.0.0.1:9222` and MCP will auto-discover the WebSocket URL. If it returns 404, use `--wsEndpoint` with explicit UUID.

## Connection setup and troubleshooting

Edge must expose a working Chrome DevTools Protocol (CDP) endpoint. A process listening on port `9222` does not by itself prove CDP is enabled.

### Verify connection

Run `mcp__chrome-devtools__list_pages` first. If it times out during initial browser connection, retry once. If retry succeeds and lists tabs, connection works; first timeout may have been startup timing.

If MCP still fails, check the configured endpoint directly:

```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:9222/json/version"
Invoke-RestMethod -Uri "http://127.0.0.1:9222/json/list"
```

Working CDP endpoints return browser metadata and a tab list. In this session, both URLs returned HTTP 404, while `list_pages` later succeeded and listed 18 tabs. That mismatch means those HTTP probes did not verify the transport used by MCP. Do not assume MCP is broken or change Edge configuration based only on a 404 when MCP calls succeed.

### Diagnose a failed endpoint

Identify the process listening on port 9222 and inspect its command line:

```powershell
$listener = Get-NetTCPConnection -State Listen -LocalPort 9222 | Select-Object -First 1
Get-CimInstance Win32_Process -Filter "ProcessId = $($listener.OwningProcess)" | Select-Object ProcessId, CommandLine
```

A background Edge process without `--remote-debugging-port=9222` may own the port without serving CDP. Confirm MCP's actual `--connect` address and port before treating this as root cause.

Do not run `Stop-Process -Name msedge -Force` as a first-line fix; it closes all Edge windows and user tabs. Do not point `--user-data-dir` at the active Edge profile. If a separate debug-enabled Edge instance is needed, use a dedicated profile:

```powershell
$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
$profile = Join-Path $env:TEMP "edge-cdp-profile"
Start-Process $edge -ArgumentList "--remote-debugging-port=9222", "--user-data-dir=$profile"
```

If port 9222 is already occupied by a non-CDP listener, choose a free port and update MCP's `--connect` URL to the same port. Restart/reconnect the MCP server after config changes. Ask before closing an existing Edge instance.

### Confirmation criteria

1. Run `list_pages`; retry once after an initial timeout.
2. If MCP still fails, probe `/json/version` and `/json/list` at the configured endpoint.
3. Check listener owner and command line; confirm MCP host/port matches intended endpoint.
4. Make only the change supported by evidence, preserving the user's active browser session.
5. Confirm success with `list_pages` returning tabs.

CDP grants full control of the browser session, including signed-in pages. Keep the debug port bound to loopback and prefer a dedicated profile for automation.

## Core Workflow

1. **Open page**: `mcp__chrome-devtools__new_page` with URL
2. **Inspect content**: `mcp__chrome-devtools__take_snapshot` - returns accessibility tree with UIDs
3. **Interact**: Use UIDs from snapshot with click/fill/drag tools
4. **Extract data**: `mcp__chrome-devtools__evaluate_script` for JS evaluation
5. **Debug network**: `mcp__chrome-devtools__get_network_request` for requests/responses

## Key Patterns

### Navigation
- `new_page`: Opens new tab, returns page ID
- `navigate_page`: Go to URL, back/forward/reload on existing page
- `close_page`: Close tab (can't close last tab)

### Content Inspection
- Always take snapshot before interacting - UIDs change after page updates
- Snapshot shows elements with `uid` attributes - reference these in click/fill/drag
- Use `verbose: true` for full a11y tree details
- Save large snapshots to file with `filePath`

### Interaction
- `click`: Needs `uid` from snapshot, supports `dblClick: true`
- `fill`: Type text or select options, use "true"/"false" for checkboxes
- `drag`: Drag one uid to another uid
- Set `includeSnapshot: true` to get updated snapshot after action

### Script Execution
- `evaluate_script`: Runs JS, returns JSON-serializable results only
- `format: "function"` (default): Function with optional args (element uids)
  - Example: `function: "(el) => el.innerText"` with `args: ["uid123"]`
- `format: "script"`: Classic JS, no args support
- `waitForStableDom: true` (default) waits for DOM to settle
- `dialogAction: "accept"/"dismiss"` handles alerts/confirms automatically

### Network Inspection
- `get_network_request`: Get request/response by reqid or currently selected in DevTools
- Returns headers (including Cookie/Set-Cookie), body, status
- Save bodies to files with `requestFilePath`/`responseFilePath`

### Emulation
- `emulate`: Set viewport, user agent, network throttling, geolocation, color scheme
- All settings in single call - each call replaces previous settings
- Common: `viewport: "1920x1080x1"`, `networkConditions: "Fast 3G"`

## Common Gotchas

1. **Separate Edge profile**: Never use `--user-data-dir` pointing to the running Edge profile
2. **UIDs are ephemeral**: Re-take snapshot after page changes - old UIDs invalid
3. **Page reuse**: MCP reuses existing Edge instance, opens new tabs - check page list
4. **JSON serialization**: `evaluate_script` returns only JSON-serializable values - no DOM nodes, functions
5. **Dialog handling**: Pass `dialogAction` to `evaluate_script`/`navigate_page` to auto-accept/dismiss alerts
6. **Timeout**: Default 120s for navigate, configurable with `timeout` param
7. **CDP verification**: A listening port alone does not confirm CDP; MCP `list_pages` is the end-to-end test

## Example: Scrape Page Content

```javascript
// 1. Open page
new_page({url: "https://example.com"})  // Returns pageId: 42

// 2. Take snapshot
take_snapshot({pageId: 42})  // Returns elements with uids

// 3. Click element
click({pageId: 42, uid: "heading-123", includeSnapshot: true})

// 4. Extract data
evaluate_script({
  pageId: 42,
  function: "() => document.body.innerText",
  waitForStableDom: false
})
```

## Example: Form Fill

```javascript
// 1. Take snapshot - find input uids
take_snapshot({pageId: 42})

// 2. Fill inputs
fill({pageId: 42, uid: "input-name", value: "John Doe"})
fill({pageId: 42, uid: "input-email", value: "john@example.com"})
fill({pageId: 42, uid: "checkbox-agree", value: "true"})

// 3. Submit
click({pageId: 42, uid: "button-submit"})
```

## When to Use

- Web scraping - extract structured data from pages
- Testing web apps - automated interaction flows
- Form automation - fill and submit forms
- Screenshot/visual inspection - capture page state
- Network debugging - inspect API calls and responses
- Browser state manipulation - cookies, localStorage via `evaluate_script`

## Terminal commands

Use PowerShell only. Do not use Bash commands.
