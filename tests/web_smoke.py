"""Integration check for the local HTML/Wasm export with an isolated WebGL runtime."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import mimetypes
import os
from pathlib import Path
import subprocess
import tempfile
import threading
import unittest

ROOT = Path(__file__).resolve().parents[1]
PREFIX = "/priester-game/"
# A test-only reporter in the local copy. No hooks are shipped in index.html.
REPORTER = """
<script>
const report = message => fetch('/report', {method:'POST', body: String(message)});
const originalError = console.error;
console.error = (...args) => { originalError(...args); report('error: ' + args.join(' ')); };
window.addEventListener('error', event => report('error: ' + event.message));
window.addEventListener('unhandledrejection', event => report('error: ' + event.reason));
</script>
"""
PROBE = """
  const gl = document.querySelector('canvas').getContext('webgl2');
  let frame = 0;
  let title = '';
  function verifyFrame() {
    if (++frame < 4 || frame === 5 || frame === 6) { requestAnimationFrame(verifyFrame); return; }
    const pixel = new Uint8Array(4);
    const colors = new Set();
    for (let y = 30; y < gl.drawingBufferHeight; y += 80) {
      for (let x = 35; x < gl.drawingBufferWidth; x += 90) {
        gl.readPixels(x, y, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, pixel);
        colors.add(pixel.slice(0,3).join(','));
      }
    }
    if (frame === 4) {
      title = Array.from(colors).join('|');
      const canvas = document.querySelector('#canvas');
      const rect = canvas.getBoundingClientRect();
      // Fresh browser profile, first title button starts a new game.
      for (const type of ['mousedown', 'mouseup']) {
        canvas.dispatchEvent(new MouseEvent(type, {
          clientX: rect.left + rect.width * .12, clientY: rect.top + rect.height * .43,
          button: 0, bubbles: true
        }));
      }
      requestAnimationFrame(verifyFrame);
      return;
    }
    if (title === Array.from(colors).join('|')) report('error: unchanged title');
    report('frame: ' + colors.size);
  }
  requestAnimationFrame(verifyFrame);
"""


class WebExport(unittest.TestCase):
    def test_new_game(self):
        finished = threading.Event()
        results = []
        served = set()

        class Handler(BaseHTTPRequestHandler):
            def do_POST(self):
                if self.path != '/report':
                    self.send_error(404)
                    return
                message = self.rfile.read(int(self.headers['Content-Length'])).decode()
                results.append(message)
                self.send_response(204)
                self.end_headers()
                if message.startswith('frame:'):
                    finished.set()

            def do_GET(self):
                if self.path == PREFIX:
                    shell = (ROOT / 'index.html').read_text()
                    shell = shell.replace('width="1280" height="720"', 'width="640" height="360"')
                    self_test = shell.replace('</head>', REPORTER + '</head>')
                    data = self_test.replace("loading.style.display = 'none';",
                                             "loading.style.display = 'none';" + PROBE).encode()
                    mime = 'text/html'
                elif self.path.startswith(PREFIX):
                    path = self.path[len(PREFIX):]
                    if path not in assets:
                        self.send_error(404)
                        return
                    data = (ROOT / path).read_bytes()
                    mime = mimetypes.guess_type(path)[0] or 'application/octet-stream'
                    served.add(path)
                else:
                    self.send_error(404)
                    return
                self.send_response(200)
                self.send_header('Content-type', mime)
                self.send_header('Content-length', str(len(data)))
                self.end_headers()
                self.wfile.write(data)

        assets = {'web/' + p.name for p in (ROOT / 'web').glob('game.*')}
        assets.add('docs/screenshots/village.png')
        with ThreadingHTTPServer(('127.0.0.1', 0), Handler) as server, tempfile.TemporaryDirectory() as profile:
            threading.Thread(target=server.serve_forever, daemon=True).start()
            args = [os.environ.get('CHROMIUM', 'chromium'), '--headless',
                    '--no-first-run', '--disable-background-networking',
                    '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
                    '--user-data-dir=' + profile,
                    f'http://127.0.0.1:{server.server_port}{PREFIX}']
            with subprocess.Popen(args) as runtime:
                try:
                    for _ in range(300):
                        if finished.wait(1) or runtime.poll() is not None:
                            break
                finally:
                    runtime.terminate()
                    runtime.wait(timeout=20)
                    server.shutdown()
        self.assertTrue({'web/game.js','web/game.pck','web/game.wasm'} <= served, served)
        self.assertTrue(finished.is_set(), results)
        self.assertFalse([m for m in results if m.startswith('error:')],results)
        self.assertGreater(int(results[-1].split(':')[1]), 12)


if __name__ == '__main__':
    unittest.main()
