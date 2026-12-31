# shellcheck shell=zsh
# function-dependent exports
() {
  local \
    github_fgt=$(
      bw_cache read github_fgt password "GitHub FGT"
    ) \
    grafana_service_account_token=$(
      bw_cache read grafana_service_account_token password "Grafana service account token"
    ) \
    sentry_auth_token=$(
      bw_cache read sentry_auth_token password "Sentry auth token"
    )
  export \
    GITHUB_TOKEN="$github_fgt" \
    GRAFANA_SERVICE_ACCOUNT_TOKEN="$grafana_service_account_token" \
    SENTRY_AUTH_TOKEN="$sentry_auth_token"
}
