# opencode-warp

A `/warp` command for the OpenCode terminal UI that routes only OpenCode through Cloudflare WARP. The rest of your system stays on your normal connection.

- Works with OpenCode 1.x and 2.x on Linux
- No root for WARP, no system-wide VPN

## Requirements

`python3` and `curl`:

```bash
sudo pacman -S --needed python curl      # Arch / CachyOS
sudo apt install -y python3 curl         # Ubuntu / Debian / Mint
sudo dnf install -y python3 curl         # Fedora
```

OpenCode:

```bash
curl -fsSL https://opencode.ai/v2/install | bash
```

Open a new terminal afterwards.

## Install

```bash
curl -fsSL https://github.com/noxis668/Opencode-warp/archive/refs/heads/main.tar.gz | tar xz
cd Opencode-warp-main
bash install.sh
```

## Usage

```bash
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

## Troubleshooting

If `/warp` says it failed to connect, check the log:

```bash
cat ~/.local/share/opencode-warp/wireproxy.log
```

## Notes

- The installer accepts the Cloudflare WARP terms (`wgcf register --accept-tos`).
- You cannot choose the exit country.
- Not affiliated with OpenCode or Cloudflare.

## License

MIT
