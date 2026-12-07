#!/usr/bin/env bash
set -euo pipefail

: "${RUNNER_PAT:?RUNNER_PAT is required (Fine-grained PAT with Self-hosted runners Read+Write or classic admin:org/repo)}"
: "${RUNNER_SCOPE:=org}"
: "${RUNNER_TARGET:=NuIIX-org}"
: "${RUNNER_NAME_PREFIX:=nuiix-ephemeral}"
: "${RUNNER_LABELS:=linux,x64,docker}"
: "${RUNNER_GROUP:=Default}"

if [[ "$RUNNER_SCOPE" == "org" ]]; then
  REG_ENDPOINT="https://api.github.com/orgs/${RUNNER_TARGET}/actions/runners/registration-token"
  RUNNER_URL="https://github.com/${RUNNER_TARGET}"
  GROUP_ARGS=(--runnergroup "${RUNNER_GROUP}")
elif [[ "$RUNNER_SCOPE" == "repo" ]]; then
  REG_ENDPOINT="https://api.github.com/repos/${RUNNER_TARGET}/actions/runners/registration-token"
  RUNNER_URL="https://github.com/${RUNNER_TARGET}"
  GROUP_ARGS=()
else
  echo "Invalid RUNNER_SCOPE='$RUNNER_SCOPE' (expected 'org' or 'repo')" >&2
  exit 1
fi

RUNNER_NAME="${RUNNER_NAME_PREFIX}-$(hostname | cut -c1-12)-$(date +%s)"

fetch_token() {
  curl -fsSL -X POST \
    -H "Authorization: Bearer ${RUNNER_PAT}" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "${REG_ENDPOINT}" | jq -er '.token'
}

cleanup() {
  echo "[runner] Caught shutdown signal, attempting deregistration..."
  if [[ -f ".runner" ]]; then
    local remove_token
    if remove_token="$(fetch_token 2>/dev/null)"; then
      ./config.sh remove --token "${remove_token}" || true
    fi
  fi
}
trap cleanup SIGINT SIGTERM

echo "[runner] Registering ephemeral runner '${RUNNER_NAME}' for ${RUNNER_URL} (labels: ${RUNNER_LABELS})..."
rm -rf _work/* _work/.[!.]* 2>/dev/null || true
REG_TOKEN="$(fetch_token)"

./config.sh \
  --url "${RUNNER_URL}" \
  --token "${REG_TOKEN}" \
  --name "${RUNNER_NAME}" \
  --labels "${RUNNER_LABELS}" \
  "${GROUP_ARGS[@]}" \
  --work "_work" \
  --unattended \
  --replace \
  --ephemeral

echo "[runner] Ready for 1 ephemeral job..."
./run.sh &
wait $!
echo "[runner] Ephemeral job completed; exiting cleanly for container recycle."
