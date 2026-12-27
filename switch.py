#!/usr/bin/env python3
"""Local proxy: goes direct or through WARP (wireproxy), depending on a flag file."""
import asyncio, os
from urllib.parse import urlsplit

FLAG = os.path.expanduser("~/.local/share/opencode-warp/on")
LISTEN, WARP = 40081, 40080
active = set()

async def pipe(r, w):
    try:
        while data := await r.read(65536):
            w.write(data)
            await w.drain()
    except OSError:
        pass
    finally:
        w.close()

async def handle(cr, cw):
    sw = None
    try:
        head = await cr.readuntil(b"\r\n\r\n")
        method, target, rest = head.split(b" ", 2)
        if os.path.exists(FLAG):
            sr, sw = await asyncio.open_connection("127.0.0.1", WARP)
            sw.write(head)
        else:
            url = urlsplit((b"//" if method == b"CONNECT" else b"") + target)
            sr, sw = await asyncio.open_connection(url.hostname, url.port or 80)
            if method == b"CONNECT":
                cw.write(b"HTTP/1.1 200 Connection established\r\n\r\n")
            else:
                path = (url.path or b"/") + (b"?" + url.query if url.query else b"")
                rest = rest.replace(b"\r\n", b"\r\nConnection: close\r\n", 1)
                sw.write(method + b" " + path + b" " + rest)
        active.update((cw, sw))
        await asyncio.gather(pipe(cr, sw), pipe(sr, cw))
    except (OSError, ValueError, asyncio.IncompleteReadError, asyncio.LimitOverrunError):
        pass
    finally:
        for w in (cw, sw):
            if w:
                active.discard(w)
                w.close()

async def main():
    server = await asyncio.start_server(handle, "127.0.0.1", LISTEN)
    last = os.path.exists(FLAG)
    async with server:
        while True:
            await asyncio.sleep(0.3)
            now = os.path.exists(FLAG)
            if now != last:  # drop old connections so they take the new route
                for w in list(active):
                    w.close()
                last = now

asyncio.run(main())
