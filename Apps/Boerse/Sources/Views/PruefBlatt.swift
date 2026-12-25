import SwiftUI

/// Lage jeder Zeile im Blatt (ihr Text, nicht die Tippfläche); daran liegen Marker und Band.
private struct Zeilenanker: PreferenceKey {
    static let defaultValue: [PruefFeld: Anchor<CGRect>] = [:]
    static func reduce(value: inout [PruefFeld: Anchor<CGRect>], nextValue: () -> [PruefFeld: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Prüfen, von Hand eingeben und korrigieren: oben der Ausschnitt des Belegs, darunter ein Blatt mit den gelesenen Angaben. Ein Band verbindet
/// die gewählte Zeile mit der Stelle, an der sie auf dem Beleg steht. Unsicheres steht zuoberst und wird einzeln bestätigt.
struct EntwurfFormular: View {
    @Binding var entwurf: Entwurf
    var fortschritt: String? = nil
    var nochOffen = 0
    var bestaetigung: String? = nil
    /// Gespeicherte Buchung wird korrigiert: nur „Speichern“, Abbrechen steht in der Leiste.
    var korrektur = false
    let onSpeichern: (Entwurf, Bool) -> Void
    let onVerwerfen: () -> Void

    /// `-shotMore YES` öffnet „Weitere Angaben“ nur für ein Bildschirmfoto.
    @State private var mehrOffen = Foto.an && UserDefaults.standard.bool(forKey: "shotMore")
    @State private var datumOffen = false
    /// Kleines iPhone: Der Name steht als erste Zeile ohne Beschriftung; angetippt wird er zum Feld.
    @State private var nameOffen = false
    /// Zuletzt angetippte Zeile: Auf ihr liegt der Marker, auch wenn die Tastatur zu ist.
    /// `-shotFeld kurs` wählt für ein Bildschirmfoto eine andere.
    @State private var zuletzt = Foto.an ? UserDefaults.standard.string(forKey: "shotFeld").flatMap(PruefFeld.init(rawValue:)) : nil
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
        return zuletzt ?? entwurf.offenePruefung.first ?? .betrag
    }
    /// Das Band steht nur, wenn es auf dem Beleg eine eindeutige Stelle zu diesem Feld gibt und die Zeile im Blatt steht.
    private var mitBand: Bool {
        mitBeleg && !gross && !entwurf.bandStellen(gewaehlt).isEmpty && !(kurzerName && gewaehlt == .name)
            && (entwurf.unsichereFelder + entwurf.hauptfelder).contains(gewaehlt)
    }
    /// So viel Platz lassen beide Blätter rechts für das Band. Ohne Band nehmen sie die volle Breite ein.
    private var platz: CGFloat { mitBand ? Prueflage.platz : 0 }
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
    /// Drei Zeilen des Belegs, die gewählte in der Mitte: Alle Zahlen stehen nur einmal da, im Blatt darunter.
    private let belegHoehe: CGFloat = 95
    /// In der gewählten Zeile zeigt ein Stift, dass man die Zahl ändern kann. Leere Felder haben stattdessen ihre Aufforderung.
    private func mitStift(_ feld: PruefFeld) -> Bool { entwurf.quelle == .dokument && feld == gewaehlt && !entwurf.istLeer(feld) }
    /// Speichern erst, wenn alle Pflichtangaben da sind und jedes unsichere Feld einzeln bestätigt ist.
    private var darfSpeichern: Bool { entwurf.kannSpeichern && entwurf.offenePruefung.isEmpty }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: gross ? [] : [.sectionHeaders]) {
                kopf
                Section { inhalt } header: { ausschnitt }
            }
            .textGrenze()
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) { if fokus == nil { fuss } }
        .onChange(of: fokus) { alt, neu in
            if let alt { entwurf.bearbeite(alt, an: false) }
            // Auch ein anfangs leerer Name bleibt ein Feld, solange die Tastatur darauf steht.
            nameOffen = neu == .name
            if let neu {
                entwurf.bearbeite(neu, an: true)
                zuletzt = neu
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
            BelegAusschnitt(entwurf: entwurf, feld: gewaehlt, hoehe: 112, gross: true).padding(.bottom, 4)
        } else if mitBeleg {
            BelegAusschnitt(entwurf: entwurf, feld: gewaehlt, hoehe: belegHoehe, mitBand: mitBand)
                .padding(.trailing, platz)
                .padding(.top, eng ? 4 : 8)
                .padding(.bottom, eng ? 4 : 8)
                .animation(ruhig ? nil : .easeInOut(duration: 0.3), value: platz)
                .background(stil.grund.padding(.horizontal, -stil.rand))
        }
    }

