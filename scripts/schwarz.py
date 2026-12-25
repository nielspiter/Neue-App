"""Schwarze Kacheln im Foto des kleinen Simulators (Grafikfehler): Ausgang 0 = vorhanden."""
import struct, subprocess, sys, tempfile, os
p = os.path.join(tempfile.mkdtemp(), "x.bmp")
subprocess.run(["sips", "-s", "format", "bmp", "-Z", "300", sys.argv[1], "--out", p], stdout=subprocess.DEVNULL, check=True)
b = open(p, "rb").read()
off, = struct.unpack_from("<I", b, 10); w, h = struct.unpack_from("<ii", b, 18); bits, = struct.unpack_from("<H", b, 28)
n = bits // 8; row = (w * n + 3) // 4 * 4
black = sum(1 for y in range(abs(h)) for x in range(w) if sorted(b[off + y * row + x * n:off + y * row + x * n + n])[2] < 4)
print("schwarz", round(100 * black / (w * abs(h)), 2), "%")
sys.exit(0 if black > 0.01 * w * abs(h) else 1)
