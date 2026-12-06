// Erstellt zwei Google-Formulare: 1) Namens-Befragung (ohne App), 2) Befragung zur App (nach dem Testen).
// Anonym: keine Namen, keine E-Mail, kein Gewicht, keine Gesundheitsangaben.
// Nach "Ausführen" stehen die Links unten im "Ausführungsprotokoll".

var NAMEN = ['Macroveo', 'Kalumeo', 'Makrevo', 'Kalureo', 'Kalvumi'];
var BESCHREIBUNG = 'Eine iPhone-App zum Kalorienzählen: Essen fotografieren, Strichcode scannen oder suchen, ' +
  'Kalorien und Eiweiß sehen und den Fortschritt verfolgen, egal ob man Muskeln aufbauen, das Gewicht halten oder abnehmen will.';

function umfragenErstellen() {
  // 1) Namens-Befragung
  var a = FormApp.create('Kurze Umfrage: Wie soll die App heißen?');
  a.setDescription(BESCHREIBUNG + '\n\nDie Umfrage dauert etwa 2 Minuten und ist anonym: keine Namen, keine E-Mail, kein Gewicht. Danke!');
  allgemein(a);
  wahl(a, 'Welcher Name gefällt dir am besten?', gemischt(), true);
  wahl(a, 'Bei welchem Namen denkst du am ehesten an Kalorien zählen und Fitness?', gemischt(), true);
  mehrfach(a, 'Welche Namen gefallen dir gar nicht? (freiwillig)', gemischt(), 0, false, false);
  a.addPageBreakItem().setTitle('Ein paar Fragen zu dir');
  wahl(a, 'Wie alt bist du?', ['unter 18', '18–24', '25–34', '35–44', '45 oder älter'], true);
  wahl(a, 'Was trifft beim Essen gerade am ehesten auf dich zu?',
    ['Ich will Muskeln aufbauen oder zunehmen', 'Ich will mein Gewicht halten', 'Ich will abnehmen',
     'Ich habe kein bestimmtes Ziel'], true);
  mehrfach(a, 'Welche Kalorien- oder Ernährungs-Apps hast du schon benutzt?',
    ['Keine', 'MyFitnessPal', 'Yazio', 'MacroFactor', 'Cal AI', 'Lose It', 'Fddb'], 0, true, true);
  wahl(a, 'Würdest du für so eine App bezahlen, wenn sie dir wirklich hilft?',
    ['Ja', 'Vielleicht, nach einem kostenlosen Test', 'Nein, nur wenn sie kostenlos ist'], true);
  a.addPageBreakItem().setTitle('Letzte Frage');
  a.addTextItem().setTitle('Welcher App-Name ist dir noch im Kopf? Schreib ihn so, wie du ihn im App Store suchen würdest. (Nicht zurückblättern!)')
    .setRequired(true);
  a.addParagraphTextItem().setTitle('Hast du selbst eine Idee für einen Namen, oder sonst eine Anmerkung? (freiwillig)');

  // 2) Befragung zur App
  var b = FormApp.create('Rückmeldung zur Test-App');
  b.setDescription('Danke fürs Ausprobieren über TestFlight! Etwa 4 Minuten, anonym: keine Namen, keine E-Mail, kein Gewicht.');
  allgemein(b);
  wahl(b, 'Was ist gerade dein Ziel?',
    ['Muskeln aufbauen oder zunehmen', 'Gewicht halten', 'Abnehmen', 'Kein bestimmtes Ziel'], true);
  wahl(b, 'Wie oft hast du die App benutzt?',
    ['Einmal kurz', 'An 2–3 Tagen', 'An 4 oder mehr Tagen'], true);
  skala(b, 'Wie gefällt dir das Aussehen der App?', 'gar nicht', 'sehr gut');
  skala(b, 'Wie leicht hast du dich zurechtgefunden?', 'sehr schwer', 'sehr leicht');
  mehrfach(b, 'Was hast du ausprobiert?',
    ['Essen fotografieren', 'Strichcode scannen', 'Lebensmittel suchen', 'Gewicht eintragen',
     'Fortschritt / Verlauf ansehen', 'Rezepte oder Plan'], 0, true, true);
  wahl(b, 'Wie gut passte die Foto-Schätzung (Kalorien, Eiweiß) zu deinem Essen?',
    ['Passte gut', 'Etwas daneben', 'Weit daneben', 'Habe kein Foto ausprobiert'], true);
  b.addParagraphTextItem().setTitle('Was hat dir am besten gefallen? (freiwillig)');
  b.addParagraphTextItem().setTitle('Wo bist du hängen geblieben, oder was war unklar? (freiwillig)');
  mehrfach(b, 'Was fehlt dir am meisten? (höchstens 3)',
    ['Mehr Lebensmittel in der Suche', 'Genauere Foto-Schätzung', 'Bessere Rezepte und Ideen',
     'Erinnerungen', 'Apple Health / Waage verbinden', 'Übersichtlichere Startseite', 'Nichts, passt'], 3, false, true);
  wahl(b, 'Würdest du nach dem kostenlosen Test bezahlen?',
    ['Ja, Monatsabo (5,99 €)', 'Ja, Jahresabo (30,99 €)', 'Vielleicht, wenn es günstiger wäre', 'Nein'], true);
  b.addScaleItem().setTitle('Wie wahrscheinlich empfiehlst du die App einem Freund?')
    .setBounds(0, 10).setLabels('gar nicht', 'auf jeden Fall').setRequired(true);

  Logger.log('Namens-Befragung (für alle): ' + a.getPublishedUrl());
  Logger.log('App-Befragung (für Tester): ' + b.getPublishedUrl());
  Logger.log('Bearbeiten und Antworten Namen: ' + a.getEditUrl());
  Logger.log('Bearbeiten und Antworten App: ' + b.getEditUrl());
}

function allgemein(f) {
  f.setCollectEmail(false);
  f.setProgressBar(true);
  f.setConfirmationMessage('Danke! Das hilft mir sehr.');
  try { f.setPublished(true); } catch (e) { /* ältere Formulare sind automatisch veröffentlicht */ }
}

function wahl(f, titel, werte, pflicht) {
  f.addMultipleChoiceItem().setTitle(titel).setChoiceValues(werte).setRequired(pflicht);
}

function mehrfach(f, titel, werte, hoechstens, pflicht, sonstiges) {
  var it = f.addCheckboxItem().setTitle(titel).setChoiceValues(werte).setRequired(pflicht);
  if (sonstiges) { it.showOtherOption(true); }
  if (hoechstens > 0) {
    it.setValidation(FormApp.createCheckboxValidation().requireSelectAtMost(hoechstens).build());
  }
}

function skala(f, titel, links, rechts) {
  f.addScaleItem().setTitle(titel).setBounds(1, 5).setLabels(links, rechts).setRequired(true);
}

function gemischt() {
  var x = NAMEN.slice();
  for (var i = x.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)); var t = x[i]; x[i] = x[j]; x[j] = t; }
  return x;
}
