// TownForge three.js mode: film a three.js scene frame by frame in headless Chrome (GPU) and stream the frames
// into ffmpeg. Called by `python pipeline/tf.py three ...` (which fills in the tool paths); usable directly:
//
//   node pipeline/three/render.mjs --scene library/three/scenes/level_crossing.js --out out.mp4 --seconds 6
//   node pipeline/three/render.mjs --scene ... --out still.png --still 2.5
//   node pipeline/three/render.mjs --scene ... --out sheet.png --times 0,2,4,6
//
// Frames are rendered at the look's internal size (pixel looks: width/pixel) and scaled to --width x --height
// by ffmpeg (nearest neighbour for pixel looks, so the pixels stay crisp).

import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { spawn } from "node:child_process";
import { fileURLToPath } from "node:url";
import puppeteer from "puppeteer-core";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, "..", "..");

function parseArgs(argv) {
  const a = { width: 1080, height: 1920, fps: 30, seconds: null, t0: 0, seed: 1, params: "{}", look: null,
              ffmpeg: "ffmpeg", vcodec: "libx264|-preset|medium|-crf|17", chrome: null, still: null, times: null };
  for (let i = 0; i < argv.length; i++) {
    const k = argv[i];
    if (!k.startsWith("--")) throw new Error(`unexpected argument '${k}'`);
    const key = k.slice(2);
    if (!(key in a) && !["scene", "out"].includes(key)) throw new Error(`unknown option --${key}`);
    a[key] = argv[++i];
  }
  if (!a.scene || !a.out) throw new Error("need --scene FILE and --out FILE");
  for (const k of ["width", "height", "fps", "t0", "seed"]) a[k] = Number(a[k]);
  if (a.seconds !== null) a.seconds = Number(a.seconds);
  if (a.still !== null) a.still = Number(a.still);
  a.params = JSON.parse(a.params);
  if (a.look && a.look.trim().startsWith("{")) a.look = JSON.parse(a.look);
  return a;
}

const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".json": "application/json",
               ".glb": "model/gltf-binary", ".gltf": "model/gltf+json", ".bin": "application/octet-stream",
               ".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp",
               ".hdr": "application/octet-stream", ".ktx2": "image/ktx2", ".wasm": "application/wasm" };

function serve() {
  // Static files from the repository root, localhost only.
  const server = http.createServer((req, res) => {
    const rel = decodeURIComponent(new URL(req.url, "http://x").pathname);
    const file = path.resolve(ROOT, "." + rel);
    if (!file.startsWith(ROOT) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) {
      res.writeHead(404); res.end("not found: " + rel); return;
    }
    res.writeHead(200, { "Content-Type": MIME[path.extname(file).toLowerCase()] || "application/octet-stream" });
    fs.createReadStream(file).pipe(res);
  });
  return new Promise((ok) => server.listen(0, "127.0.0.1", () => ok(server)));
}