    // MARK: Blatt

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            blatt.padding(.trailing, platz).padding(.top, mitBeleg ? (eng ? 4 : 8) : 0)
                .animation(ruhig ? nil : .easeInOut(duration: 0.3), value: platz)
            pruefungen
            weitere.padding(.top, 6)
            nebenwege
        }
    }

    private var blatt: some View {
        VStack(spacing: 0) {
            if kurzerName { nameKurz }
            gruppe(entwurf.unsichereFelder)
            if !entwurf.unsichereFelder.isEmpty { Linie().padding(.horizontal, Prueflage.textrand).padding(.vertical, 6) }
            gruppe(entwurf.hauptfelder.filter { $0 != .name || !kurzerName })
        }
        .padding(.vertical, mitBeleg ? 0 : 9)
        .modifier(Markiert(feld: PruefFeld.allCases.first { markiert($0) }, band: mitBand, rahmen: !mitBeleg, gross: gross, ruhig: ruhig))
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
        guard feld == .name, !nameOffen, !entwurf.istLeer(.name) else { return fokus = feld }
        nameOffen = true
        // Erst muss das Feld dastehen, dann bekommt es die Tastatur.
        Task { @MainActor in fokus = .name }
    }

    private func feldZeile(_ feld: PruefFeld) -> some View {
        let offen = entwurf.offenePruefung.contains(feld), leer = entwurf.istLeer(feld)
        return VStack(alignment: .leading, spacing: 0) {
            eingabe(feld, minHoehe: offen && leer && !eng ? 52 : zeilenHoehe)
            if feld == .datum, datumOffen { kalender }
            if !entwurf.deutungen(feld).isEmpty { deutung(feld) }
            if offen { if leer { nichtErkannt(feld) } else { bestaetigen(feld) } }
        }
        .padding(.vertical, gross ? 12 : 0)
        .padding(.horizontal, Prueflage.textrand)
    }

    /// Bei größter Schrift 8 frei unter der Kante des Markers.
    private static let unterMarker = 8 + Markerlage.zeile.height

    /// Unter einem offenen Feld ohne Wert: ein Satz, warum es leer ist, bei Gebühren und Steuern „Keine Gebühren“ oder „Keine Steuern“ und beim Kurs das Ergebnis aus Kurswert
    /// und Stückzahl.
    @ViewBuilder
    private func nichtErkannt(_ feld: PruefFeld) -> some View {
        let ohneKurs = feld.istGeld && entwurf.fremdwaehrung != nil && entwurf.umrechnung == nil
        let grund = Text(T(ohneKurs ? "open.norate" : "open.unread"))
            .font(stil.notiz).foregroundStyle(stil.pruefen)
        if entwurf.kannEntfallen(feld) {
            nebenOderUnter(grund, keine(feld)).padding(.top, gross ? Self.unterMarker : -10)
        } else {
            grund.fixedSize(horizontal: false, vertical: true).padding(.top, gross ? Self.unterMarker : eng ? -4 : -6).padding(.bottom, 8)
        }
        if let vorschlag = entwurf.vorschlag(feld) { uebernehmen(feld, vorschlag.rechnung, vorschlag.wert) }
    }

    /// Satz links, Taste rechts. Passt der Satz daneben nicht in eine Zeile, steht die Taste darunter, statt ihn umzubrechen.
    @ViewBuilder
    private func nebenOderUnter(_ satz: Text, _ taste: some View, darunter: HorizontalAlignment = .trailing) -> some View {
        if gross {
            VStack(alignment: .leading, spacing: 0) { satz.fixedSize(horizontal: false, vertical: true); taste }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) { satz.fixedSize(); Spacer(minLength: 12); taste.fixedSize() }
                VStack(alignment: .leading, spacing: 0) {
                    satz.fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                    taste.frame(maxWidth: .infinity, alignment: Alignment(horizontal: darunter, vertical: .center))
                }
            }
        }
    }

    /// Gebühren und Steuern dürfen fehlen: Die Taste trägt 0 ein.
    private func keine(_ feld: PruefFeld) -> some View {
        let wort = T(feld == .gebuehren ? "open.none.fees" : "open.none.taxes")
        return kurzTaste(wort) {
            fokus = nil
            entwurf.keine(feld)
            zuletzt = entwurf.offenePruefung.first ?? feld
        }
        .accessibilityLabel(entwurf.titel(feld) + ": " + wort)
        .accessibilityIdentifier("keine-" + feld.rawValue)
    }

    /// Links, woher der Vorschlag kommt, rechts die Taste; bei größter Schrift und langen Beträgen die Rechnung darüber, nie umgebrochen.
    private func uebernehmen(_ feld: PruefFeld, _ rechnung: String, _ wert: Double) -> some View {
        let weg = Text(rechnung).font(stil.zeile).monospacedDigit().foregroundStyle(stil.gedaempft)
        let taste = kurzTaste(T("open.take", feld == .kurs ? wert.kursGenau : wert.geldImmer)) {
            fokus = nil
            entwurf.setze(feld, wert.feld(2...(feld == .kurs ? 4 : 2)))
            zuletzt = entwurf.offenePruefung.first ?? feld
        }
        return Group {
            if gross {
                VStack(alignment: .leading, spacing: 4) { weg; taste }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 0) { weg.fixedSize(); Spacer(minLength: 12); taste }
                    VStack(alignment: .leading, spacing: 0) {
                        weg.padding(.top, 8)
                        taste.frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .padding(.top, -8)
            }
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

    /// Unter einer unsicheren Zeile mit Wert: was zu tun ist, rechts die Bestätigung.
    private func bestaetigen(_ feld: PruefFeld) -> some View {
        let satz = Text(feld == .datum && entwurf.tagIstNebentag ? T("check.date.other") : feld == .art && entwurf.storno ? T("check.storno") : T("check.named", entwurf.titel(feld)))
            .font(stil.zeile).foregroundStyle(stil.pruefen)
        let taste = kurzTaste(T("confirm.ok")) {
            entwurf.bestaetigt.insert(feld)
            zuletzt = entwurf.offenePruefung.first ?? feld
        }
        return nebenOderUnter(satz, taste.accessibilityLabel(entwurf.titel(feld) + ": " + T("confirm.ok")), darunter: .leading)
            .padding(.top, gross ? Self.unterMarker : -9)
            .padding(.bottom, 4)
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
            .onTapGesture { oeffne(feld) }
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
        return T(feld == .kurs && mitBeleg ? "open.price" : "open.enter")
    }

    private func platzhalter(_ feld: PruefFeld) -> Text {
        Text(aufforderung(feld)).foregroundStyle(noetig(feld) ? stil.akzent : stil.freiwillig)
    }

    private func feldSchrift(_ feld: PruefFeld) -> Font { !entwurf.istLeer(feld) ? stil.zahl : noetig(feld) ? stil.zahl : stil.text }

    /// Zahl oder Kennung: Das Feld ist so breit wie sein Inhalt, damit das Währungszeichen direkt daneben steht; antippbar ist die ganze Zeile.
    private func textFeld(_ feld: PruefFeld) -> some View {
        // Mit Wert ohne Platzhalter: Das Feld richtete seine Breite sonst nach dem längeren von beiden, und das Währungszeichen stünde abseits.
        let titel = entwurf.titel(feld), leer = entwurf.text(feld).isEmpty
        let zeichen = feld.istGeld && !leer ? Waehrungszeichen() : nil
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
                    .accessibilityLabel(zeichen.map { titel + ", " + $0.text } ?? titel)
                if let zeichen, !zeichen.vorn { Text(zeichen.text).accessibilityHidden(true) }
            }
        }
        .font(feldSchrift(feld))
        .monospacedDigit()
        .foregroundStyle(entwurf.unlesbar(feld) ? stil.pruefen : stil.tinte)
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
    private var artWahl: some View {
        let offen = entwurf.istLeer(.art)
        return menue(T("field.kind"), offen ? T("open.kind") : entwurf.art.titel, feld: .art) {
            Picker(T("field.kind"), selection: Binding<BuchungsArt?>(get: { entwurf.istLeer(.art) ? nil : entwurf.art }, set: { neu in
                guard let neu else { return }
                entwurf.waehle(art: neu)
                zuletzt = entwurf.offenePruefung.first ?? .art
            })) {
                ForEach(BuchungsArt.allCases) { Text($0.titel).tag(Optional($0)) }
            }
        }
    }

    private var papierWahl: some View {
        menue(T("position.type"), entwurf.papierArt.titel) {
            Picker(T("position.type"), selection: $entwurf.papierArt) {
                ForEach(PapierArt.allCases) { Text($0.titel).tag($0) }
            }
        }
    }

    private func menue<Wahl: View>(_ titel: String, _ wert: String, feld: PruefFeld? = nil, @ViewBuilder _ wahl: () -> Wahl) -> some View {
        // Vorab bauen: `FlexZeile` hebt ihren Inhalt auf, die übergebene Funktion darf das nicht.
        let auswahl = wahl()
        let knopf = Menu { auswahl } label: {
            HStack(spacing: 6) {
                Text(wert).font(stil.zahl).multilineTextAlignment(.leading)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(stil.akzent)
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
            } else {
                Text(T(mitBeleg ? "open.date" : "open.pick")).font(stil.zahl).foregroundStyle(stil.akzent)
            }
        }
    }

    private func datumWahl(_ minHoehe: CGFloat) -> some View {
        Button {
            fokus = nil
            zuletzt = .datum
            withAnimation(ruhig ? nil : .easeInOut(duration: 0.2)) { datumOffen.toggle() }
        } label: {
            anker(datumZeile, .datum, an: !gross)
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity, minHeight: minHoehe, alignment: .leading)
            .contentShape(Rectangle().inset(by: -ueberhang))
        }
        .buttonStyle(.plain)
    }

    /// Ohne gewähltes Datum steht der Kalender nur auf dem heutigen Monat; heute selbst wählt man mit der Zeile darunter.
    private var kalender: some View {
        VStack(alignment: .leading, spacing: 0) {
            DatePicker(entwurf.titel(.datum), selection: Binding(get: { entwurf.datum ?? jetzt }, set: { waehle($0) }), displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(stil.akzent)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            if entwurf.datum == nil { kurzTaste(T("open.today", jetzt.local(date: .numeric, time: .omitted))) { waehle(jetzt) } }
        }
    }

    private func waehle(_ tag: Date) {
        entwurf.waehle(datum: tag)
        datumOffen = false
        zuletzt = entwurf.offenePruefung.first ?? .datum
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
        // Fehlen die Gebühren noch, steht der Unterschied schon als Vorschlag im Blatt.
        if let a = entwurf.abgleich, !a.passt, !gebuehrVorgeschlagen { hinweis(T("check.sum.off", a.gerechnet.geldImmer, a.beleg.geldImmer), pruefen: true) }
        if entwurf.art == .kapitalmassnahme { hinweis(T("capture.corporate.footer")) }
        if let fremd = entwurf.fremdwaehrung {
            hinweis(entwurf.umrechnung.map { T("capture.foreign.converted", fremd, $0.eingabe, Steuerland.aktuell.waehrung) }
                    ?? T("capture.foreign.missing", fremd, Steuerland.aktuell.waehrung), pruefen: entwurf.umrechnung == nil)
            if entwurf.umrechnungUnsicher { hinweis(T("capture.foreign.doubt"), pruefen: true) }
        }
    }

    private var gebuehrVorgeschlagen: Bool {
        entwurf.offenePruefung.contains(.gebuehren) && entwurf.istLeer(.gebuehren) && entwurf.vorschlag(.gebuehren) != nil
    }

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
            .padding(.trailing, platz)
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

    private var verwerfbar: Bool { !korrektur && entwurf.begonnen }

    private var verwerfen: some View {
        Button(action: onVerwerfen) {
            Text(nochOffen > 0 ? T("capture.skip") : T("capture.discard")).font(stil.reihe).foregroundStyle(stil.minus).multilineTextAlignment(.leading)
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

    /// Fester Fuß: „Speichern“ ist nie erst nach dem Rollen zu sehen. Solange es nicht geht, steht darüber, was fehlt.
    private var fuss: some View {
        VStack(spacing: 8) {
            if let fehlt = entwurf.wasFehlt {
                Text(fehlt).font(stil.notiz).foregroundStyle(stil.gedaempft).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true).nebenbei()
            }
            Button(nochOffen > 0 ? T("capture.save.continue", String(nochOffen)) : T("common.save")) { onSpeichern(entwurf, nochOffen > 0) }
                .buttonStyle(HauptTaste())
                .disabled(!darfSpeichern)
                .accessibilityIdentifier("speichern")
        }
        .seitenFuss()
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
                BandAnkunft(zeile: r, rand: rand).fill(stil.markeBand).transition(.identity)
            } else {
                Markerstrich().fill(stil.markeZeile).frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY).transition(.identity)
            }
        }
        // Nur beim Wechsel des Felds: Beim Öffnen und Umbrechen soll nichts hinterherlaufen.
        .animation(ruhig ? nil : .easeInOut(duration: 0.3), value: feld)
    }
}
