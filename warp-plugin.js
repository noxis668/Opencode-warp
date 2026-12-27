import { existsSync, writeFileSync, rmSync } from "node:fs"
import { homedir } from "node:os"
import { join } from "node:path"

const flag = join(homedir(), ".local/share/opencode-warp/on")

export default {
  id: "opencode-warp",
  tui: async (api) => {
    const toast = (message, variant = "info") => api.ui.toast({ message, variant })
    api.keymap.registerLayer({
      commands: [{
        name: "warp.toggle",
        title: "Toggle WARP",
        category: "Network",
        namespace: "palette",
        slashName: "warp",
        run: async () => {
          if (!process.env.OPENCODE_WARP) return toast("Start OpenCode with opencode-warp", "error")
          if (existsSync(flag)) {
            rmSync(flag, { force: true })
            return toast("WARP disabled")
          }
          writeFileSync(flag, "")
          try {
            const res = await fetch("https://www.cloudflare.com/cdn-cgi/trace", { signal: AbortSignal.timeout(10000) })
            if (!/warp=(on|plus)/.test(await res.text())) throw new Error()
            toast("WARP enabled", "success")
          } catch {
            rmSync(flag, { force: true })
            toast("WARP failed to connect, turned it off", "error")
          }
        },
      }],
    })
  },
}
