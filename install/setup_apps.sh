#!/usr/bin/env bash
#
# Contains functions to install tools and applications: Homebrew packages from
# the Brewfile, tools from the mise config, and any per-tool install.sh scripts.

source "$(dirname "${BASH_SOURCE[0]}")/utils.sh"

#######################################
# Run the install.sh script of each tool folder in the root directory that has
# one. These handle steps the Brewfile cannot, such as setting up oh-my-zsh.
# Arguments:
#   None
# Returns:
#   0 if each tool was installed successfully, non-zero on error.
#######################################
install_tools_in_root_directory() {
  local install_script
  local skip_folders
  install_script="install.sh"
  skip_folders=("bin" "install" "scripts")

  # Find folders in dotfiles directory with a install.sh file (returns list of paths)
  while read -r app_install_file_path; do
    # Extract substring from second-last "/" to last "/" to get folder name (app name)
    local folder_name
    folder_name="${app_install_file_path%/*}"
    folder_name="${folder_name##*/}"

    # If folder is in skip_folders array, skip this iteration
    if [[ " ${skip_folders[*]} " == *" ${folder_name} "* ]]; then
      continue
    fi

    printf "Installing %s\n" "$folder_name"
    bash "$app_install_file_path"
  done < <(find -H "$DOTFILES" -maxdepth 2 -name "$install_script")
}

#######################################
# Install the Homebrew formulae, casks and fonts listed in the Brewfile.
# Globals:
#   DOTFILES
# Arguments:
#   None
# Returns:
#   0 if every entry was installed successfully, non-zero on error.
#######################################
install_brew_packages() {
  brew bundle --file="$DOTFILES/Brewfile"
}

#######################################
# Install the tools listed in the mise config (mise/config/config.toml). Must
# run after the dotfiles are linked, so ~/.config/mise/config.toml exists.
# Arguments:
#   None
# Returns:
#   0 if every tool was installed successfully, non-zero on error.
#######################################
install_mise_tools() {
  # Run from $HOME so only the global config applies.
  (cd "$HOME" && mise install)
}
