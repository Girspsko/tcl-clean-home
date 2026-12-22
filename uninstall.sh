#!/usr/bin/env bash
# Put the TV back: remove the home screen and enable every app in debloat.txt. Usage: TV_HOST=<tv ip> ./uninstall.sh
set -euo pipefail
cd "$(dirname "$0")"
: "${TV_HOST:?usage: TV_HOST=<tv ip> ./uninstall.sh}"
export TV_HOST
tv() { build/cleanyourtv/tools/venv/bin/python -I build/cleanyourtv/tools/tv.py "$1" </dev/null; }
grep -vE '^\s*(#|$)' debloat.txt | while read -r p _; do tv "pm enable --user 0 $p"; done
tv 'pm uninstall com.gathin.tvhome'
tv 'input keyevent KEYCODE_HOME'
