#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

PGHOST=localhost
PGPORT=5432
PGUSER=ai
PGPASSWORD=human
PGDATABASE=lumiflowdb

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
REPO_ROOT="$(pwd)"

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

log_info "Installing AWS CLI..."
tmpdir=$(mktemp -d)
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip" -o "$tmpdir/awscliv2.zip"
unzip "$tmpdir/awscliv2.zip" -d "$tmpdir"
sudo "$tmpdir/aws/install" --update
rm -rf "$tmpdir"
echo "AWS CLI installed. You may configure it with 'aws configure'."

if [ -d "$REPO_ROOT/backend" ]; then
  log_info "Setting up backend ..."
  cd "$REPO_ROOT/backend"
  nvm install
  npm install
  npm run build
  npm run dev:services
  # Wait for Postgres to be ready
  until PGPASSWORD="human" psql --host=$PGHOST --port=$PGPORT  --username=$PGUSER $PGDATABASE -c '\q'; do
    >&2 log_warn "Postgres is unavailable - sleeping"
    sleep 1
  done
  npm run db:migrate
  cd "$REPO_ROOT"
  echo "Backend setup completed. You may run it with 'npm run dev' inside the backend directory."
else
  log_warn "Skipping backend setup because backend/ is not checked out."
fi

if [ -d "$REPO_ROOT/inference" ]; then
  log_info "Setting up inference..."
  cd "$REPO_ROOT/inference"
  uv sync --all-packages
  bash scripts/install-git-hooks.sh
  cd "$REPO_ROOT"
  echo "Inference setup completed. You may run it with 'uv run eval_service' inside the inference directory."
else
  log_warn "Skipping inference setup because inference/ is not checked out."
fi

if [ -f "$REPO_ROOT/backend/scripts/install-git-hooks.sh" ]; then
  bash "$REPO_ROOT/backend/scripts/install-git-hooks.sh"
fi


log_success "Setup script completed."
