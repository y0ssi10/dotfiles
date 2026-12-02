#!/bin/bash
set -euo pipefail

DOT_DIR="${DOT_DIR:-${HOME}/workspace/github.com/y0ssi10/dotfiles}"
GITHUB_URL="https://github.com/y0ssi10/dotfiles"
LOGO='
       _       _    __ _ _
    __| | ___ | |_ / _(_) | ___  ___
   / _` |/ _ \| __| |_| | |/ _ \/ __|
  | (_| | (_) | |_|  _| | |  __/\__ \
   \__,_|\___/ \__|_| |_|_|\___||___/
'
DIALOG="
  author: @y0ssi10
  repository: $GITHUB_URL

  This script includes:
  (1) install Xcode CLT, Homebrew and Nix
  (2) download dotfiles
  (3) bootstrap Nix (nix-darwin / home-manager)
  (4) install mise tools

  Select:
  [a] run all steps above (i + d + b + m)
  [i] only install Xcode CLT, Homebrew and Nix
  [d] only download dotfiles
  [b] only bootstrap Nix
  [m] only install mise tools
  You can combine choices like 'idb'
"

has() {
  type "$1" > /dev/null 2>&1
}

die() {
  echo "$1"
  echo "  terminated."
  exit 1
}

install_xcode() {
  echo "Try to install Xcode Command Line Tools..."

  if xcode-select -p > /dev/null 2>&1; then
    echo "Xcode Command Line Tools is already installed."
  else
    sudo xcodebuild -license
    xcode-select --install
    echo "Xcode Command Line Tools installed successfully."
  fi

  if [ "$(uname -m)" = "arm64" ]; then
    if ! /usr/bin/pgrep -q oahd; then
      echo "Installing Rosetta..."
      sudo softwareupdate --install-rosetta --agree-to-license
      echo "Rosetta installed successfully."
    else
      echo "Rosetta is already installed."
    fi
  fi
}

install_homebrew() {
  has "curl" || die "curl is required."
  if has "brew"; then
    echo "Homebrew is already installed."
  else
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo "Homebrew installed successfully."
  fi
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  has "brew" || die "brew is required."

  echo "  Updating Homebrew..."
  brew update
}

install_nix() {
  if has "nix"; then
    echo "Nix is already installed."
  else
    echo "Running (determinate) nix installer..."
    # use Determinate Nix installer, https://docs.determinate.systems/
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install --no-confirm
    echo "Nix installed successfully."
  fi

  if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    set +o errexit
    set +o nounset
    set +o pipefail
    # load nix commands into the current shell, so that we don't have to open a new one
    # shellcheck disable=SC1091
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
    set -o errexit
    set -o nounset
    set -o pipefail
  fi

  has "nix" || die "nix is required."
  nix --version
  echo "configured Nix environment successfully."
}

download_dotfiles() {
  if [ -d "$DOT_DIR" ]; then
    echo "$DOT_DIR already exists."
  else
    has "git" || die "git is required."
    mkdir -p "$(dirname "$DOT_DIR")"
    git clone --recursive "$GITHUB_URL" "$DOT_DIR"
  fi
}

bootstrap_nix() {
  echo "Bootstrapping nix with 'default' configuration..."

  cd "$DOT_DIR" || die "Failed to change directory to $DOT_DIR"

  {
    echo "Backing up /etc/* files..."
    [ ! -f /etc/zshenv ] || sudo mv /etc/zshenv /etc/zshenv.before-nix-darwin
    [ ! -f /etc/zshrc ] || sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin
    [ ! -f /etc/zprofile ] || sudo mv /etc/zprofile /etc/zprofile.before-nix-darwin

    nix run

    echo "Bootstrapping nix with 'default' configuration successfully."
  } || {
    echo "Bootstrapping nix with 'default' configuration failed, restoring /etc/* files..."
    [ -f /etc/zshenv.before-nix-darwin ] && sudo mv /etc/zshenv.before-nix-darwin /etc/zshenv
    [ -f /etc/zshrc.before-nix-darwin ] && sudo mv /etc/zshrc.before-nix-darwin /etc/zshrc
    [ -f /etc/zprofile.before-nix-darwin ] && sudo mv /etc/zprofile.before-nix-darwin /etc/zprofile
    echo "Bootstrapping nix with 'default' configuration failed, restoring /etc/* files successfully."
    return 1
  }
}

install_mise_tools() {
  export PATH="$HOME/.nix-profile/bin:/etc/profiles/per-user/${USER}/bin:/run/current-system/sw/bin:$PATH"
  has "mise" || die "mise is required."
  mise install
}

echo "$LOGO" "$DIALOG"

if [ -n "${1:-}" ]; then
  selection="$1"
elif [ -t 0 ]; then
  read -r selection
elif [ -r /dev/tty ]; then
  read -r selection < /dev/tty
else
  die "No selection provided. Pass choices as an argument (e.g. 'a' or 'idb')."
fi

if [[ "$selection" = *"a"* ]] || [[ "$selection" = *"i"* ]]; then
  echo "  begin install Xcode Command Line Tools..."
  install_xcode
  echo "  end install Xcode Command Line Tools."
  echo ""
  echo "  begin install Homebrew..."
  install_homebrew
  echo "  end install Homebrew."
  echo ""
  echo "  begin install Nix..."
  install_nix
  echo "  end install Nix."
  echo ""
fi

if [[ "$selection" = *"a"* ]] || [[ "$selection" = *"d"* ]]; then
  echo "  begin download dotfiles."
  download_dotfiles
  echo "  end download dotfiles."
  echo ""
fi

if [[ "$selection" = *"a"* ]] || [[ "$selection" = *"b"* ]]; then
  echo "  begin bootstrap Nix..."
  bootstrap_nix
  echo "  end bootstrap Nix."
  echo ""
fi

if [[ "$selection" = *"a"* ]] || [[ "$selection" = *"m"* ]]; then
  echo "  begin install mise tools..."
  install_mise_tools
  echo "  end install mise tools."
  echo ""
fi

echo "  finished."
