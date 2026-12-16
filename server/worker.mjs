// Only signaling travels through the room. Godot sends game traffic over WebRTC.
export default {
  async fetch(request, env) {
    const url = new URL(request.url)
    if (url.pathname === "/index.wasm") {
      const file = await env.ASSETS.fetch(new URL("/engine.gz", url))
      if (!file.ok) return new Response("Missing engine", {status: 404})
      return new Response(file.body, {
        headers: {"Content-Type": "application/wasm", "Content-Encoding": "gzip"},
        encodeBody: "manual"
      })
    }
    const match = /^\/room\/([a-f0-9]{12})\/(host|join)$/.exec(url.pathname)
    if (!match) return new Response("Not found", {status: 404})
    if (request.headers.get("Origin") !== url.origin || request.headers.get("Upgrade") !== "websocket")
      return new Response("Invalid connection", {status: 403})
    return env.ROOMS.get(env.ROOMS.idFromName(match[1])).fetch(request)
  }
}

async function iceServers(env) {
  const servers = [{urls: "stun:stun.cloudflare.com:3478"}]
  if (!env.TURN_KEY_ID || !env.TURN_TOKEN) return servers
  try {
    const response = await fetch("https://rtc.live.cloudflare.com/v1/turn/keys/" +
      env.TURN_KEY_ID + "/credentials/generate-ice-servers", {
      method: "POST", headers: {Authorization: "Bearer " + env.TURN_TOKEN,
        "Content-Type": "application/json"}, body: JSON.stringify({ttl: 3600}),
      signal: AbortSignal.timeout(4000)
    })
    if (response.ok) return servers.concat((await response.json()).iceServers)
  } catch {
    // Direct connections can still work during a TURN outage.
  }
  return servers
}

export class Room {
  constructor(ctx, env) {
    this.ctx = ctx
    this.env = env
  }

  socket(id) {
    return this.ctx.getWebSockets(String(id))[0]
  }

  async fetch(request) {
    const hosting = request.url.endsWith("/host")
    const servers = await iceServers(this.env)
    const host = this.socket(1)
    const pair = new WebSocketPair()
    const socket = pair[1]
    if (hosting ? this.ctx.getWebSockets().length : !host || this.ctx.getWebSockets().length >= 4) {
      socket.accept()
      socket.send(JSON.stringify({error: hosting ? "Room already exists." :
        host ? "Room full." : "Room not found. Ask for a new invite."}))
      socket.close(1000)
    } else {
      let id = 1
      if (!hosting) {
        do { id = 2 + crypto.getRandomValues(new Uint32Array(1))[0] % 2147483645 }
        while (this.socket(id))
      }
      this.ctx.acceptWebSocket(socket, [String(id)])
      socket.send(JSON.stringify({id, servers}))
      if (host) host.send(JSON.stringify({join: id}))
    }
    return new Response(null, {status: 101, webSocket: pair[0]})
  }

  webSocketMessage(socket, raw) {
    const from = Number(this.ctx.getTags(socket)[0])
    let data
    if (typeof raw === "string" && raw.length <= 16384) {
      try { data = JSON.parse(raw) } catch {}
    }
    if (!Number.isInteger(data?.to) || (from === 1) === (data.to === 1) ||
        !["offer", "answer", "ice"].includes(data.type) ||
        typeof data.value !== "string" || data.value.length > 12000 ||
        (data.type === "ice" && (typeof data.mid !== "string" || !Number.isInteger(data.line)))) {
      socket.close(1008, "Invalid signal")
      return
    }
    this.socket(data.to)?.send(JSON.stringify({from, type: data.type, value: data.value,
      mid: data.mid, line: data.line}))
  }

  webSocketClose(socket, code, reason) {
    const id = Number(this.ctx.getTags(socket)[0])
    socket.close(1000)
    if (id === 1) {
      for (const guest of this.ctx.getWebSockets()) {
        if (guest !== socket) guest.close(1000, "Host left")
      }
    } else this.socket(1)?.send(JSON.stringify({left: id}))
  }

  webSocketError(socket) {
    this.webSocketClose(socket)
  }
}
