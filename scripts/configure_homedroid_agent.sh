#!/usr/bin/env bash
set -Eeuo pipefail

# Run on HomeDroid (Jenkins controller).
# Requires curl and python3, plus an existing Jenkins SSH private-key credential.
JENKINS_URL="${JENKINS_URL:-http://192.168.1.3:8080}"
NODE_NAME="${NODE_NAME:-ec2-builder}"
NODE_LABELS="${NODE_LABELS:-ec2-builder}"
EC2_HOST="${EC2_HOST:-54.82.45.106}"
SSH_PORT="${SSH_PORT:-22}"
SSH_CREDENTIAL_ID="${SSH_CREDENTIAL_ID:-agent}"
REMOTE_ROOT="${REMOTE_ROOT:-/var/lib/jenkins/agent}"
EXECUTORS="${EXECUTORS:-2}"
JAVA_PATH="${JAVA_PATH:-}"
HOST_KEY_STRATEGY="${HOST_KEY_STRATEGY:-known_hosts}"

: "${JENKINS_USER:?Set JENKINS_USER to your Jenkins username}"
: "${JENKINS_API_TOKEN:?Set JENKINS_API_TOKEN to a Jenkins API token}"

command -v curl >/dev/null || { echo "curl is required"; exit 1; }
command -v python3 >/dev/null || { echo "python3 is required"; exit 1; }

TMP_XML="$(mktemp)"
trap 'rm -f "$TMP_XML"' EXIT

# Known-hosts verification is the safe default. Populate the controller user's
# ~/.ssh/known_hosts with the verified EC2 host key before connecting.
if [[ "$HOST_KEY_STRATEGY" == "known_hosts" ]]; then
  STRATEGY_CLASS="hudson.plugins.sshslaves.verifiers.KnownHostsFileKeyVerificationStrategy"
else
  echo "Unsupported or insecure HOST_KEY_STRATEGY: $HOST_KEY_STRATEGY"
  exit 1
fi

cat > "$TMP_XML" <<XML
<slave>
  <name>${NODE_NAME}</name>
  <description>EC2 Jenkins SSH build agent</description>
  <remoteFS>${REMOTE_ROOT}</remoteFS>
  <numExecutors>${EXECUTORS}</numExecutors>
  <mode>NORMAL</mode>
  <retentionStrategy class="hudson.slaves.RetentionStrategy\$Always"/>
  <launcher class="hudson.plugins.sshslaves.SSHLauncher">
    <host>${EC2_HOST}</host>
    <port>${SSH_PORT}</port>
    <credentialsId>${SSH_CREDENTIAL_ID}</credentialsId>
    <sshHostKeyVerificationStrategy class="${STRATEGY_CLASS}"/>
    <tcpNoDelay>true</tcpNoDelay>
    <launchTimeoutSeconds>60</launchTimeoutSeconds>
    <maxNumRetries>3</maxNumRetries>
    <retryWaitTime>15</retryWaitTime>
    <workDir>${REMOTE_ROOT}</workDir>
    <javaPath>${JAVA_PATH}</javaPath>
  </launcher>
  <label>${NODE_LABELS}</label>
  <nodeProperties/>
</slave>
XML

python3 - "$TMP_XML" <<'PY'
import sys
from xml.etree import ElementTree as ET
ET.parse(sys.argv[1])
PY

AUTH="${JENKINS_USER}:${JENKINS_API_TOKEN}"
BASE="${JENKINS_URL%/}"

echo "Checking Jenkins API..."
HTTP_CODE="$(curl -sS -o /dev/null -w '%{http_code}' -u "$AUTH" "$BASE/api/json")"
if [[ "$HTTP_CODE" != "200" ]]; then
  echo "Jenkins API check failed (HTTP $HTTP_CODE). Check URL, username and API token."
  exit 1
fi

CRUMB_JSON="$(curl -fsS -u "$AUTH" "$BASE/crumbIssuer/api/json" || true)"
CRUMB_FIELD="$(python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("crumbRequestField",""))' <<<"$CRUMB_JSON" 2>/dev/null || true)"
CRUMB_VALUE="$(python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("crumb",""))' <<<"$CRUMB_JSON" 2>/dev/null || true)"
CRUMB_ARGS=()
if [[ -n "$CRUMB_FIELD" && -n "$CRUMB_VALUE" ]]; then
  CRUMB_ARGS=(-H "$CRUMB_FIELD: $CRUMB_VALUE")
fi

echo "Checking whether node '$NODE_NAME' already exists..."
if curl -fsS -u "$AUTH" "$BASE/computer/${NODE_NAME}/api/json" >/dev/null 2>&1; then
  echo "Node exists; updating its configuration..."
  curl -fsS -u "$AUTH" "${CRUMB_ARGS[@]}" -H 'Content-Type: application/xml' \
    --data-binary @"$TMP_XML" "$BASE/computer/${NODE_NAME}/config.xml" >/dev/null
else
  echo "Creating node '$NODE_NAME'..."
  curl -fsS -u "$AUTH" "${CRUMB_ARGS[@]}" -H 'Content-Type: application/xml' \
    --data-binary @"$TMP_XML" \
    "$BASE/computer/doCreateItem?name=${NODE_NAME}&mode=hudson.slaves.DumbSlave" >/dev/null
fi

echo
echo "Node configuration submitted."
echo "Jenkins:        $BASE"
echo "Node:           $NODE_NAME"
echo "EC2 host:       $EC2_HOST:$SSH_PORT"
echo "SSH credential: $SSH_CREDENTIAL_ID"
echo "Label:          $NODE_LABELS"
echo
echo "Verify in Jenkins: Manage Jenkins -> Nodes -> $NODE_NAME."
echo "If offline, inspect the node launch log. Check SSH username/key, known_hosts, TCP/22, Java availability, and agent directory permissions."
