# Blattkunde: bestanden (0 schwer / 0 mittel / 0 klein)
Unterschied a0c5bae9f → a71eb6fc6.
- FM1 erfüllt: eine Frage im Einstieg (Haushalt), die Orte freiwillig im Profil. Alte Antworten gelten weiter, ein Update mitten im Fragebogen landet auf der Haushaltsfrage. Datenschutzseite angepasst.
- FM2 erfüllt: ohne Dienst und ohne Gratis-Zähler, kein Gießabstand vorgewählt, kein Herbarbeleg, Erinnerung geht.
- FM3 nicht gebaut (braucht den Inhaber).

**Darf eine nicht bestimmte Pflanze irgendwo als harmlos erscheinen?** Nein, keine solche Stelle gefunden:
- Einzelseite: „Nicht bestimmt. Ob diese Pflanze giftig ist …, weiß die App nicht“ steht ganz oben, kein Giftband, keine Pflegeangaben.
- Filter „giftig oder unbekannt“: Sie wird mitgezeigt (`Sources/Garden.swift:516`). Vorher fielen Pflanzen ohne Bestimmung heraus.
- Profil: zählt als „unbekannte Giftigkeit“ (`Garden.swift:606-617`), „nichts als giftig bekannt“ kommt dann nicht; Kacheln und Liste je Mitglied ebenso (`Sources/Views/ProfileScreen.swift:164,197`).
- Gartenkachel: zeigt für keine Pflanze eine Einstufung, auch nicht für giftige. Herbar und Etikett schließen sie aus.
- `testOwnPlantIsNeverCountedAsHarmless` prüft Filter und Profil für Kind, Hund und Katze.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht. Texte in 8 Sprachen gelesen, `check_strings.py` ohne Fehler.
