import { readFileSync, writeFileSync } from "node:fs"
import { inflateRawSync } from "node:zlib"
import { createHash } from "node:crypto"
import assert from "node:assert/strict"

const entry = readFileSync(process.argv[2])
assert.equal(entry.readUInt32LE(0), 0x04034b50)
const nameEnd = 30 + entry.readUInt16LE(26)
assert.equal(entry.toString("utf8", 30, nameEnd), "templates/web_nothreads_release.zip")
const payload = entry.subarray(nameEnd + entry.readUInt16LE(28))
const template = inflateRawSync(payload, {maxOutputLength: 10000000})
assert.equal(createHash("sha256").update(template).digest("hex"),
  "db4f4b1b66353f7e33e0f190dc2e608e50970a1995e8ad9628e8d2852e57105a")
writeFileSync(process.argv[3], template)
