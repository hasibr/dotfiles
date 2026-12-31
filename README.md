# Dotfiles

Repository containing the "dotfiles", or tools and configuration, that are used in my development environment. It also includes scripts to automate the installation and configuration of these tools, and the system, to ensure a similar experience across any machine.
Repository containing the "dotfiles", or tools and configuration, that are used
in my development environment. It also includes scripts to automate the
installation and configuration of these tools, and the system, to ensure a
similar experience across any machine.

## Table of Contents

- [Organization](#organization)
  - [install folder](#install-folder)
  - [Brewfile and mise](#brewfile-and-mise)
  - [dotfile / tool folders](#dotfile--tool-folders)
- [Installation](#installation)
  - [Prerequisites](#prerequisites)
  - [First-time Setup](#first-time-setup)
- [Update](#update)
  - [Pull Changes Made on Another Machine](#pull-changes-made-on-another-machine)
  - [Clean Up Removed Tools](#clean-up-removed-tools)
  - [Update Git Submodules to the Latest Versions](#update-git-submodules-to-the-latest-versions)
  - [Change the Neovim Configuration](#change-the-neovim-configuration)
  - [Reset Neovim Plugins](#reset-neovim-plugins)
- [Footnotes](#footnotes)
  - [Local ZSH Config](#local-zsh-config)
  - [Local Git Config](#local-git-config)

## Organization

The repository is organized as follows:

```
dotfiles/
├── tool/
│   ├── config/
│   │   └── **
│   ├── install.sh      (optional)
│   ├── links.prop
│   └── post_setup.sh   (optional)
├── install/
│   └── setup.sh
├── Brewfile
├── .gitignore
├── .gitmodules
└── README.md
```

### install folder
The `install` directory contains a `setup.sh` and supporting shell scripts to set up a system for development with specific tools / applications.

### Brewfile and mise
Packages, fonts and applications installed with Homebrew are listed in the
[`Brewfile`](Brewfile). Language runtimes and dev tools (node, go, dotnet,
java, kubectl, Go formatters, npm CLIs, ...) are listed in the mise config,
[`mise/config/config.toml`](mise/config/config.toml). To add a tool, add it to
one of these files rather than writing an install script.

### dotfile / tool folders
Each "dotfile", or tool and its configuration, is contained in its own folder inside the root directory (shown above as `tool`). To be configured on the system by the setup script, each dotfile folder should have:

| File | Description |
|---|---|
| `config/**` | All the files (can be in subdirectories) that make up the configuration for the tool. |
| `install.sh` | Optional. Shell script for install steps the Brewfile and mise cannot do (e.g. setting up oh-my-zsh). |
| `links.prop` | Property file for creating symbolic links for configs. Each line should contain a single key-value pair in the form `SOURCE_PATH=DESTINATION_PATH`. Typically the `SOURCE_PATH` would be the path to the configuration file or directory in this directory, and the `DESTINATION_PATH` would be the path on the system where the configuration for that tool would normally live. This way, configuration can be managed from this repository and tracked in source control.  |
| `post_setup.sh` | Optional. Shell script to run any post-configuration steps for the tool. This is run after the install script for the tool and the creation of its symlinks. |

On setup, `install/setup.sh` runs these steps in order:

1. Installs Homebrew, then everything in the `Brewfile`.
2. Runs each tool folder's `install.sh`, if it has one.
3. Creates the symbolic links listed in each tool folder's `links.prop`.
4. Installs the tools in the mise config with `mise install`.
5. Runs each tool folder's `post_setup.sh`, if it has one.
6. On macOS, applies system settings (`install/setup_macos.sh`). This script is safe to re-run on its own, and `--dry-run` shows what it would change.

## Installation

### Prerequisites

- **Git:** a new Mac has no `git` until the Xcode Command Line Tools are
  installed:

    ```sh
    xcode-select --install
    ```

- **GitHub SSH key:** cloning over SSH needs an SSH key added to your GitHub
  account. Alternatively, clone over HTTPS
  (`https://github.com/hasibr/dotfiles.git`).

### First-time Setup

1. Clone this repository, with its submodules, to `~/dotfiles` (other configs,
   such as tmux-sessionx, expect it there).

    ```sh
    git clone --recurse-submodules git@github.com:hasibr/dotfiles.git ~/dotfiles \
      && cd ~/dotfiles
    ```

2. Run the setup script.

    ```sh
    ./install/setup.sh
    ```

    The script is interactive:
    - Homebrew and the macOS settings ask for your password.
    - If a config file already exists where a symlink should go, it asks
      whether to overwrite, back up or skip it.

    It is safe to re-run: installed tools, existing symlinks and macOS
    settings that already match are skipped.

3. Finish up:
    - Open a new terminal window so the new shell config, Ghostty config and
      tools are loaded.
    - Set this machine's default Git email (see
      [Local Git Config](#local-git-config)).
    - Start `nvim` once to let it install its plugins.

## Update

### Pull Changes Made on Another Machine

```sh
cd ~/dotfiles \
  && git pull \
  && git submodule update --init --recursive
```

`--init` clones any submodules added since the last pull (without it, their
folders stay empty and the symlinks to them are broken).

Then, depending on what changed:

| Changed | What to run |
|---|---|
| Config files | Nothing: they are symlinked, so the change is already in place. Reload the app if it's running (open a new shell; tmux `<prefix> R`; Ghostty `⌘ ⇧ ,`). |
| `Brewfile` | `brew bundle --file=Brewfile` |
| `mise/config/config.toml` | `mise install` |
| A `links.prop` (new symlink) or `install.sh` | `./install/setup.sh` |
| `install/setup_macos.sh` | `./install/setup_macos.sh` (add `--dry-run` to preview) |

When unsure, re-run `./install/setup.sh`; it only does what's missing.

### Clean Up Removed Tools

Setup adds things but never removes them. When a tool or config is removed
from this repository:

- List Homebrew packages that are installed but not in the `Brewfile` (add
  `--force` to uninstall them):

    ```sh
    brew bundle cleanup --file=Brewfile
    ```

- List broken symlinks left behind by removed configs, then delete them:

    ```sh
    find ~ ~/.config -maxdepth 2 -type l ! -exec test -e {} \; -print
    ```

- A removed submodule's folder can be left behind. If `git status` shows it as
  untracked, delete the folder.

### Update Git Submodules to the Latest Versions

To update the submodules (plugins, themes, Neovim config) to the latest commit
of their own repositories:

```sh
git submodule update --recursive --remote
```

Then stage, commit, and push the submodule changes to this repository.

### Change the Neovim Configuration

The Neovim config (`nvim/config`) is a submodule pointing to its own
repository. To change it:

1. Commit and push the change inside `nvim/config`.
2. In this repository, commit the updated `nvim/config` submodule pointer and
   push.

`lazy-lock.json` changes whenever plugins update, so `nvim/config` often shows
as modified in `git status`. Commit it inside `nvim/config` to pin the plugin
versions, or discard it with `git -C nvim/config checkout lazy-lock.json`.

### Reset Neovim Plugins

If a Neovim config change leaves plugins in a broken state, clear Neovim's
local data and caches; the plugins are reinstalled on the next start:

```sh
rm -rf ~/.local/share/nvim \
  && rm -rf ~/.cache/nvim \
  && nvim
```

## Footnotes

### Local ZSH Config

If there's customization you want ZSH to load on startup that is specific to
this machine (stuff you don't want to commit into the repo), create `~/.env.sh`
and put it in there. It will be loaded near the top of `.zshrc`.

### Local Git Config

Settings for this machine that shouldn't be committed, such as `user.email` or
work-specific config, go in `~/.gitconfig.local`. The shared
[`git/config/.gitconfig`](git/config/.gitconfig) includes it last, so it can
override anything there. Git skips it if the file doesn't exist.

```sh
git config --file ~/.gitconfig.local user.email "you@example.com"
```
