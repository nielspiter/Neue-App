const W = { A: .25, B: .20, C: .15, D: .10, E: .20, F: .10 };
const sum = o => Math.round(Object.keys(W).reduce((a, k) => a + o[k] * W[k], 0) * 100) / 100;
const mk = (A, B, C, D, E, F, warum) => { const o = { A, B, C, D, E, F }; o.summe = sum(o); o.warum = warum; return o; };
const screens = {
  start: {
    2: mk(5, 5, 5, 4, 5, 4, "Aufnehmen 1 Tipp (Taste), Weiterschreiben 1 Tipp; Randspalte gibt Uhrzeit/Dauer ohne Suchen; Stempel ehrlich; Liste vertraut; Stenoblock-Rand + Sprecher-Streifen eigen; Randspalte 56 px braucht bei großer Schrift Umbruch."),
    3: mk(5, 4, 4, 3, 3, 5, "Aufnahme sofort, aber nur drei Gespräche sichtbar; großes Dunkelfeld ist ein bekanntes Muster."),
    4: mk(4, 4, 4, 2, 4, 3, "Wochenstapel eigen und ehrlich, aber Liste rutscht nach unten; Tagesauswahl ungewohnt; Stapel bei 8 Sprachen ok, bei kleinen iPhones eng."),
    5: mk(4, 4, 4, 4, 3, 3, "Filter schnell, aber Reiter laufen bei langen Ordnernamen und Sprachen aus dem Bild; wirkt wie viele Listen-Apps.")
  },
  aufnahme: {
    2: mk(4, 5, 4, 3, 4, 4, "Untertitel sehr gut lesbar; Stopp gut erreichbar; Einwilligungs-Zeile klein; große Zeile verdrängt Verlauf."),
    3: mk(5, 4, 5, 4, 5, 4, "Stopp-Leiste breit und eindeutig beschriftet; Zeiger-Pegel zeigt sofort, dass der Ton ankommt; Einwilligung fest sichtbar; Randspalte eigen."),
    4: mk(5, 5, 3, 3, 3, 5, "Sehr robust, aber Mitlesen und Sprecher fehlen fast ganz; große Zeit in der Mitte ist ein verbreitetes Muster."),
    5: mk(3, 4, 4, 2, 4, 3, "Schöne Idee, aber nur zwei Personen; Tasten rechts überdecken Text, Linkshänder benachteiligt.")
  },
  abschrift: {
    2: mk(5, 4, 5, 4, 5, 4, "Springen, Sprecher zuweisen („Wer?“) und Teilen in 1–2 Tipps; Band zeigt Markierungen; eigenständige Randspalte."),
    3: mk(4, 4, 4, 4, 3, 4, "Schneller Überblick, aber Zusammenfassung gibt es nur auf neueren iPhones; Kasten oben ist ein übliches Muster."),
    4: mk(4, 5, 5, 3, 5, 4, "Sehr lesbar und eigen; Spieler nur als Zeile, Sprecher-Zuweisung nicht sichtbar."),
    5: mk(4, 4, 4, 3, 4, 3, "Bedienfeld gut greifbar, aber nimmt viel Höhe; Zählwerk bei langen Gesprächen (1:21:40) zu breit.")
  },
  ordner: {
    2: mk(5, 4, 5, 4, 5, 4, "„Neuer Ordner“ unübersehbar (Kritik am Leitbild behoben); Zahl, Dauer und letztes Gespräch auf einen Blick; Karteireiter eigen; Reiter-Staffelung bei langen Namen gekürzt."),
    3: mk(4, 5, 5, 3, 4, 4, "Bandlänge ehrlich und eigen, aber „Neu“ klein oben rechts."),
    4: mk(4, 4, 4, 5, 2, 5, "Sehr vertraut und robust, aber ohne eigenes Gesicht."),
    5: mk(4, 4, 4, 3, 3, 3, "Direkter Sprung ins Gespräch, aber nur drei Ordner sichtbar; Plus klein.")
  },
  suche: {
    2: mk(5, 4, 5, 4, 5, 4, "Zahl der Stellen sofort, jede Stelle mit Zeit und Sprecher, „Zur Stelle“ 1 Tipp; Randspalte eigen."),
    3: mk(4, 4, 5, 3, 5, 4, "Treffer-Striche auf dem Band sehr eigen, Satz nur einer je Gespräch."),
    4: mk(4, 4, 4, 4, 3, 4, "Hilft ohne Tippen, zeigt aber noch keine Treffer (ergänzt v2, ersetzt sie nicht)."),
    5: mk(4, 5, 4, 3, 3, 5, "Sehr dicht und robust, Gesprächstitel nur klein.")
  },
  bezahl: {
    2: mk(5, 4, 5, 4, 5, 3, "Gratis und Plus nebeneinander, Abbuchungstag sichtbar, „Gratis weiter“ gleich groß; Tabelle bei langen Sprachen eng."),
    3: mk(5, 5, 4, 3, 3, 5, "Sehr klar, aber Vergleich erst nach einem Tipp; großer Satz + Knopf ist ein übliches Muster."),
    4: mk(4, 4, 5, 2, 4, 4, "Ehrlich beraten, aber ein Schritt mehr."),
    5: mk(4, 5, 4, 4, 3, 4, "Preise sehr klar, Gratis-Umfang nur in Klammern.")
  },
  ich: {
    2: mk(5, 4, 5, 4, 5, 4, "Kernversprechen „0 Byte übertragen“ sofort sichtbar; Speicher, Sprache, Einwilligung, Abo, Löschen ohne Blättern; Randspalten-Etiketten bei 8 Sprachen kürzen."),
    3: mk(4, 5, 4, 5, 2, 5, "Wie die iPhone-Einstellungen, sehr vertraut, aber ohne eigenes Gesicht."),
    4: mk(4, 4, 5, 3, 4, 4, "Gut für volle iPhones, Einstellungen rutschen nach unten."),
    5: mk(4, 5, 4, 2, 4, 5, "Freundlich für Ungeübte, aber mehr Tipps bis zur Einstellung.")
  }
};
const themes = {
  steno: mk(5, 5, 5, 4, 5, 4, "Blendarmes Papier, hoher Kontrast Navy auf Hellgrün, Rot nur für Aufnahme/Randlinie; Herkunft (Stenografie) erklärt sich selbst."),
  band: mk(4, 4, 4, 4, 5, 3, "Eigen und sachlich; Michroma ist sehr breit, bei langen Wörtern und großer Schrift knapp."),
  film: mk(4, 5, 4, 3, 4, 4, "Sehr lesbar im Dunkeln, aber im Sonnenlicht schwächer; Schwarz + Gelb erinnert entfernt an Warnschilder anderer Apps."),
  plenar: mk(4, 4, 5, 4, 4, 4, "Wirkt seriös und passt zum Protokoll; Antiqua in kleinen Größen auf dem iPhone etwas schwächer."),
  kass: mk(4, 4, 4, 3, 4, 3, "Fröhlich und eigen, aber Filzstift-Titel für Arzt- und Behördengespräche zu verspielt; Filzstift-Schrift deckt nicht alle Schriftzeichen der 8 Sprachen ab.")
};
const markenzeichen = [
  "Stenoblock-Randspalte: Uhrzeit und Dauer (bzw. Zeit und Sprecher) stehen links vor einer durchgehenden roten Randlinie – Liste, Abschrift, Suche und Ich folgen derselben Randspalte.",
  "Sprecher-Streifen: Jedes Gespräch zeigt als kleinen gestückelten Strich, wer wie viel gesprochen hat (Farbe je Sprecher) – dazu der Stempel „Nur auf diesem iPhone“ im Kopf."
];
const ki_muster_genutzt = [
  "Titel mit kleinerer grauer Zeile in der Gesprächsliste (1 Muster): begründet, weil der Textanfang der eigentliche Inhalt ist; er ist als Zitat gesetzt und steht mit Randspalte, Sprecher-Streifen und Ordner-Marke, nicht als bloßer Untertitel.",
  "Nicht genutzt in den Empfehlungen: gleich runde Karten mit weichem Schatten, 2×2-Kacheln, Symbol im farbigen Kreis, „Guten Morgen“-Kopf, Fortschrittsring, Verläufe/Glas, Emoji, Funkel-Symbole, zentrierte Leer-Zustände, Creme mit Grün/Rost. Die runden Karten mit Schatten kommen nur in der Otter-Nachzeichnung vor."
];
module.exports = { W, screens, themes, markenzeichen, ki_muster_genutzt };
