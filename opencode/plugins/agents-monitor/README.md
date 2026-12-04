# agents-monitor

Vendored copy of [opencode-agents-monitor](https://github.com/Dqz00116/opencode-agents-monitor)
(`feat/v2` line, npm `opencode-agents-monitor@0.2.0-beta.0`). It adds an `Agents`
widget to the session sidebar listing child sessions: state, current tool,
context, elapsed time, model, cost, and a `[view]` link to the child session.

- Plugin id: `agents-sidebar`
- Slot: `sidebar.content` (same slot as the built-in Todo widget)
- License: MIT (see `LICENSE`)
- Upstream entry: `dist/index.js`, copied verbatim to `tui.js`

To update, replace `tui.js` with the new `dist/index.js` from the upstream
`feat/v2` branch (or the `beta` npm tarball) and bump the version in
`package.json`.
