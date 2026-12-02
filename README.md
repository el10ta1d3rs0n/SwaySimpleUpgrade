# SwaySimpleUpgrade

An upgrade layer for my base install,
[SwaySimpleFastArchDotFile](https://github.com/el10ta1d3rs0n/SwaySimpleFastArchDotFile).
Run one script and it drops in a refreshed theme, configs, wallpapers and a
wallpaper cycler on top of an existing Sway setup on Arch Linux.

## What the installer does

- Copies configs for **btop, fastfetch, foot, fuzzel, mpv, sway, wiremix, wlogout and yazi** into `~/.config`
- Installs the **Starship** config and your **`~/.zshrc`** (if one is in the repo)
- Installs Neovim plugin files (colorscheme and a dashboard with a custom ASCII header)
- Copies wallpapers to `~/Wallpapers`
- Applies a dark **GTK 3/4** theme and sets the dark-mode preference
- Builds and installs [EWallCycle](https://github.com/el10ta1d3rs0n/EWallCycle) and points it at `~/Wallpapers`

Anything it overwrites is backed up first to
`~/.dotfiles-backup-<timestamp>`.

## Requirements

- Arch Linux with the base install above (or any Sway setup)
- `git`, `curl`, `sudo` and `base-devel` (the installer adds `base-devel` if missing)
- [LazyVim](https://www.lazyvim.org/) for the Neovim files to take effect
- A [Nerd Font](https://www.nerdfonts.com/) (the GTK theme uses JetBrainsMono Nerd Font)
- `zsh` if you use the included `.zshrc`

## Install

```bash
git clone https://github.com/el10ta1d3rs0n/SwaySimpleUpgrade.git
cd SwaySimpleUpgrade
chmod +x install_upgrade.sh
./install_upgrade.sh
```

You will be asked for a dashboard header text (for example `ARCH` or your
name). Reload Sway afterwards with `Mod+Shift+C`, or log out and back in.

### Options

| Variable | Effect |
| --- | --- |
| `HEADER_TEXT="NAME"` | Set the Neovim dashboard header without prompting |
| `SKIP_EWALLCYCLE=1` | Skip building EWallCycle |
| `EWALLCYCLE_TAG=v1.0` | Use a specific release's PKGBUILD (default: latest) |

Example for an unattended run:

```bash
HEADER_TEXT="ARCH" ./install_upgrade.sh
```

EWallCycle is a `-git` package, so it always builds the repository's newest
commit. The installer skips the rebuild when that commit is already installed.

## Layout

```
.
├── install_upgrade.sh      main installer
├── scripts/nvim-header.sh  generates the Neovim dashboard header
├── nvim-upgrade/           colorscheme.lua + fallback dashboard.lua
├── Wallpapers/
├── btop/ fastfetch/ foot/ fuzzel/ mpv/ sway/ wiremix/ wlogout/ yazi/
├── starship.toml
└── .zshrc
```

## Restoring a backup

```bash
cp -a ~/.dotfiles-backup-<timestamp>/.config/. ~/.config/
```

## Branches and contributing

- `main` is the stable branch and is maintained by the owner.
- `New_styles` is where new themes and styling experiments are developed.

Changes reach `main` through a pull request from `New_styles`. Keep your
branch current with `git merge main`.

## Credits

- Base install: [SwaySimpleFastArchDotFile](https://github.com/el10ta1d3rs0n/SwaySimpleFastArchDotFile)
- Wallpaper cycler: [EWallCycle](https://github.com/el10ta1d3rs0n/EWallCycle)
- Yazi flavors: Catppuccin Mocha and Dracula, each under its own license in its folder

SwaySimpleArch Baseline installation upgrade 🙃😊
