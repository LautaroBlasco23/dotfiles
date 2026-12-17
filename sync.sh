#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: sync.sh [--dry-run|-n]

Copies tracked dotfiles from this repo into the user's config directories
as real files (no symlinks). Sync is one-way: repo -> home. Local edits to
the copied configs are overwritten on the next run.

Sync wipes and re-copies on every run: self-contained destinations
(~/.config/nvim, the skills dirs) are removed entirely; shared destinations
(~/.config/opencode, ~/.claude) only have the repo-managed entries replaced,
so machine-local files are never touched.

All repo files are synced, not only git-tracked ones. Gitignored files
(secrets, node_modules, runtime data) are still excluded.

Sources:
  opencode/  -> ~/.config/opencode
  claude/    -> ~/.claude          (settings.local.json is excluded)
  AGENTS.md  -> ~/.config/opencode/AGENTS.md, ~/.claude/CLAUDE.md
  nvim/      -> ~/.config/nvim
  skills/    -> ~/.claude/skills, ~/.config/opencode/skills
  agents/    -> ~/.config/opencode/agents, ~/.claude/agents
  workflows/ -> ~/.config/opencode/workflows, ~/.claude/workflows

The local AI-setup memory (.memory/) is gitignored, stays in the dotfiles
checkout, and is intentionally not synced.

Dependencies: run ./install.sh to install the system tools these configs
require (ripgrep, fd, fzf, lazygit, build tools). Or run sync with
--install-deps to invoke it automatically when something is missing.

Options:
  -n, --dry-run      Print what would be copied without changing anything
  -i, --install-deps Run install.sh before syncing (installs missing deps)
  -h, --help         Show this help
EOF
}

for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) DRY_RUN=true ;;
    -i|--install-deps) INSTALL_DEPS=true ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Error: unknown option: $arg" >&2; usage; exit 1 ;;
  esac
done

# Tracked files never synced (machine-local config)
EXCLUDE=("claude/settings.local.json")

is_excluded() {
  local tracked="$1"
  for excl in "${EXCLUDE[@]}"; do
    [ "$tracked" = "$excl" ] && return 0
  done
  return 1
}

