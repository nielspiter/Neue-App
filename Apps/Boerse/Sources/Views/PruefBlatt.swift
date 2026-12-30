import SwiftUI

/// Lage jeder Zeile im Blatt (ihr Text, nicht die Tippfläche); daran liegen Marker und Band.
private struct Zeilenanker: PreferenceKey {
    static let defaultValue: [PruefFeld: Anchor<CGRect>] = [:]
    static func reduce(value: inout [PruefFeld: Anchor<CGRect>], nextValue: () -> [PruefFeld: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Prüfen, von Hand eingeben und korrigieren: oben der Ausschnitt des Belegs, darunter ein Blatt mit den gelesenen Angaben. Ein Band verbindet
/// die gewählte Zeile mit der Stelle, an der sie auf dem Beleg steht. Unsicheres steht zuoberst und wird einzeln bestätigt, eine Rückfrage nach
/// der anderen.
struct EntwurfFormular: View {
    @Binding var entwurf: Entwurf
    var fortschritt: String? = nil
    var nochOffen = 0
    var bestaetigung: String? = nil
    /// Gespeicherte Buchung wird korrigiert: nur „Speichern“, Abbrechen steht in der Leiste.
    var korrektur = false
    let onSpeichern: (Entwurf, Bool) -> Void
    let onVerwerfen: () -> Void
    /// Nur beim Korrigieren: die gespeicherte Buchung löschen.
    var onLoeschen: (() -> Void)? = nil

    /// `-shotMore YES` öffnet „Weitere Angaben“ nur für ein Bildschirmfoto.
    @State private var mehrOffen = Foto.an && UserDefaults.standard.bool(forKey: "shotMore")
    @State private var datumOffen = false
    /// Kleines iPhone: Der Name steht als erste Zeile ohne Beschriftung; angetippt wird er zum Feld.
    @State private var nameOffen = false
    /// Zuletzt angetippte Zeile: Auf ihr liegt der Marker, auch wenn die Tastatur zu ist.
    /// `-shotFeld kurs` wählt für ein Bildschirmfoto eine andere.
    @State private var zuletzt = Foto.an ? UserDefaults.standard.string(forKey: "shotFeld").flatMap(PruefFeld.init(rawValue:)) : nil
    /// Wann zuletzt geantwortet wurde: Ein zweiter Tipp darf nicht schon die nächste Frage beantworten oder speichern.
    @State private var geantwortet = Date.distantPast
    @FocusState private var fokus: PruefFeld?
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(\.jetzt) private var jetzt

    private var gross: Bool { schriftgroesse.isAccessibilitySize }
    private var mitBeleg: Bool { !entwurf.seiten.isEmpty && !entwurf.zeilen.isEmpty }
    private var vonHand: Bool { entwurf.quelle == .hand && !korrektur }
    /// Von Hand ist das nächste fehlende Pflichtfeld dran, beim Beleg das erste offene.
    private var gewaehlt: PruefFeld {
        if vonHand { return fokus ?? (datumOffen ? PruefFeld.datum : entwurf.fehlend.first ?? zuletzt ?? PruefFeld.isin) }
        return zuletzt ?? entwurf.frage(nil) ?? .betrag
    }
    /// Das Band steht nur, wenn es auf dem Beleg eine eindeutige Stelle zu diesem Feld gibt und die Zeile im Blatt steht.
    private var mitBand: Bool {
        mitBeleg && !entwurf.bandStellen(gewaehlt).isEmpty && !(kurzerName && gewaehlt == .name)
            && (entwurf.unsichereFelder + entwurf.hauptfelder).contains(gewaehlt)
    }
    /// So viel Platz lassen beide Blätter rechts für das Band, auch wenn gerade keines da ist: Die Spalte der Zahlen springt nie.
    private var platz: CGFloat { mitBeleg && !gross ? Prueflage.platz : 0 }
    /// Die eine Rückfrage, die offen steht. Solange noch getippt wird oder eine getippte Zahl zweierlei heißen kann, folgt keine weitere.
    private var frage: PruefFeld? {
        if let fokus, entwurf.unsicher.contains(fokus) { return fokus }
        let unklar = PruefFeld.allCases.contains { !entwurf.deutungen($0).isEmpty }
        return unklar ? nil : entwurf.frage(zuletzt)
    }
    /// Der Marker liegt auf dem gewählten Feld: beim Beleg immer, von Hand auf dem, das gerade dran ist.
    private func markiert(_ feld: PruefFeld) -> Bool {
        feld == gewaehlt && (vonHand || mitBeleg || (korrektur && zuletzt != nil))
    }
    /// Auf dem kleinen iPhone stehen Name, Tag, Stück, Kurs, Kurswert und Gebühren ohne Rollen da: Zeilen 38 statt 44 hoch.
    private var eng: Bool { Geraet.klein && mitBeleg && !gross }
    private var kurzerName: Bool { eng && !nameOffen && !entwurf.istLeer(.name) }
    /// Solange etwas offen ist, rücken die übrigen Zeilen etwas zusammen, damit die Rechnung nicht auf der Linie des Fußes sitzt.
    private var zeilenHoehe: CGFloat { eng ? 38 : mitBeleg && !entwurf.offenePruefung.isEmpty ? 40 : 44 }
    /// So weit ragt die Tippfläche über die Zeile hinaus, damit sie trotzdem 44 hoch ist.
    private var ueberhang: CGFloat { (44 - zeilenHoehe) / 2 }
    /// Höchstens drei Zeilen des Belegs, die gewählte in der Mitte: Alle Zahlen stehen nur einmal da, im Blatt darunter.
    private let belegHoehe: CGFloat = 95
    /// In der gewählten Zeile zeigt ein Stift, dass man die Zahl ändern kann. Leere Felder haben stattdessen ihre Aufforderung.
    private func mitStift(_ feld: PruefFeld) -> Bool { entwurf.quelle == .dokument && feld == gewaehlt && !entwurf.istLeer(feld) }
    /// Speichern erst, wenn alle Pflichtangaben da sind und jedes unsichere Feld einzeln bestätigt ist.
    private var darfSpeichern: Bool { entwurf.darfSpeichern }

    /// Die Zahl, die in der falschen Währung dasteht.
    private var falsch: PruefFeld? { entwurf.inFremderWaehrung?.feld }

    var body: some View {
        ScrollViewReader { leser in
            RollSeite {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: gross ? [] : [.sectionHeaders]) {
                    kopf
                    Section { inhalt } header: { ausschnitt }
                }
                .textGrenze()
                .padding(.horizontal, stil.rand)
                .padding(.bottom, 24)
            }
            // Bei größter Schrift passt nicht alles auf den Bildschirm: Das Feld mit der falschen Zahl rückt samt Hinweis und Knopf nach oben.
            .onChange(of: fokus == nil ? falsch : nil, initial: true) { _, feld in
                guard gross, let feld else { return }
                Task { @MainActor in
                    // Erst muss die Seite stehen.
                    try? await Task.sleep(for: .milliseconds(150))
                    withAnimation(ruhig || Foto.an ? nil : .easeInOut(duration: 0.3)) { leser.scrollTo(feld, anchor: .top) }
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        // Bei größter Schrift rollt der Fuß als letztes Stück der Seite mit: Er nähme sonst der Rückfrage den Platz.
        .safeAreaInset(edge: .bottom, spacing: 0) { if fokus == nil, !gross, !(datumOffen && frage == .datum) { fuss.seitenFuss(weich: true) } }
        .onChange(of: fokus) { alt, neu in
            if let alt { entwurf.bearbeite(alt, an: false) }
            // Auch ein anfangs leerer Name bleibt ein Feld, solange die Tastatur darauf steht.
            nameOffen = neu == .name
            if let neu {
                entwurf.bearbeite(neu, an: true)
                zuletzt = neu
            } else if let alt, alt == zuletzt, entwurf.unsicher.contains(alt) {
                // Beantwortet: Marker und Band wandern zur nächsten Rückfrage.
                zuletzt = entwurf.frage(alt) ?? alt
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { fokus = nil }
            }
        }
    }

    // MARK: Kopf und Beleg

    private var kopf: some View {
        let titel = Titel(korrektur ? T("position.booking.edit") : entwurf.quelle == .dokument ? T("capture.right") : T("capture.manual"))
        return VStack(alignment: .leading, spacing: 2) {
            if let fortschritt {
                let schritt = Text(fortschritt).font(stil.zeile).monospacedDigit().foregroundStyle(stil.gedaempft).nebenbei()
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) { titel.fixedSize(); Spacer(minLength: 12); schritt.fixedSize() }
                    VStack(alignment: .leading, spacing: 2) { titel; schritt }
                }
            } else {
                titel
            }
            if entwurf.quelle == .dokument {
                Text((entwurf.istLeer(.art) ? "" : entwurf.art.titel + "\u{00A0}· ") + T("capture.tap"))
                    .font(stil.zeile).foregroundStyle(stil.gedaempft).nebenbei()
            }
            if let bestaetigung { Text(bestaetigung).font(stil.zeile).foregroundStyle(stil.gedaempft).nebenbei() }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, mitBeleg && !gross ? 4 : 16)
    }

    /// Bleibt beim Rollen oben stehen, damit Beleg und Zahlen zugleich zu sehen sind; bei sehr großer Schrift rollt er mit, stark vergrößert.
    @ViewBuilder
    private var ausschnitt: some View {
        if mitBeleg, gross {
            BelegAusschnitt(entwurf: entwurf, feld: gewaehlt, hoehe: 112, mitBand: mitBand, gross: true).padding(.bottom, 4)
        } else if mitBeleg {
            BelegAusschnitt(entwurf: entwurf, feld: gewaehlt, hoehe: belegHoehe, mitBand: mitBand)
                .padding(.trailing, platz)
                .padding(.top, eng ? 4 : 8)
                .padding(.bottom, eng ? 4 : 8)
                .background(stil.grund.padding(.horizontal, -stil.rand))
        }
    }

    // MARK: Blatt

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            blatt.padding(.trailing, platz).padding(.top, mitBeleg ? (eng ? 4 : 8) : 0)
            pruefungen
            weitere.padding(.top, 6)
            if gross { fuss.padding(.top, 24) }
            nebenwege
        }
    }

    private var blatt: some View {
        VStack(spacing: 0) {
            if kurzerName { nameKurz }
            gruppe(entwurf.unsichereFelder)
            if !entwurf.unsichereFelder.isEmpty { Linie().padding(.horizontal, Prueflage.textrand).padding(.vertical, 6) }
            gruppe(blattfelder)
        }
        .padding(.vertical, mitBeleg ? 0 : 9)
        .modifier(Markiert(feld: PruefFeld.allCases.first { markiert($0) }, band: mitBand, rahmen: !mitBeleg, gross: gross, ruhig: ruhig))
    }

    /// Bei größter Schrift steht der Kurswert vorn: Er ist beim Öffnen markiert und liegt so direkt unter dem Beleg.
    private var blattfelder: [PruefFeld] {
        let felder = entwurf.hauptfelder.filter { $0 != .name || !kurzerName }
        guard gross, mitBeleg, entwurf.unsichereFelder.isEmpty, felder.contains(.betrag) else { return felder }
        return [.betrag] + felder.filter { $0 != .betrag }
    }

    /// Bei sehr großer Schrift trennt eine Linie jedes Paar aus Bezeichnung und Wert vom nächsten.
    private func gruppe(_ felder: [PruefFeld]) -> some View {
        ForEach(felder, id: \.self) { feld in
            if gross, feld != felder.first { Linie().padding(.horizontal, Prueflage.textrand) }
            feldZeile(feld)
        }
    }

    private var nameKurz: some View {
        Button { oeffne(.name) } label: {
            Text(Kurzname.teile(entwurf.name).name.festeStriche)
                .font(stil.zeileStark).foregroundStyle(stil.tinte).lineLimit(1)
                .frame(maxWidth: .infinity, minHeight: zeilenHoehe, alignment: .leading)
                .contentShape(Rectangle().inset(by: -ueberhang))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Prueflage.textrand)
        .accessibilityLabel(entwurf.titel(.name) + ": " + entwurf.name)
    }

    private func oeffne(_ feld: PruefFeld) {
        if feld == .datum { return oeffneDatum() }
        guard feld == .name, !nameOffen, !entwurf.istLeer(.name) else { return fokus = feld }
        nameOffen = true
        // Erst muss das Feld dastehen, dann bekommt es die Tastatur.
        Task { @MainActor in fokus = .name }
    }

    /// Eine offene Angabe, nach der gerade nicht gefragt wird, holt ein Tipp nach vorn; jede andere öffnet ihr Feld.
    private func tippe(_ feld: PruefFeld) {
        guard entwurf.offenePruefung.contains(feld), feld != frage else {
            if feld != .art { oeffne(feld) }
            return
        }
        fokus = nil
        datumOffen = false
        zuletzt = feld
    }

    private func feldZeile(_ feld: PruefFeld) -> some View {
        let dran = feld == frage
        return VStack(alignment: .leading, spacing: 0) {
            eingabe(feld, minHoehe: zeilenHoehe)
            if feld == .datum, datumOffen { kalender }
            if !entwurf.deutungen(feld).isEmpty { deutung(feld) }
            // Solange hier getippt oder ein Tag gewählt wird, wäre der Vorschlag doppelt.
            if fokus == feld { beimTippen(feld) } else if feld == falsch { fremdeZahl(feld, dran: dran) } else if dran, !(feld == .datum && datumOffen) { antwort(feld) }
        }
        .padding(.vertical, gross ? 12 : 0)
        // Dorthin rollt die Seite: dann stehen 16 zwischen Kopf und Feld.
        .padding(.top, gross && feld == falsch ? 4 : 0)
        .id(feld)
        .padding(.bottom, dran ? 10 : 0)
        .padding(.horizontal, Prueflage.textrand)
    }

    /// Bei größter Schrift 8 frei unter der Kante des Markers.
    private static let unterMarker = 8 + Markerlage.zeile.height

    // MARK: Offene Angaben

    /// Unter der Rückfrage: woran es liegt oder woher der Vorschlag kommt, und der andere Weg. Die Antwort selbst gibt der Hauptknopf im Fuß; bei
    /// größter Schrift, wo der Fuß am Ende der Seite steht, steht er gleich hier.
    private func antwort(_ feld: PruefFeld) -> some View {
        let gelesen = istGelesen(feld), vorschlag = entwurf.vorschlag(feld)
        return VStack(alignment: .leading, spacing: 0) {
            Text(vorschlag?.rechnung ?? warum(feld, gelesen: gelesen)).monospacedDigit()
                .font(stil.zeile).foregroundStyle(gelesen || vorschlag != nil ? stil.gedaempft : stil.pruefen).fixedSize(horizontal: false, vertical: true)
            if gross { hauptAntwort(feld).padding(.top, 12) }
            if vorschlag != nil {
                leise([Nebenweg(id: "anders-" + feld.rawValue, titel: T("open.other")) { oeffne(feld) }])
            } else if gelesen {
                aendern(feld)
            } else if entwurf.kannEntfallen(feld) {
                leise([keine(feld)])
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, gross ? Self.unterMarker : 2)
    }

    /// Direkt unter einer Zahl vom Beleg, die in der fremden Währung dasteht: was auf dem Beleg steht und was es umgerechnet ist. Den richtigen Wert
    /// setzt der Hauptknopf ein, wenn der Beleg ihn hergibt; wer bei seiner Zahl bleibt, sagt das ausdrücklich.
    private func fremdeZahl(_ feld: PruefFeld, dran: Bool) -> some View {
        let richtig = entwurf.richtigerWert(feld), da = entwurf.inFremderWaehrung
        let zahl = da?.wert ?? "", fremd = da?.waehrung ?? ""
        return VStack(alignment: .leading, spacing: 0) {
            Text(richtig.map { T("capture.foreign.known", zahl + "\u{00A0}" + fremd, wertText(feld, $0)) } ?? T("capture.foreign.here", zahl, fremd, Steuerland.aktuell.waehrung))
                .font(stil.zeile).monospacedDigit().foregroundStyle(stil.pruefen).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("fremdeZahl")
            if dran {
                if gross { hauptAntwort(feld).padding(.top, 12) }
                leise(wegeBeiFremder(feld, mitVorschlag: richtig != nil))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, gross ? Self.unterMarker : 4)
    }

    private func wegeBeiFremder(_ feld: PruefFeld, mitVorschlag: Bool) -> [Nebenweg] {
        let bleibt = Nebenweg(id: "bleibt-" + feld.rawValue, titel: T("confirm.value", entwurf.wertText(feld) ?? "")) {
            entwurf.bleibtBei(feld)
            weiter(nach: feld)
        }
        // Ohne Vorschlag öffnet schon der Hauptknopf das Feld.
        guard mitVorschlag else { return [bleibt] }
        return [Nebenweg(id: "anders-" + feld.rawValue, titel: T("open.other")) { oeffne(feld) }, bleibt]
    }

    private func wertText(_ feld: PruefFeld, _ wert: Double) -> String { feld == .kurs ? wert.kursGenau : wert.geldImmer }

    /// Setzt einen Wert ein, den die App aus dem Beleg kennt.
    private func uebernimm(_ wert: Double, _ feld: PruefFeld) {
        einmal {
            entwurf.setze(feld, wert.feld(2...(feld == .kurs ? 4 : 2)))
            weiter(nach: feld)
        }
    }

    /// Steht im Feld oder auf dem Beleg ein Wert, den man bestätigen kann?
    private func istGelesen(_ feld: PruefFeld) -> Bool { !entwurf.istLeer(feld) || entwurf.fraglich(feld) != nil }

    /// Beantwortet die Rückfrage, die offen steht: den errechneten Wert übernehmen, den gelesenen bestätigen oder das leere Feld öffnen. Jede
    /// Bestätigung nennt ihren Wert, damit niemand etwas bestätigt, das er gerade nicht sieht.
    private func hauptAntwort(_ feld: PruefFeld) -> some View {
        Group {
            if let wert = feld == falsch ? entwurf.richtigerWert(feld) : entwurf.vorschlag(feld)?.wert {
                Button(T("open.take", wertText(feld, wert))) { uebernimm(wert, feld) }
            } else if feld == falsch {
                Button(entwurf.aendern(feld)) { einmal { oeffne(feld) } }
            } else if istGelesen(feld), let wert = entwurf.wertText(feld) {
                Button(T("confirm.value", wert)) {
                    einmal {
                        entwurf.bestaetige(feld)
                        weiter(nach: feld)
                    }
                }
            } else if feld == .art {
                Menu { artAuswahl } label: { Text(T("open.kind")) }.menuStyle(.button)
            } else {
                Button(entwurf.eintragen(feld)) { einmal { oeffne(feld) } }
            }
        }
        .buttonStyle(HauptTaste())
        .accessibilityHint(entwurf.titel(feld))
        .accessibilityIdentifier("antwort-" + feld.rawValue)
    }

    private func einmal(_ aktion: () -> Void) {
        guard Date.now.timeIntervalSince(geantwortet) > 0.5 else { return }
        geantwortet = .now
        aktion()
    }

    /// Ist die Rückfrage beantwortet, öffnet sich die nächste.
    private func weiter(nach feld: PruefFeld) {
        fokus = nil
        zuletzt = entwurf.frage(nil) ?? feld
        // Der Hauptknopf fragt jetzt etwas anderes: VoiceOver sagt, was.
        if let neu = entwurf.frage(nil) { UIAccessibility.post(notification: .announcement, argument: T("check.named", entwurf.titel(neu))) }
    }

    private func warum(_ feld: PruefFeld, gelesen: Bool) -> String {
        if gelesen {
            if feld == .art { return entwurf.storno ? T("check.storno") : T("check.named", entwurf.titel(feld)) }
            // Auf zwei von drei Käufen und Verkäufen, die so fragen, ist der gelesene Tag nicht der Handelstag: Das muss vor der Antwort dastehen.
            if feld == .datum { return entwurf.tagIstNebentag ? T("check.date.side") : T("check.date.hint", entwurf.titel(.datum)) }
            if let h = entwurf.herleitung(feld) { return T("open.converted", h.rechnung, h.original, h.kurs) }
            if let a = entwurf.widerspruch(feld) { return T(entwurf.abgleichSatz, a.gerechnet.geldImmer, a.beleg.geldImmer) }
            return T("open.compare")
        }
        if feld == .steuern, entwurf.vorSteuern { return T(entwurf.nenntSteuermitteilung ? "open.taxletter" : "open.beforetax") }
        if entwurf.ohneKurs(feld) { return T("open.norate") }
        return T(entwurf.zurueckgehalten.contains(feld) ? "open.unproven" : "open.unread")
    }

    /// „Ändern“ öffnet das Feld, bei der Art gleich die Auswahl.
    @ViewBuilder
    private func aendern(_ feld: PruefFeld) -> some View {
        if feld == .art {
            Menu { artAuswahl } label: { nebenwegText(T("open.change")) }
                .accessibilityLabel(entwurf.titel(feld) + ": " + T("open.change"))
        } else {
            leise([Nebenweg(id: "aendern-" + feld.rawValue, titel: T("open.change")) { oeffne(feld) }])
        }
    }

    private func nebenwegText(_ titel: String) -> some View {
        Text(titel).font(stil.zeile).monospacedDigit().foregroundStyle(stil.akzent).multilineTextAlignment(.leading)
            .frame(minHeight: 44).contentShape(Rectangle())
    }

    private struct Nebenweg: Identifiable {
        let id: String
        let titel: String
        let aktion: () -> Void
    }

    private func keine(_ feld: PruefFeld) -> Nebenweg {
        Nebenweg(id: "keine-" + feld.rawValue, titel: T(feld == .gebuehren ? "open.none.fees" : "open.none.taxes")) {
            entwurf.keine(feld)
            weiter(nach: feld)
        }
    }

    /// Unter dem Feld, solange darin getippt wird: Es gab keine, oder die Bank hat Steuer erstattet statt abgezogen. Ohne diesen Weg würde aus
    /// der Erstattung ein Abzug; an derselben Stelle nimmt man sie zurück.
    @ViewBuilder
    private func beimTippen(_ feld: PruefFeld) -> some View {
        let wege = tippWege(feld)
        if !wege.isEmpty { leise(wege) }
    }

    private func tippWege(_ feld: PruefFeld) -> [Nebenweg] {
        guard entwurf.quelle == .dokument, entwurf.unsicher.contains(feld) else { return [] }
        var liste: [Nebenweg] = []
        if entwurf.offenePruefung.contains(feld), entwurf.kannEntfallen(feld) { liste.append(keine(feld)) }
        if feld == .steuern, entwurf.kannGutschriftSein {
            liste.append(Nebenweg(id: "erstattung-steuern", titel: T(entwurf.steuerGutgeschrieben ? "open.withheld" : "open.refund")) { entwurf.steuerGutgeschrieben.toggle() })
        }
        return liste
    }

    /// Nebeneinander, solange alle in eine Zeile passen; der zweite Weg steht rechts.
    @ViewBuilder
    private func leise(_ wege: [Nebenweg]) -> some View {
        let tasten = ForEach(wege) { weg in
            Button(action: weg.aktion) { nebenwegText(weg.titel) }
            .buttonStyle(.plain)
            .accessibilityIdentifier(weg.id)
        }
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { tasten }.fixedSize(horizontal: true, vertical: false)
            VStack(alignment: .leading, spacing: 0) { tasten }.fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func kurzTaste(_ titel: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(titel).font(stil.zeileStark).monospacedDigit().foregroundStyle(stil.akzent).multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// „1.234“ kann tausend oder eins Komma zwei heißen, wenn App und Tastatur verschieden schreiben: der Nutzer sagt, was gemeint ist.
    private func deutung(_ feld: PruefFeld) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("input.which")).font(stil.notiz).foregroundStyle(stil.pruefen).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 24) {
                ForEach(entwurf.deutungen(feld), id: \.self) { wert in
                    kurzTaste(wert.feld(2...8)) { entwurf.setze(feld, wert.genau) }
                }
            }
        }
    }

    @ViewBuilder
    private func eingabe(_ feld: PruefFeld, minHoehe: CGFloat) -> some View {
        switch feld {
        case .art: anker(artWahl, .art, an: !gross).frame(minHeight: minHoehe)
        case .datum: datumWahl(minHoehe)
        case .name: tippflaeche(namensFeld, .name, minHoehe)
        default: tippflaeche(textFeld(feld), feld, minHoehe)
        }
    }

    /// Die ganze Zeile, mindestens 44 hoch, öffnet das Feld.
    private func tippflaeche(_ inhalt: some View, _ feld: PruefFeld, _ minHoehe: CGFloat) -> some View {
        anker(inhalt, feld, an: !gross)
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity, minHeight: minHoehe, alignment: .leading)
            .contentShape(Rectangle().inset(by: -ueberhang))
            .onTapGesture { tippe(feld) }
    }

