// HTTPS-Vorschaltung für den lokalen Vermittler: Die App nimmt nur https-Adressen an.
// Leitet https://127.0.0.1:8443 an http://127.0.0.1:8787 weiter. Zertifikat erzeugt scripts/qa_hauptablauf.sh.
// Aufruf: node qa/UIAblauf/tls_vorschalt.mjs <cert.pem> <key.pem>
import https from "node:https";
import http from "node:http";
import { readFileSync } from "node:fs";

const [cert, key] = process.argv.slice(2);
https.createServer({ cert: readFileSync(cert), key: readFileSync(key) }, (req, res) => {
  const started = Date.now();
  const up = http.request({ host: "127.0.0.1", port: 8787, path: req.url, method: req.method, headers: req.headers }, (r) => {
    res.writeHead(r.statusCode ?? 502, r.headers);
    r.pipe(res);
    r.on("end", () => console.log(`${req.method} ${req.url} -> ${r.statusCode} in ${Date.now() - started} ms`));
  });
  up.on("error", (e) => { res.writeHead(502); res.end(String(e)); });
  req.pipe(up);
}).listen(8443, "127.0.0.1", () => console.log("HTTPS-Vorschaltung auf 8443"));
