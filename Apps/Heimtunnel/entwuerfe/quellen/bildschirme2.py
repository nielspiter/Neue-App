# Sammelt die Bildschirm-Entwürfe Fassung 2 aus s_<key>.py. Variante 1 = Marktführer-Nachzeichnung (aus Fassung 1), 2–5 = eigene leichte Varianten.
import importlib, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from basis import marktfuehrer  # noqa: E402

ORDER = [("Start", "Start (Verbinden)"), ("WLAN", "WLAN-Prüfung"), ("Zuhause", "Meine Zuhause"), ("Einrichten", "Einrichten (QR/FRITZ!Box)"),
         ("Tagebuch", "Tagebuch"), ("Profil", "Ich (Einstellungen)"), ("Bezahlen", "Bezahlseite (Homevia Plus)")]
S = {}
for key, _ in ORDER:
    try:
        mod = importlib.import_module("s_" + key.lower())
        S[key] = [marktfuehrer(key)] + mod.VARIANTEN
    except ModuleNotFoundError:
        S[key] = [marktfuehrer(key)]
