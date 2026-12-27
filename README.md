# opencode-warp

A `/warp` command for the OpenCode terminal UI (1.x and 2.x) that routes only OpenCode through Cloudflare WARP. No root, no system-wide VPN.

## Install (Linux)

Requires `opencode`, `python3` and `curl`.

```bash
bash install.sh
~/.local/bin/opencode-warp
```

Inside OpenCode, type `/warp` to turn WARP on, and again to turn it off.

## How it works

`OpenCode → switch.py → direct, or wireproxy → WARP`

| File | Purpose |
|---|---|
| `install.sh` | downloads wgcf and wireproxy, registers WARP, adds the plugin |
| `opencode-warp` | starts OpenCode behind the local proxy |
| `switch.py` | switches the route |
| `warp-plugin.js` | plugin for OpenCode 1.x |
| `tui.js` | plugin for OpenCode 2.x |

## Notes
- Not affiliated with OpenCode or Cloudflare.

## Quick install

```bash
curl -fsSL https://opencode.ai/v2/install | bash
# open a new terminal, then:
curl -fsSL https://github.com/noxis668/Opencode-warp/archive/refs/heads/main.tar.gz | tar xz
cd Opencode-warp-main && bash install.sh
~/.local/bin/opencode-warp
```
