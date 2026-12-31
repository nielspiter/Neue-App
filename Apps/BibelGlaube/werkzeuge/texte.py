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
 ("color.turquoise", "Türkis", "Turquoise"), ("color.green", "Grün", "Green"), ("color.blue", "Blau", "Blue"),
 ("color.pink", "Rosa", "Pink"), ("color.violet", "Violett", "Violet"), ("color.none", "Markierung entfernen", "Remove highlight"),
 ("streak.days", "%d Tage in Folge", "%d days in a row"), ("week.read", "gelesen", "read"),
 # Heute
 ("today.verse", "Tagesvers", "Verse of the day"), 
 ("today.noPlan", "Wähle einen Leseplan. Jeden Tag ein kleines Stück, in deinem Tempo.", "Choose a reading plan. A small part each day, at your own pace."),
 ("today.choosePlan", "Plan wählen", "Choose a plan"),
 # Lesen
 ("reader.choose", "Stelle wählen, jetzt %@", "Choose passage, now %@"),
 ("reader.font.bigger", "Schrift größer", "Larger text"), ("reader.font.smaller", "Schrift kleiner", "Smaller text"),
 ("reader.next", "Weiter: %@", "Next: %@"), ("reader.verses", "%d Verse", "%d verses"),
 ("reader.verse.hint", "Antippen, um den Vers zu markieren, eine Notiz zu schreiben oder ihn zu teilen.", "Tap to highlight, add a note or share this verse."),
 ("note.field", "Deine Notiz", "Your note"),
 ("note.private", "Notizen sind privat und bleiben auf diesem iPhone.", "Notes are private and are kept on this iPhone."),
 ("picker.title", "Stelle wählen", "Choose passage"), ("picker.ot", "Altes Testament", "Old Testament"),
 ("picker.nt", "Neues Testament", "New Testament"), ("picker.recent", "Zuletzt gelesen", "Recently read"),
 ("search.title", "Suche", "Search"), ("search.placeholder", "Wort oder Satz suchen", "Search a word or phrase"),
 ("search.none", "Nichts gefunden. Versuche ein anderes Wort oder nur den Anfang.", "Nothing found. Try another word or just its beginning."), ("search.count", "%d Treffer", "%d results"),
 # Pläne
 ("plans.finished", "Abgeschlossen", "Finished"),
 ("plan.dayOf", "Tag %1$d von %2$d", "Day %1$d of %2$d"),
 ("plan.start", "Plan beginnen", "Start plan"), 
 ("plan.day", "Tag %d", "Day %d"), ("plan.days", "Alle Tage", "All days"),
 ("plan.private", "Dein Fortschritt bleibt auf diesem iPhone. Kein Konto nötig.", "Your progress is kept on this iPhone. No account needed."),
 ("plan.stop", "Plan beenden", "Stop plan"), ("plan.stop.confirm", "Plan beenden? Der Fortschritt wird gelöscht.", "Stop this plan? Your progress will be deleted."),
 ("plan.anfang5", "Erste Schritte in 5 Tagen", "First steps in 5 days"),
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
 ("done.noReminder", "Keine Erinnerung eingestellt", "No reminder set"),
 # Entdecken
 ("discover.prayers", "Gebete", "Prayers"),
 ("vtopic.comfort", "Trost", "Comfort"), ("vtopic.fear", "Gegen die Angst", "When afraid"), ("vtopic.hope", "Hoffnung", "Hope"),
 ("vtopic.peace", "Frieden", "Peace"), ("vtopic.thanks", "Dank", "Thanks"), ("vtopic.love", "Liebe", "Love"),
 ("prayer.placeholder", "Wofür möchtest du beten?", "What would you like to pray for?"), ("prayer.add", "Hinzufügen", "Add"),
 ("prayer.open", "Offen", "Open"), ("prayer.answered", "Erhört", "Answered"),
 ("prayer.answeredOn", "erhört am %@", "answered on %@"), ("prayer.since", "seit %@", "since %@"),
 # Ich
 ("me.collection", "Meine Sammlung", "My collection"), ("me.highlights", "Markierungen", "Highlights"),
 ("me.notes", "Notizen", "Notes"), ("me.bookmarks", "Lesezeichen", "Bookmarks"), ("me.badges", "Abzeichen", "Badges"),
 ("me.settings", "Einstellungen", "Settings"), 
 ("me.export", "Notizen als Text teilen", "Share notes as text"),
 ("me.private", "Ohne Konto. Deine Einträge werden nur auf diesem Gerät gespeichert, nicht bei uns.", "No account. Your entries are stored only on this device, not with us."),
 ("me.empty", "Noch nichts hier. Halte beim Lesen einen Vers lange gedrückt.", "Nothing here yet. Touch and hold a verse while reading."),
 ("me.search", "In Versen und Notizen suchen", "Search verses and notes"),
 ("settings.translation", "Übersetzung", "Translation"), ("settings.font", "Schrift", "Text size"),
 ("settings.reminder", "Tägliche Erinnerung", "Daily reminder"),
 ("settings.reminderTime", "Uhrzeit", "Time"), ("settings.appearance", "Aussehen", "Appearance"),
 ("settings.appearance.system", "Wie das iPhone", "Like the iPhone"), ("settings.appearance.light", "Hell", "Light"),
 ("settings.appearance.dark", "Dunkel (Nachtmodus)", "Dark (night mode)"),
 ("about.plans", "Lesepläne, Themen und der Tagesvers sind eigene Zusammenstellungen von Bibelstellen ohne Auslegung.", "Reading plans, topics and the verse of the day are our own selections of passages, without commentary."),
 # Bezahlseite
 ("paywall.headline", "Lucevia Plus", "Lucevia Plus"),
 ("paywall.sub", "Die ganze Bibel bleibt immer gratis. Plus schenkt dir mehr Raum für Pläne, Notizen und Gebete.", "The whole Bible is always free. Plus gives you more room for plans, notes and prayers."),
 ("paywall.b.read", "Ganze Bibel, Suche, Tagesvers", "Whole Bible, search, verse of the day"),
 ("paywall.b.plans", "Lesepläne gleichzeitig", "Reading plans at the same time"),
 ("paywall.b.notes", "Notizen zu Versen", "Notes on verses"),
 ("paywall.b.export", "Notizen als Text teilen", "Share notes as text"),
 # Fragebogen
 ("q.welcome.title", "Jeden Tag ein Stück Bibel", "A little Bible every day"),
 ("q.welcome.sub", "Was du gelesen hast, wird golden.", "What you have read turns gold."),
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
 ("reminder.body", "Magst du heute ein Stück lesen?", "Would you like to read a little today?"),
 # Abzeichen
 ("badge.first_day", "Erster Lesetag", "First reading day"), ("badge.first_day.d", "Du hast zum ersten Mal gelesen.", "You read for the first time."),
 ("badge.streak_7", "Eine Woche", "One week"), ("badge.streak_7.d", "Sieben Tage in Folge gelesen.", "Read seven days in a row."),
 ("badge.first_plan", "Plan geschafft", "Plan finished"), ("badge.first_plan.d", "Deinen ersten Leseplan beendet.", "Finished your first reading plan."),
 ("badge.notes_10", "Gedanken gesammelt", "Thoughts collected"), ("badge.notes_10.d", "Zehn Notizen geschrieben.", "Wrote ten notes."),
 # Grundstil Laudes (Kalenderblatt, Leiste im Text, Heute fällig, Abgehaktes Kalenderblatt, Suchen und nach Buch)
 
 ("plans.doneToday", "Heute schon gelesen", "Already read today"),
 ("plans.dayShort", "Tag %1$d/%2$d", "Day %1$d/%2$d"),
 ("plans.new", "Neuer Plan", "New plan"),
 
 ("picker.goto", "Stelle eingeben, z. B. Joh 3,16", "Type a passage, e.g. John 3:16"),
 ("picker.allBooks", "Alle Bücher", "All books"),
 ("picker.notFound", "Diese Stelle gibt es nicht. Beispiel: Psalm 23 oder Röm 8,28", "Passage not found. Example: Psalm 23 or Rom 8:28"),
 ("done.keep", "Was möchtest du festhalten? (freiwillig)", "Anything you want to keep? (optional)"),
 ("done.keepHint", "Ein Satz für dich – bleibt auf diesem iPhone", "A sentence for yourself – stays on this iPhone"),
 ("done.saveClose", "Notiz speichern und schließen", "Save note and close"),
 ("done.reminderOn", "Einschalten", "Turn on"),
 ("me.searchAll", "Markierungen und Notizen", "Highlights and notes"),
 ("me.byBook", "Nach Buch", "By book"),
 ("me.byDate", "Nach Datum", "By date"),
 ("me.byColor", "Nach Farbe", "By colour"),
 ("me.entries", "%d Einträge", "%d entries"),
 ("me.aboutShort", "Über die Texte", "About the texts"),
 ("me.publicDomain", "gemeinfrei", "public domain"),
 ("me.local", "Gespeichert nur auf diesem iPhone · ohne Konto", "Saved only on this iPhone · no account"),
 # Design v2 (16.12.2026): Offenes Tagesblatt, Kalender je Plan, Die fünfte Pfeife
 ("today.readPart", "%@ lesen", "Read %@"),
 ("done.headline", "Tag %d geschafft", "Day %d done"),
 ("done.planHeadline", "Plan geschafft", "Plan finished"),
 ("done.isRead", "%@ ist gelesen.", "You have read %@."),
 
 ("done.addThought", "Gedanken notieren", "Write down a thought"),
 # Einzahl (17.12.2026): eigener Schlüssel für 1
 ("me.entries1", "%d Eintrag", "%d entry"),
 ("streak.days1", "%d Tag in Folge", "%d day in a row"),
 ("search.count1", "%d Treffer", "%d result"),
 # Umbau 22.12.2026: Regal, Vorlesen, Vergleichen, Erinnerung, eigene Wortlaute für Kern-Texte (core.*)

 ("reader.localRange", "Zählung der Ausgabe „%1$@“: %2$@", "Numbering in “%1$@”: %2$@"),
 ("audio.start", "Kapitel vorlesen", "Read chapter aloud"),
 ("audio.stop", "Vorlesen beenden", "Stop reading aloud"),
 ("audio.pause", "Pause", "Pause"),
 ("audio.resume", "Weiter vorlesen", "Resume"),
 ("audio.back", "Einen Vers zurück", "Back one verse"),
 ("audio.forward", "Einen Vers weiter", "Forward one verse"),
 ("audio.rate", "Tempo", "Speed"),
 ("audio.verse", "Vers %@", "Verse %@"),
 ("audio.noVoice", "Auf diesem iPhone fehlt eine Stimme für diese Sprache. Du kannst sie unter Einstellungen, Bedienungshilfen, Gesprochene Inhalte laden.", "This iPhone has no voice for this language. You can download one in Settings, Accessibility, Spoken Content."),
 ("action.compare", "Vergleichen", "Compare"),
 ("search.open", "%@ öffnen", "Open %@"),
 ("search.countOf", "%1$d von %2$d Treffern", "%1$d of %2$d results"),
 ("demo.search", "Glaube Liebe Hoffnung", "faith hope love"),
 ("plans.switch", "Plan wechseln, jetzt %@", "Switch plan, now %@"),
 ("plan.tickDay", "Tag %d abhaken", "Mark day %d as read"),
 ("plan.reopenDay", "Tag %d wieder öffnen", "Reopen day %d"),
 ("reminder.blocked", "Mitteilungen sind für Lucevia nicht erlaubt. Deshalb ist keine Erinnerung geplant.", "Notifications are not allowed for Lucevia, so no reminder is scheduled."),
 ("reminder.openSettings", "In den iPhone-Einstellungen erlauben", "Allow in iPhone Settings"),
 ("about.numbering", "Manche Ausgaben zählen Verse anders, vor allem in den Psalmen. Die App zeigt immer die Nummern der gewählten Ausgabe. Deine Markierungen bleiben beim Wechsel auf demselben Vers.", "Some editions number verses differently, mostly in the Psalms. The app always shows the numbers of the chosen edition. Your highlights stay on the same verse when you switch."),
 ("paywall.b.prayers", "Gebetsanliegen mit „erhört“", "Prayer requests with “answered”"),
 ("paywall.free", "Gratis bleiben: ganze Bibel, Vorlesen, Suche, Tagesvers, Markieren, Lesezeichen, ein Plan, fünf Notizen und ein Gebetsanliegen.", "Always free: the whole Bible, reading aloud, search, verse of the day, highlights, bookmarks, one plan, five notes and one prayer request."),
 ("core.settings.privacy.title", "Kein Konto, keine Übertragung", "No account, nothing sent"),
 ("core.settings.privacy.body", "Die App sendet nichts an uns. Notizen, Markierungen, Gebete, Pläne, Lesetage und zuletzt gelesene Stellen sind nur auf diesem iPhone gespeichert. Käufe laufen über Apple.", "The app sends nothing to us. Notes, highlights, prayers, plans, reading days and recently read passages are stored only on this iPhone. Purchases are handled by Apple."),
 ("core.settings.consent.none", "Keine KI, keine Werbung, keine Auswertung deines Verhaltens", "No AI, no ads, no tracking"),
 ("core.consent.privacyOf", "Datenschutzerklärung lesen", "Read the privacy policy"),
 ("core.settings.delete.message", "Gelöscht werden Markierungen, Notizen, Lesezeichen, Gebete, Pläne, Lesetage, gelesene Kapitel, Abzeichen, zuletzt gelesene Stellen und deine Einstellungen samt Erinnerung. Die Sprache der App und dein Abo bleiben. Eine schon geplante Erinnerung vor dem Ende deines Gratis-Tests bleibt auch. Das lässt sich nicht rückgängig machen.", "This deletes highlights, notes, bookmarks, prayers, plans, reading days, chapters read, badges, recently read passages and your settings, including the reminder. The app language and your subscription stay. A reminder already scheduled before the end of your free trial also stays. This cannot be undone."),
 ("core.settings.noFree", "Lesen, Suchen und Markieren bleiben gratis", "Reading, search and highlights stay free"),
 ("core.settings.getPremium", "Lucevia Plus ansehen", "See Lucevia Plus"),
 ("core.settings.language", "iPhone-Einstellungen der App öffnen", "Open the app’s iPhone settings"),
 ("core.trial.today.detail", "Pläne, Notizen und Gebete ohne Grenze.", "Plans, notes and prayers without limits."),
 ("core.onboarding.price.nofree", "Die ganze Bibel ist gratis. Lucevia Plus kostet %1$@ pro %2$@, ist freiwillig und jederzeit kündbar.", "The whole Bible is free. Lucevia Plus is optional: %1$@ per %2$@, cancel anytime."),
 ("core.onboarding.price.nofree.trial", "Die ganze Bibel ist gratis. Lucevia Plus ist freiwillig: %3$d Tage gratis testen, danach %1$@ pro %2$@, jederzeit kündbar.", "The whole Bible is free. Lucevia Plus is optional: %3$d days free, then %1$@ per %2$@, cancel anytime."),
 ("core.onboarding.price.nofree.unknown", "Die ganze Bibel ist gratis. Lucevia Plus ist freiwillig; den Preis siehst du, bevor etwas abgebucht wird.", "The whole Bible is free. Lucevia Plus is optional; you see the price before anything is charged."),
 ("core.settings.consent.withdraw", "Keine KI, keine Werbung, keine Auswertung deines Verhaltens", "No AI, no ads, no tracking"),
 ("core.settings.getPremium.card", "Lucevia Plus ansehen", "See Lucevia Plus"),
 ("core.settings.premiumActive", "Lucevia Plus ist aktiv", "Lucevia Plus is active"),
 # 22.12.2026: Bezahlseite „Plus“, Aufholen, fertige Pläne, Regal auf „Ich“


 ("plus.charge", "%1$d Tage gratis. Erste Abbuchung am %2$@.", "Free for %1$d days. First charge on %2$@."),
 ("plus.fine", "Verlängert sich automatisch. Jederzeit kündbar, spätestens 24 Stunden vor Ablauf.", "Renews automatically. Cancel anytime, at least 24 hours before the period ends."),
 ("plus.terms", "Bedingungen", "Terms"),
 ("plus.remind", "Wir erinnern dich zwei Tage vor der ersten Abbuchung mit einer Mitteilung.", "We'll remind you with a notification two days before the first charge."),
 ("plus.remindAsk", "Wenn du Mitteilungen erlaubst, erinnern wir dich zwei Tage vor der ersten Abbuchung.", "If you allow notifications, we'll remind you two days before the first charge."),
 ("plus.cancel", "Kündigen geht jederzeit direkt bei Apple, auch während der Gratis-Tage.", "You can cancel anytime directly with Apple, even during the free days."),
 ("plus.reminderBody", "Dein Gratis-Test von Lucevia Plus endet in zwei Tagen. Wenn du nicht weitermachen möchtest, kündige spätestens morgen.", "Your Lucevia Plus free trial ends in two days. If you don't want to continue, cancel by tomorrow."),
 ("plus.active", "aktiv", "active"),
 ("plus.manage", "Abo verwalten", "Manage subscription"),
 ("plans.more", "Weitere Pläne", "More plans"),
 
 ("plan.finishedOn", "Abgeschlossen am %@", "Finished on %@"),
 ("plan.again", "Noch einmal beginnen", "Start again"),
 ("shelf.started", "%1$d von %2$d Büchern begonnen, %3$d ganz gelesen", "%1$d of %2$d books started, %3$d fully read"),
 ("vtopic.forgive", "Vergebung", "Forgiveness"),
 ("vtopic.trust", "Vertrauen", "Trust"),
 ("core.paywall.unavailable", "Die Abos konnten gerade nicht geladen werden. Prüfe deine Internetverbindung.", "The subscriptions could not be loaded right now. Check your internet connection."),
 ("core.settings.cancel.help", "Kündigen geht jederzeit direkt bei Apple. „Abo verwalten“ öffnet die richtige Seite. Anderer Weg: iPhone-Einstellungen, dein Name, Abonnements. Nach dem Kündigen bleibt Lucevia Plus bis zum Ende des bezahlten Zeitraums aktiv.", "You can cancel anytime directly with Apple. “Manage subscription” opens the right page. Another way: iPhone Settings, your name, Subscriptions. After cancelling, Lucevia Plus stays active until the end of the paid period."),
 ("core.settings.cancel.helpFree", "Du hast gerade kein Abo, dir wird nichts abgebucht. Abos schließt und kündigst du immer direkt bei Apple.", "You have no subscription right now and are not being charged. You always subscribe and cancel directly with Apple."),
 ("about.footer", "Alle Übersetzungen sind gemeinfrei. Die Texte stammen aus den genannten Quellen. Bearbeitet haben wir nur Zeichen: Anführungszeichen, Leerzeichen und offensichtliche Tippfehler der Datei; Fußnoten und Zwischenüberschriften sind weggelassen. Psalm-Überschriften stehen getrennt vom ersten Vers.", "All translations are in the public domain. The texts come from the sources named above. We only edited characters: quotation marks, spaces and obvious typing errors in the file; footnotes and section headings are left out. Psalm titles are shown separately from the first verse."),
 ("restore.unreachable", "App Store nicht erreichbar", "App Store not reachable"),
 ("verse.missing", "In dieser Übersetzung nicht enthalten", "Not included in this translation"),
 ("first.running", "Dein laufender Plan", "Your current plan"),
 ("first.keep", "Bei diesem Plan bleiben", "Stay with this plan"),
 # 25.12.2026: Bezahlseite mit dem aufgeschlagenen Buch
 ("plus.headline", "Mehrere Pläne nebeneinander", "Several plans side by side"),
 ("plus.sub", "Die ganze Bibel bleibt immer gratis.", "The whole Bible always stays free."),
 ("plus.first", "Erste Abbuchung am %1$@: %2$@.", "First charge on %1$@: %2$@."),
 ("plus.perMonth", "%@ im Monat", "%@ a month"),
 # Beispieldaten
 ("demo.note", "Gott schickt nicht, um zu richten. Das will ich mir merken.", "God did not send to condemn. I want to remember that."),
 ("demo.prayer", "Für Mama: Genesung", "For Mum: recovery"),
 # Neuer Aufbau (Dezember 2026)
 ("common.back", "Zurück", "Back"),
 ("common.delete", "Löschen", "Delete"),
 ("range", "%1$@ %2$d bis %3$d", "%1$@ %2$d to %3$d"),
 ("part.tick", "Als gelesen abhaken", "Mark as read"),
 ("part.reopen", "Wieder öffnen", "Reopen"),
 ("empty.title", "66 Bücher warten auf dich", "66 books are waiting for you"),









 ("plans.open1", "Tag %d offen", "Day %d open"),
 ("plans.open2", "Tag %1$d und %2$d offen", "Days %1$d and %2$d open"),
 ("plans.openRange", "Tag %1$d bis %2$d offen", "Days %1$d to %2$d open"),
 ("plans.openMany", "%1$d Tage offen, ab Tag %2$d", "%1$d days open, from day %2$d"),

 ("plans.freeNote", "Gratis läuft ein Plan auf einmal. Mit Plus liest du mehrere nebeneinander.", "Free includes one plan at a time. With Plus you can read several side by side."),
 ("plan.startPlus", "Mit Plus beginnen", "Start with Plus"),
 ("plan.open", "offen", "open"),
 ("reader.chapterOf", "%1$d von %2$d", "%1$d of %2$d"),
 ("done.next", "Als Nächstes", "Up next"),
 ("done.readRange", "%@ gelesen", "%@ read"),
 ("discover.today", "Thema des Tages", "Topic of the day"),

 ("discover.allVerses", "Alle Verse", "All verses"),
 ("prayer.markAnswered", "Als erhört markieren", "Mark as answered"),
 ("prayer.privateShort", "Nur auf diesem iPhone.", "Only on this iPhone."),
 ("prayer.more", "Weiteres Anliegen", "Another request"),
 ("prayer.freeNote", "Gratis ist ein Gebetsanliegen. Mit Plus sind es beliebig viele.", "Free includes one prayer request. With Plus you can add as many as you like."),
 ("settings.reading", "Lesen", "Reading"),
 ("settings.size", "Schriftgröße", "Text size"),
 ("settings.plus", "Lucevia Plus ansehen", "View Lucevia Plus"),

 ("paywall.renewsLine", "%@, verlängert sich", "%@, renews automatically"),
 ("plus.then", "danach %1$@ pro %2$@", "then %1$@ per %2$@"),
 # Meisterbau
 ("reader.finishNext", "Gelesen, weiter mit %@", "Read, continue to %@"),
 ("reader.finishDay", "Gelesen, Tag %d abschließen", "Read, finish day %d"),
 ("me.days", "Lesetage und Abzeichen", "Reading days and badges"),
 ("days.total", "Lesetage insgesamt: %d", "Reading days in total: %d"),
 ("days.none", "Lies heute ein Kapitel, dann beginnt deine Serie.", "Read a chapter today to start your streak."),
 ("legend.marked", "markiert oder notiert", "highlighted or noted"),
 ("book.chapters", "%1$d von %2$d Kapiteln gelesen", "%1$d of %2$d chapters read"),
 ("book.noMarks", "In diesem Buch hast du noch nichts markiert oder notiert.", "You have not highlighted or noted anything in this book yet."),

 ("short.GEN", "1. Mo", "Gen"),
 ("short.EXO", "2. Mo", "Exod"),
 ("short.LEV", "3. Mo", "Lev"),
 ("short.NUM", "4. Mo", "Num"),
 ("short.DEU", "5. Mo", "Deut"),
 ("short.JOS", "Jos", "Josh"),
 ("short.JDG", "Ri", "Judg"),
 ("short.RUT", "Rut", "Ruth"),
 ("short.1SA", "1. Sam", "1 Sam"),
 ("short.2SA", "2. Sam", "2 Sam"),
 ("short.1KI", "1. Kön", "1 Kgs"),
 ("short.2KI", "2. Kön", "2 Kgs"),
 ("short.1CH", "1. Chr", "1 Chr"),
 ("short.2CH", "2. Chr", "2 Chr"),
 ("short.EZR", "Esra", "Ezra"),
 ("short.NEH", "Neh", "Neh"),
 ("short.EST", "Est", "Esth"),
 ("short.JOB", "Hiob", "Job"),
 ("short.PSA", "Ps", "Ps"),
 ("short.PRO", "Spr", "Prov"),
 ("short.ECC", "Pred", "Eccl"),
 ("short.SNG", "Hld", "Song"),
 ("short.ISA", "Jes", "Isa"),
 ("short.JER", "Jer", "Jer"),
 ("short.LAM", "Klgl", "Lam"),
 ("short.EZK", "Hes", "Ezek"),
 ("short.DAN", "Dan", "Dan"),
 ("short.HOS", "Hos", "Hos"),
 ("short.JOL", "Joel", "Joel"),
 ("short.AMO", "Am", "Amos"),
 ("short.OBA", "Obd", "Obad"),
 ("short.JON", "Jona", "Jonah"),
 ("short.MIC", "Mi", "Mic"),
 ("short.NAM", "Nah", "Nah"),
 ("short.HAB", "Hab", "Hab"),
 ("short.ZEP", "Zef", "Zeph"),
 ("short.HAG", "Hag", "Hag"),
 ("short.ZEC", "Sach", "Zech"),
 ("short.MAL", "Mal", "Mal"),
 ("short.MAT", "Mt", "Matt"),
 ("short.MRK", "Mk", "Mark"),
 ("short.LUK", "Lk", "Luke"),
 ("short.JHN", "Joh", "John"),
 ("short.ACT", "Apg", "Acts"),
 ("short.ROM", "Röm", "Rom"),
 ("short.1CO", "1. Kor", "1 Cor"),
 ("short.2CO", "2. Kor", "2 Cor"),
 ("short.GAL", "Gal", "Gal"),
 ("short.EPH", "Eph", "Eph"),
 ("short.PHP", "Phil", "Phil"),
 ("short.COL", "Kol", "Col"),
 ("short.1TH", "1. Th", "1 Thes"),
 ("short.2TH", "2. Th", "2 Thes"),
 ("short.1TI", "1. Tim", "1 Tim"),
 ("short.2TI", "2. Tim", "2 Tim"),
 ("short.TIT", "Tit", "Titus"),
 ("short.PHM", "Phlm", "Phlm"),
 ("short.HEB", "Hebr", "Heb"),
 ("short.JAS", "Jak", "Jas"),
 ("short.1PE", "1. Petr", "1 Pet"),
 ("short.2PE", "2. Petr", "2 Pet"),
 ("short.1JN", "1. Joh", "1 John"),
 ("short.2JN", "2. Joh", "2 John"),
 ("short.3JN", "3. Joh", "3 John"),
 ("short.JUD", "Jud", "Jude"),
 ("short.REV", "Offb", "Rev"),
 # Meisterentwurf Dezember 2026 (goldener Schnitt, Planbuch, drei Baendchen)
 ("me.allBooks", "Alle 66 Bücher", "All 66 books"),
 ("shelf.begun", "%1$d von %2$d Büchern begonnen", "%1$d of %2$d books started"),
 ("me.of", "%1$d von %2$d", "%1$d of %2$d"),
 ("plans.daysRead", "%1$d von %2$d Tagen gelesen", "%1$d of %2$d days read"),
 ("common.tomorrow", "Morgen", "Tomorrow"),
 ("today.parts", "Tag %1$d von %2$d, %3$d von %4$d Kapiteln gelesen", "Day %1$d of %2$d, %3$d of %4$d chapters read"),
 ("plus.exampleThese", "Zum Beispiel diese drei", "For example, these three"),
 ("plus.unlimited", "Dazu Notizen und Gebete ohne Grenze.", "Plus unlimited notes and prayers."),
 ("plus.perYear", "pro Jahr", "per year"),
 ("plus.perMonthShort", "pro Monat", "per month"),
 ("plus.text", "Mit Plus teilst du deine Notizen auch als Text.", "With Plus, you can also share your notes as text."),
 # Ursachen beheben (Dezember 2026): Rueckstand mit klaren Wegen, Empfehlung fuer den Anfang
 ("plans.openCount", "%d Tage offen", "%d days open"),
 ("plans.openCount1", "%d Tag offen", "%d day open"),
 ("plans.continueToday", "Plan ab heute fortsetzen", "Continue plan from today"),
 ("plans.continueHint", "Tag %d ist dann heute dran", "Day %d moves to today"),
 ("plans.backlog", "Der Plan endet %d Tage später. Gelesenes bleibt golden.", "The plan ends %d days later. What you have read stays gold."),
 ("plans.backlog1", "Der Plan endet %d Tag später. Gelesenes bleibt golden.", "The plan ends %d day later. What you have read stays gold."),
 # Mehrdeutige Kurzform, geänderte Notiz (27.12.2026)
 ("picker.which", "Welche Stelle meinst du?", "Which passage do you mean?"),
 ("picker.unclear", "Das habe ich nicht verstanden. Beispiel: Psalm 23 oder Joh 3,16-18", "I didn’t understand that. Example: Psalm 23 or John 3:16-18"),
 ("note.resume", "Angefangene Notiz zu %@ fortsetzen?", "Continue your unfinished note on %@?"),
 ("note.resumeYes", "Fortsetzen", "Continue"),
 ("note.unsaved", "Änderungen an der Notiz sichern?", "Save the changes to this note?"),
 ("note.discard", "Änderungen verwerfen", "Discard changes"),
 ("plans.starter", "Neu in der Bibel? Fang hier an", "New to the Bible? Start here"),
 # Freiwillige Fragen, Vers als Bild (28.12.2026)
 ("plans.find", "Passenden Plan finden", "Find a plan that suits you"),
 ("share.image", "Als Bild teilen", "Share as image"),
 ("share.text", "Als Text teilen", "Share as text"),
 ("plan.startDay", "Beginnt am", "Starts on"),
 ("plan.startsOn", "Beginnt am %@", "Starts on %@"),
 ("reader.holdHint", "Halte einen Vers lange gedrückt, um ihn zu markieren oder eine Notiz zu schreiben.", "Touch and hold a verse to highlight it or add a note."),
 # Lesetage als Blätter, gegliederte Bücher, Rückgängig (30.12.2026)
 ("days.weeks", "Die letzten fünf Wochen", "The last five weeks"),
 ("days.best", "Längste Serie in Tagen: %d", "Longest streak in days: %d"),
 ("group.law", "Fünf Bücher Mose", "Books of Moses"),
 ("group.history", "Geschichtsbücher", "Books of history"),
 ("group.wisdom", "Lieder und Weisheit", "Poetry and wisdom"),
 ("group.prophets", "Propheten", "Prophets"),
 ("group.gospels", "Evangelien und Apostelgeschichte", "Gospels and Acts"),
 ("group.letters", "Briefe und Offenbarung", "Letters and Revelation"),
 ("common.deleted", "Gelöscht", "Deleted"),
 ("common.undo", "Rückgängig", "Undo"),
 # Spitzenplan (30.12.2026)
 ("save.failed.title", "Nicht gesichert", "Not saved"),
 ("save.failed.text", "Es wurde nichts geändert. Vielleicht ist auf dem iPhone kein Platz mehr frei. Schaffe etwas Platz und versuche es noch einmal.", "Nothing was changed. Your iPhone may be out of space. Free up some space and try again."),
 ("common.more", "Mehr", "More"),
 # Pläne als Blätter im Buch (31.12.2026), nur mit 5 bis 365 Tagen
 ("plan.length", "%d Tage", "%d days"),
 # Beschriftung am großen Buch: Empfehlung unter den Plänen, was die Zahlen sind
 ("plan.recommended", "Empfohlen", "Recommended"), ("today.chapter", "Kapitel", "Chapter"),
 # Standen bisher nur in den fertigen Dateien
 ("me.chaptersOf", "von %d Kapiteln gelesen", "of %d chapters read"),
 ("me.leafPerBook", "Ein Blatt je Buch, %1$d von %2$d begonnen", "One page per book, %1$d of %2$d started"),
 ("look.title", "Gestaltung zum Testen", "Design for testing"),
 ("look.classic", "Bisher", "Current"),
 ("look.bold", "Neu", "New"),
 ("plans.toCome", "noch %d Tage", "%d days to go"), ("plans.toCome1", "noch %d Tag", "%d day to go"),
 ("plus.step.today", "Heute gratis", "Free today"), ("plus.step.free", "gratis", "free"),
 ("plus.step.remind", "Erinnerung", "Reminder"),
 ("plus.step.charge", "Abbuchung", "Payment"),
 # Offene Tage mit zwei Wegen, Suche ohne Treffer (31.12.2026, nur neue Gestaltung)
 ("plans.way.shift", "Ab heute fortsetzen", "Continue from today"),
 ("plans.way.catchUp", "Nachholen", "Catch up"),
 ("plans.way.today", "Heute %@", "Today %@"),
 ("plans.way.chapters", "Offene Kapitel bis heute: %d", "Open chapters up to today: %d"),
 ("plans.way.end", "Der Plan endet am %@", "The plan ends on %@"),
 ("plans.way.note", "Gelesenes bleibt golden, egal wie du weiterliest.", "What you have read stays gold, whichever you choose."),
 ("search.noVerse", "%@: kein Vers mit", "%@: no verse with"),
 ("search.noVerseAll", "%@: kein Vers mit allen Wörtern", "%@: no verse with all of these words"),
 ("search.with", "Verse mit „%1$@“ (%2$d)", "Verses with “%1$@” (%2$d)"),
 ("search.hint", "Versuche ein anderes Wort oder nur den Anfang.", "Try another word or just its beginning."),
 ("search.byTopic", "Oder Verse zu einem Thema", "Or verses on a topic"),
 # „Pläne“ mit beschriftetem Buch (31.12.2026, nur neue Gestaltung); die Zeile mit der Zahl steht groß
 ("plans.until", "bis %@", "until %@"),
 ("plans.count1", "1 Plan", "1 plan"), ("plans.count", "%d Pläne", "%d plans"),
 ("plans.book.read", "%d Tage\ngelesen", "%d days\nread"), ("plans.book.read1", "1 Tag\ngelesen", "1 day\nread"),
 ("plans.book.toCome", "noch\n%d Tage", "%d days\nto go"), ("plans.book.toCome1", "noch\n1 Tag", "1 day\nto go"),
]

