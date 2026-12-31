#!/usr/bin/env bash
set -Eeuo pipefail

# Run on the Amazon Linux 2023 EC2 instance.
# Set AGENT_USER to the username used by the existing Jenkins SSH credential.
AGENT_USER="${AGENT_USER:-ec2-user}"
REMOTE_ROOT="${REMOTE_ROOT:-/var/lib/jenkins/agent}"

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo AGENT_USER=$AGENT_USER $0"
  exit 1
fi

id "$AGENT_USER" >/dev/null 2>&1 || {
  echo "User '$AGENT_USER' does not exist. Set AGENT_USER to the SSH credential username."
  exit 1
}

echo "[1/5] Installing Java 21 and Docker..."
dnf install -y java-21-amazon-corretto-headless docker

echo "[2/5] Enabling Docker..."
systemctl enable --now docker

echo "[3/5] Adding $AGENT_USER to the Docker group..."
usermod -aG docker "$AGENT_USER"

echo "[4/5] Preparing Jenkins remote root..."
install -d -o "$AGENT_USER" -g "$AGENT_USER" -m 0755 "$REMOTE_ROOT"
install -d -o "$AGENT_USER" -g "$AGENT_USER" -m 0755 "$REMOTE_ROOT/workspace"

echo "[5/5] Checking Java and Docker..."
java -version
docker --version

echo
echo "EC2 agent prerequisites are ready."
echo "SSH user:   $AGENT_USER"
echo "Remote root: $REMOTE_ROOT"
echo
echo "IMPORTANT: Log out and back in (or reconnect the SSH session) so the new Docker group membership takes effect."
echo "Then test: sudo -u $AGENT_USER docker ps"
