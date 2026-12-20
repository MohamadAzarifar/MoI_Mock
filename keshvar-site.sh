#!/usr/bin/env bash
set -euo pipefail

HOST="${DEPLOY_HOST:-192.168.0.183}"
USER="${DEPLOY_USER:-keshvar}"
FLAG="/var/lib/keshvar/enabled"
SITE_URL="${KESHVAR_SITE_URL:-https://keshvar.digital}"

usage() {
  echo "Usage: bash keshvar-site.sh on|off|status"
  exit 1
}

remote() {
  ssh -o StrictHostKeyChecking=yes "${USER}@${HOST}" "$@"
}

cmd="${1:-}"
case "$cmd" in
  on)
    remote "mkdir -p /var/lib/keshvar && touch '${FLAG}'"
    echo "keshvar.digital enabled"
    ;;
  off)
    remote "rm -f '${FLAG}'"
    echo "keshvar.digital disabled"
    ;;
  status)
    if remote "test -f '${FLAG}'"; then
      echo "flag: enabled"
    else
      echo "flag: disabled"
    fi
    echo "public:"
    curl -sI --max-time 12 "${SITE_URL}" | head -n 12
    ;;
  *)
    usage
    ;;
esac
