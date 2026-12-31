#!/usr/bin/env bash
### ------------------------ symlink dotfiles repo ------------------------ ###

select_environment() {
  ENV_DIR=$HOME/.dotfiles/env
  # `env/current` remembers the environment for later runs.
  if [ -z "$DOTFILES_ENV" ] && [ -L "$ENV_DIR/current" ]; then
    DOTFILES_ENV=$(readlink "$ENV_DIR/current")
  elif [ -z "$DOTFILES_ENV" ] && [ -t 0 ]; then
    # Prompt on stdout because bootstrap.sh hides stderr, where `read -p` writes.
    printf '%s' "-> Select environment ($(cd "$ENV_DIR" && echo *)) [main]: "
    read -r DOTFILES_ENV
  fi
  : "${DOTFILES_ENV:=main}"
  if ! [ -d "$ENV_DIR/$DOTFILES_ENV" ] || [ -L "$ENV_DIR/$DOTFILES_ENV" ]; then
    echo "-> Error: Environment '$DOTFILES_ENV' not found in $ENV_DIR."
    return 1
  fi
  echo "-> Selecting '$DOTFILES_ENV' environment."
  ln -nsf "$DOTFILES_ENV" "$ENV_DIR/current"
}

symlink_dir_contents() {
  TARGET_DIR=$3/${1##"$2"/}
  ! [ -d "$TARGET_DIR" ] && mkdir -p "$TARGET_DIR"
  for FILE in "$1/"*; do
    symlink_file "$FILE" "$TARGET_DIR"
  done
}

symlink_file() {
  TARGET="$2/${1##*/}"
  if [ -d "$TARGET" ] && ! [ -L "$TARGET" ]; then
    if command -v trash >/dev/null 2>&1; then
      trash "$TARGET"
    else
      rm -rf "$TARGET"
    fi
  fi
  ln -nsf "$1" "$TARGET"
}

symlink_repo_dotfiles() {
  echo "-> Symlinking dotfiles into home directory."
  DOT_DIR=$HOME/.dotfiles
  IGNORES=(
    "$DOT_DIR/.DS_Store"
    "$DOT_DIR/.git"
    "$DOT_DIR/.gitattributes"
    "$DOT_DIR/.github"
    "$DOT_DIR/.gitignore"
  )
  for DOTFILE in "$DOT_DIR/."*; do
    if ! [[ ${IGNORES[*]} =~ $DOTFILE ]]; then
      [ -d "$DOTFILE" ] && symlink_dir_contents "$DOTFILE" "$DOT_DIR" "$HOME"
      [ -f "$DOTFILE" ] && symlink_file "$DOTFILE" "$HOME"
    fi
  done
  # Link environment files last so they replace shared files at the same path.
  for DOTFILE in "$ENV_DIR/current/".[!.]*; do
    symlink_dir_contents "$DOTFILE" "$ENV_DIR/current" "$HOME"
  done
  mkdir -p "$DOT_DIR/.config/mise/conf.d"
  ln -nsf "$ENV_DIR/current/mise.toml" \
    "$DOT_DIR/.config/mise/conf.d/environment.toml"
  mkdir -p "$HOME/.local/bin"
  # symlink agent scripts for non-interactive shells
  for AGENT_SCRIPT in adversarial_review gh_pr_threads; do
    symlink_file \
      "$DOT_DIR/.config/shell/functions/$AGENT_SCRIPT" \
      "$HOME/.local/bin"
  done
  ln -nsf "$DOT_DIR/Brewfile" "$HOME/.Brewfile"
}

symlink_vscode_settings() {
  echo "-> Symlinking VSCode settings."
  SETTINGS_DIR=$HOME/.dotfiles/vscode
  case $(uname -s) in
  Darwin) : "$HOME/Library/Application Support" ;;
  Linux) : "$HOME/.config" ;;
  *) echo "-> Error: symlink.sh only supports macOS and Linux." && return 1 ;;
  esac
  DIRS=(
    "$_/Code"
    "$_/Code - Exploration"
    "$_/Code - Insiders"
    "$_/VSCodium"
  )
  for DIR in "${DIRS[@]}"; do
    symlink_dir_contents "$SETTINGS_DIR/User" "$SETTINGS_DIR" "$DIR"
  done
}

select_environment || exit 1

if symlink_repo_dotfiles && symlink_vscode_settings; then
  echo "-> Symlinking successful. Finishing up..."
  chmod 700 "$HOME"/.gnupg
  chmod 600 "$HOME"/.gnupg/gpg.conf
  # Restart Karabiner after symlinking config
  # https://karabiner-elements.pqrs.org/docs/manual/misc/configuration-file-path/
  KARABINER=gui/"$(id -u)"/org.pqrs.service.agent.karabiner_console_user_server
  if launchctl kickstart "$KARABINER" &>/dev/null; then
    launchctl kickstart -k "$KARABINER"
  else
    echo "-> Skipping Karabiner restart."
  fi
  echo "-> Finished."
else
  echo "-> Symlinking unsuccessful."
  ! [ -d "$HOME"/.dotfiles ] && echo "-> Error: Dotfiles directory not found."
fi
