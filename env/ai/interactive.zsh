# shellcheck shell=zsh
# function-dependent exports
() {
  local \
    github_fgt=$(
      op_cache read "github_fgt" "op://AI/GitHub FGT/token"
    )
  export \
    GITHUB_TOKEN="$github_fgt"
}
