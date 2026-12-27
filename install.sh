#!/usr/bin/env bash
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
D="$HOME/.local/share/opencode-warp"
C="$HOME/.config/opencode"
case "$(uname -m)" in x86_64) A=amd64;; aarch64) A=arm64;; *) echo "Unsupported architecture"; exit 1;; esac
mkdir -p "$D" "$C" "$HOME/.local/bin"
cp "$SRC/switch.py" "$SRC/warp-plugin.js" "$D/"
install -m755 "$SRC/opencode-warp" "$HOME/.local/bin/"
mkdir -p "$D/plugin"
cp "$SRC/tui.js" "$D/plugin/"
echo '{"name":"opencode-warp","type":"module","exports":{"./tui":"./tui.js"}}' > "$D/plugin/package.json"
python3 - "$C" "$D" <<'PY'
import json, os, sys
c, d = sys.argv[1:]
for name, key, plugin in (("tui.json", "plugin", d + "/warp-plugin.js"), ("cli.json", "plugins", d + "/plugin")):
    path = os.path.join(c, name)
    try:
        cfg = json.load(open(path)) if os.path.exists(path) else {}
    except ValueError:
        print(f'Could not read {path}. Add manually: "{key}": ["{plugin}"]')
        continue
    items = cfg.setdefault(key, [])
    if plugin not in items:
        items.append(plugin)
        json.dump(cfg, open(path, "w"), indent=2)
PY
cd "$D"
if [ ! -x wgcf ]; then
  tag=$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/ViRb3/wgcf/releases/latest)
  tag=${tag##*/}
  curl -fL "https://github.com/ViRb3/wgcf/releases/download/$tag/wgcf_${tag#v}_linux_$A" -o wgcf.tmp
  chmod +x wgcf.tmp && mv wgcf.tmp wgcf
fi
if [ ! -x wireproxy ]; then
  curl -fL "https://github.com/windtf/wireproxy/releases/latest/download/wireproxy_linux_$A.tar.gz" | tar xz wireproxy
fi
[ -f wgcf-account.toml ] || ./wgcf register --accept-tos
[ -f wgcf-profile.conf ] || ./wgcf generate
{ cat wgcf-profile.conf; printf '\n[http]\nBindAddress = 127.0.0.1:40080\n'; } > wireproxy.conf
chmod 600 wgcf-account.toml wgcf-profile.conf wireproxy.conf
echo "Done. Run: ~/.local/bin/opencode-warp"
