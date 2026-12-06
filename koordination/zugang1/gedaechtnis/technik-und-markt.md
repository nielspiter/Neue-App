# Technik-Grundentscheidungen, Design-Maßstab, Markt (Stand der Notizen bis 4.12.)

## Technik
- KI-Anbieter: zuerst OpenAI; austauschbar (Proxy-Einstellung PROVIDER, Modell per Variable).
- Proxy: Cloudflare Worker (Gratisstufe) hält Schlüssel und Prompts, speichert nichts (OpenAI store:false). Worker-Name foto-ki-proxy.
- Daten nur lokal auf dem iPhone (SwiftData), kein Konto. Abos über StoreKit 2 direkt (kein RevenueCat).
- Bau: GitHub Actions macOS (Repo öffentlich = gratis), XcodeGen, TestFlight mit App-Store-Connect-API-Schlüssel. Keine Geheimnisse im Code.
- Dienste sind im Chrome-Profil „Apps“ angemeldet (GitHub, App Store Connect, Cloudflare, OpenAI, OpenRouter). Das private Google-Konto ist tabu.
- Xcode-27-Pflicht: ab April 2027 Upload nur mit iOS-27-SDK (Apple-Hinweis ITMS-90725).

## Design-Maßstab
- Cal AI ist das einzige Leitbild für Menü, Interaktion, Aussehen (Niels 4.12.), für GainPlate und alle Apps.
- Aber nichts darf kopiert wirken: je App 3–5 ähnliche Spitzen-Apps ansehen und einen eigenen Mittelweg bilden (Ruhe und Qualität wie Cal AI, eigene Anordnung, Diagrammform, Farben). Kein Bildschirm gleicht einer Konkurrenz-App 1:1 (Pizza-Regel, Apple 4.3).

## Markt und App-Auswahl (Branchenreport)
- Seite: https://claude.ai/artifact/UDwGQyqAw2Vqfa5o8EFvcL
- Datenweg: Cloud-Container ist für itunes.apple.com gesperrt; der eingebaute Browser auf Niels' Mac öffnet https://itunes.apple.com/us/rss/topgrossingapplications/limit=200/json und holt per fetch weitere Listen (gleiche Herkunft). Max 100 je Liste.
- TEIL 6 GILT (Niels 4.12. 13:50, dauerhaft): nur Apps OHNE Startkapital (keine Investitionen in Inhalte, Menschen, Lizenzen), vom ersten Kunden an im Plus; Kapital-Apps nur Backup. Kennzahl: Gewinn 24 Monate je Bau-Tag, gewichtet nach gemessener DE-Konkurrenz.
- Rangliste Plan (Rang 1–8): Kartenwert, Blutdruck, GainPlate, Mitschrift, Trainings-Tagebuch, Jagd, Getrennte Eltern, Fangbuch. Von 27 alten Apps: 9 Plan/fertig, 5 Funktion, 4 Backup, 9 raus.
- Start deutschsprachig, dann Wellen DACH → EN+3 → Süden → Rest. USA später nach Rechtsprüfung.
- Apple-4.3-Regel: höchstens 1 neue App je Woche, höchstens 1 Foto-KI-App je Monat.
- Wöchentliche Marktprüfung sonntags; nach ersten echten Verkaufszahlen neu rechnen.
- Gründer-Eigenangaben nicht glauben, nur Nachprüfbares mit Spanne.
