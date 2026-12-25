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
    /// So viel Platz lassen beide Blätter rechts für das Band.
    private var platz: CGFloat { mitBeleg && !gross ? Prueflage.platz : 0 }
    /// Das Band steht nur, wenn der Leser die Stelle kennt, der Wert noch der gelesene ist und die Zeile im Blatt steht.
    private var mitBand: Bool {
        platz > 0 && !entwurf.belegStellen(gewaehlt).isEmpty && entwurf.wieGelesen(gewaehlt)
            && (entwurf.unsichereFelder + entwurf.hauptfelder).contains(gewaehlt)
    }
    /// Der Marker liegt nur auf Gelesenem oder Eingetragenem, von Hand auf dem Feld, das gerade dran ist.
    private func markiert(_ feld: PruefFeld) -> Bool {
        guard feld == gewaehlt else { return false }
        return vonHand || (mitBeleg && !entwurf.istLeer(feld)) || (korrektur && zuletzt != nil)
    }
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
        let zeile = [fortschritt, entwurf.quelle == .dokument && !entwurf.istLeer(.art) ? entwurf.art.titel : nil].compactMap { $0 }.joined(separator: "\u{00A0}· ")
        return VStack(alignment: .leading, spacing: 4) {
            Text(korrektur ? T("position.booking.edit") : entwurf.quelle == .dokument ? T("capture.right") : T("capture.manual"))
                .font(stil.titel).foregroundStyle(stil.tinte).nebenbei()
                .accessibilityAddTraits(.isHeader)
            if !zeile.isEmpty { Text(zeile).font(stil.zeile).foregroundStyle(stil.gedaempft).nebenbei() }
            if let bestaetigung { Text(bestaetigung).font(stil.zeile).foregroundStyle(stil.gedaempft).nebenbei() }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, mitBeleg ? 8 : 16)
    }

    /// Bleibt beim Rollen oben stehen, damit Beleg und Zahlen zugleich zu sehen sind; bei sehr großer Schrift rollt er mit, stark vergrößert.
    @ViewBuilder
    private var ausschnitt: some View {
        if mitBeleg, gross {
            BelegAusschnitt(entwurf: entwurf, feld: gewaehlt, hoehe: 112, gross: true).padding(.bottom, 12)
        } else if mitBeleg {
            BelegAusschnitt(entwurf: entwurf, feld: gewaehlt, hoehe: Geraet.klein ? 104 : 140, mitBand: mitBand)
                .padding(.trailing, platz)
                .padding(.vertical, 8)
                .background(stil.grund.padding(.horizontal, -stil.rand))
        }
    }

    // MARK: Blatt

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            blatt.padding(.trailing, platz).padding(.top, mitBeleg ? 8 : 0)
            pruefungen
            weitere.padding(.top, 4)
            nebenwege
        }
    }

    private var blatt: some View {
        VStack(spacing: 0) {
            ForEach(entwurf.unsichereFelder, id: \.self) { feldZeile($0) }
            if !entwurf.unsichereFelder.isEmpty { Linie().padding(.horizontal, 16).padding(.vertical, 6) }
            ForEach(entwurf.hauptfelder, id: \.self) { feldZeile($0) }
        }
        .padding(.vertical, 8)
        .modifier(Markiert(feld: PruefFeld.allCases.first { markiert($0) }, band: mitBand, gross: gross, ruhig: ruhig))
    }

    private func feldZeile(_ feld: PruefFeld) -> some View {
        let offen = entwurf.offenePruefung.contains(feld), leer = entwurf.istLeer(feld)
        return VStack(alignment: .leading, spacing: 0) {
            eingabe(feld, minHoehe: offen && leer ? 52 : 44)
            if feld == .datum, datumOffen { kalender }
            if !entwurf.deutungen(feld).isEmpty { deutung(feld) }
            if offen { if leer { nichtErkannt(feld) } else { bestaetigen(feld) } }
        }
        .padding(.horizontal, 16)
    }

    /// Unter einem offenen Feld ohne Wert: ein Satz, warum es leer ist, bei Gebühren und Steuern „Keine Gebühren“ oder „Keine Steuern“ und beim Kurs das Ergebnis aus Kurswert
    /// und Stückzahl.
    @ViewBuilder
    private func nichtErkannt(_ feld: PruefFeld) -> some View {
        let ohneKurs = feld.istGeld && entwurf.fremdwaehrung != nil && entwurf.umrechnung == nil
        let grund = Text(T(ohneKurs ? "open.norate" : "open.unread"))
            .font(stil.notiz).foregroundStyle(stil.pruefen)
            .fixedSize(horizontal: false, vertical: true)
        if entwurf.kannEntfallen(feld) {
            FlexZeile(ausrichtung: .center) {
                grund
                FlexLuecke()
                keine(feld)
            }
            .padding(.top, -10)
        } else {
            grund.padding(.top, -6).padding(.bottom, 8)
        }
        if let vorschlag = entwurf.vorschlag(feld) { uebernehmen(feld, vorschlag.rechnung, vorschlag.wert) }
    }

    /// Gebühren und Steuern dürfen fehlen: Die Taste trägt 0 ein.
    private func keine(_ feld: PruefFeld) -> some View {
        kurzTaste(feld == .gebuehren ? T("open.none.fees") : T("open.none.taxes")) {
            fokus = nil
            entwurf.keine(feld)
            zuletzt = entwurf.offenePruefung.first ?? feld
        }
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
        FlexZeile(ausrichtung: .center) {
            Text(feld == .datum && entwurf.tagIstNebentag ? T("check.date.other") : T("check.named", entwurf.titel(feld)))
                .font(stil.zeile).foregroundStyle(stil.pruefen)
                .fixedSize(horizontal: false, vertical: true)
            FlexLuecke()
            Button {
                entwurf.bestaetigt.insert(feld)
                zuletzt = entwurf.offenePruefung.first ?? feld
            } label: {
                Text(T("confirm.ok")).font(stil.zeileStark).foregroundStyle(stil.akzent).fixedSize()
                    .frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(entwurf.titel(feld) + ": " + T("confirm.ok"))
        }
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func eingabe(_ feld: PruefFeld, minHoehe: CGFloat) -> some View {
        switch feld {
        case .art: artWahl.anchorPreference(key: Zeilenanker.self, value: .bounds) { [.art: $0] }.frame(minHeight: minHoehe)
        case .datum: datumWahl(minHoehe)
        case .name: tippflaeche(namensFeld, .name, minHoehe)
        default: tippflaeche(textFeld(feld), feld, minHoehe)
        }
    }

    /// Die ganze Zeile, mindestens 44 hoch, öffnet das Feld.
    private func tippflaeche(_ inhalt: some View, _ feld: PruefFeld, _ minHoehe: CGFloat) -> some View {
        inhalt
            .anchorPreference(key: Zeilenanker.self, value: .bounds) { [feld: $0] }
            .padding(.vertical, 5)
            .frame(minHeight: minHoehe)
            .contentShape(Rectangle())
            .onTapGesture { fokus = feld }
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

    private func feldSchrift(_ feld: PruefFeld) -> Font { !entwurf.istLeer(feld) ? stil.zahl : noetig(feld) ? stil.reiheStark : stil.reihe }

    /// Zahl oder Kennung: Das Feld ist so breit wie sein Inhalt, damit das Währungszeichen direkt daneben steht; antippbar ist die ganze Zeile.
    private func textFeld(_ feld: PruefFeld) -> some View {
        // Mit Wert ohne Platzhalter: Das Feld richtete seine Breite sonst nach dem längeren von beiden, und das Währungszeichen stünde abseits.
        let titel = entwurf.titel(feld), leer = entwurf.text(feld).isEmpty
        let zeichen = feld.istGeld && !leer ? Waehrungszeichen() : nil
        return FlexZeile(ausrichtung: .firstTextBaseline) {
            beschriftung(titel)
            FlexLuecke()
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
            .font(feldSchrift(feld))
            .monospacedDigit()
            .foregroundStyle(entwurf.unlesbar(feld) ? stil.pruefen : stil.tinte)
        }
    }

    /// Der Name darf umbrechen; die Eingabetaste schließt die Tastatur, statt eine neue Zeile zu beginnen.
    private var namensFeld: some View {
        // Oben ausgerichtet: Ein leeres mehrzeiliges Feld hat keine brauchbare Grundlinie.
        FlexZeile(ausrichtung: .top, abstand: 4) {
            beschriftung(entwurf.titel(.name)).padding(.top, 1)
            FlexLuecke()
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

    /// Eine Auswahl gilt als Bestätigung, wie beim Tippen in ein Feld. War die Art nicht zu lesen, ist noch nichts ausgewählt.
    private var artWahl: some View {
        let offen = entwurf.istLeer(.art)
        return menue(T("field.kind"), offen ? T("open.kind") : entwurf.art.titel, stark: offen) {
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

    private func menue<Wahl: View>(_ titel: String, _ wert: String, stark: Bool = false, @ViewBuilder _ wahl: () -> Wahl) -> some View {
        // Vorab bauen: `FlexZeile` hebt ihren Inhalt auf, die übergebene Funktion darf das nicht.
        let auswahl = wahl()
        return FlexZeile(ausrichtung: .center) {
            beschriftung(titel)
            FlexLuecke()
            Menu { auswahl } label: {
                HStack(spacing: 6) {
                    Text(wert).font(stark ? stil.reiheStark : stil.zahl).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(titel)
            .accessibilityValue(wert)
        }
    }

    private func datumWahl(_ minHoehe: CGFloat) -> some View {
        Button {
            fokus = nil
            zuletzt = .datum
            withAnimation(ruhig ? nil : .easeInOut(duration: 0.2)) { datumOffen.toggle() }
        } label: {
            FlexZeile(ausrichtung: .firstTextBaseline) {
                beschriftung(entwurf.titel(.datum))
                FlexLuecke()
                if let datum = entwurf.datum {
                    Text(datum.local(date: .numeric, time: .omitted)).font(stil.zahl).monospacedDigit().foregroundStyle(stil.tinte)
                } else {
                    Text(T(mitBeleg ? "open.date" : "open.pick")).font(stil.reiheStark).foregroundStyle(stil.akzent)
                }
            }
            .anchorPreference(key: Zeilenanker.self, value: .bounds) { [.datum: $0] }
            .padding(.vertical, 5)
            .frame(minHeight: minHoehe)
            .contentShape(Rectangle())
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
                .monospacedDigit()
                .foregroundStyle(probe.passt ? stil.tinte : stil.pruefen)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                .accessibilityLabel(T("check.math.title") + ": " + probe.text)
        }
        if let a = entwurf.abgleich, !a.passt { hinweis(T("check.sum.off", a.gerechnet.geldImmer, a.beleg.geldImmer), pruefen: true) }
        if entwurf.art == .kapitalmassnahme { hinweis(T("capture.corporate.footer")) }
        if let fremd = entwurf.fremdwaehrung {
            hinweis(entwurf.umrechnung.map { T("capture.foreign.converted", fremd, $0.eingabe, Steuerland.aktuell.waehrung) }
                    ?? T("capture.foreign.missing", fremd, Steuerland.aktuell.waehrung), pruefen: entwurf.umrechnung == nil)
            if entwurf.umrechnungUnsicher { hinweis(T("capture.foreign.doubt"), pruefen: true) }
        }
    }

    private func hinweis(_ text: String, pruefen: Bool = false) -> some View {
        Text(text).font(stil.zeile).foregroundStyle(pruefen ? stil.pruefen : stil.gedaempft)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
    }

    private var weitere: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(ruhig ? nil : .easeInOut(duration: 0.2)) { mehrOffen.toggle() } } label: {
                HStack(spacing: 8) {
                    Text(T("capture.further")).font(stil.reiheStark).foregroundStyle(stil.akzent).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Pfeil(nach: mehrOffen ? "chevron.up" : "chevron.down", farbe: stil.akzent).padding(.trailing, platz)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if mehrOffen { weitereZeilen }
        }
    }

    private var weitereZeilen: some View {
        VStack(spacing: 0) {
            ForEach(entwurf.weitereFelder, id: \.self) { feldZeile($0) }
            papierWahl.frame(minHeight: 44).padding(.horizontal, 16)
            if entwurf.kannGutschriftSein {
                FlexZeile(ausrichtung: .center) {
                    beschriftung(T("field.taxcredit"))
                    FlexLuecke()
                    Toggle(T("field.taxcredit"), isOn: $entwurf.steuerGutgeschrieben).labelsHidden().tint(stil.akzent)
                }
                .frame(minHeight: 44)
                .padding(.horizontal, 16)
            }
            // Eine Uhrzeit gibt es erst zu einem Tag.
            if let datum = entwurf.datum { uhrzeit(datum) }
        }
        .padding(.vertical, 6)
        .modifier(Markiert(feld: PruefFeld.allCases.first { markiert($0) }, band: false, gross: gross, ruhig: ruhig))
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
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private var nebenwege: some View {
        if !korrektur {
            VStack(alignment: .leading, spacing: 0) {
                if entwurf.quelle == .hand, darfSpeichern {
                    nebenweg(T("capture.save.next"), stil.akzent) { onSpeichern(entwurf, true) }
                }
                if entwurf.begonnen {
                    nebenweg(nochOffen > 0 ? T("capture.skip") : T("capture.discard"), stil.minus, aktion: onVerwerfen)
                }
            }
        }
    }

    private func nebenweg(_ titel: String, _ farbe: Color, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(titel).font(stil.reihe).foregroundStyle(farbe).multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
        .frame(maxWidth: .infinity)
        .padding(.horizontal, stil.rand)
        .padding(.vertical, 10)
        .background(stil.grund.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Linie() }
    }
}

/// Ein Blatt Papier mit dem Marker hinter einer seiner Zeilen, beim Beleg mit dem Band, das von oben hineinläuft.
/// Reihenfolge von hinten: Fläche, Band, Rand, Text.
private struct Markiert: ViewModifier {
    let feld: PruefFeld?
    let band: Bool
    let gross: Bool
    let ruhig: Bool

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1))
            .backgroundPreferenceValue(Zeilenanker.self) { anker in
                GeometryReader { geo in
                    if let feld, let ort = anker[feld] {
                        zeichne(strich(geo[ort], feld), rand: geo.size.width)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .background(stil.papier, in: RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
    }

    /// Der Marker reicht je Seite etwas über den Text. Die Auswahl der Art ist wegen ihrer Tippfläche höher als ihr Text.
    private func strich(_ r: CGRect, _ feld: PruefFeld) -> CGRect {
        let text = feld == .art && !gross ? r.insetBy(dx: 0, dy: max(0, (r.height - 20) / 2)) : r
        return text.insetBy(dx: -Markerlage.zeile.width, dy: -Markerlage.zeile.height)
    }

    private func zeichne(_ r: CGRect, rand: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if band {
                BandAnkunft(zeile: r, rand: rand).fill(stil.markeBand)
            } else {
                Markerstrich().fill(stil.markeZeile).frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY)
            }
        }
        .animation(ruhig ? nil : .easeInOut(duration: 0.3), value: r)
    }
}
