// Builds host.swf: writes an empty Flash 8 movie, then imports src/scripts with FFDec.
const fs = require('fs')
const path = require('path')
const { execFileSync } = require('child_process')

const HERE = __dirname
const FFDEC = process.env.FFDEC || 'C:/Program Files (x86)/FFDec/ffdec-cli.exe'

const w = 1024 * 20, h = 768 * 20
let bits = '10001'
for (const v of [0, w, 0, h]) bits += v.toString(2).padStart(17, '0')
while (bits.length % 8) bits += '0'
const rect = Buffer.from(bits.match(/.{8}/g).map(b => parseInt(b, 2)))

const tag = (code, body) => {
  const head = Buffer.alloc(2)
  head.writeUInt16LE((code << 6) | body.length)
  return Buffer.concat([head, body])
}
const body = Buffer.concat([
  rect, Buffer.from([0x00, 0x18, 1, 0]),
  tag(9, Buffer.from([0x0b, 0x10, 0x20])),
  tag(12, Buffer.from([0])),
  tag(1, Buffer.alloc(0)),
  tag(0, Buffer.alloc(0))
])
const head = Buffer.alloc(8)
head.write('FWS', 0)
head[3] = 8
head.writeUInt32LE(8 + body.length, 4)
fs.writeFileSync(path.join(HERE, 'blank.swf'), Buffer.concat([head, body]))

execFileSync(FFDEC, ['-importScript', path.join(HERE, 'blank.swf'), path.join(HERE, 'host.swf'), path.join(HERE, 'src')], { stdio: 'inherit' })
console.log('built host.swf')
