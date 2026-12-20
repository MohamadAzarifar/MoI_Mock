#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HOST="${DEPLOY_HOST:-192.168.0.183}"
USER="${DEPLOY_USER:-keshvar}"
DEST="${DEPLOY_DEST:-/var/www/moi}"

export PATH="${HOME}/fvm/default/bin:${PATH}"

cd "${ROOT}/mobile"
flutter build web --release
rsync -az --delete build/web/ "${USER}@${HOST}:${DEST}/"
echo "Deployed Flutter web to ${USER}@${HOST}:${DEST}"
echo "Open https://keshvar.digital"
