#!/usr/bin/env bash
# install-ruck — one-shot machine bootstrap from the ruck dotfiles.
#
# Fresh Mac:
#   git clone https://github.com/rhettjay/ruck.git ~/ruck && ~/ruck/.local/bin/install-ruck.sh
#
# Idempotent — re-run any time (after gh auth login, brew installs, or git pulls).
#   1. stow ruck into $HOME (.stow-local-ignore protects machine-local gh auth)
#   2. write a minimal ~/.zprofile if none exists
#   3. clone ruck-work (private; needs gh auth) and ship its scripts + binaries
#      to ~/.local/bin
#   4. clean legacy layouts (dangling ~/bin symlinks, mis-nested ~/.local/bin dirs)
#   5. offer to run ~/.macos (system defaults; marker-gated so it can't be
#      skipped forever, and won't nag after it has run once)
#
# Hard-won notes:
#   - stow ignore patterns are PERL REGEXES, not globs (no ** allowed!)
#   - package dir .local/bin maps onto the real ~/.local/bin: stow merges into
#     existing real directories file-by-file and never removes what it doesn't own
#   - rsync trailing slashes matter: src/ copies CONTENTS, src copies the dir

set -euo pipefail

RUCK="$HOME/ruck"
RUCK_WORK="$HOME/ruck-work"
LOCAL_BIN="$HOME/.local/bin"
RUCK_URL="https://github.com/rhettjay/ruck.git"

log()  { printf '>> %s\n' "$*"; }
warn() { printf '>> WARN: %s\n' "$*" >&2; }

# --- 1. preflight -------------------------------------------------------------
command -v git >/dev/null 2>&1 || { echo "ERROR: git missing (install Xcode CLT first)" >&2; exit 1; }
if ! command -v stow >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    log "installing stow via brew"
    brew install stow
  else
    echo "ERROR: stow missing and homebrew not installed — see https://brew.sh" >&2
    exit 1
  fi
fi

# --- 2. ruck itself -----------------------------------------------------------
if [ ! -d "$RUCK/.git" ]; then
  log "cloning ruck -> $RUCK"
  git clone "$RUCK_URL" "$RUCK"
fi

# --- 3. stow dotfiles (idempotent; --restow re-syncs after repo updates) ------
( cd "$RUCK" && stow --restow . )
log "stowed ruck -> ~"

# --- 4. machine-local ~/.zprofile (only if absent) -----------------------------
if [ ! -f "$HOME/.zprofile" ]; then
  cat > "$HOME/.zprofile" <<'EOF'
eval "$(/opt/homebrew/bin/brew shellenv)"
export PATH="$HOME/.local/bin:$PATH"
EOF
  log "wrote ~/.zprofile"
fi

# --- 5. ruck-work (private): clone + ship scripts/binaries ---------------------
mkdir -p "$LOCAL_BIN"
if [ ! -d "$RUCK_WORK/.git" ]; then
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    log "cloning ruck-work -> $RUCK_WORK"
    gh repo clone rhettjay/ruck-work "$RUCK_WORK" || warn "clone failed"
  else
    warn "ruck-work skipped (gh missing or unauthenticated) — gh auth login, then re-run"
  fi
fi
if [ -d "$RUCK_WORK" ]; then
  rsync -a "$RUCK_WORK/bin/" "$RUCK_WORK/local-bin/" "$LOCAL_BIN/"
  if [ -d "$RUCK_WORK/binaries" ]; then
    find "$RUCK_WORK/binaries" -maxdepth 1 -type f -exec cp -f {} "$LOCAL_BIN/" \;
  fi
  log "shipped ruck-work scripts + binaries -> $LOCAL_BIN"
fi

# --- 6. legacy cleanup ---------------------------------------------------------
# dangling ~/bin symlinks from when ruck stowed bin/ (pre-2026-12 layout)
if [ -d "$HOME/bin" ]; then
  find "$HOME/bin" -type l ! -exec test -e {} \; -delete 2>/dev/null || true
fi
# mis-nested dirs from a trailing-slash rsync mistake
rm -rf "$LOCAL_BIN/bin" "$LOCAL_BIN/local-bin" 2>/dev/null || true

# --- 7. macOS system defaults (interactive, sudo) --------------------------------
# .macos ships with the dotfiles and applies system defaults only. It drops a
# marker in ~/.local/state/ruck on completion so re-runs don't nag; skipping
# keeps the prompt alive so it can't silently fall through the cracks.
if [ -f "$HOME/.macos" ] && [ ! -f "$HOME/.local/state/ruck/macos-defaults-applied" ]; then
  read -r -p ">> Apply macOS system defaults now (~/.macos, asks for sudo)? [y/N] " ans || ans=no
  case "$ans" in
    [yY]|[yY][eE][sS]) bash "$HOME/.macos" || warn ".macos exited nonzero — inspect and re-run manually" ;;
    *) log "skipped .macos — run it any time with: ~/.macos" ;;
  esac
fi

# --- 8. verify -------------------------------------------------------------------
log "git identity: $(git config --global --get user.email || echo UNSET)"
command -v myip >/dev/null 2>&1 && log "scripts on PATH: OK" || warn "open a new shell for PATH"
log "done. Remaining (manual): gh auth login, brew bundle, escrow restore."
