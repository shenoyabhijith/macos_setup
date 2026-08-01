# Keep non-interactive zsh commands able to find system and Homebrew tools.
case ":$PATH:" in
  *:/usr/bin:*) ;;
  *) PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH" ;;
esac

case ":$PATH:" in
  *:/opt/homebrew/bin:*) ;;
  *) PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH" ;;
esac

export PATH

# CloakBrowser - stealth Chromium for agent-browser (all sessions)
# Only set these defaults when the local CloakBrowser binary is installed.
cloak_chrome="/Users/abhsheno/.cloakbrowser/chromium-145.0.7632.109.2/Chromium.app/Contents/MacOS/Chromium"
if [ -x "$cloak_chrome" ]; then
  export AGENT_BROWSER_EXECUTABLE_PATH="$cloak_chrome"
  export AGENT_BROWSER_ARGS="--no-sandbox,--fingerprint-platform=macos"
elif [ -n "${AGENT_BROWSER_EXECUTABLE_PATH:-}" ] && [ ! -x "$AGENT_BROWSER_EXECUTABLE_PATH" ]; then
  unset AGENT_BROWSER_EXECUTABLE_PATH
  unset AGENT_BROWSER_ARGS
fi
unset cloak_chrome

. "$HOME/.cargo/env"
