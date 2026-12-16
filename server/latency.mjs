import assert from "node:assert/strict"

// Impair only game data. Keep SDP and WebSocket room setup untouched.
export async function impair(page, delay) {
  await page.addInitScript(ms => {
    const send = RTCDataChannel.prototype.send
    const deadlines = new WeakMap()
    let n = 0
    RTCDataChannel.prototype.send = function(data) {
      const t = performance.now()
      const reliable = this.maxRetransmits == null && this.maxPacketLifeTime == null
      const jitter = [0, 10, -8, 15, -12, 4, -2][++n % 7]
      if (!reliable && n % 23 === 0) return
      const due = Math.max(t + ms + jitter, reliable ? deadlines.get(this) || 0 : 0)
      deadlines.set(this, due)
      const copy = ArrayBuffer.isView(data) || data instanceof ArrayBuffer ? data.slice(0) : data
      setTimeout(() => {
        if (this.readyState === "open") send.call(this, copy)
      }, due - t)
    }
    const get = HTMLCanvasElement.prototype.getContext
    HTMLCanvasElement.prototype.getContext = function(type, options) {
      return get.call(this, type, type.startsWith("webgl") ?
        {...options, preserveDrawingBuffer: true} : options)
    }
  }, delay)
}

export async function play(guest) {
  await guest.waitForTimeout(1400)
  await guest.evaluate(() => {
    const screen = document.querySelector("#canvas")
    const temp = document.createElement("canvas")
    temp.width = 640
    temp.height = 360
    const ctx = temp.getContext("2d", {willReadFrequently:true})
    window.motion = []
    window.startJump = null
    const motion = window.motion
    function sample(t) {
      if (motion !== window.motion) return
      ctx.drawImage(screen, 0, 0, 640, 360)
      const data = ctx.getImageData(0, 110, 640, 220).data
      let x = 0, y = 0, count = 0
      for (let i=0; i<data.length; i+=4) {
        if (data[i]>236 && data[i+1]<110 && data[i+2]>80 && data[i+2]<135) {
          x += (i/4)%640
          y += Math.floor(i/2560)
          count++
        }
      }
      window.motion.push([t, Math.round(2*x/count), Math.round(2*y/count)])
      if (window.motion.length<600) requestAnimationFrame(sample)
    }
    window.addEventListener("keydown", e => {
      if (["KeyD","KeyA"].includes(e.code)) window.startRun = performance.now()
      if (e.code==="Space") window.startJump ??= performance.now()
    })
    requestAnimationFrame(sample)
  })
  await guest.waitForTimeout(300)
  const direction = await guest.evaluate(() => window.motion.at(-1)[1]>640 ? 1 : -1)
  const key = direction>0 ? "KeyD" : "KeyA"
  await guest.keyboard.down(key)
  await guest.waitForTimeout(390)
  await guest.keyboard.up(key)
  await guest.waitForTimeout(350)
  await guest.keyboard.press("Space", {delay:80})
  await guest.waitForTimeout(1050)
  const {motion, startRun, startJump} = await guest.evaluate(() =>
    ({motion, startRun, startJump}))
  const run = motion.filter(([t]) => t >= startRun && t < startRun+390)
  const jump = motion.filter(([t]) => t >= startJump && t < startJump+150)
  const travel = direction*(run.at(-1)[1]-run[0][1])
  const rise = jump[0][2]-Math.min(...jump.map(p => p[2]))
  const reverse = Math.max(0,...run.slice(1).map((p,i) => direction*(run[i][1]-p[1])))
  const drop = Math.max(0,...jump.slice(1).map((p,i) => p[2]-jump[i][2]))
  const gap = Math.max(...run.slice(1).map((p,i) => p[0]-run[i][0]))
  console.log({travel, rise, reverse, drop, frames:run.length, gap})
  assert.ok(travel>=95 && rise>=55 && reverse<=5 && drop<=5 && gap<55 && run.length>=14,
    JSON.stringify({run,jump}))
  const floor = run[0][2]
  const land = motion.filter(([t]) => t>startJump+650)
  const checkPlatform = samples => {
    const height = samples.map(p=>floor-p[2])
    console.log("Landing height range",Math.min(...height),Math.max(...height))
    assert.ok(height.length>=10 && height.every(y=>y>=140 && y<=160))
  }
  checkPlatform(land)
  await guest.keyboard.press("Space",{delay:80})
  await guest.waitForTimeout(1250)
  checkPlatform(await guest.evaluate(() => window.motion.slice(-18)))
  await guest.keyboard.down("KeyS")
  await guest.waitForTimeout(120)
  await guest.keyboard.press("Space",{delay:80})
  await guest.keyboard.up("KeyS")
  await guest.waitForTimeout(850)
  const bottom = await guest.evaluate(() => window.motion.at(-1)[2])
  assert.ok(Math.abs(bottom-floor)<8, "Intentional drop should reach lower floor")
}
