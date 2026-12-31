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
- [Update](#update)
  - [Update Git Submodules and Push to Remote](#update-git-submodules-and-push-to-remote)
  - [Pull Latest Dotfiles from Remote](#pull-latest-dotfiles-from-remote)
  - [Update Neovim Configuration](#update-neovim-configuration)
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

1. Clone this repository.

    ```sh
    git clone git@github.com:hasibr/dotfiles.git $HOME/dotfiles \
      && cd $HOME/dotfiles
    ```

2. Pull in the latest submodules defined in the repository.

    ```sh
    git submodule update --init --recursive
    ```

    The `--init` flag initializes any new submodules that might have been added, and the `--recursive` flag ensures that nested submodules are also updated.

3. Run the setup script.

    ```sh
    chmod +x ./install/setup.sh
    ./install/setup.sh
    ```

## Update

### Update Git Submodules and Push to Remote

After the first time setup, you can update the Git submodules to the latest versions by running:

```sh
git submodule update --recursive --remote
```

Then stage, commit, and push the submodule changes to this repository.

### Pull Latest Dotfiles from Remote

To pull the latest changes to this repository and sync the local Git submodules with those in the
remote Dotfiles repository:

```sh
git pull --rebase && \
  git submodule update --recursive
```

### Update Neovim Configuration

If Neovim configuration is changed, this may sometimes require a reinstall of the packages to ensure expected behaviour. To have all the packages reinstalled on Neovim startup, clear the Neovim local caches and start Neovim again:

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
