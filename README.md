# OpenCode Dev Container

Browser-basierte VS Code-Umgebung ([code-server](https://github.com/linuxserver/docker-code-server)) mit vorinstalliertem [OpenCode](https://opencode.ai)-CLI und vollständigem Python-Entwicklungstack. Läuft als Docker-Container.

## Voraussetzungen

- Docker mit Compose Plugin (`docker compose`) oder `docker-compose`
- Linux-Host (Mount-Pfade sind für Linux unter `/home/user/docker/opencode` angelegt)

## Schnellstart

```bash
sudo docker compose up -d --build
```

Beim ersten Start installieren die Init-Skripte automatisch OpenCode, Python-Toolchain und VS Code Extensions. Den Fortschritt siehst du in den Logs:

```bash
sudo docker logs -f code-server
```

Sobald `[services.d] done.` erscheint, ist der Editor unter **http://localhost:8443** (bzw. `http://<host-ip>:8443` aus dem Netzwerk) erreichbar.

> **Hinweis:** Die Init-Skripte `install-*.sh` sind im Image eingebaut (Dockerfile), nicht mehr als Bind-Mount eingebunden — linuxserver.io verlangt, dass `/custom-cont-init.d` root gehört. Nach jeder Änderung an den Skripten also neu bauen: `sudo docker compose up -d --build`. Ein einfaches `docker compose restart` oder `up -d` **ohne** `--build` übernimmt Skriptänderungen nicht.

## Zugriff

| | |
|---|---|
| URL | `http://<host-ip>:8443` |
| Passwort | `password` (in `docker-compose.yml` ändern!) |
| Container-User | `abc` (PUID/PGID 1000) |
| sudo-Passwort | `password` (in `install-python.sh` gesetzt, nicht das Web-UI-Passwort) |

## Stoppen und Starten

```bash
sudo docker compose down         # stoppen
sudo docker compose up -d --build  # starten (inkl. Skript-Änderungen)
```

Der Container startet mit `restart: unless-stopped` automatisch neu, wenn der Host bootet.

## Python-Entwicklung

Im Terminal des Editors steht alles übliche Werkzeug zur Verfügung:

- `python3`, `pip` (systemweit, ohne `--break-system-packages`)
- `uv` (Package Manager), `uvx`
- `hatch` (Project Manager)
- `venv`, `build-essential`, `git`

Pakete installieren geht also direkt mit `pip install`, `uv pip install` oder `uv add`. Systempakete nachinstallieren mit `sudo apt install ...` (Passwort: `password`).

## VS Code Extensions

Beim Containerstart installiert `install-python.sh` bzw. `install-opencode.sh` diese Extensions nach `/config/extensions` (derselbe Ordner, den code-server über `--extensions-dir` nutzt):

- **opencode** (`sst-dev.opencode`) — OpenCode-Integration (Shortcut: `Ctrl+Esc`)
- **Python** (`ms-python.python`) — IntelliSense, Debugging, Linting, Testing
- **Ruff** (`charliermarsh.ruff`) — schneller Linter/Formatter
- **Markdown All in One** (`yzhang.markdown-all-in-one`)
- **markdownlint** (`DavidAnson.vscode-markdownlint`)

Hinweis: `Ctrl+P` ist von "Quick Open" gelöst und steht opencode zur Verfügung.

## Projektstruktur

```
├── docker-compose.yml      # Container-Definition
├── Dockerfile              # baut die Init-Skripte als root nach /custom-cont-init.d
├── install-opencode.sh     # Init: opencode-CLI + Extension + Keybindings
├── install-python.sh       # Init: Python-Toolchain + Extensions + sudo
└── README.md
```

## Datenhaltung

| Host-Pfad | Container-Pfad | Inhalt |
|---|---|---|
| `/home/user/docker/opencode/config` | `/config` | OpenCode-Config, VS Code-Einstellungen, Extensions |
| `/home/user/docker/opencode/projects` | `/home/coder/project` | Arbeitsordner |

Die Mount-Pfade in `docker-compose.yml` ggf. an deinen Host-User anpassen.

## Aufräumen

```bash
sudo docker compose down
docker system prune -a --volumes
```
