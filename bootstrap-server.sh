#!/usr/bin/env bash
# First-time bootstrap on Ubuntu 24.04 — run as root, then continue as deploy user.
set -euo pipefail

DEPLOY_USER=deploy
SWAP_GB=4

echo "==> Packages"
apt-get update
apt-get upgrade -y
apt-get install -y git curl ca-certificates ufw fail2ban unattended-upgrades rsync apache2-utils

echo "==> Deploy user"
if ! id "$DEPLOY_USER" &>/dev/null; then
  adduser --disabled-password --gecos "" "$DEPLOY_USER"
  usermod -aG sudo "$DEPLOY_USER"
  mkdir -p "/home/${DEPLOY_USER}/.ssh"
  cp /root/.ssh/authorized_keys "/home/${DEPLOY_USER}/.ssh/authorized_keys" 2>/dev/null || true
  chown -R "${DEPLOY_USER}:${DEPLOY_USER}" "/home/${DEPLOY_USER}/.ssh"
  chmod 700 "/home/${DEPLOY_USER}/.ssh"
  chmod 600 "/home/${DEPLOY_USER}/.ssh/authorized_keys" 2>/dev/null || true
fi

echo "==> Swap (${SWAP_GB}G) — required on 4 GB RAM"
if [ ! -f /swapfile ]; then
  fallocate -l "${SWAP_GB}G" /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
  echo 'vm.swappiness=10' >> /etc/sysctl.conf
  sysctl -p
fi

echo "==> Docker"
if ! command -v docker &>/dev/null; then
  curl -fsSL https://get.docker.com | sh
fi
usermod -aG docker "$DEPLOY_USER"

echo "==> Docker log rotation"
cat >/etc/docker/daemon.json <<'EOF'
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "10m", "max-file": "3" }
}
EOF
systemctl restart docker

echo "==> UFW"
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo "==> Directories"
mkdir -p /srv/{infra/proxy,repos,backups}
chown -R "${DEPLOY_USER}:${DEPLOY_USER}" /srv

echo "==> Docker network"
docker network create proxy_public 2>/dev/null || true

echo "Bootstrap complete. Log in as ${DEPLOY_USER}."
echo "Clone tapdoc to /srv/repos/tapdoc then run scripts/install-server.sh"
