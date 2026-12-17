#!/usr/bin/env python3
"""Schreibt Resources/de.lproj und en.lproj/Localizable.strings aus einer Liste (Schlüssel, Deutsch, Englisch)."""
import pathlib
R = pathlib.Path(__file__).resolve().parent.parent / "Resources"

X = [
 ("tab.today", "Heute", "Today"), ("tab.bible", "Bibel", "Bible"), ("tab.plans", "Pläne", "Plans"),
 ("tab.discover", "Entdecken", "Discover"), ("tab.me", "Ich", "Me"),
 ("common.cancel", "Abbrechen", "Cancel"), ("common.close", "Schließen", "Close"), ("common.done", "Fertig", "Done"),
 ("common.save", "Sichern", "Save"),
 ("action.read", "Lesen", "Read"), ("action.share", "Teilen", "Share"), ("action.note", "Notiz", "Note"),
 ("action.bookmark", "Lesezeichen", "Bookmark"), ("action.copy", "Kopieren", "Copy"),
 ("color.yellow", "Gelb", "Yellow"), ("color.green", "Grün", "Green"), ("color.blue", "Blau", "Blue"),
 ("color.pink", "Rosa", "Pink"), ("color.violet", "Violett", "Violet"), ("color.none", "Markierung entfernen", "Remove highlight"),
 ("streak.days", "%d Tage in Folge", "%d days in a row"), ("week.read", "gelesen", "read"),
 # Heute
 ("today.verse", "Tagesvers", "Verse of the day"), ("today.plan", "Heutiger Plan", "Today's plan"),
 ("today.continue", "Weiterlesen", "Continue reading"), ("today.streak.detail", "Serie", "Streak"),
 ("today.prayer.label", "Gebetsanliegen", "Prayer request"), ("today.prayer.empty", "Ein Anliegen notieren", "Write down a request"),
 ("today.noPlan", "Wähle einen Leseplan. Jeden Tag ein kleines Stück, in deinem Tempo.", "Choose a reading plan. A small part each day, at your own pace."),
 ("today.choosePlan", "Plan wählen", "Choose a plan"),
 # Lesen
 ("reader.choose", "Stelle wählen, jetzt %@", "Choose passage, now %@"),
 ("reader.font.bigger", "Schrift größer", "Larger text"), ("reader.font.smaller", "Schrift kleiner", "Smaller text"),
 ("reader.planStep", "Tag %1$d · Kapitel %2$d von %3$d", "Day %1$d · chapter %2$d of %3$d"),
 ("reader.done", "Gelesen", "Done reading"), ("reader.next", "Weiter: %@", "Next: %@"),
 ("reader.verse", "Vers %d", "Verse %d"), ("reader.verses", "%d Verse", "%d verses"),
 ("reader.verse.hint", "Antippen, um den Vers zu markieren, eine Notiz zu schreiben oder ihn zu teilen.", "Tap to highlight, add a note or share this verse."),
 ("note.field", "Deine Notiz", "Your note"),
 ("note.private", "Notizen sind privat und bleiben auf diesem iPhone.", "Notes are private and are kept on this iPhone."),
 ("picker.title", "Stelle wählen", "Choose passage"), ("picker.ot", "Altes Testament", "Old Testament"),
 ("picker.nt", "Neues Testament", "New Testament"), ("picker.recent", "Zuletzt gelesen", "Recently read"),
 ("picker.chapters", "%d Kapitel", "%d chapters"),
 ("search.title", "Suche", "Search"), ("search.placeholder", "Wort oder Satz suchen", "Search a word or phrase"),
 ("search.none", "Nichts gefunden", "Nothing found"), ("search.count", "%d Treffer", "%d results"),
 # Pläne
 ("plans.mine", "Meine Pläne", "My plans"), ("plans.discover", "Entdecken nach Themen", "Discover by topic"),
 ("plans.finished", "Abgeschlossen", "Finished"), ("plans.none", "Noch kein Plan. Wähle unten einen aus.", "No plan yet. Pick one below."),
 ("plans.days", "%d Tage", "%d days"),
 ("plan.ofDays", "%1$d von %2$d", "%1$d of %2$d"), ("plan.dayOf", "Tag %1$d von %2$d", "Day %1$d of %2$d"),
 ("plan.behind", "%d Tage im Rückstand", "%d days behind"), ("plan.catchUp", "Aufholen", "Catch up"),
 ("plan.start", "Plan beginnen", "Start plan"), ("plan.readDay", "Tag %d lesen", "Read day %d"),
 ("plan.day", "Tag %d", "Day %d"), ("plan.days", "Alle Tage", "All days"),
 ("plan.private", "Dein Fortschritt bleibt auf diesem iPhone. Kein Konto nötig.", "Your progress is kept on this iPhone. No account needed."),
 ("plan.stop", "Plan beenden", "Stop plan"), ("plan.stop.confirm", "Plan beenden? Der Fortschritt wird gelöscht.", "Stop this plan? Your progress will be deleted."),
 ("topic.start", "Anfangen", "Getting started"), ("topic.comfort", "Trost", "Comfort"), ("topic.hope", "Hoffnung", "Hope"),
 ("topic.prayer", "Gebet", "Prayer"), ("topic.book", "Ein Buch lesen", "Read a book"), ("topic.year", "Große Pläne", "Big plans"),
 ("plan.anfang5", "Erste Schritte", "First steps"),
 ("plan.anfang5.d", "Fünf bekannte Kapitel für den Anfang: wer Jesus ist, was Gnade heißt und wie Gott sorgt.", "Five well-known chapters to begin with: who Jesus is, what grace means and how God cares."),
 ("plan.trost7", "Trost in 7 Tagen", "Comfort in 7 days"),
 ("plan.trost7.d", "Ein Kapitel am Tag für schwere Zeiten, aus Psalmen, Propheten und Briefen.", "One chapter a day for hard times, from Psalms, prophets and letters."),
 ("plan.hoffnung10", "Hoffnung in 10 Tagen", "Hope in 10 days"),
 ("plan.hoffnung10.d", "Zehn Kapitel über Hoffnung, vom Psalm bis zur Offenbarung.", "Ten chapters about hope, from the Psalms to Revelation."),
 ("plan.gebet14", "Beten lernen in 14 Tagen", "Learning to pray in 14 days"),
 ("plan.gebet14.d", "Gebete der Bibel lesen: Psalmen, das Vaterunser und Gebete der ersten Christen.", "Read the prayers of the Bible: Psalms, the Lord's Prayer and prayers of the first Christians."),
 ("plan.psalmen30", "Psalmen in 30 Tagen", "Psalms in 30 days"),
 ("plan.psalmen30.d", "Alle 150 Psalmen, etwa fünf am Tag.", "All 150 Psalms, about five a day."),
 ("plan.sprueche31", "Sprüche in 31 Tagen", "Proverbs in 31 days"),
 ("plan.sprueche31.d", "Ein Kapitel Sprüche für jeden Tag des Monats.", "One chapter of Proverbs for each day of the month."),
 ("plan.markus16", "Markus in 16 Tagen", "Mark in 16 days"),
 ("plan.markus16.d", "Das kürzeste Evangelium, ein Kapitel am Tag.", "The shortest Gospel, one chapter a day."),
 ("plan.johannes21", "Johannes in 21 Tagen", "John in 21 days"),
 ("plan.johannes21.d", "Das Johannes-Evangelium, ein Kapitel am Tag.", "The Gospel of John, one chapter a day."),
 ("plan.evangelien40", "Die Evangelien in 40 Tagen", "The Gospels in 40 days"),
 ("plan.evangelien40.d", "Matthäus, Markus, Lukas und Johannes, gut zwei Kapitel am Tag.", "Matthew, Mark, Luke and John, a little over two chapters a day."),
 ("plan.nt90", "Das Neue Testament in 90 Tagen", "The New Testament in 90 days"),
 ("plan.nt90.d", "Alle 27 Bücher des Neuen Testaments, etwa drei Kapitel am Tag.", "All 27 books of the New Testament, about three chapters a day."),
 ("plan.bibel365", "Die Bibel in einem Jahr", "The Bible in one year"),
 ("plan.bibel365.d", "Von 1. Mose bis zur Offenbarung, drei bis vier Kapitel am Tag.", "From Genesis to Revelation, three to four chapters a day."),
 # Geschafft
 ("done.title", "Tag %d geschafft", "Day %d done"), ("done.planTitle", "Plan geschafft", "Plan finished"),
 ("done.sub", "%@ gelesen. Schön, dass du dabei bist.", "You read %@. Good to have you here."),
 ("done.week", "Diese Woche", "This week"), ("done.tomorrow", "Morgen: %@", "Tomorrow: %@"),
 ("done.reminder", "Erinnerung täglich um %@", "Daily reminder at %@"), ("done.noReminder", "Keine Erinnerung eingestellt", "No reminder set"),
 # Entdecken
 ("discover.topics", "Themen", "Topics"), ("discover.search", "Suche", "Search"), ("discover.prayers", "Gebete", "Prayers"),
 ("topic.verses", "%d Verse", "%d verses"),
 ("vtopic.comfort", "Trost", "Comfort"), ("vtopic.fear", "Gegen die Angst", "When afraid"), ("vtopic.hope", "Hoffnung", "Hope"),
 ("vtopic.peace", "Frieden", "Peace"), ("vtopic.thanks", "Dank", "Thanks"), ("vtopic.love", "Liebe", "Love"),
 ("prayer.placeholder", "Wofür möchtest du beten?", "What would you like to pray for?"), ("prayer.add", "Hinzufügen", "Add"),
 ("prayer.private", "Gebete sind privat und bleiben auf diesem iPhone. Antippen, wenn ein Gebet erhört ist.", "Prayers are private and are kept on this iPhone. Tap when a prayer has been answered."),
 ("prayer.open", "Offen", "Open"), ("prayer.answered", "Erhört", "Answered"),
 ("prayer.answeredOn", "erhört am %@", "answered on %@"), ("prayer.since", "seit %@", "since %@"),
 ("prayer.hint", "Antippen, um als erhört zu markieren", "Tap to mark as answered"),
 # Ich
 ("me.collection", "Meine Sammlung", "My collection"), ("me.highlights", "Markierungen", "Highlights"),
 ("me.notes", "Notizen", "Notes"), ("me.bookmarks", "Lesezeichen", "Bookmarks"), ("me.badges", "Abzeichen", "Badges"),
 ("me.settings", "Einstellungen", "Settings"), ("me.about", "Über die Texte (gemeinfrei)", "About the texts (public domain)"),
 ("me.export", "Notizen als Text teilen", "Share notes as text"),
 ("me.private", "Ohne Konto. Deine Einträge werden nur auf diesem Gerät gespeichert, nicht bei uns.", "No account. Your entries are stored only on this device, not with us."),
 ("me.empty", "Noch nichts hier. Tippe beim Lesen auf einen Vers.", "Nothing here yet. Tap a verse while reading."),
 ("me.search", "In Versen und Notizen suchen", "Search verses and notes"),
 ("settings.translation", "Übersetzung", "Translation"), ("settings.font", "Schrift", "Text size"),
 ("settings.fontSize", "Schriftgröße %d", "Text size %d"), ("settings.reminder", "Tägliche Erinnerung", "Daily reminder"),
 ("settings.reminderTime", "Uhrzeit", "Time"), ("settings.appearance", "Aussehen", "Appearance"),
 ("settings.appearance.system", "Wie das iPhone", "Like the iPhone"), ("settings.appearance.light", "Hell", "Light"),
 ("settings.appearance.dark", "Dunkel (Nachtmodus)", "Dark (night mode)"),
 ("about.footer", "Alle Übersetzungen sind gemeinfrei. Der Wortlaut ist unverändert übernommen; Fehler der Vorlage bleiben möglich.", "All translations are in the public domain. The wording is unchanged; errors in the source remain possible."),
 ("about.plans", "Lesepläne, Themen und der Tagesvers sind eigene Zusammenstellungen von Bibelstellen ohne Auslegung.", "Reading plans, topics and the verse of the day are our own selections of passages, without commentary."),
 # Bezahlseite
 ("paywall.headline", "Lucevia Plus", "Lucevia Plus"),
 ("paywall.sub", "Die ganze Bibel bleibt immer gratis. Plus schenkt dir mehr Raum für Pläne, Notizen und Gebete.", "The whole Bible is always free. Plus gives you more room for plans, notes and prayers."),
 ("paywall.b.read", "Ganze Bibel, Suche, Tagesvers", "Whole Bible, search, verse of the day"),
 ("paywall.b.plans", "Lesepläne gleichzeitig", "Reading plans at the same time"),
 ("paywall.b.notes", "Notizen zu Versen", "Notes on verses"),
 ("paywall.b.prayers", "Gebetsliste mit „erhört“", "Prayer list with “answered”"),
 ("paywall.b.export", "Notizen als Text teilen", "Share notes as text"),
 ("paywall.free", "Gratis bleiben: Bibel lesen, Suche, Tagesvers, Markieren, Lesezeichen, ein Plan und fünf Notizen.", "Always free: reading, search, verse of the day, highlights, bookmarks, one plan and five notes."),
 # Fragebogen
 ("q.welcome.title", "Jeden Tag ein Stück Bibel", "A little Bible every day"),
 ("q.welcome.sub", "Lesen, markieren, notieren. Still und privat.", "Read, highlight, take notes. Quiet and private."),
 ("q.welcome.b1", "Die ganze Bibel, auch ohne Internet", "The whole Bible, even offline"),
 ("q.welcome.b2", "Lesepläne mit Erinnerung und Aufholen", "Reading plans with reminders and catch-up"),
 ("q.welcome.b3", "Kein Konto: Notizen und Pläne bleiben auf diesem iPhone", "No account: notes and plans are kept on this iPhone"),
 ("q.experience.title", "Wie gut kennst du die Bibel?", "How well do you know the Bible?"),
 ("q.experience.new", "Ich fange gerade an", "I'm just starting"), ("q.experience.sometimes", "Ich lese ab und zu", "I read now and then"),
 ("q.experience.daily", "Ich lese regelmäßig", "I read regularly"),
 ("q.minutes.title", "Wie viel Zeit hast du am Tag?", "How much time do you have each day?"),
 ("q.minutes.5", "Etwa 5 Minuten", "About 5 minutes"), ("q.minutes.10", "Etwa 10 Minuten", "About 10 minutes"),
 ("q.minutes.20", "20 Minuten oder mehr", "20 minutes or more"),
 ("q.time.title", "Wann möchtest du lesen?", "When would you like to read?"),
 ("q.time.sub", "Wir erinnern dich einmal am Tag. Das lässt sich jederzeit ändern.", "We'll remind you once a day. You can change this any time."),
 ("q.time.morning", "Morgens", "Morning"), ("q.time.noon", "Mittags", "Midday"), ("q.time.evening", "Abends", "Evening"),
 ("q.time.none", "Ohne Erinnerung", "No reminder"),
 ("settings.language", "Sprache", "Language"), ("settings.language.system", "Wie das iPhone", "Same as iPhone"),
 ("q.finish", "Meinen Plan zeigen", "Show my plan"),
 ("first.label", "Dein erster Plan", "Your first plan"),
 ("first.privacy", "Kein Konto, keine Anmeldung. Dein Fortschritt bleibt auf diesem iPhone.", "No account, no sign-up. Your progress is kept on this iPhone."),
 ("first.start", "Mit diesem Plan beginnen", "Start with this plan"), ("first.skip", "Erst einmal umsehen", "Just look around first"),
 ("reminder.title", "Zeit für deine Bibel", "Time for your Bible"),
 ("reminder.body", "Dein heutiger Abschnitt wartet auf dich.", "Today's reading is waiting for you."),
 # Abzeichen
 ("badge.first_day", "Erster Lesetag", "First reading day"), ("badge.first_day.d", "Du hast zum ersten Mal gelesen.", "You read for the first time."),
 ("badge.streak_7", "Eine Woche", "One week"), ("badge.streak_7.d", "Sieben Tage in Folge gelesen.", "Read seven days in a row."),
 ("badge.first_plan", "Plan geschafft", "Plan finished"), ("badge.first_plan.d", "Deinen ersten Leseplan beendet.", "Finished your first reading plan."),
 ("badge.notes_10", "Gedanken gesammelt", "Thoughts collected"), ("badge.notes_10.d", "Zehn Notizen geschrieben.", "Wrote ten notes."),
 # Grundstil Laudes (Kalenderblatt, Leiste im Text, Heute fällig, Abgehaktes Kalenderblatt, Suchen und nach Buch)
 ("today.inPlan", "Heute im Plan · Tag %1$d von %2$d", "Today's plan · day %1$d of %2$d"),
 ("today.nextInPlan", "Als Nächstes · Tag %1$d von %2$d", "Up next · day %1$d of %2$d"),
 ("reader.chapter", "Kapitel %d", "Chapter %d"),
 ("plans.due", "Heute lesen", "Read today"),
 ("plans.doneToday", "Heute schon gelesen", "Already read today"),
 ("plans.dayShort", "Tag %1$d/%2$d", "Day %1$d/%2$d"),
 ("plans.open", "%1$@ · %2$d Tage offen", "%1$@ · %2$d days open"),
 ("plans.backlog", "Kein Druck: Verschieben rückt den Plan um %d Tage nach hinten, oder du liest die offenen Tage nach.", "No pressure: moving the plan pushes it back by %d days, or you can read the open days."),
 ("plans.shift", "Plan verschieben", "Move plan"),
 ("plans.readMissed", "Nachlesen", "Read missed days"),
 ("plans.new", "Neuer Plan · nach Länge", "New plan · by length"),
 ("plans.len.week", "1 Woche", "1 week"),
 ("plans.len.weeks", "2–3 Wo.", "2–3 wks"),
 ("plans.len.month", "1 Monat", "1 month"),
 ("plans.len.long", "Länger", "Longer"),
 ("done.stamp", "Gelesen", "Read"),
 ("picker.goto", "Stelle eingeben, z. B. Joh 3,16", "Type a passage, e.g. John 3:16"),
 ("picker.allBooks", "Alle Bücher", "All books"),
 ("picker.notFound", "Diese Stelle gibt es nicht. Beispiel: Psalm 23 oder Röm 8,28", "Passage not found. Example: Psalm 23 or Rom 8:28"),
 ("done.read", "Tag %1$d von %2$d gelesen", "Day %1$d of %2$d read"),
 ("done.keep", "Was möchtest du festhalten? (freiwillig)", "Anything you want to keep? (optional)"),
 ("done.keepHint", "Ein Satz für dich – bleibt auf diesem iPhone", "A sentence for yourself – stays on this iPhone"),
 ("done.saveClose", "Notiz speichern und schließen", "Save note and close"),
 ("done.reminderOn", "Einschalten", "Turn on"),
 ("me.searchAll", "Notizen und Markierungen durchsuchen", "Search notes and highlights"),
 ("me.byBook", "Nach Buch", "By book"),
 ("me.byDate", "Nach Datum", "By date"),
 ("me.byColor", "Nach Farbe", "By colour"),
 ("me.entries", "%d Einträge", "%d entries"),
 ("me.prayersValue", "%1$d · %2$d erhört", "%1$d · %2$d answered"),
 ("me.settingsDetail", "Schrift, Sprache, Nachtmodus", "Text, language, night mode"),
 ("me.aboutShort", "Über die Texte", "About the texts"),
 ("me.publicDomain", "gemeinfrei", "public domain"),
 ("me.local", "Gespeichert nur auf diesem iPhone · ohne Konto", "Saved only on this iPhone · no account"),
 # Design v2 (16.12.2026): Offenes Tagesblatt, Kalender je Plan, Die fünfte Pfeife
 ("today.ofDays", "von %d Tagen", "of %d days"),
 ("today.daysRead", "%d Tage gelesen", "%d days read"),
 ("today.dayRead", "%d Tag gelesen", "%d day read"),
 ("today.readPart", "%@ lesen", "Read %@"),
 ("today.prayerList", "Gebetsliste · %d Anliegen", "Prayer list · %d requests"),
 ("plans.calendarSub", "%1$d geschafft · als Nächstes Tag %2$d · noch %3$d", "%1$d done · next: day %2$d · %3$d to go"),
 ("plans.window", "Tage %1$d–%2$d von %3$d", "Days %1$d–%2$d of %3$d"),
 ("plans.calm", "Ausgelassene Tage bleiben einfach offen und lassen sich nachholen.", "Missed days simply stay open, and you can catch up on them later."),
 ("done.headline", "Tag %d geschafft.", "Day %d done."),
 ("done.planHeadline", "Plan geschafft.", "Plan finished."),
 ("done.isRead", "%@ ist gelesen.", "You have read %@."),
 ("done.ofDays", "%1$d von %2$d Tagen gelesen", "%1$d of %2$d days read"),
 ("done.left", "Noch %d Tage", "%d days to go"),
 ("done.left1", "Noch %d Tag", "%d day to go"),
 ("done.forTomorrow", "Für morgen", "For tomorrow"),
 ("done.since", "seit dem %@", "since %@"),
 ("done.addThought", "Gedanken notieren", "Write down a thought"),
 # Einzahl (17.12.2026): eigener Schlüssel für 1
 ("me.entries1", "%d Eintrag", "%d entry"),
 ("streak.days1", "%d Tag in Folge", "%d day in a row"),
 ("topic.verses1", "%d Vers", "%d verse"),
 ("search.count1", "%d Treffer", "%d result"),
 ("today.prayerList1", "Gebetsliste · %d Anliegen", "Prayer list · %d request"),
 ("plans.open1", "%1$@ · %2$d Tag offen", "%1$@ · %2$d day open"),
 ("plans.backlog1", "Kein Druck: Verschieben rückt den Plan um %d Tag nach hinten, oder du liest den offenen Tag nach.", "No pressure: moving the plan pushes it back by %d day, or you can read the open day."),
 # Beispieldaten
 ("demo.note", "Gott schickt nicht, um zu richten. Das will ich mir merken.", "God did not send to condemn. I want to remember that."),
 ("demo.prayer", "Für Mama: Genesung", "For Mum: recovery"),
]

