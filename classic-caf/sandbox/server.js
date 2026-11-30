// classic CAF build; works with ruffle. tiny static server on port 8090 that is NOT connected to
// the live site:
// nothing here writes anywhere outside this folder, and it makes no calls to
// web-api. run it with:  node experiments/classic-caf/sandbox/server.js

const http = require('http')
const fs = require('fs')
const path = require('path')

const HERE = __dirname
const EXPERIMENT = path.join(HERE, '..')
const RUFFLE = path.join(HERE, '..', '..', '..', 'backend_2', 'web', 'ruffle')
const PORT = Number(process.env.PORT || 8090)

const types = {
  '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json',
  '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.swf': 'application/x-shockwave-flash',
  '.wasm': 'application/wasm', '.xml': 'text/xml', '.map': 'application/json'
}

// Where a URL path maps to, first match wins.
const roots = [
  { prefix: '/app/', dir: path.join(EXPERIMENT, 'app') },
  { prefix: '/host/', dir: path.join(EXPERIMENT, 'host') },
  { prefix: '/host-data/', dir: path.join(EXPERIMENT, 'host-data') },
  { prefix: '/ruffle/', dir: RUFFLE },
  { prefix: '/', dir: path.join(HERE, 'public') }
]

http.createServer((req, res) => {
  let url = decodeURIComponent(req.url.split('?')[0])
  if (url.endsWith('/')) url += 'index.html'

  for (const root of roots) {
    if (!url.startsWith(root.prefix)) continue

    const file = path.normalize(path.join(root.dir, url.slice(root.prefix.length)))
    if (!file.startsWith(root.dir)) break // never out of the folder

    if (fs.existsSync(file) && fs.statSync(file).isFile()) {
      res.writeHead(200, { 'content-type': types[path.extname(file).toLowerCase()] || 'application/octet-stream', 'cache-control': 'no-store' })
      return fs.createReadStream(file).pipe(res)
    }
  }

  res.writeHead(404)
  res.end('not found: ' + url)
}).listen(PORT, '127.0.0.1', () => console.log(`classic-caf sandbox on http://127.0.0.1:${PORT}/`))