# Buchnamen (Deutsch/Englisch aus Sources/Bible.swift), Schlüssel book.<Kürzel>
import re, json
_src = (R.parent / "Sources/Bible.swift").read_text(encoding="utf-8")
for code, de, en in re.findall(r'BookInfo\(code: "(\w+)", german: "([^"]+)", english: "([^"]+)"', _src):
    X.append((f"book.{code}", de, en))

NAMEN = {l: "Lucevia" for l in ("de", "en", "fr", "es", "it", "pt", "nl", "pl")}  # internationaler Name (marke/README.md)

# Zahl und Einheit bleiben zusammen („7 Tage“, „45 Verse“): geschütztes Leerzeichen, nur in reinen Zahl-Texten.
FEST = {"streak.days", "streak.days1", "me.entries", "me.entries1", "plan.day", "plan.dayOf", "plan.length", "plans.openCount", "plans.openCount1", "search.count", "search.count1", "reader.verses",
        "reader.chapterOf", "done.headline"}
def fest(k, s): return re.sub(r"(%(?:\d\$)?d) (?=\w)|(?<=\w) (?=%(?:\d\$)?d)", lambda m: (m.group(1) or "") + "\u00a0", s) if k in FEST else s

def esc(s): return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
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
    (R / f"{lang}.lproj/Localizable.strings").write_text("\n".join(f'"{k}" = "{esc(fest(k, t[k]))}";' for k in keys) + "\n", encoding="utf-8")
    # Nur den Namen setzen; der von Apple verlangte Kamera-Satz in derselben Datei bleibt stehen.
    info = R / f"{lang}.lproj/InfoPlist.strings"
    rest = [z for z in (info.read_text(encoding="utf-8").splitlines() if info.exists() else []) if not z.startswith('"CFBundleDisplayName"')]
    info.write_text("\n".join([f'"CFBundleDisplayName" = "{NAMEN[lang]}";'] + rest) + "\n", encoding="utf-8")
print(len(X), "Texte,", len(texte), "Sprachen")