# Walk the destination path replacing any symlink component with a real
# directory/file, creating parent directories as needed. Side-effect only.
ensure_sync_path() {
  local base="$1" rel="$2"
  local cur="$base"
  local comp
  local parts
  local i=0 last

  local IFS='/'
  read -ra parts <<< "$rel"
  unset IFS

  last=$(( ${#parts[@]} - 1 ))
  for comp in "${parts[@]}"; do
    cur="$cur/$comp"
    if [ -L "$cur" ]; then
      echo "    replacing symlink: $cur -> $(readlink "$cur")"
      if [ "$DRY_RUN" = false ]; then
        rm "$cur"
      fi
    fi
    if [ "$i" -lt "$last" ] && [ "$DRY_RUN" = false ]; then
      mkdir -p "$cur"
    fi
    i=$((i + 1))
  done
}

# Wipe phase, driven by the file list:
#   full    -> destination is fully repo-managed: remove it entirely
#   managed -> destination is shared with machine-local files: remove only
#              the top-level entries the repo manages
wipe_dest() {
  local mode="$1" dest="$2" files="$3" src="$4"
  local entries name

  if [ "$mode" = full ]; then
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      if [ "$DRY_RUN" = true ]; then
        echo "  wipe (dry-run): $dest"
      else
        rm -rf "$dest"
        echo "  wiped: $dest"
      fi
    fi
    return 0
  fi

  entries="$(printf '%s\n' "$files" | sed "s|^$src/||" | cut -d/ -f1 | sort -u)"
  while IFS= read -r name; do
    [ -z "$name" ] && continue
    if [ -e "$dest/$name" ] || [ -L "$dest/$name" ]; then
      if [ "$DRY_RUN" = true ]; then
        echo "  wipe (dry-run): $name"
      else
        rm -rf "$dest/$name"
        echo "  wiped: $name"
      fi
    fi
  done <<< "$entries"
}

sync_pair() {
  local src="$1" dest="$2" mode="$3"

  # Tracked + untracked-but-not-ignored files: new local files sync without
  # needing `git add`; ignored files (secrets, node_modules) stay excluded.
  # Files deleted from the working tree but still in the index are skipped.
  local files
  files="$(git -C "$REPO_DIR" ls-files --cached --others --exclude-standard -- "$src" |
    while IFS= read -r f; do
      if [ -f "$REPO_DIR/$f" ]; then
        printf '%s\n' "$f"
      fi
    done)"

  if [ -z "$files" ]; then
    echo "== $src/ -> $dest/ (nothing to sync, skipped) =="
    return 0
  fi

  if [ -L "$dest" ]; then
    echo "== $src/ -> $dest/ (replacing symlink: $(readlink "$dest")) =="
    if [ "$DRY_RUN" = false ]; then
      rm "$dest"
    fi
  else
    echo "== $src/ -> $dest/ =="
  fi

  wipe_dest "$mode" "$dest" "$files" "$src"

  if [ "$mode" = full ] && [ "$DRY_RUN" = false ]; then
    mkdir -p "$dest"
  fi

  while IFS= read -r tracked; do
    local rel="${tracked#"$src"/}"

    if is_excluded "$tracked"; then
      echo "  skip: $rel (excluded)"
      continue
    fi

    ensure_sync_path "$dest" "$rel"

    if [ "$DRY_RUN" = true ]; then
      echo "  copy: $rel"
      continue
    fi

    mkdir -p "$(dirname "$dest/$rel")"
    cp "$REPO_DIR/$tracked" "$dest/$rel"
    echo "  copied: $rel"
  done <<< "$files"
}

# Copy the shared agent instructions under each tool's expected filename.
sync_agent_instructions() {
  local src="$REPO_DIR/AGENTS.md"
  local dest rel

  for dest in "$HOME/.config/opencode/AGENTS.md" "$HOME/.claude/CLAUDE.md"; do
    rel="${dest#"$HOME/"}"
    echo "== AGENTS.md -> $dest =="

    if [ ! -f "$src" ]; then
      echo "Error: source instructions not found: $src" >&2
      return 1
    fi

    if [ -L "$dest" ]; then
      echo "  replacing symlink: $dest -> $(readlink "$dest")"
      if [ "$DRY_RUN" = false ]; then
        rm "$dest"
      fi
    fi

    if [ "$DRY_RUN" = true ]; then
      echo "  copy: $rel"
      continue
    fi

    mkdir -p "$(dirname "$dest")"
    cp "$src" "$dest"
    echo "  copied: $rel"
  done
}

# Ensure the managed opencode alias block exists in a shell rc file.
# Idempotent: skips if the alias is already present. Side-effect only.
ensure_alias() {
  local rc="$1"
  local marker_begin="# >>> dotfiles opencode alias >>>"
  local marker_end="# <<< dotfiles opencode alias <<<"

  if [ ! -f "$rc" ]; then
    echo "  skip: $rc (not found)"
    return 0
  fi

  if grep -qF "alias oc='opencode --auto'" "$rc"; then
    echo "  ok: alias oc already in $rc"
    return 0
  fi

  if [ "$DRY_RUN" = true ]; then
    echo "  would add alias oc to $rc"
    return 0
  fi

  {
    echo ""
    echo "$marker_begin"
    echo "alias oc='opencode --auto'"
    echo "$marker_end"
  } >> "$rc"
  echo "  added: alias oc to $rc"
}

sync_aliases() {
  echo "== Shell aliases =="
  ensure_alias "$HOME/.bashrc"
  ensure_alias "$HOME/.zshrc"
}

main() {
  echo "== Dotfiles sync =="
  [ "$DRY_RUN" = true ] && echo "(dry run — nothing will be changed)"

  sync_pair "opencode" "$HOME/.config/opencode" managed
  sync_pair "claude" "$HOME/.claude" managed
  sync_agent_instructions
  sync_pair "nvim" "$HOME/.config/nvim" full
  sync_pair "skills" "$HOME/.claude/skills" full
  sync_pair "skills" "$HOME/.config/opencode/skills" full
  sync_pair "agents" "$HOME/.config/opencode/agents" managed
  sync_pair "agents" "$HOME/.claude/agents" managed
  sync_pair "workflows" "$HOME/.config/opencode/workflows" full
  sync_pair "workflows" "$HOME/.claude/workflows" full
  sync_aliases

  # Verify the system tools the configs require. On a missing first run,
  # install them (not during dry-run) so everything is ready right after sync.
  if [ "$DRY_RUN" = false ]; then
    if [ "${INSTALL_DEPS:-}" = true ]; then
      echo ""
      echo "== Dependencies =="
      "$REPO_DIR/install.sh" --lazygit-version "${LAZYGIT_VERSION:-latest}" || true
    elif ! "$REPO_DIR/install.sh" --check >/dev/null 2>&1; then
      echo ""
      echo "== Dependencies =="
      "$REPO_DIR/install.sh" --check || true
      echo "  run ./install.sh or sync.sh --install-deps to install them"
    fi
  fi

  echo "== Sync complete =="
  echo ""
  echo "Note: Neovim config expects a NerdFont for proper icons."
  echo "If you haven't set it up, download one from: https://www.nerdfonts.com/font-downloads"
  if [ "$DRY_RUN" = true ]; then
    echo "Re-run without --dry-run to apply."
  fi
}

main