function findChrome(given) {
  const c = [given, process.env.TOWNFORGE_CHROME,
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "/usr/bin/google-chrome", "/usr/bin/chromium", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"];
  for (const p of c) if (p && fs.existsSync(p)) return p;
  throw new Error("no Chrome/Edge found: set \"chrome\" in config.local.json");
}

function ffmpegFor(a, info, n) {
  const [rw, rh] = info.size;
  const scale = info.pixel > 0 ? `scale=${a.width}:${a.height}:flags=neighbor` : (rw !== a.width || rh !== a.height ? `scale=${a.width}:${a.height}:flags=lanczos` : "null");
  const input = ["-y", "-loglevel", "error", "-f", "image2pipe", "-c:v", "png", "-framerate", String(a.fps), "-i", "-"];
  if (a.out.toLowerCase().endsWith(".png")) {
    if (n === 1) return [...input, "-vf", scale, "-pix_fmt", "rgb24", "-frames:v", "1", a.out];
    const cols = Math.min(n, 6), rows = Math.ceil(n / cols);
    const tw = Math.round(a.width / 4), th = Math.round(a.height / 4);
    const flags = info.pixel > 0 ? "neighbor" : "lanczos";
    return [...input, "-vf", `scale=${tw}:${th}:flags=${flags},tile=${cols}x${rows}:padding=4:color=white`, "-pix_fmt", "rgb24", "-frames:v", "1", a.out];
  }
  return [...input, "-vf", scale, ...a.vcodec.split("|"), "-pix_fmt", "yuv420p", "-r", String(a.fps), "-movflags", "+faststart", a.out];
}

async function main() {
  const a = parseArgs(process.argv.slice(2));
  const sceneFile = path.resolve(ROOT, a.scene);
  if (!sceneFile.startsWith(ROOT) || !fs.existsSync(sceneFile)) throw new Error(`scene not found inside the repo: ${a.scene}`);
  fs.mkdirSync(path.dirname(path.resolve(a.out)), { recursive: true });
  const server = await serve();
  const origin = `http://127.0.0.1:${server.address().port}`;
  const sceneUrl = origin + "/" + path.relative(ROOT, sceneFile).split(path.sep).join("/");
  const browser = await puppeteer.launch({
    executablePath: findChrome(a.chrome),
    headless: true,
    args: ["--use-angle=d3d11", "--enable-gpu", "--force_high_performance_gpu", "--ignore-gpu-blocklist", "--enable-unsafe-webgpu",
           "--disable-gpu-sandbox", "--no-first-run", "--disable-extensions", "--mute-audio"],
    protocolTimeout: 600000,
  });
  let failed = null;
  try {
    const page = await browser.newPage();
    page.on("pageerror", (e) => { failed = failed || e; console.error("[three] page error:", e.message); });
    page.on("console", (m) => { if (["error", "warning"].includes(m.type())) console.error(`[three] ${m.type()}: ${m.text()}`); });
    page.on("requestfailed", (r) => console.error(`[three] failed to load ${r.url()}`));
    page.on("response", (r) => { if (r.status() >= 400) console.error(`[three] ${r.status()} ${r.url()}`); });
    await page.setViewport({ width: 64, height: 64 });
    await page.goto(origin + "/pipeline/three/runtime/page.html", { waitUntil: "load" });
    await page.waitForFunction("window.__tfLoaded === true", { timeout: 30000 });
    const info = await page.evaluate((o) => window.__tfBoot(o), {
      sceneUrl, width: a.width, height: a.height, seed: a.seed, params: a.params, look: a.look });
    if (failed) throw failed;
    if (/swiftshader|llvmpipe|software/i.test(info.gpu)) console.error(`[three] WARNING: software WebGL (${info.gpu}); frames will be slow`);
    console.log(`[three] ${path.basename(a.scene)}: look ${info.look}, render ${info.size[0]}x${info.size[1]} -> ${a.width}x${a.height}, GPU ${info.gpu}`);

    let times;
    if (a.still !== null) times = [a.still];
    else if (a.times) times = a.times.split(",").map(Number);
    else {
      const secs = a.seconds ?? info.seconds;
      if (!secs) throw new Error("no length: pass --seconds or set meta.seconds in the scene");
      const n = Math.max(1, Math.round(secs * a.fps));
      times = Array.from({ length: n }, (_, i) => a.t0 + i / a.fps);
    }
    const ff = spawn(a.ffmpeg, ffmpegFor(a, info, times.length), { stdio: ["pipe", "inherit", "inherit"] });
    const ffDone = new Promise((ok, no) => ff.on("close", (c) => (c === 0 ? ok() : no(new Error(`ffmpeg exited ${c}`)))));
    const t0 = Date.now();
    for (let i = 0; i < times.length; i++) {
      const url = await page.evaluate((t, i) => window.__tf.frame(t, i), times[i], i);
      if (failed) throw failed;
      const buf = Buffer.from(url.slice(url.indexOf(",") + 1), "base64");
      if (!ff.stdin.write(buf)) await new Promise((ok) => ff.stdin.once("drain", ok));
      if (times.length > 30 && (i + 1) % 60 === 0) {
        const fps = (i + 1) / ((Date.now() - t0) / 1000);
        console.log(`[three]   frame ${i + 1}/${times.length} (${fps.toFixed(1)} fps)`);
      }
    }
    ff.stdin.end();
    await ffDone;
    console.log(`[three] ${times.length} frame${times.length > 1 ? "s" : ""} in ${((Date.now() - t0) / 1000).toFixed(1)} s -> ${a.out}`);
  } finally {
    await browser.close();
    server.close();
  }
}

main().catch((e) => { console.error("[three] ERROR:", e.message || e); process.exit(1); });
