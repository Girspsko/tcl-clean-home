#!/usr/bin/env bash
# Build the home screen in Docker and install it on the TV. Usage: TV_HOST=192.168.1.50 ./install.sh
#   DEBLOAT=0  leaves the TV's ad apps alone (home screen only)
set -euo pipefail
cd "$(dirname "$0")"
: "${TV_HOST:?usage: TV_HOST=<tv ip> ./install.sh}"
export TV_HOST
COMMIT=2e51b2920d3c1162cdc1cbbcb760ff745a34e29a   # cleanyourtv version this was tested with
SRC=build/cleanyourtv
for c in git docker python3; do command -v $c >/dev/null || { echo "Install $c first."; exit 1; }; done

if [ ! -d $SRC/.git ]; then
  mkdir -p $SRC && git -C $SRC init -q
  git -C $SRC remote add origin https://github.com/Gathin23/cleanyourtv
fi
git -C $SRC cat-file -e $COMMIT 2>/dev/null || git -C $SRC fetch -q --depth 1 origin $COMMIT
git -C $SRC checkout -q -f $COMMIT
git -C $SRC clean -fdq launcher/app/src
git -C $SRC apply "$PWD/patches/server-panel.patch"
# Open the menu at every power-on: after a long standby the TV wakes on its stock home screen
python3 -I - $SRC/launcher/app/src/main/res/values/config.xml <<'P'
import sys
s = open(sys.argv[1], encoding="utf-8").read()
old = '<bool name="power_on_home_always">false</bool>'
assert s.count(old) == 1
open(sys.argv[1], "w", encoding="utf-8").write(s.replace(old, old.replace("false", "true")))
P

if [ -f servers.conf ]; then
  python3 -I - servers.conf $SRC/launcher/app/src/main/res/values/config.xml <<'P'
import sys
from xml.sax.saxutils import escape
lines = [l.strip() for l in open(sys.argv[1], encoding="utf-8") if l.strip() and not l.startswith("#")]
for l in lines:
    if "|http" not in l: sys.exit("servers.conf: expected Name|http://ip:8799/stats, got: " + l)
s = open(sys.argv[2], encoding="utf-8").read()
tag = '<string-array name="server_panel" translatable="false">'
assert s.count(tag) == 1
items = "".join("\n        <item>%s</item>" % escape(l).replace("'", "\\'") for l in lines)
open(sys.argv[2], "w", encoding="utf-8").write(s.replace(tag, tag + items))
P
fi

[ -d $SRC/tools/venv ] || python3 -m venv $SRC/tools/venv
$SRC/tools/venv/bin/pip install -q -r $SRC/tools/requirements.txt
echo "If the TV asks 'Allow USB debugging?', choose Always allow."
$SRC/tools/venv/bin/python -I $SRC/tools/tv.py 'getprop ro.product.name'
$SRC/tools/docker-build.sh
if [ "${DEBLOAT:-1}" = 1 ]; then (cd $SRC && tools/disable.sh "$OLDPWD/debloat.txt"); fi
cd $SRC/launcher
SKIP_BUILD=1 STOCK_LAUNCHER=none HOME_KEY_SERVICE=1 ./build-and-install.sh