    /// Hier liegt der Marker: auf der ganzen Zeile, bei sehr großer Schrift nur auf dem Wert.
    @ViewBuilder
    private func anker(_ inhalt: some View, _ feld: PruefFeld, an: Bool) -> some View {
        if an { inhalt.anchorPreference(key: Zeilenanker.self, value: .bounds) { [feld: $0] } } else { inhalt }
    }

    private func beschriftung(_ text: String) -> some View {
        Text(text).font(stil.zeile).foregroundStyle(stil.gedaempft).multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true).layoutPriority(1)
    }

    /// Eine Eingabe in ein unsicheres Feld gilt als Bestätigung dieses Felds.
    private func bindung(_ feld: PruefFeld) -> Binding<String> {
        Binding(get: { entwurf.text(feld) }, set: { entwurf.setze(feld, $0) })
    }

    /// Muss dieses leere Feld noch gefüllt werden?
    private func noetig(_ feld: PruefFeld) -> Bool { entwurf.offenePruefung.contains(feld) || entwurf.fehlend.contains(feld) }

    /// Ein leeres Feld sagt, was hier zu tun ist, und nie, was es enthielte.
    private func aufforderung(_ feld: PruefFeld) -> String {
        guard noetig(feld) else { return T("open.optional") }
        // Nur die eine Rückfrage sagt „fehlt“, der Hauptknopf beantwortet sie; jede andere offene Zeile wartet ruhig auf einen Tipp.
        return T(entwurf.offenePruefung.contains(feld) && feld == frage ? "open.missing" : "open.enter")
    }

    private func aufforderungsFarbe(_ feld: PruefFeld) -> Color {
        !noetig(feld) ? stil.freiwillig : entwurf.offenePruefung.contains(feld) ? offenFarbe(feld) : stil.akzent
    }

    /// Höchstens eine Angabe ist rot: die, nach der gerade gefragt wird. Die übrigen offenen sind antippbar wie jede Taste.
    private func offenFarbe(_ feld: PruefFeld) -> Color { feld == frage ? stil.pruefen : stil.akzent }

    private func platzhalter(_ feld: PruefFeld) -> Text {
        Text(entwurf.fraglich(feld).map { $0 + "?" } ?? aufforderung(feld)).foregroundStyle(aufforderungsFarbe(feld))
    }

    private func feldSchrift(_ feld: PruefFeld) -> Font { !entwurf.istLeer(feld) ? stil.zahl : noetig(feld) ? stil.zahl : stil.text }

    /// Zahl oder Kennung: Das Feld ist so breit wie sein Inhalt, damit das Währungszeichen direkt daneben steht; antippbar ist die ganze Zeile.
    private func textFeld(_ feld: PruefFeld) -> some View {
        // Mit Wert ohne Platzhalter: Das Feld richtete seine Breite sonst nach dem längeren von beiden, und das Währungszeichen stünde abseits.
        let titel = entwurf.titel(feld), leer = entwurf.text(feld).isEmpty, offen = entwurf.offenePruefung.contains(feld)
        let zeichen = feld.istGeld && !leer ? Waehrungszeichen() : nil
        let ansage: String = [offen ? T("check.named", titel) : titel, zeichen?.text].compactMap { $0 }.joined(separator: ", ")
        let wert = HStack(alignment: .firstTextBaseline, spacing: 8) {
            stift(feld)
            HStack(alignment: .firstTextBaseline, spacing: zeichen?.abstand ?? 0) {
                if let zeichen, zeichen.vorn { Text(zeichen.text).accessibilityHidden(true) }
                TextField(titel, text: bindung(feld), prompt: leer ? platzhalter(feld) : Text(verbatim: ""))
                    .keyboardType(feld == .isin ? .asciiCapable : .decimalPad)
                    .textInputAutocapitalization(feld == .isin ? .characters : .never)
                    .autocorrectionDisabled()
                    .multilineTextAlignment(gross ? .leading : .trailing)
                    .focused($fokus, equals: feld)
                    .fixedSize()
                    // Erst die Rückfrage, dann das Feld: Ein Tipp auf die Zahl zählt wie einer auf die Zeile.
                    .allowsHitTesting(!offen || feld == frage)
                    .accessibilityLabel(ansage)
                if let zeichen, !zeichen.vorn { Text(zeichen.text).accessibilityHidden(true) }
                if offen, !leer { Text(verbatim: "?").accessibilityHidden(true) }
            }
        }
        .font(feldSchrift(feld))
        .monospacedDigit()
        .foregroundStyle(entwurf.unlesbar(feld) || (feld == falsch && fokus != feld) ? stil.pruefen : offen && !leer ? offenFarbe(feld) : stil.tinte)
        return FlexZeile(ausrichtung: .firstTextBaseline, knapp: true) {
            beschriftung(titel)
            FlexLuecke()
            anker(wert, feld, an: gross)
        }
    }

    /// Links vom Wert, damit die Spalte der Zahlen bündig bleibt.
    @ViewBuilder
    private func stift(_ feld: PruefFeld) -> some View {
        if mitStift(feld) {
            let mass: CGFloat = gross ? 26 : 16
            Stiftform().stroke(stil.akzent, style: StrokeStyle(lineWidth: mass * 0.095, lineCap: .round, lineJoin: .round))
                .frame(width: mass, height: mass)
                // Sitzt mittig zu den Ziffern statt auf ihrer Grundlinie.
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] - mass * 0.17 }
                .accessibilityHidden(true)
        }
    }

    /// Der Name darf umbrechen; die Eingabetaste schließt die Tastatur, statt eine neue Zeile zu beginnen.
    private var namensFeld: some View {
        // Mittig ausgerichtet: Ein leeres mehrzeiliges Feld hat keine brauchbare Grundlinie.
        FlexZeile(ausrichtung: .center, abstand: 4, knapp: true) {
            beschriftung(entwurf.titel(.name))
            FlexLuecke()
            anker(namensWert, .name, an: gross)
        }
    }

    private var namensWert: some View {
        HStack(spacing: 8) {
            stift(.name)
            if !nameOffen, !entwurf.istLeer(.name) {
                // Solange niemand tippt, steht der Name gut umgebrochen da; ein Tipp macht ihn zum Feld.
                Text(Kurzname.voll(entwurf.name)).font(stil.zahl).foregroundStyle(stil.tinte)
                    .multilineTextAlignment(gross ? .leading : .trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(entwurf.titel(.name) + ", " + entwurf.name)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { oeffne(.name) }
            } else {
            TextField(T("field.name"), text: Binding(get: { entwurf.name }, set: { neu in
                if neu.contains("\n") { fokus = nil }
                entwurf.setze(.name, neu.replacingOccurrences(of: "\n", with: ""))
            }), prompt: platzhalter(.name), axis: .vertical)
                .lineLimit(1...4)
                .autocorrectionDisabled()
                .multilineTextAlignment(gross ? .leading : .trailing)
                .focused($fokus, equals: .name)
                .font(feldSchrift(.name))
                .foregroundStyle(stil.tinte)
            }
        }
    }

    /// Eine Auswahl gilt als Bestätigung, wie beim Tippen in ein Feld. War die Art nicht zu lesen, ist noch nichts ausgewählt.
    @ViewBuilder
    private var artWahl: some View {
        if entwurf.istLeer(.art) {
            FlexZeile(ausrichtung: .center, knapp: true) {
                beschriftung(T("field.kind"))
                FlexLuecke()
                anker(Text(T(frage == .art ? "open.missing" : "open.pick")).font(stil.zahl).foregroundStyle(offenFarbe(.art)), .art, an: gross)
            }
            .contentShape(Rectangle())
            .onTapGesture { tippe(.art) }
        } else {
            let offen = entwurf.offenePruefung.contains(.art)
            menue(T("field.kind"), entwurf.art.titel + (offen ? "?" : ""), feld: .art, farbe: offen ? offenFarbe(.art) : stil.akzent) { artAuswahl }
        }
    }

    private var artAuswahl: some View {
        Picker(T("field.kind"), selection: Binding<BuchungsArt?>(get: { entwurf.istLeer(.art) ? nil : entwurf.art }, set: { neu in
            guard let neu else { return }
            entwurf.waehle(art: neu)
            zuletzt = entwurf.frage(nil) ?? .art
        })) {
            ForEach(entwurf.art == .bestand ? BuchungsArt.allCases : BuchungsArt.waehlbar) { Text($0.titel).tag(Optional($0)) }
        }
    }

    private var papierWahl: some View {
        menue(T("position.type"), entwurf.papierArt.titel) {
            Picker(T("position.type"), selection: $entwurf.papierArt) {
                ForEach(PapierArt.allCases) { Text($0.titel).tag($0) }
            }
        }
    }

    private func menue<Wahl: View>(_ titel: String, _ wert: String, feld: PruefFeld? = nil, farbe: Color = stil.akzent, @ViewBuilder _ wahl: () -> Wahl) -> some View {
        // Vorab bauen: `FlexZeile` hebt ihren Inhalt auf, die übergebene Funktion darf das nicht.
        let auswahl = wahl()
        let knopf = Menu { auswahl } label: {
            HStack(spacing: 6) {
                Text(wert).font(stil.zahl).multilineTextAlignment(.leading)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(farbe)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(titel)
        .accessibilityValue(wert)
        return FlexZeile(ausrichtung: .center, knapp: true) {
            beschriftung(titel)
            FlexLuecke()
            anker(knopf, feld ?? .art, an: gross && feld != nil)
        }
    }

    private var datumZeile: some View {
        FlexZeile(ausrichtung: .firstTextBaseline, knapp: true) {
            beschriftung(entwurf.titel(.datum))
            FlexLuecke()
            anker(datumWert, .datum, an: gross)
        }
    }

    private var datumWert: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if let datum = entwurf.datum {
                stift(.datum)
                Text(datum.local(date: .numeric, time: .omitted)).font(stil.zahl).monospacedDigit().foregroundStyle(stil.tinte)
            } else if let tag = entwurf.fraglich(.datum) {
                Text(tag + "?").font(stil.zahl).monospacedDigit().foregroundStyle(offenFarbe(.datum))
            } else {
                let fehlt = entwurf.offenePruefung.contains(.datum) && frage == .datum
                Text(T(fehlt ? "open.missing" : "open.pick")).font(stil.zahl).foregroundStyle(fehlt ? stil.pruefen : stil.akzent)
            }
        }
    }

    private func datumWahl(_ minHoehe: CGFloat) -> some View {
        Button {
            if datumOffen { withAnimation(ruhig ? nil : .easeInOut(duration: 0.2)) { datumOffen = false } } else { tippe(.datum) }
        } label: {
            anker(datumZeile, .datum, an: !gross)
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity, minHeight: minHoehe, alignment: .leading)
            .contentShape(Rectangle().inset(by: -ueberhang))
        }
        .buttonStyle(.plain)
    }

    private func oeffneDatum() {
        fokus = nil
        zuletzt = .datum
        withAnimation(ruhig ? nil : .easeInOut(duration: 0.2)) { datumOffen = true }
    }

    /// Ohne gewähltes Datum steht der Kalender auf dem Tag, der auf dem Beleg steht, sonst auf heute; heute selbst wählt man mit der Zeile darunter.
    private var kalender: some View {
        VStack(alignment: .leading, spacing: 0) {
            DatePicker(entwurf.titel(.datum), selection: Binding(get: { entwurf.datum ?? entwurf.andererTag ?? jetzt }, set: { waehle($0) }), displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(stil.akzent)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            if entwurf.datum == nil, entwurf.andererTag == nil { kurzTaste(T("open.today", jetzt.local(date: .numeric, time: .omitted))) { waehle(jetzt) } }
        }
    }

    private func waehle(_ tag: Date) {
        entwurf.waehle(datum: tag)
        datumOffen = false
        zuletzt = entwurf.frage(nil) ?? .datum
    }

    // MARK: Unter dem Blatt

    /// Rechnung wie unter jedem Beleg; geht sie nicht auf, steht dort, was nicht passt. Danach die Umrechnung.
    @ViewBuilder
    private var pruefungen: some View {
        if let probe = entwurf.rechenprobe {
            Text(probe.text)
                .font(probe.passt ? stil.abschnitt : stil.zeile)
                .foregroundStyle(probe.passt ? stil.tinte : stil.pruefen)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, eng ? 10 : 15)
                .accessibilityLabel(T("check.math.title") + ": " + probe.text)
        }
        if let summe = entwurf.summenzeile, entwurf.rechenprobe?.passt != false {
            Text(summe)
                .font(stil.abschnitt)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, entwurf.rechenprobe == nil ? (eng ? 10 : 15) : 4)
        }
        // Fehlt noch ein Betrag, kann die Rechnung nicht aufgehen.
        if let a = entwurf.abgleich, !a.passt, !betragFehlt {
            hinweis(T(entwurf.abgleichSatz, a.gerechnet.geldImmer, a.beleg.geldImmer), pruefen: true)
        }
        if let netto = entwurf.nachSteuern { hinweis(T("check.aftertax", netto.geldImmer)) }
        if entwurf.art == .kapitalmassnahme { hinweis(T("capture.corporate.footer")) }
        if let fremd = entwurf.fremdwaehrung {
            if let kurs = entwurf.gedruckterKurs {
                hinweis(T("capture.foreign.rate", fremd, kurs.text))
                if entwurf.umrechnungUnsicher { hinweis(T("capture.foreign.doubt"), pruefen: true) }
            } else if entwurf.brauchtUmrechnung {
                hinweis(T(entwurf.nenntKurs ? "capture.foreign.unsure" : "capture.foreign.missing", fremd, Steuerland.aktuell.waehrung), pruefen: true)
            } else if entwurf.nenntKurs, entwurf.zeigtUmgerechnetes {
                // Die Richtung des Kurses ist nicht bewiesen: Die App sagt nur, dass sie mit ihm umgerechnet hat.
                hinweis(T("capture.foreign.converted", fremd, entwurf.gelesenes?.gerechneterKurs?.zahl.feld(2...8) ?? "", Steuerland.aktuell.waehrung))
            }
        }
    }

    private var betragFehlt: Bool { entwurf.offenePruefung.contains { $0.istGeld && entwurf.istLeer($0) } }

    private func hinweis(_ text: String, pruefen: Bool = false) -> some View {
        Text(text).font(stil.zeile).foregroundStyle(pruefen ? stil.pruefen : stil.gedaempft)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
    }

    private var weitere: some View {
        VStack(alignment: .leading, spacing: 0) {
            // „Weitere Angaben“ und „Verwerfen“ in einer Zeile; nur wenn beide Wörter zu lang sind, untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    weitereTaste.fixedSize()
                    Spacer(minLength: 16)
                    if verwerfbar { verwerfen.fixedSize() }
                }
                VStack(alignment: .leading, spacing: 0) {
                    weitereTaste
                    if verwerfbar { verwerfen }
                }
            }
            if mehrOffen { weitereZeilen }
        }
    }

    private var weitereTaste: some View {
        Button { withAnimation(ruhig ? nil : .easeInOut(duration: 0.2)) { mehrOffen.toggle() } } label: {
            HStack(spacing: 8) {
                Text(T("capture.further")).font(stil.reiheStark).foregroundStyle(stil.akzent).multilineTextAlignment(.leading)
                Pfeil(nach: mehrOffen ? .oben : .unten, farbe: stil.akzent)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var verwerfbar: Bool { korrektur ? onLoeschen != nil : entwurf.begonnen }

    private var verwerfen: some View {
        Button(action: korrektur ? onLoeschen ?? onVerwerfen : onVerwerfen) {
            Text(korrektur ? T("booking.delete") : nochOffen > 0 ? T("capture.skip") : T("capture.discard")).font(stil.reihe).foregroundStyle(stil.minus).multilineTextAlignment(.leading)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var weitereZeilen: some View {
        VStack(spacing: 0) {
            gruppe(entwurf.weitereFelder)
            if gross { Linie().padding(.horizontal, Prueflage.textrand) }
            papierWahl.frame(minHeight: 44).padding(.vertical, gross ? 12 : 0).padding(.horizontal, Prueflage.textrand)
            if entwurf.kannGutschriftSein {
                FlexZeile(ausrichtung: .center) {
                    beschriftung(T("field.taxcredit"))
                    FlexLuecke()
                    Toggle(T("field.taxcredit"), isOn: $entwurf.steuerGutgeschrieben).labelsHidden().tint(stil.akzent)
                }
                .frame(minHeight: 44)
                .padding(.horizontal, Prueflage.textrand)
            }
            // Eine Uhrzeit gibt es erst zu einem Tag.
            if let datum = entwurf.datum { uhrzeit(datum) }
        }
        .padding(.vertical, 6)
        .modifier(Markiert(feld: PruefFeld.allCases.first { markiert($0) }, band: false, rahmen: !mitBeleg, gross: gross, ruhig: ruhig))
        .padding(.trailing, platz)
    }

    private func uhrzeit(_ datum: Date) -> some View {
        FlexZeile(ausrichtung: .center) {
            beschriftung(T("field.time"))
            FlexLuecke()
            DatePicker(T("field.time"), selection: Binding(get: { datum }, set: { entwurf.datum = $0; entwurf.mitUhrzeit = true }),
                       displayedComponents: .hourAndMinute)
                .labelsHidden()
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .frame(minHeight: 44)
        .padding(.horizontal, Prueflage.textrand)
    }

    @ViewBuilder
    private var nebenwege: some View {
        if vonHand, darfSpeichern {
            Button { onSpeichern(entwurf, true) } label: {
                Text(T("capture.save.next")).font(stil.reihe).foregroundStyle(stil.akzent).multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Fester Fuß, damit der Hauptknopf ohne Rollen zu sehen ist; nur bei größter Schrift steht er am Ende der Seite. Solange etwas offen ist,
    /// beantwortet der Knopf die eine Rückfrage, darüber steht, wie viel noch fehlt. „Speichern“ gibt es erst danach, auch nicht neben einer Zahl
    /// in der falschen Währung.
    private var fuss: some View {
        VStack(spacing: 8) {
            if let fehlt = entwurf.wasFehlt ?? falsch.map({ T("confirm.left", entwurf.titel($0)) }) {
                // VoiceOver nennt alle offenen Angaben beim Namen.
                Text(entwurf.offeneZahl > 1 ? T("open.count", String(entwurf.offeneZahl)) : fehlt).accessibilityLabel(fehlt).font(stil.notiz).foregroundStyle(stil.gedaempft).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true).nebenbei()
            }
            if let frage, !gross {
                hauptAntwort(frage)
            } else {
                Button(nochOffen > 0 ? T("capture.save.continue", String(nochOffen)) : T("common.save")) { einmal { onSpeichern(entwurf, nochOffen > 0) } }
                    .buttonStyle(HauptTaste())
                    .disabled(!darfSpeichern)
                    .accessibilityIdentifier("speichern")
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// Stift in dünnem Strich, Feld 16.
struct Stiftform: Shape {
    func path(in r: CGRect) -> Path {
        let s = r.width / 16
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
        var p = Path()
        p.move(to: pt(2.2, 13.8))
        p.addLine(to: pt(3, 10.4))
        p.addLine(to: pt(10.3, 3.1))
        p.addQuadCurve(to: pt(12.9, 5.7), control: pt(12.9, 2.1))
        p.addLine(to: pt(5.6, 13))
        p.closeSubpath()
        p.move(to: pt(8.9, 4.5))
        p.addLine(to: pt(11.5, 7.1))
        return p
    }
}

/// Ein Blatt Papier mit dem Marker hinter einer seiner Zeilen, beim Beleg mit dem Band, das von oben hineinläuft.
/// Reihenfolge von hinten: Fläche, Band, Rand, Text.
private struct Markiert: ViewModifier {
    let feld: PruefFeld?
    let band: Bool
    /// Unter einem Beleg steht das Blatt ohne eigenen Kasten: Gerahmt ist dort nur der Beleg.
    let rahmen: Bool
    let gross: Bool
    let ruhig: Bool

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(rahmen ? stil.papierRand : .clear, lineWidth: 1))
            .backgroundPreferenceValue(Zeilenanker.self) { anker in
                GeometryReader { geo in
                    if let feld, let ort = anker[feld] {
                        zeichne(strich(geo[ort], feld), rand: geo.size.width).transition(.identity)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .background(rahmen ? stil.papier : .clear, in: RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
    }

    /// Der Marker reicht je Seite etwas über den Text. Die Auswahl der Art ist wegen ihrer Tippfläche höher als ihr Text.
    private func strich(_ r: CGRect, _ feld: PruefFeld) -> CGRect {
        let text = feld == .art && !gross ? r.insetBy(dx: 0, dy: max(0, (r.height - 20) / 2)) : r
        return Markerlage.strich(text)
    }

    private func zeichne(_ r: CGRect, rand: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if band {
                // Ohne Übergang: Beides steht sofort da und blendet nicht erst ein.
                BandAnkunft(zeile: r, rand: rand, gross: gross).fill(stil.markeBand).transition(.identity)
            } else {
                Markerstrich().fill(stil.markeZeile).frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY).transition(.identity)
            }
        }
        // Nur beim Wechsel des Felds: Beim Öffnen und Umbrechen soll nichts hinterherlaufen.
        .animation(ruhig ? nil : .easeInOut(duration: 0.3), value: feld)
    }
}
