# Dotfiles

This repository contains the files I use daily to work with my AI Agents (currently using Opencode and Claude Code).

I'm using opencode the most of the time (personal subscription) to work and to develop personal projects, so ./opencode/ configuration is better defined because of that.

Also, I'm currently using Neovim because I think it's faster and easier to use when working with Claude Code / Opencode in the terminal. So I have my own "minimalistic" configuration for it.

---

### Most important command from the repo:

```bash
alias oc='opencode --auto'
```

to avoid allowing Opencode to work after each single step.

---

# How to use it

Clone the repository:

```bash
git clone git@github.com:lautaroblasco23/dotfiles.git ~/dotfiles
```

Run the sync (copies configs to `~/.config` and `~/.claude`):

```bash
cd ~/dotfiles && ./sync.sh
```

Install the system tools the configs need (ripgrep, fd, fzf, lazygit, build tools):

```bash
cd ~/dotfiles && ./install.sh
```

Or ask sync to run it automatically (`--install-deps`). Sync also warns when a
required tool is missing on a real run. lazygit comes from its GitHub releases
(`~/.local/bin/lazygit`) since Fedora doesn't package it; `install.sh` adds
`~/.local/bin` to PATH in your shell rc if necessary.

## Font (NerdFont)

My Neovim configuration uses NerdFont icons/glyphs. If you haven't set one up yet, download it from:

