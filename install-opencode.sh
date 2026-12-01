#!/usr/bin/with-contenv bash
set -e

echo "==> OpenCode Init gestartet"

export HOME=/config
export USER=abc
export SHELL=/bin/bash
# /usr/local/sbin + /usr/sbin + /sbin noetig (gleicher PATH wie install-python.sh)
export PATH=/config/.local/bin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

#code-server CLI. 
CS_CLI=/app/code-server/bin/code-server

# OpenCode CLI installieren.
# Der Installer legt das Binary nach ~/.opencode/bin, nicht ~/.local/bin.
if ! command -v opencode >/dev/null 2>&1 && [ ! -x /config/.local/bin/opencode ] && [ ! -x /config/.opencode/bin/opencode ]; then
  apt-get update
  apt-get install -y --no-install-recommends curl bash ca-certificates

  echo "==> Installiere OpenCode"
  curl -fsSL https://opencode.ai/v2/install | bash || echo "WARN: OpenCode-Installation fehlgeschlagen" >&2
fi

# Global verlinken, damit opencode auch in nicht-interactiven Shells gefunden wird
if [ ! -x /usr/local/bin/opencode ]; then
  if [ -x /config/.local/bin/opencode ]; then
    ln -sf /config/.local/bin/opencode /usr/local/bin/opencode
  elif [ -x /config/.opencode/bin/opencode ]; then
    ln -sf /config/.opencode/bin/opencode /usr/local/bin/opencode
  fi
fi

# code-server-CLI global verlinken (der Init-PATH kennt /app/code-server nicht).
if [ -x "$CS_CLI" ]; then
  ln -sf "$CS_CLI" /usr/local/bin/code-server
fi

# Der Server laeuft waehrend cont-init noch nicht. Die CLI bekommt den
# Zielordner deshalb explizit ueber --extensions-dir: /config/extensions
mkdir -p /config/extensions
# Fuer Werkzeuge, die den Default-Pfad (~/.local/share/code-server/extensions)
# verwenden, denselben Ordner per Symlink erreichbar machen.
mkdir -p /config/.local/share/code-server

if [ ! -e /config/.local/share/code-server/extensions ]; then
  ln -sfn /config/extensions /config/.local/share/code-server/extensions
fi

# SST OpenCode VS Code Extension installieren
EXT_LOG=/tmp/install-extension.log
if [ -x "$CS_CLI" ]; then
  if ! "$CS_CLI" --extensions-dir /config/extensions --install-extension sst-dev.opencode 2>"$EXT_LOG"; then
    echo "WARN: Extension sst-dev.opencode konnte nicht installiert werden:" >&2
    cat "$EXT_LOG" >&2
  fi
else
  echo "WARN: code-server CLI nicht gefunden ($CS_CLI) - Extension nicht installiert" >&2
fi
rm -f "$EXT_LOG"

# ctrl+p ist standardmaessig "Quick Open" — fuer opencode freigeben
KEYBINDINGS_DIR="/config/data/User"
KEYBINDINGS_FILE="$KEYBINDINGS_DIR/keybindings.json"
mkdir -p "$KEYBINDINGS_DIR"
if [ ! -f "$KEYBINDINGS_FILE" ]; then
  cat > "$KEYBINDINGS_FILE" <<'EOF'
[
  {
    "key": "ctrl+p",
    "command": "-workbench.action.quickOpen"
  }
]
EOF
fi

chown -R abc:abc /config

echo "==> OpenCode Installation abgeschlossen"
