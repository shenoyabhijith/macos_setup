#!/usr/bin/env bash
# Keeps agents inside the declarative workflow on this Nix-managed Mac.
#
# Blocks two things:
#   1. Editing a generated file (resolves into /nix/store, or has a source
#      counterpart under ~/.dotfiles/home/) instead of the repo source.
#   2. Imperative package installs, which onActivation.cleanup = "uninstall"
#      silently removes on the next switch.
#
# Wired as a PreToolUse hook. Denies via permissionDecision so the reason is
# fed back to the agent. Exits 0 always: a broken guard must not wedge the tool.
set -uo pipefail

DOTFILES="$HOME/.dotfiles"
payload=$(cat)
tool=$(printf '%s' "$payload" | jq -r '.tool_name // empty' 2>/dev/null) || exit 0

deny() {
  jq -nc --arg r "$1" \
    '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
  exit 0
}

case "$tool" in
  Edit | Write | NotebookEdit | MultiEdit)
    f=$(printf '%s' "$payload" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
    [ -n "$f" ] || exit 0

    # Editing the source repo itself is the whole point. Always allow.
    case "$f" in "$DOTFILES"/*) exit 0 ;; esac

    # The home directory root holds only macOS defaults and dotfiles.
    # Block NEW files there; existing dotfiles are handled by the checks below.
    if [ "$(dirname "$f")" = "$HOME" ] && [ ! -e "$f" ]; then
      deny "BLOCKED by nix-guard: do not create files in the home directory root.
'$f' would clutter \$HOME, which holds only the macOS defaults and dotfiles.
Put it where it belongs instead:
  - work product     -> the relevant project directory
  - scratch/throwaway -> the session scratchpad directory, or /tmp
  - config            -> ~/.config/<app>/ (and $DOTFILES/home/.config/<app>/ to persist it)
If a new top-level location is genuinely needed, ask first."
    fi

    # Anything routed through the nix store is generated, not a source.
    # Check the IMMEDIATE link too: mkOutOfStoreSymlink chains
    # ~/x -> /nix/store/... -> ~/.dotfiles/home/x, so `readlink -f` alone
    # lands back in the repo and would look like an ordinary file.
    link=$(readlink "$f" 2>/dev/null || true)
    real=$(readlink -f "$f" 2>/dev/null || printf '%s' "$f")
    case "$link$real" in
      */nix/store/*)
        if [ "${real#"$DOTFILES"/}" != "$real" ]; then
          deny "BLOCKED by nix-guard: '$f' is a nix-managed link.
Edit '$real' directly — that is the real file this path points at.
It is linked with mkOutOfStoreSymlink, so your edit is live immediately with NO rebuild and no sudo.
Load the 'nix-system' skill for the full workflow."
        fi
        deny "BLOCKED by nix-guard: '$f' resolves into the read-only nix store.
This Mac is Nix-managed. Edit the source under $DOTFILES/home/ instead, then run $DOTFILES/rebuild.sh.
Load the 'nix-system' skill for the full workflow."
        ;;
    esac

    # A source counterpart exists in the repo => that file is the source of truth.
    rel=${f#"$HOME"/}
    if [ "$rel" != "$f" ] && [ -e "$DOTFILES/home/$rel" ]; then
      deny "BLOCKED by nix-guard: '$f' is nix-managed.
Edit '$DOTFILES/home/$rel' instead — that is the source of truth; this path is generated from it.
Run $DOTFILES/rebuild.sh only if you added a NEW file (existing linked files are live immediately).
Load the 'nix-system' skill for the full workflow."
    fi
    ;;

  Bash)
    cmd=$(printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null)
    [ -n "$cmd" ] || exit 0

    # --- Python: uv only, always into a project-local venv ---
    # Mask the sanctioned uv subcommands first, so 'uv pip install' is not
    # mistaken for bare pip. grep -E has no lookbehind, hence the rewrite.
    norm=$(printf '%s' "$cmd" | sed -E 's/uv[[:space:]]+pip/uv-pip/g; s/uv[[:space:]]+tool[[:space:]]+install/uv-tool-install/g')

    if printf '%s' "$norm" | grep -Eq '(^|[;&|(]|[[:space:]])((python[0-9.]*[[:space:]]+-m[[:space:]]+)?pip[0-9.]*[[:space:]]+install|easy_install|pipx[[:space:]]+install)'; then
      deny "BLOCKED by nix-guard: pip is not used on this machine. Use uv, always into a project-local venv.
  - Project dependency:  uv add <pkg>            (creates/uses ./.venv automatically)
  - Ad hoc into a venv:  uv venv && uv pip install <pkg>
  - Standalone CLI tool: uv tool install <pkg>   (replaces pipx)
Never install into the system interpreter. The venv belongs in the project directory as ./.venv.
If the package is a system-wide CLI rather than a Python project dependency, declare it in $DOTFILES/home.nix instead."
    fi

    # uv can still escape the venv; close that door.
    if printf '%s' "$cmd" | grep -Eq 'uv[[:space:]]+(pip[[:space:]]+install|tool[[:space:]]+install)[^;|&]*(--system|--break-system-packages)'; then
      deny "BLOCKED by nix-guard: '--system' / '--break-system-packages' bypasses the virtualenv.
Python packages go into a project-local venv: run 'uv venv' in the project directory, then 'uv pip install <pkg>' (or just 'uv add <pkg>').
The system interpreter is Nix-managed and must not be mutated."
    fi

    # --- System packages: declare in the flake, never install imperatively ---
    if printf '%s' "$cmd" | grep -Eq '(^|[;&|(]|[[:space:]])(brew[[:space:]]+(install|reinstall)|npm[[:space:]]+(i|install|add)[[:space:]]+([^;|&]*[[:space:]])?(-g|--global)|pnpm[[:space:]]+add[[:space:]]+([^;|&]*[[:space:]])?(-g|--global)|yarn[[:space:]]+global[[:space:]]+add|cargo[[:space:]]+install|gem[[:space:]]+install|nix[[:space:]]+profile[[:space:]]+install|nix-env[[:space:]]+(-i|--install))'; then
      deny "BLOCKED by nix-guard: imperative package install detected.
This Mac is Nix-managed and 'homebrew.onActivation.cleanup = \"uninstall\"' SILENTLY REMOVES anything not declared in the flake on the next switch. An install that appears to work is not done.
Declare it instead:
  - GUI app / brew formula -> homebrew.casks or homebrew.brews in $DOTFILES/configuration.nix
  - CLI tool              -> home.packages in $DOTFILES/home.nix
Then run $DOTFILES/rebuild.sh.
Load the 'nix-system' skill for the full workflow."
    fi
    ;;
esac

exit 0