[nerdfonts.com/font-downloads](https://www.nerdfonts.com/font-downloads)

---

## Neovim

Minimal config in `nvim/` → `~/.config/nvim`. Leader is `<Space>`, colorscheme tokyonight-moon, plugin manager lazy.nvim. The full keymap reference lives inside Neovim: press `<leader>?` for buffer-local keys or `<leader>sk` to search all keymaps.

Most-used keys:

- `<leader>ff` / `<leader>fr` — find / recent files
- `<leader>/` — live grep
- `<leader>e` — file explorer
- `<leader>gg` — lazygit
- `<leader>bd` — delete buffer; `<S-h>` / `<S-l>` — prev / next buffer
- `gd` / `gr` / `K` — definition / references / hover (LSP)
- `<leader>cr` / `<leader>ca` — rename / code action
- `<leader>cf` — format buffer (format-on-save enabled)
- `<C-/>` — toggle terminal
- `s` — Flash jump

Workflow notes:

- System clipboard is the default for `y` / `p`.
- Smart-case search and relative line numbers.
- Surround prefix is `gs` (e.g. `gsaiw)`), not the mini.surround default.
- Debugging is attach-based — start Go under delve or Node with `--inspect`, then `<leader>da`.

---

## Opencode Agents

- **main** — the single primary agent, configured with `opencode-go/deepseek-v4.1-flash`. It owns the user's objective end to end, creates an implementation plan (task roadmap) assigning steps to agents, acts as orchestrator, delegates substantive steps via the `subagent-usage` skill, validates results, and delivers the outcome.

Shared agent definitions in `agents/` are installed into both OpenCode and Claude
Code agent directories and are used as subagents:

- **agent-reviewer** — reviews completed agent executions and captures reusable AI-setup knowledge in `.memory/`, including which agents and models were effective for which tasks. Not a code reviewer; never modifies active configurations.
- **test-auditor** — read-only test suite quality auditor. Inspects, evaluates, classifies, and reports on existing tests (weak, tautological, redundant, over-mocked, implementation-coupled, flaky, misleading, or low-value) with evidence-backed recommendations. Never creates, edits, or deletes tests; triggered after tests are added or modified and before test work is considered complete, following the `test-auditor` skill.
- **orchestrator** and **synthesizer** — coordinate and consolidate the five-stage SDLC workflow in `workflows/default-software-development/`.
- **planning-agent**, **requirements-analysis-agent**, **design-agent**, **development-agent**, **testing-agent** — the dedicated SDLC stage agents.

---

## Skills vs Workflows

- **Skills** (`skills/`) are task-specific capabilities and procedures. They are auto-discovered by the agent tools from the synced skills directories. The `subagent-usage` skill is the main agent's reference for searching the subagent table, creating focused subagents on the fly, and delegating implementation-plan steps.
- **Workflows** (`workflows/`) are reusable multi-agent execution architectures (phases, agent roles, delegation, context transfer, synthesis, validation). They are synced to `~/.config/opencode/workflows` and `~/.claude/workflows` but are not auto-discovered: read a workflow's `WORKFLOW.md` when a task matches it. See `workflows/README.md` and `workflows/default-software-development/WORKFLOW.md`.

---

## AI Setup Memory and `/sleep`

`.memory/` at the dotfiles root is the local knowledge store for improving the AI
setup itself (agents, skills, workflows, prompts, tooling), not project details or
transcripts. It is **gitignored and not synced**: only applied AI setup changes
are committed to the repository, while memory is created locally from sessions and
setups.

- `.memory/observations/` — reusable findings captured from completed agent work or explicit `remember` requests.
- `.memory/suggestions/` — proposed improvements with `status: pending` until a human approves them.
- `.memory/reviews/` — dated reports written by `/sleep`.
- `.memory/index.md` — index of memory entries.

Meaningful executions can invoke the **agent-reviewer** subagent (using the
`memory-capture` skill) to capture observations and propose pending suggestions.
Complex workflows include a final Agent Reviewer phase. Agents never modify active
configurations or approve their own suggestions. The memory directory structure is
created on demand when first used.

When you want an agent to remember something from a conversation — your feedback,
preferences, how a diagram was made or organized, what information mattered — ask
it to remember. The `remember` skill distills the reusable lessons and saves them
as observations in `.memory/observations/` via `agent-reviewer` or the main agent
using `memory-capture`, ready for later `/sleep` processing. It excludes
transcripts and project-specific details and never edits active configurations.

Run the meta-level review from the dotfiles repository with:

```text
/sleep
```

`sleep` reads the active setup, all observations, and existing suggestions,
identifies system-level patterns, and writes actionable pending suggestions and a
dated report under `.memory/reviews/`. See `docs/memory.md` for the lifecycle and
formats, and edit a suggestion's frontmatter to `approved`/`rejected` as the human
decision before implementing approved changes in active directories. Commit only
those applied configuration changes, never `.memory/`.

---

## Structure

| Repo Path   | Synced To                                |
| ----------- | ---------------------------------------- |
| `opencode/` | `~/.config/opencode`                     |
| `claude/`   | `~/.claude`                              |
| `AGENTS.md` | `~/.config/opencode/AGENTS.md`, `~/.claude/CLAUDE.md` |
| `nvim/`     | `~/.config/nvim`                         |
| `skills/`   | `~/.claude/skills`, `~/.config/opencode/skills` |
| `agents/`   | `~/.config/opencode/agents`, `~/.claude/agents` |
| `workflows/`| `~/.config/opencode/workflows`, `~/.claude/workflows` |
| `.memory/`  | Local only — gitignored, not synced (created on demand) |

Notes:

- All repo files are synced, tracked or not; gitignored files and machine-local files (`claude/settings.local.json`) are excluded.
- Root `AGENTS.md` is the single source of shared agent instructions; Sync installs it under each tool's instruction filename.
- Sync is one-way (repo → home). Local edits to the copied configs are overwritten on the next run.
- Sync wipes and re-copies: `~/.config/nvim`, the skills directories, and the workflows directories are removed entirely on each run; `~/.config/opencode` and `~/.claude` only have the repo-managed entries replaced, so machine-local files are never touched.
- `agents/` holds shared agent definitions; `opencode/agents/` holds platform-specific OpenCode agents. Both land in `~/.config/opencode/agents` (avoid identical filenames). Claude Code receives the shared definitions in `~/.claude/agents`.
- Workflows are not natively auto-discovered by agent tools; see `workflows/README.md` for invocation and compatibility notes.

