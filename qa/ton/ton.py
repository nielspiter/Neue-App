#!/usr/bin/env python3
"""Bildschirmvideo mit gesprochenem Kommentar des Inhabers: Einzelbilder + Abschrift mit Zeitmarken (nur in der CI).

Auftrag (qa/ton/auftrag.enc) ist mit dem CI-Schlüssel verschlüsselt und nennt die Quelle. Ergebnis wird mit dem
Leser-Schlüssel (qa/video/leser.pub) verschlüsselt abgelegt: qa/ton/<name>-paket.enc (tar: Bilder, zeiten.txt, abschrift.json).
"""
import io, json, os, subprocess, sys, tarfile, tempfile, urllib.request, uuid
from pathlib import Path

sys.path.insert(0, "scripts")
import qa_geheim

auftrag = json.loads(qa_geheim.decrypt(qa_geheim.ci_private(), Path("qa/ton/auftrag.enc").read_bytes()))
pub = Path("qa/video/leser.pub").read_text()


def abschrift(mp3):
    grenze = uuid.uuid4().hex
    teile = []
    for k, v in [("model", "whisper-1"), ("language", "de"), ("response_format", "verbose_json"),
                 ("timestamp_granularities[]", "segment")]:
        teile.append(f"--{grenze}\r\nContent-Disposition: form-data; name=\"{k}\"\r\n\r\n{v}\r\n".encode())
    teile.append(f"--{grenze}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"a.mp3\"\r\n"
                 f"Content-Type: audio/mpeg\r\n\r\n".encode() + mp3.read_bytes() + b"\r\n")
    teile.append(f"--{grenze}--\r\n".encode())
    req = urllib.request.Request("https://api.openai.com/v1/audio/transcriptions", data=b"".join(teile),
                                 headers={"Authorization": "Bearer " + os.environ["OPENAI_API_KEY"],
                                          "Content-Type": f"multipart/form-data; boundary={grenze}"})
    with urllib.request.urlopen(req, timeout=600) as r:
        return json.loads(r.read())


for v in auftrag["videos"]:
    tmp = Path(tempfile.mkdtemp())
    mp4 = tmp / "v.mp4"
    url = f"https://drive.usercontent.google.com/download?id={v['id']}&export=download&confirm=t"
    subprocess.run(["curl", "-sS", "-L", "--fail", "-o", str(mp4), url], check=True)
    kopf = mp4.read_bytes()[:12]
    print(v["name"], "Größe", mp4.stat().st_size)
    if mp4.stat().st_size < 5_000_000 or kopf[4:8] != b"ftyp":
        print("Download ist kein Video"); sys.exit(1)
    out = tmp / "b"; out.mkdir()
    vf = f"fps={v.get('fps', 2)},scale={v.get('breite', 500)}:-2,mpdecimate=hi=64*24:lo=64*10:frac=0.12,showinfo"
    r = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(mp4), "-vf", vf, "-vsync", "vfr", "-q:v", "6",
                        str(out / "%04d.jpg")], capture_output=True, text=True)
    zeiten = [z.split("pts_time:")[1].split()[0] for z in r.stderr.splitlines() if "pts_time:" in z]
    print("Bilder", len(list(out.glob("*.jpg"))))
    (out / "zeiten.txt").write_text("\n".join(zeiten))
    mp3 = tmp / "a.mp3"
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", str(mp4), "-vn", "-ac", "1", "-ar", "16000",
                    "-b:a", "32k", str(mp3)], check=True)
    print("Ton MB", round(mp3.stat().st_size / 1e6, 1))
    a = abschrift(mp3)
    print("Abschnitte", len(a.get("segments", [])), "Dauer", a.get("duration"))
    (out / "abschrift.json").write_text(json.dumps(a, ensure_ascii=False, indent=1))
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w") as t:
        for b in sorted(out.iterdir()):
            t.add(b, arcname=b.name)
    Path(f"qa/ton/{v['name']}-paket.enc").write_bytes(qa_geheim.encrypt(pub, buf.getvalue()))
