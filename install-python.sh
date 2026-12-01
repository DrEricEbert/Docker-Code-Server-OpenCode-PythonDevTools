#!/usr/bin/with-contenv bash
set -e

echo "==> Python Dev Init gestartet"

export HOME=/config
export USER=abc
export SHELL=/bin/bash
# /usr/local/sbin + /usr/sbin + /sbin noetig: chpasswd/usermod liegen in /usr/sbin
export PATH=/config/.local/bin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# code-server CLI. 
CS_CLI=/app/code-server/bin/code-server

# System-Pakete (passwd + sudo muessen zuerst sein, damit chpasswd funktioniert)
apt-get update
apt-get install -y --no-install-recommends \
    passwd \
    sudo

#Passwort + sudo fuer abc.
echo "abc:password" | chpasswd
echo "abc ALL=(ALL) ALL" > /etc/sudoers.d/abc
chmod 440 /etc/sudoers.d/abc

# System-Pakete
apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    python-is-python3 \
    build-essential \
    curl \
    ca-certificates \
    git

# pip "normal" zulassen (Ubuntu >= 24.04 blockiert System-Pip)
rm -f /usr/lib/python3*/EXTERNALLY-MANAGED

# Der pip-Cache darf nicht unter /config liegen
export PIP_CACHE_DIR=/var/cache/pip
mkdir -p "$PIP_CACHE_DIR"

# Pip aktualisieren
python3 -m pip install --upgrade --ignore-installed --root-user-action=ignore pip \
  || echo "WARN: pip-Upgrade fehlgeschlagen" >&2

# uv installieren
if curl -LsSf https://astral.sh/uv/install.sh -o /tmp/uv-installer.sh && bash /tmp/uv-installer.sh; then
  if [ -x /config/.local/bin/uv ]; then
    ln -sf /config/.local/bin/uv /usr/local/bin/uv
  fi
  if [ -x /config/.local/bin/uvx ]; then
    ln -sf /config/.local/bin/uvx /usr/local/bin/uvx
  fi
else
  echo "WARN: uv-Installation fehlgeschlagen" >&2
fi

# hatch installieren
if command -v uv >/dev/null 2>&1; then
  uv tool install hatch || echo "WARN: hatch-Installation fehlgeschlagen" >&2
  if [ -x /config/.local/bin/hatch ]; then
    ln -sf /config/.local/bin/hatch /usr/local/bin/hatch
  fi
else
  echo "WARN: uv nicht verfuegbar, hatch uebersprungen" >&2
fi

# Extensions-Verzeichnis erstellen und mit dem Server-Pfad verbinden
mkdir -p /config/extensions
mkdir -p /config/.local/share/code-server
if [ ! -e /config/.local/share/code-server/extensions ]; then
  ln -sfn /config/extensions /config/.local/share/code-server/extensions
fi

# VS Code Extensions: Python & Markdown
EXT_LOG=/tmp/install-extensions.log
if [ -x "$CS_CLI" ]; then
  for EXT in ms-python.python charliermarsh.ruff yzhang.markdown-all-in-one DavidAnson.vscode-markdownlint; do
    if ! "$CS_CLI" --extensions-dir /config/extensions --install-extension "$EXT" 2>"$EXT_LOG"; then
      echo "WARN: Extension $EXT konnte nicht installiert werden:" >&2
      cat "$EXT_LOG" >&2
    fi
  done
else
  echo "WARN: code-server CLI nicht gefunden ($CS_CLI) - Extensions nicht installiert" >&2
fi
rm -f "$EXT_LOG"

chown -R abc:abc /config

echo "==> Python Dev Installation abgeschlossen"
