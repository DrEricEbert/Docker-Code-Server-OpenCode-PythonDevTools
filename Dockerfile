# OpenCode Dev Container
FROM lscr.io/linuxserver/code-server:latest

# COPY legt Dateien als root:root an, die Rechte kommen aus dem Build-Context.
COPY install-python.sh install-opencode.sh /custom-cont-init.d/
RUN chmod 0755 /custom-cont-init.d/install-python.sh /custom-cont-init.d/install-opencode.sh
