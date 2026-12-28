# Zeilenweise: bestanden (0 schwer / 0 mittel / 0 klein)
Unterschied f9a52cc4e → 864281cc0.
- FM1 erfüllt: Bis zu vier Seiten werden auf dem iPhone zu Bildern, dann Rückfrage, dann derselbe Ablauf wie bei Fotos (Zustimmung, Foto-Prüfung, Zählung). Bei längeren PDF steht die Zahl der gelesenen Seiten da; defekte oder geschützte werden abgelehnt, ohne etwas zu senden. Der Eingang ist auch ohne Kamera-Erlaubnis da. Datenschutzseite angepasst.
- FM2 erfüllt: sucht in Abschrift, heutiger Schreibweise, Übersetzungen, Namen und Orten, mit eigenen Änderungen, ohne Groß/Klein und Akzente.
- Tests prüfen die Wirkung. Offen am Gerät: Rückfrage nach der Dateiauswahl (wartet fest 0,5 Sekunden).

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht. Texte in 8 Sprachen gelesen, `check_strings.py` ohne Fehler.
