#!/usr/bin/env bash
#
# Contains function to install prerequisites for environment setup.

#######################################
# Install Homebrew package manager (Homebrew Cask is built in).
# Arguments:
#   None
# Returns:
#   0 if Homebrew was installed successfully, non-zero on error.
#######################################
install_homebrew() {
  # If Homebrew package manager is not installed, install it. Otherwise update Homebrew itself.
  if which brew >/dev/null 2>&1; then
    printf "Homebrew is already installed. Updating Homebrew.\n"
    brew update
  else
    printf "Installing Homebrew package manager.\n"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh)"
    # Add brew to PATH for the rest of this script. ~/.zprofile (zsh/config/profile.zsh)
    # does the same for new shells once the dotfiles are linked.
    eval "$(/opt/homebrew/bin/brew shellenv)"
    printf "Installed Homebrew.\n"
  fi
}

#######################################
# Install all prerequisites for environment setup.
# Arguments:
#   None
# Returns:
#   0 if all prerequisites were installed successfully, non-zero on error.
#######################################
install_all_prerequisities() {
  install_homebrew
}
