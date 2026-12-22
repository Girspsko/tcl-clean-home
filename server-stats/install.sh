#!/usr/bin/env bash
# Run on each Linux server. Usage: ./install.sh "Name" Label=/mount [Label=/mount ...]
#   ./install.sh "Home server" SSD=/ Storage=/mnt/storage
set -euo pipefail
[ $# -ge 2 ] || { sed -n 2,3p "$0"; exit 1; }
mkdir -p ~/.local/share/server-stats ~/.config/systemd/user
cp "$(dirname "$0")/stats.py" ~/.local/share/server-stats/stats.py
args=""; for a in "$@"; do args+=" \"$a\""; done
cat > ~/.config/systemd/user/server-stats.service <<U
[Unit]
Description=Server load for the TV panel
[Service]
ExecStart=/usr/bin/python3 -I %h/.local/share/server-stats/stats.py$args
Restart=always
RestartSec=5
[Install]
WantedBy=default.target
U
systemctl --user daemon-reload
systemctl --user enable server-stats
systemctl --user restart server-stats
loginctl enable-linger "$USER" || echo "Run: sudo loginctl enable-linger $USER   (so it starts at boot)"
echo "Check from another computer: curl http://<this server's ip>:8799/stats"
