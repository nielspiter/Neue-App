import sys, wave, numpy as np
from faster_whisper import WhisperModel
w = wave.open(sys.argv[1]); assert w.getframerate() == 16000 and w.getnchannels() == 1
audio = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(np.float32) / 32768.0
m = WhisperModel(sys.argv[2], device="cpu", compute_type="int8")
segs, info = m.transcribe(audio, language="de", vad_filter=True)
for s in segs:
    print(f"[{int(s.start//60):02d}:{int(s.start%60):02d}] {s.text.strip()}", flush=True)