# Buchnamen (Deutsch/Englisch aus Sources/Bible.swift), Schlüssel book.<Kürzel>
import re, json
_src = (R.parent / "Sources/Bible.swift").read_text(encoding="utf-8")
for code, de, en in re.findall(r'BookInfo\(code: "(\w+)", german: "([^"]+)", english: "([^"]+)"', _src):
    X.append((f"book.{code}", de, en))

NAMEN = {l: "Lucevia" for l in ("de", "en", "fr", "es", "it", "pt", "nl", "pl")}  # internationaler Name (marke/README.md)

def esc(s): return s.replace("\\", "\\\\").replace('"', '\\"')
keys = [k for k, _, _ in X]
assert len(keys) == len(set(keys)), "doppelter Schlüssel"
S = pathlib.Path(__file__).resolve().parent / "sprachen"
S.mkdir(exist_ok=True)
# Quelle für Übersetzer: Schlüssel, Deutsch, Englisch
(S / "quelle.json").write_text(json.dumps([{"key": k, "de": d, "en": e} for k, d, e in X], ensure_ascii=False, indent=1), encoding="utf-8")
texte = {"de": {k: d for k, d, _ in X}, "en": {k: e for k, _, e in X}}
for lang in ("fr", "es", "it", "pt", "nl", "pl"):
    f = S / f"{lang}.json"
    if f.exists():
        t = json.loads(f.read_text(encoding="utf-8"))
        fehlt = [k for k in keys if k not in t]
        assert not fehlt, f"{lang}: fehlende Schlüssel {fehlt[:5]}"
        texte[lang] = t
for lang, t in texte.items():
    (R / f"{lang}.lproj").mkdir(parents=True, exist_ok=True)
    (R / f"{lang}.lproj/Localizable.strings").write_text("\n".join(f'"{k}" = "{esc(t[k])}";' for k in keys) + "\n", encoding="utf-8")
    (R / f"{lang}.lproj/InfoPlist.strings").write_text(f'"CFBundleDisplayName" = "{NAMEN[lang]}";\n', encoding="utf-8")
print(len(X), "Texte,", len(texte), "Sprachen")
