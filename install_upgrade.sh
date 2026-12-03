#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

# Optional overrides:
#   HEADER_TEXT="MYNAME"  set the nvim dashboard header without prompting
#   SKIP_EWALLCYCLE=1     skip building EWallCycle
#   EWALLCYCLE_TAG=v1.0   choose which release's PKGBUILD to use (default: latest).
#                         Note: it is a -git package, so the code is always the
#                         repo's newest commit.
WARNINGS=()

info() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() {
  printf '\033[1;33mWARNING:\033[0m %s\n' "$*" >&2
  WARNINGS+=("$*")
}
die() {
  printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2
  exit 1
}

[[ $EUID -ne 0 ]] || die "Run this script as a normal user, not root (makepkg refuses to run as root)."

# Make the repo's own scripts executable.
for f in "$ROOT/install_upgrade.sh" "$ROOT"/scripts/*.sh; do
  [[ -f "$f" ]] && chmod +x "$f" || true
done

backup() {
  local path="$1" rel
  [[ -e "$path" ]] || return 0
  rel="${path#"$HOME"/}"
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  cp -a "$path" "$BACKUP_DIR/$rel"
}

# Copy the contents of a directory onto another, even if existing destination
# files are read-only (e.g. yazi flavors installed with mode 444).
copy_tree() {
  local src="$1" dst="$2"
  mkdir -p "$dst"
  chmod -R u+w "$dst" 2>/dev/null || true
  cp -a --remove-destination "$src/." "$dst/" ||
    die "Could not write to $dst. If it is owned by root, run: sudo chown -R \"$USER\": \"$dst\""
  chmod -R u+w "$dst" 2>/dev/null || true
}

# Copy a single file, replacing the destination even if it is read-only.
copy_file() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  rm -f "$dst"
  cp "$src" "$dst"
  chmod u+w "$dst" 2>/dev/null || true
}

# ---------------------------------------------------------------------------
# Application configs
# ---------------------------------------------------------------------------
info "Copying application configs"
for name in btop fastfetch foot fuzzel mpv sway wiremix wlogout yazi swaylock; do
  [[ -d "$ROOT/$name" ]] || continue
  backup "$CFG/$name"
  copy_tree "$ROOT/$name" "$CFG/$name"
done

if [[ -f "$ROOT/starship.toml" ]]; then
  backup "$CFG/starship.toml"
  copy_file "$ROOT/starship.toml" "$CFG/starship.toml"
fi

# ---------------------------------------------------------------------------
# Zsh config (~/.zshrc)
# Looks for .zshrc, zshrc, or zsh/.zshrc in the repo, in that order.
# ---------------------------------------------------------------------------
ZSHRC_SRC=""
for candidate in "$ROOT/.zshrc" "$ROOT/zshrc" "$ROOT/zsh/.zshrc"; do
  if [[ -f "$candidate" ]]; then
    ZSHRC_SRC="$candidate"
    break
  fi
done

if [[ -n "$ZSHRC_SRC" ]]; then
  info "Installing ~/.zshrc (from ${ZSHRC_SRC#"$ROOT"/})"
  backup "$HOME/.zshrc"
  copy_file "$ZSHRC_SRC" "$HOME/.zshrc"
  if ! command -v zsh >/dev/null 2>&1; then
    warn "zsh is not installed; install it with: sudo pacman -S zsh"
  fi
else
  info "No .zshrc found in the repo; skipping"
fi

# ---------------------------------------------------------------------------
# Neovim plugin files
# ---------------------------------------------------------------------------
info "Installing Neovim plugin files"
NVIM_PLUGINS="$CFG/nvim/lua/plugins"
mkdir -p "$NVIM_PLUGINS"

if [[ ! -f "$CFG/nvim/lua/config/lazy.lua" ]]; then
  warn "LazyVim not detected in $CFG/nvim; the Neovim plugin files may have no effect."
fi

if [[ -f "$ROOT/nvim-upgrade/colorscheme.lua" ]]; then
  backup "$NVIM_PLUGINS/colorscheme.lua"
  copy_file "$ROOT/nvim-upgrade/colorscheme.lua" "$NVIM_PLUGINS/colorscheme.lua"
fi

backup "$NVIM_PLUGINS/dashboard.lua"
rm -f "$NVIM_PLUGINS/dashboard.lua"
dashboard_done=0
if [[ -f "$ROOT/scripts/nvim-header.sh" ]]; then
  if bash "$ROOT/scripts/nvim-header.sh" "$NVIM_PLUGINS/dashboard.lua"; then
    dashboard_done=1
  else
    warn "Custom dashboard header was not generated; using the repo default."
  fi
fi
if [[ $dashboard_done -eq 0 && -f "$ROOT/nvim-upgrade/dashboard.lua" ]]; then
  copy_file "$ROOT/nvim-upgrade/dashboard.lua" "$NVIM_PLUGINS/dashboard.lua"
fi

# ---------------------------------------------------------------------------
# Wallpapers
# ---------------------------------------------------------------------------
if [[ -d "$ROOT/Wallpapers" ]]; then
  info "Copying wallpapers to ~/Wallpapers"
  copy_tree "$ROOT/Wallpapers" "$HOME/Wallpapers"
fi

# ---------------------------------------------------------------------------
# GTK theme and dark-mode settings
# ---------------------------------------------------------------------------
info "Installing GTK theme"
mkdir -p "$CFG/gtk-3.0" "$CFG/gtk-4.0"
backup "$CFG/gtk-3.0/gtk.css"
backup "$CFG/gtk-4.0/gtk.css"
backup "$CFG/gtk-3.0/settings.ini"
backup "$CFG/gtk-4.0/settings.ini"
rm -f "$CFG/gtk-3.0/gtk.css" "$CFG/gtk-4.0/gtk.css" \
  "$CFG/gtk-3.0/settings.ini" "$CFG/gtk-4.0/settings.ini"

cat >"$CFG/gtk-3.0/gtk.css" <<'EOF'
@define-color window_bg_color #1c1a17;
@define-color window_fg_color #edeae2;
@define-color view_bg_color #1c1a17;
@define-color view_fg_color #edeae2;
@define-color headerbar_bg_color #24211d;
@define-color headerbar_fg_color #edeae2;
@define-color headerbar_border_color #524d44;
@define-color headerbar_backdrop_color #1c1a17;
@define-color sidebar_bg_color #201d19;
@define-color sidebar_fg_color #edeae2;
@define-color sidebar_backdrop_color #1c1a17;
@define-color sidebar_border_color #524d44;
@define-color card_bg_color #24211d;
@define-color card_fg_color #edeae2;
@define-color popover_bg_color #24211d;
@define-color popover_fg_color #edeae2;
@define-color dialog_bg_color #1c1a17;
@define-color dialog_fg_color #edeae2;
@define-color accent_bg_color #35312b;
@define-color accent_fg_color #ffffff;
@define-color accent_color #c4bfb3;
@define-color theme_bg_color #1c1a17;
@define-color theme_fg_color #edeae2;
@define-color theme_base_color #1c1a17;
@define-color theme_text_color #edeae2;
@define-color theme_selected_bg_color #35312b;
@define-color theme_selected_fg_color #ffffff;
@define-color borders #524d44;
@define-color unfocused_borders #35312b;

window, dialog, popover, popover > contents, menu, .menu,
button, entry, row, headerbar, scrollbar slider {
    border-radius: 0;
}
popover > contents, menu, .menu {
    border: 1px solid #8a8578;
    background-color: #24211d;
}
button {
    background-color: #24211d;
    border: 1px solid #524d44;
    color: #edeae2;
}
button:hover, button:checked {
    background-color: #35312b;
    border-color: #8a8578;
    color: #ffffff;
}
row:selected, listview row:selected, treeview.view:selected {
    background-color: #35312b;
    color: #ffffff;
}
EOF
cp "$CFG/gtk-3.0/gtk.css" "$CFG/gtk-4.0/gtk.css"

for version in 3.0 4.0; do
  printf '[Settings]\ngtk-application-prefer-dark-theme=1\ngtk-font-name=JetBrainsMono Nerd Font 11\n' \
    >"$CFG/gtk-$version/settings.ini"
done

if command -v gsettings >/dev/null 2>&1 &&
  gsettings get org.gnome.desktop.interface color-scheme >/dev/null 2>&1; then
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' ||
    warn "gsettings could not set dark mode (no D-Bus session?). GTK settings.ini still applies."
fi

# ---------------------------------------------------------------------------
# EWallCycle (non-fatal: failures are reported but do not abort the upgrade)
# Uses the PKGBUILD published as a release asset.
# ---------------------------------------------------------------------------
install_ewallcycle() {
  local cmd tag url tmp pkgname pkgver installed head f
  local pkgfiles=()

  for cmd in curl makepkg pacman sudo git; do
    command -v "$cmd" >/dev/null 2>&1 || {
      warn "EWallCycle: missing command '$cmd'"
      return 1
    }
  done

  if ! pacman -Qq base-devel >/dev/null 2>&1; then
    info "Installing base-devel (needed by makepkg)"
    sudo pacman -S --needed --noconfirm base-devel ||
      {
        warn "EWallCycle: could not install base-devel"
        return 1
      }
  fi

  tag="${EWALLCYCLE_TAG:-latest}"
  if [[ "$tag" == "latest" ]]; then
    url='https://github.com/el10ta1d3rs0n/EWallCycle/releases/latest/download/PKGBUILD'
  else
    url="https://github.com/el10ta1d3rs0n/EWallCycle/releases/download/$tag/PKGBUILD"
  fi

  tmp="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$tmp'" RETURN

  info "Downloading EWallCycle PKGBUILD ($tag)"
  curl -fsSL "$url" -o "$tmp/PKGBUILD" ||
    {
      warn "EWallCycle: could not download $url"
      return 1
    }

  grep -q '^pkgname=' "$tmp/PKGBUILD" ||
    {
      warn "EWallCycle: downloaded file does not look like a PKGBUILD"
      return 1
    }

  pkgname="$(sed -n 's/^pkgname=//p' "$tmp/PKGBUILD" | head -n1 | tr -d "\"'")"
  pkgver="$(sed -n 's/^pkgver=//p' "$tmp/PKGBUILD" | head -n1 | tr -d "\"'")"
  installed="$(pacman -Q "${pkgname:-ewallcycle-git}" 2>/dev/null | awk '{print $2}' || true)"

  # Skip the rebuild if the installed version is already current.
  if [[ -n "$installed" ]]; then
    if [[ "$pkgname" == *-git ]]; then
      # VCS package: the installed version embeds the short commit hash.
      head="$(git ls-remote https://github.com/el10ta1d3rs0n/EWallCycle HEAD 2>/dev/null | cut -c1-7 || true)"
      if [[ -n "$head" && "$installed" == *"$head"* ]]; then
        info "EWallCycle is already at the latest commit ($head); skipping build"
        return 0
      fi
    elif [[ -n "$pkgver" && "${installed%%-*}" == "$pkgver" ]]; then
      info "EWallCycle $pkgver already installed; skipping build"
      return 0
    fi
  fi

  info "Building EWallCycle"
  (cd "$tmp" && makepkg -s --noconfirm) ||
    {
      warn "EWallCycle: makepkg failed"
      return 1
    }

  # Install only the main package, not the -debug one.
  while IFS= read -r f; do
    [[ -f "$f" ]] && pkgfiles+=("$f")
  done < <(cd "$tmp" && makepkg --packagelist 2>/dev/null | grep -v -- '-debug-' || true)

  ((${#pkgfiles[@]})) || {
    warn "EWallCycle: no built package found"
    return 1
  }

  info "Installing EWallCycle"
  sudo pacman -U --noconfirm "${pkgfiles[@]}" ||
    {
      warn "EWallCycle: pacman install failed"
      return 1
    }

  if command -v ewallcycle >/dev/null 2>&1; then
    ewallcycle set-dir "$HOME/Wallpapers" ||
      warn "EWallCycle: 'set-dir' failed; set the wallpaper directory manually (see its README)."
  else
    warn "EWallCycle installed but 'ewallcycle' is not in PATH."
  fi
  return 0
}

if [[ "${SKIP_EWALLCYCLE:-0}" != "1" ]]; then
  install_ewallcycle || true
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
rmdir "$BACKUP_DIR" 2>/dev/null || true
echo
info "Installation complete."
[[ -d "$BACKUP_DIR" ]] && info "Previous configs backed up to: $BACKUP_DIR"
if ((${#WARNINGS[@]})); then
  printf '\033[1;33mWarnings:\033[0m\n'
  printf '  - %s\n' "${WARNINGS[@]}"
fi
info "Reload sway with Mod+Shift+C (or log out and back in) to apply changes."
