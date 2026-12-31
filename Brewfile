cask_args appdir: "/Applications", require_sha: true

# Selected by scripts/symlink.sh. Homebrew does not pass $DOTFILES_ENV through.
# Raise an error if no environment is selected, so that `brew bundle cleanup`
# does not remove packages based on the wrong environment.
environment = File.basename(File.realpath("#{Dir.home}/.dotfiles/env/current"))
ai = environment == "ai"
work = environment == "work"

tap "ampcode/tap", trusted: { formula: "ampcode" } if ai || work

brew "ampcode" if ai || work
brew "bash"
brew "bat"
brew "bitwarden-cli" if work
brew "coreutils"
brew "curl"
brew "fd"
brew "findutils"
brew "fzf"
brew "gawk"
brew "git-lfs"
brew "git"
brew "gnu-getopt"
brew "gnu-sed"
brew "gnu-tar"
brew "gnupg"
brew "grep"
brew "hyperfine"
brew "libfido2"
brew "mas" if OS.mac?
brew "mise"
brew "openssh"
brew "pinentry"
brew "postgresql@18" # [Keg-only](https://docs.brew.sh/FAQ). Added to $PATH by .config/shell/environment.sh.
brew "r" unless work
brew "ripgrep"
brew "starship"
brew "syncthing" unless work
brew "tmux"
brew "tree"
brew "vim"
brew "wget"
brew "ykman"
brew "zsh-syntax-highlighting"
brew "zsh"

cask "1password"
cask "1password-cli"
cask "amp-app" if ai || work
cask "bitwarden" if work
cask "brave-browser"
cask "chatgpt" if ai || work
cask "claude-code" if work
cask "claude" if work
cask "codex" if ai || work
cask "font-recursive-code"
cask "handy" if ai || work
cask "homebrew-app"
# cask "karabiner-elements"
cask "keymapp", args: { appdir: "~/Applications", require_sha: false }
cask "kitty"
cask "linear" if work
cask "navigator", args: { appdir: "~/Applications", require_sha: false }
cask "netnewswire" unless work
cask "orbstack"
cask "postico" if work
cask "proton-drive" unless work
cask "protonvpn"
cask "prusaslicer" if ai || work
# cask "rstudio"
cask "session-manager-plugin" if work
cask "slack" if work
cask "tailscale-app" if work
# cask "visual-studio-code"
cask "vlc"
cask "vscodium"
cask "warp"
# cask "zed-delta"
# cask "zed"
# cask "zoom"
cask "zotero" unless work

# mas "1password", id: 1333542190
unless work
  mas "1password for safari", id: 1569813296
  mas "bear", id: 1091189122
  mas "daisydisk", id: 411643860
  mas "keynote", id: 361285480
  mas "numbers", id: 361304891
  mas "pages", id: 361309726
end
