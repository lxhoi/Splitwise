// Re-creates assets/after/*.png from the prototype. Usage: node docs/shots.mjs
// Needs Node 22+ and Google Chrome (set CHROME to use another path).
import { spawn } from "node:child_process";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));
const bin = process.env.CHROME || "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
const chrome = spawn(bin, ["--headless=new", "--remote-debugging-port=0", "--user-data-dir=" + mkdtempSync(tmpdir() + "/shots-"), "about:blank"]);
const base = await new Promise((ok) => chrome.stderr.on("data", (d) => { const m = /ws:\/\/([^/]+)/.exec(d); if (m) ok("http://" + m[1]); }));

for (const state of ["home", "expanded", "people", "settle", "original", "add", "done"]) {
  const url = new URL("../prototype/index.html", import.meta.url) + "#" + state;
  const page = await (await fetch(`${base}/json/new?about:blank`, { method: "PUT" })).json();
  const ws = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((ok) => (ws.onopen = ok));
  let id = 0;
  const send = (method, params = {}) => new Promise((ok) => {
    const n = ++id;
    ws.addEventListener("message", (m) => { const d = JSON.parse(m.data); if (d.id === n) ok(d.result); });
    ws.send(JSON.stringify({ id: n, method, params }));
  });
  await send("Emulation.setDeviceMetricsOverride", { width: 393, height: 852, deviceScaleFactor: 2, mobile: true });
  await send("Page.navigate", { url });
  await new Promise((ok) => setTimeout(ok, 900));
  const { data } = await send("Page.captureScreenshot", { format: "png" });
  writeFileSync(`${root}assets/after/${state}.png`, Buffer.from(data, "base64"));
  ws.close();
}
chrome.kill();
