import { Plugin } from "@opencode/plugin/tui"
import { existsSync, writeFileSync, rmSync } from "node:fs"
import { homedir } from "node:os"
import { join } from "node:path"

const flag = join(homedir(), ".local/share/opencode-warp/on")

export default Plugin.define({
  id: "opencode-warp",
  setup(context) {
    const toast = (message, variant = "info") => context.ui.toast.show({ message, variant })
    const run = async () => {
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
    }
    context.keymap.layer(() => ({
      mode: "global",
      commands: [{ id: "warp.toggle", title: "Toggle WARP", group: "Network", palette: true, slash: { name: "warp" }, run }],
    }))
  },
})
