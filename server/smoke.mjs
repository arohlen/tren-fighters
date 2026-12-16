import assert from "node:assert/strict"
import { chromium } from "playwright-core"
import { impair, play } from "./latency.mjs"
const delay = Number(process.env.DELAY_MS || 0)

const base = process.env.GAME_ORIGIN || "http://127.0.0.1:8793"
const browser = await chromium.launch({channel: "chrome", headless: true})
const errors = []
async function open(url) {
  const page = await browser.newPage({
    viewport: {width: 1280, height: 720},
    permissions: ["clipboard-read", "clipboard-write"]
  })
  page.on("pageerror", e => errors.push(e.message))
  page.on("console", m => {
    if (m.type() === "error") {
      errors.push(m.text())
      console.error(m.text().slice(0,200))
    }
  })
  if (delay) await impair(page,delay)
  await page.goto(url)
  await page.waitForSelector("#status", {state: "hidden"})
  await page.waitForSelector(url===base ? 'body[data-menu="title"]' : 'body[data-menu="join"]',{state:"attached"})
  await page.waitForTimeout(350)
  return page
}

try {
  const host = await open(base)
  await host.mouse.click(180, 331)
  await host.waitForSelector('body[data-menu="host"]',{state:"attached"})
  await host.waitForTimeout(200)
  if (delay) {
    // Keep only Rooftops, whose first one-way platforms are 150 px high.
    await host.mouse.click(965,255)
    await host.waitForTimeout(250)
    for (const key of ["ArrowUp","Enter","ArrowUp","Enter","ArrowUp","Enter","ArrowUp","Enter","Escape"]) {
      await host.keyboard.press(key,{delay:50})
    }
    await host.waitForTimeout(200)
  }
  await host.mouse.click(835, 561)
  await host.waitForFunction(() => document.title.includes("Lobby (1/4)"))
  await host.mouse.click(770, 164)
  const link = await host.evaluate(() => navigator.clipboard.readText())
  assert.equal(new URL(link).origin, base)
  assert.match(new URL(link).search, /^\?room=[a-f0-9]{12}$/)
  const code = new URL(link).searchParams.get("room")
  const duplicate = await host.evaluate(room => new Promise((resolve, reject) => {
    const url = location.origin.replace(/^http/, "ws")
    const socket = new WebSocket(url + "/room/" + room + "/host")
    socket.onmessage = event => resolve(JSON.parse(event.data).error)
    socket.onerror = () => reject(new Error("Room check failed"))
  }), code)
  assert.equal(duplicate, "Room already exists.")
  const guest = await open(link)
  await guest.mouse.click(1040, 240)
  await guest.waitForFunction(() => document.title.includes("Lobby (2/4)"),null,{timeout:15000})
  if (delay) await play(guest)
  for (const page of [host, guest]) {
    await page.waitForFunction(() => document.title.includes("Lobby (2/4)"))
    await page.mouse.click(1140, 165)
  }
  await host.waitForTimeout(750)
  await host.mouse.click(970, 165)
  await guest.waitForFunction(() => document.title.startsWith("Match"))
  await guest.waitForTimeout(3800)
  if (delay) await play(guest)
  for (const [page,key] of [[guest,"KeyA"],[host,"KeyD"]]) {
    await page.keyboard.down(key)
    await page.keyboard.press("Space", {delay:80})
    await page.waitForTimeout(300)
    await page.keyboard.up(key)
    await page.keyboard.press("KeyF", {delay:90})
  }
  await host.close()
  await guest.waitForSelector('body[data-menu="title"]',{state:"attached"})
  assert.deepEqual(errors, [])
  console.log("PASS invite, lobby, ready, match and host disconnect")
} finally {
  await browser.close()
}
