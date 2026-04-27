#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

COLOR_INFO="\033[1;34m"
COLOR_WARN="\033[1;33m"
COLOR_SUCCESS="\033[1;32m"
COLOR_RESET="\033[0m"

log_info() {
  echo -e "${COLOR_INFO}$1${COLOR_RESET}"
}

log_warn() {
  echo -e "${COLOR_WARN}$1${COLOR_RESET}"
}

log_success() {
  echo -e "${COLOR_SUCCESS}$1${COLOR_RESET}"
}

log_info "Starting setup script..."

log_info "Configuring nvm auto-switching..."
cat >> ~/.bashrc << 'EOF'

# Auto-switch Node version when entering a directory with .nvmrc
load-nvmrc() {
  local nvmrc_path="$(nvm_find_nvmrc)"
  if [ -n "$nvmrc_path" ]; then
    local nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")
    if [ "$nvmrc_node_version" = "N/A" ]; then
      nvm install
    elif [ "$nvmrc_node_version" != "$(nvm version)" ]; then
      nvm use
    fi
  fi
}
PROMPT_COMMAND="load-nvmrc; ${PROMPT_COMMAND}"
EOF

log_info "Installing dependencies..."
sudo apt-get update
sudo apt-get install -y git-lfs openjdk-17-jdk-headless python3.11 python3-pip pipx postgresql 
pipx install uv
source /usr/local/share/nvm/nvm.sh

log_success "Setup script completed."
