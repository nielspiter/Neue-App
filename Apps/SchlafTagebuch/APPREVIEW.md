# Hinweis für Apples Prüfer (App Review Notes) · Nachtbuch

Wird beim Einreichen in App Store Connect unter „App-Prüfinformationen → Hinweise“ eingefügt (Englisch, weil Apple prüft).
Stand 14.12.2026. Hürde in `koordination/HUERDEN.md` (cznay1): „Hintergrund-Ton hält die App nachts wach (Apple-Regel 2.5.4)“.

## Text (Englisch, zum Einfügen)

Nachtbuch is a manual sleep diary with a gentle alarm clock. It does not measure anything (no microphone, no motion sensors,
no HealthKit) and makes no medical claims. All data stays on the device; there is no account and no server.

Background audio (UIBackgroundModes: audio) is used only for the alarm clock:
- It starts only when the user taps "Good night" with the alarm switched on, and stops when the user taps "Get up"
  or cancels the night. With the alarm switched off ("No alarm, diary only") no audio session is started.
- During the night the app keeps an inaudible audio track playing so that it can sound the alarm at the chosen time.
  In the chosen wake-up window (10, 20 or 30 minutes) a bundled bell sound (our own recording, `morgenglocken.wav`)
  starts quietly and rises to full volume at the alarm time. This is audible content the user asked for.
- As a fallback, if the user force-quits the app, three local notifications with the same sound are scheduled
  at the alarm time (+0, +2, +4 minutes). They are removed when the night ends.

How to test: open the app, tap the large alarm time on the Night tab, set the alarm 2 minutes ahead with a
10-minute window, go back, tap the round "Good night" button in the middle of the tab bar, then "Good night".
Lock the phone. The bell starts quietly at once (inside the window) and becomes loud at the alarm time.
Tap "Get up" to stop it and fill in the morning entry.

Subscriptions (Nachtbuch Plus, 35.99 €/year, 8.99 €/month) unlock 30-day history, the notes comparison and the PDF
sleep log. Alarm, diary and 7-day history are free. Sandbox test accounts work; no login is needed.

## Deutsch (für den Inhaber)
Die App spielt nachts nur dann einen (unhörbaren) Ton im Hintergrund, wenn der Wecker an ist – sonst könnte sie morgens
nicht wecken. Ohne Wecker läuft nichts im Hintergrund. Der Weckton ist selbst erzeugt. Als Sicherung gibt es drei
Mitteilungen zur Weckzeit. Prüfweg: Wecker 2 Minuten nach vorn stellen, „Gute Nacht“, Handy sperren.
