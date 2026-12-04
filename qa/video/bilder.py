#!/usr/bin/env python3
"""Zerlegt ein Bildschirmvideo lückenlos in Einzelbilder (nur in der CI).

Der Auftrag (qa/video/auftrag.enc) ist mit dem CI-Schlüssel verschlüsselt und nennt die Quelle; sie steht
nie offen im Repo. Die Bilder werden mit dem Leser-Schlüssel (qa/video/leser.pub) verschlüsselt abgelegt,
weil fremde App-Oberflächen nicht offen im öffentlichen Repo liegen dürfen.
"""
import io, json, os, subprocess, sys, tarfile, tempfile
from pathlib import Path

sys.path.insert(0, "scripts")
import qa_geheim

auftrag = json.loads(qa_geheim.decrypt(qa_geheim.ci_private(), Path("qa/video/auftrag.enc").read_bytes()))
pub = Path("qa/video/leser.pub").read_text()
for v in auftrag["videos"]:
    tmp = Path(tempfile.mkdtemp())
    mp4 = tmp / "v.mp4"
    url = f"https://drive.usercontent.google.com/download?id={v['id']}&export=download&confirm=t"
    subprocess.run(["curl", "-sS", "-L", "--fail", "-o", str(mp4), url], check=True)
    groesse = mp4.stat().st_size
    kopf = mp4.read_bytes()[:12]
    print(v["name"], "Größe", groesse, "Kopf", kopf[4:8])
    if groesse < 5_000_000 or kopf[4:8] != b"ftyp":
        print("Download ist kein Video"); sys.exit(1)
    out = tmp / "b"; out.mkdir()
    if v.get("fenster"):
        # Dichte Bildfolgen über einzelne Übergänge: [[Startsekunde, Dauer], ...]
        for nr, (start, dauer) in enumerate(v["fenster"], 1):
            subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-ss", str(start), "-t", str(dauer), "-i", str(mp4),
                            "-vf", f"fps={v.get('fps', 8)},scale={v.get('breite', 400)}:-2", "-q:v", str(v.get("q", 6)),
                            str(out / f"w{nr:02d}_s{int(start):04d}_%03d.jpg")], check=True)
        print("Bilder", len(list(out.glob("*.jpg"))))
    else:
        vf = f"fps={v.get('fps', 2)},scale={v.get('breite', 500)}:-2,mpdecimate=hi=64*{v.get('hi', 24)}:lo=64*{v.get('lo', 10)}:frac={v.get('frac', 0.12)},showinfo"
        r = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(mp4), "-vf", vf, "-vsync", "vfr", "-q:v", str(v.get("q", 6)),
                            str(out / "%04d.jpg")], capture_output=True, text=True)
        zeiten = [z.split("pts_time:")[1].split()[0] for z in r.stderr.splitlines() if "pts_time:" in z]
        bilder = sorted(out.glob("*.jpg"))
        print("Bilder", len(bilder), "Zeiten", len(zeiten))
        if not bilder:
            print(r.stderr[-2000:]); sys.exit(1)
        (out / "zeiten.txt").write_text("\n".join(zeiten))
    if v.get("ton"):
        # Abschrift des gesprochenen Kommentars mit Zeitmarken (OpenAI whisper-1, etwa 0,006 $ je Minute).
        # Liegt nur verschlüsselt im Paket (ton.txt), nie offen im Repo.
        mp3 = tmp / "ton.mp3"
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", str(mp4), "-vn", "-ac", "1", "-ar", "16000",
                        "-b:a", "32k", str(mp3)], check=True)
        dauer = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(mp3)],
                                     capture_output=True, text=True, check=True).stdout.strip() or 0)
        print("Ton Minuten", round(dauer / 60, 1), "MB", round(mp3.stat().st_size / 1e6, 1), "Kosten ca. $", round(dauer / 60 * 0.006, 3))
        if dauer > 20 * 60 or mp3.stat().st_size > 24_000_000:
            print("Ton zu lang für einen Aufruf, übersprungen")
        else:
            r = subprocess.run(["curl", "-sS", "--fail-with-body", "https://api.openai.com/v1/audio/transcriptions",
                                "-H", f"Authorization: Bearer {os.environ['OPENAI_API_KEY']}",
                                "-F", f"file=@{mp3}", "-F", "model=whisper-1", "-F", "language=de",
                                "-F", "response_format=verbose_json", "-F", "timestamp_granularities[]=segment"],
                               capture_output=True, text=True)
            if r.returncode != 0:
                print("Abschrift gescheitert", r.stdout[-500:]); sys.exit(1)
            seg = json.loads(r.stdout).get("segments", [])
            zeilen = [f"[{int(x['start'])//60:02d}:{int(x['start'])%60:02d}-{int(x['end'])//60:02d}:{int(x['end'])%60:02d}] {x['text'].strip()}" for x in seg]
            (out / "ton.txt").write_text("\n".join(zeilen) + "\n")
            print("Abschnitte", len(zeilen))
            with open("docs/qualitaet/kosten.md", "a", encoding="utf-8") as f:
                f.write(f"| Ton-Abschrift {v['name']} | whisper-1 | {round(dauer/60,1)} Min | ca. {round(dauer/60*0.006,3)} $ |\n")
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w") as t:
        for b in sorted(out.iterdir()):
            t.add(b, arcname=b.name)
    roh = buf.getvalue()
    print("Paket MB", round(len(roh) / 1e6, 1))
    Path(f"qa/video/{v['name']}-bilder.enc").write_bytes(qa_geheim.encrypt(pub, roh))
