# Hinweis für Apples Prüfer (App Review Notes) · NotaVolta (Ordner Notenpult)

Wird beim Einreichen in App Store Connect unter „App-Prüfinformationen → Hinweise“ eingefügt (Englisch, weil Apple prüft).
Stand 18.12.2026 (Name NotaVolta, Wochen-Fahrplan). Begründet den eigenen Nutzen (Regel 4.3) und die Zugriffe auf Kamera und Mikrofon.

## Text (Englisch, zum Einfügen)

NotaVolta is a practice companion for the sheet music people already have on their music stand: pieces from their
lessons, orchestra, band or choir, for any instrument or voice. It is not a course and has no song library; it does not
teach its own content and does not replicate apps like Simply Piano or Yousician. The niche is "practise your own
sheet music, any instrument".

What it does:
- The user photographs up to four pages of a piece. The photos are sent (after an in-app consent screen naming the AI
  provider) through our relay to the AI service, together with instrument, level and an optional sentence, the language, the
  country and a random ID; it returns only features: title, composer, key, time signature,
  tempo marking, number of bars, tricky bars and a suggested split into practice sections. The notes themselves are never
  transcribed or returned. Our relay stores nothing; the AI service may keep requests briefly. Straightening and
  cropping the photo happens on the device.
- A piece can also be added by hand (title, bars, tempo) without a photo and without a connection; sections can be split,
  joined, renamed and moved on the device.
- Each section gets an on-device "tempo ladder": start slowly; after the user taps "Clean" the built-in metronome goes
  4 bpm faster up to the goal tempo; after two "Again" in a row it goes 4 bpm slower. This rule runs on the device.
  The app does not listen to or judge the playing; the user decides.
- Built-in metronome (generated click, accent on beat 1, tap tempo), chromatic tuner (pitch detection on the device,
  adjustable concert pitch), recording of a run-through for comparison, practice diary with teacher notes, and a plan
  to a performance date (weekly goal tempo per section plus a buffer week; day by day when less than two weeks remain).

Permissions:
- Camera: only to photograph sheet music.
- Microphone: for the tuner (analysed on the device, nothing recorded or sent) and, only when the user taps
  "Record" on the practice page, to save a recording as a file on the device. Recordings are never uploaded.

How to test: an example piece ("Etude in C", our own composition) is on the "Stand" tab from the first
launch. Tap "Practise bars 1–8", then "Start", play, "Stop" and "Clean", a few times, and watch the tempo ladder and metronome speed up. The tuner
and metronome are on the "Tools" tab; the tuner also opens from "Tune" on the practice page. Only the practice page and the full sheet turn to landscape; everything else stays upright. To try the photo analysis, open "Pieces", tap "New piece" and photograph any printed
sheet music. One analysis and one piece are free.

Background audio is used for exactly two things the user has started: the metronome keeps clicking when the screen is locked
while the user plays an instrument, and a recording of a run-through the user has started keeps running until it is stopped.
The tuner releases the microphone as soon as the app goes to the background.

Subscriptions (NotaVolta Plus, yearly with a 7-day free trial, and monthly) unlock unlimited pieces, the performance plan and
comparing earlier recordings. Metronome, tuner and diary are always free. No login is needed; sandbox accounts work.

## Deutsch (für den Inhaber)
NotaVolta ist kein Kurs wie Simply Piano, sondern hilft beim Üben der eigenen Noten, für jedes Instrument. Kamera nur fürs
Notenblatt; Mikrofon fürs Stimmgerät (bleibt auf dem Gerät) und für Aufnahmen, die nur auf Knopfdruck entstehen und das
iPhone nie verlassen. Prüfweg: Beispielstück auf dem Pult, „Takte 1–8 üben“, dann ein paarmal „Start“, „Stopp“ und „Sauber“.
Im Hintergrund laufen nur das Metronom und eine bewusst gestartete Aufnahme weiter; das Stimmgerät lässt das Mikrofon los.
