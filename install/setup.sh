#!/usr/bin/env bash
#
# Install and configure tools and applications for development environment.
# Usage:
# 1. Make the script executable (first time usage):
#       chmod +x ./install/setup.sh
# 2. Run the script:
#       ./install/setup.sh

# Enable exiting immediately if a command exits with a non-zero status
set -e

#######################################
# Main function.
# Arguments:
#   All the arguments passed to the script (i.e. main "$@")
#######################################
main() {
  # ░░░  ░██████╗███████╗████████╗██╗░░░██╗██████╗░
  # ░░░  ██╔════╝██╔════╝╚══██╔══╝██║░░░██║██╔══██╗
  # ░░░  ╚█████╗░█████╗░░░░░██║░░░██║░░░██║██████╔╝
  # ░░░  ░╚═══██╗██╔══╝░░░░░██║░░░██║░░░██║██╔═══╝░
  # ██╗  ██████╔╝███████╗░░░██║░░░╚██████╔╝██║░░░░░
  # ╚═╝  ╚═════╝░╚══════╝░░░╚═╝░░░░╚═════╝░╚═╝░░░░░
  echo -e "\n░░░  ░██████╗███████╗████████╗██╗░░░██╗██████╗░\n░░░  ██╔════╝██╔════╝╚══██╔══╝██║░░░██║██╔══██╗\n░░░  ╚█████╗░█████╗░░░░░██║░░░██║░░░██║██████╔╝\n░░░  ░╚═══██╗██╔══╝░░░░░██║░░░██║░░░██║██╔═══╝░\n██╗  ██████╔╝███████╗░░░██║░░░╚██████╔╝██║░░░░░\n╚═╝  ╚═════╝░╚══════╝░░░╚═╝░░░░╚═════╝░╚═╝░░░░░\n"

  # Set DOTFILES variable for the current shell session
  cd "$(dirname "$0")/.."
  DOTFILES=$(pwd -P)
  export DOTFILES

  source "$DOTFILES/install/utils.sh"
  source "$DOTFILES/install/setup_prerequisites.sh"
  source "$DOTFILES/install/setup_apps.sh"
  source "$DOTFILES/install/setup_dotfiles.sh"
  source "$DOTFILES/install/setup_post.sh"

  info "Installing prerequisties"
  install_all_prerequisities
  success "Prerequisites installed"

  info "Installing Homebrew packages, fonts and applications (Brewfile)"
  install_brew_packages
  success "Homebrew packages installed"

  info "Running install scripts for tools configured in root directory"
  install_tools_in_root_directory
  success "Tools installed"

  info "Setting up configurations / dotfiles (creating symbolic links to application config files)"
  setup_dotfiles
  success "Configurations (dotfiles) are set up"

  info "Installing tools with mise (mise/config/config.toml)"
  install_mise_tools
  success "mise tools installed"

  info "Running post-setup for tools configured in root directory"
  run_post_setup_for_tools_in_root_directory
  success "Post-setup completed"

  info "Configuring system"
  if [ "$(uname)" == "Darwin" ]; then
    # Run (not source) so a failing setting can't stop setup. Safe to re-run.
    bash "$DOTFILES/install/setup_macos.sh"
  elif [ "$(uname)" == "Linux" ]; then
    echo "System configuration for Linux not supported at the moment."
  fi
  success "System configured. Some settings apply only after apps are relaunched or you log out."

  success "Setup complete!"
}

# Invoke main function with all script arguments
main "$@"
