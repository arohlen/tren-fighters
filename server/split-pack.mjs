// Keep the generated pack within the same static asset limit as the engine.
// Godot accepts an ArrayBuffer as a preload, so no worker routing is needed.
import { readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { createHash } from 'node:crypto'
import assert from 'node:assert/strict'

const directory = process.argv[2]
const pack = readFileSync(join(directory, 'index.pck'))
const chunk = 16 * 1024 * 1024
if (pack.length > chunk) {
  const page = join(directory, 'index.html')
  const html = readFileSync(page, 'utf8')
  const marker = 'const engine = new Engine(GODOT_CONFIG);'
  assert(html.includes(marker), 'Review the Godot web shell before splitting packs')
  const parts = []
  for (let offset = 0; offset < pack.length; offset += chunk) {
    const data = pack.subarray(offset, offset + chunk)
    const hash = createHash('sha256').update(data).digest('hex').slice(0, 16)
    const name = offset ? 'index.' + hash + '.pck' : 'index.pck'
    parts.push({ name, offset, length: data.length })
    writeFileSync(join(directory, name), data)
  }
  writeFileSync(page, html.replace(marker, marker + '\n' +
    '(' + installPack.toString() + ')(engine,' + JSON.stringify(parts) + ',' + pack.length + ');'))
  console.log('Split pack into', parts.length, 'files')
}

function installPack(engine, parts, size) {
  const preload = engine.preloadFile.bind(engine)
  engine.preloadFile = async (file, path) => {
    if (file !== 'index.pck') return preload(file, path)
    const bytes = new Uint8Array(size)
    await Promise.all(parts.map(async ({ name, offset, length }) => {
      const response = await fetch(name)
      if (!response.ok) throw new Error('Missing game data ' + name)
      const buffer = await response.arrayBuffer()
      if (buffer.byteLength !== length) throw new Error('Incomplete game data ' + name)
      bytes.set(new Uint8Array(buffer), offset)
    }))
    return preload(bytes.buffer, path)
  }
}
