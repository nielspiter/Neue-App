import SwiftUI

/// Prüfen, von Hand eingeben und korrigieren: oben der Ausschnitt des Belegs, darunter ein Blatt mit den gelesenen Angaben.
/// Jede Zeile lässt sich antippen und ändern; unsichere stehen zuoberst und werden einzeln bestätigt.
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
    @State private var zuletzt: PruefFeld?
    @FocusState private var fokus: PruefFeld?
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig

    private var gross: Bool { schriftgroesse.isAccessibilitySize }
    private var mitBeleg: Bool { !entwurf.seiten.isEmpty && !entwurf.zeilen.isEmpty }
    private var gewaehlt: PruefFeld { zuletzt ?? entwurf.offenePruefung.first ?? .betrag }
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
        .onChange(of: fokus) { _, neu in if let neu { zuletzt = neu } }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { fokus = nil }
            }
        }
    }

    // MARK: Kopf und Beleg

    private var kopf: some View {
        let zeile = [fortschritt, entwurf.quelle == .dokument ? entwurf.art.titel : nil].compactMap { $0 }.joined(separator: "\u{00A0}· ")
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

    /// Bleibt beim Rollen oben stehen, damit Beleg und Zahlen zugleich zu sehen sind; bei sehr großer Schrift rollt nur die eine Zeile mit.
    @ViewBuilder
    private var ausschnitt: some View {
        if mitBeleg, gross {
            if let bild = entwurf.originalAusschnitt(gewaehlt) {
                Image(uiImage: bild).resizable().scaledToFit().frame(maxWidth: .infinity)
                    .overlay(Rectangle().strokeBorder(stil.papierRand, lineWidth: 1))
                    .accessibilityLabel(T("confirm.original") + " " + (entwurf.originalZeile(gewaehlt) ?? ""))
                    .padding(.bottom, 16)
            }
        } else if mitBeleg {
            BelegAusschnitt(entwurf: entwurf, feld: gewaehlt, hoehe: Geraet.klein ? 104 : 140)
                .padding(.vertical, 8)
                .background(stil.grund.padding(.horizontal, -stil.rand))
        }
    }

    // MARK: Blatt

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            blatt.padding(.top, mitBeleg ? 8 : 0)
            pruefungen
            weitere.padding(.top, 8)
            nebenwege.padding(.top, 8)
        }
    }

    private var blatt: some View {
        VStack(spacing: 0) {
            ForEach(entwurf.unsichereFelder, id: \.self) { feldZeile($0) }
            if !entwurf.unsicher.isEmpty { Linie().padding(.horizontal, 16).padding(.vertical, 6) }
            ForEach(entwurf.hauptfelder, id: \.self) { feldZeile($0) }
        }
        .padding(.vertical, 8)
        .papier()
    }

    private func feldZeile(_ feld: PruefFeld) -> some View {
        let offen = entwurf.offenePruefung.contains(feld)
        return VStack(alignment: .leading, spacing: 0) {
            eingabe(feld)
                .background {
                    if mitBeleg, feld == gewaehlt {
                        Markerstrich().fill(stil.markeZeile)
                            .padding(.horizontal, -Markerlage.zeile.width).padding(.vertical, -Markerlage.zeile.height)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.vertical, 5)
                .frame(minHeight: 44)
            if feld == .datum, datumOffen { kalender }
            if offen { bestaetigen(feld) }
        }
        .padding(.horizontal, 16)
    }

    /// Unter einer unsicheren Zeile: was zu tun ist, rechts die Bestätigung. Ohne gelesenen Wert gibt es nichts zu bestätigen.
    private func bestaetigen(_ feld: PruefFeld) -> some View {
        let wahl = feld == .art || feld == .datum
        let leer = !wahl && entwurf.text(feld).trimmingCharacters(in: .whitespaces).isEmpty
        return FlexZeile(ausrichtung: .center) {
            Text(wahl ? T("confirm.pick") : T("check.named", entwurf.titel(feld)))
                .font(stil.zeile).foregroundStyle(stil.pruefen)
                .fixedSize(horizontal: false, vertical: true)
            FlexLuecke()
            if !leer {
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
        }
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func eingabe(_ feld: PruefFeld) -> some View {
        switch feld {
        case .art: artWahl
        case .datum: datumWahl
        case .name: namensFeld
        default: textFeld(feld)
        }
    }

    private func beschriftung(_ text: String) -> some View {
        Text(text).font(stil.zeile).foregroundStyle(stil.gedaempft).multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true).layoutPriority(1)
    }

    /// Eine Eingabe in ein unsicheres Feld gilt als Bestätigung dieses Felds.
    private func bindung(_ feld: PruefFeld) -> Binding<String> {
        Binding(get: { entwurf.text(feld) }, set: { entwurf.setze(feld, $0) })
    }

    private func platzhalter(_ feld: PruefFeld) -> Text {
        let offen = entwurf.offenePruefung.contains(feld)
        return Text(offen ? T("confirm.missing") : "–").foregroundStyle(offen ? stil.pruefen : stil.gedaempft)
    }

    /// Zahl oder Kennung: Das Feld ist so breit wie sein Inhalt, damit das Währungszeichen direkt daneben steht; antippbar ist die ganze Zeile.
    private func textFeld(_ feld: PruefFeld) -> some View {
        let titel = entwurf.titel(feld), leer = entwurf.text(feld).isEmpty
        let zeichen = feld.istGeld && !leer ? Waehrungszeichen() : nil
        return FlexZeile(ausrichtung: .firstTextBaseline) {
            beschriftung(titel)
            FlexLuecke()
            HStack(alignment: .firstTextBaseline, spacing: zeichen?.abstand ?? 0) {
                if let zeichen, zeichen.vorn { Text(zeichen.text).accessibilityHidden(true) }
                TextField(titel, text: bindung(feld), prompt: platzhalter(feld))
                    .keyboardType(feld == .isin ? .asciiCapable : .decimalPad)
                    .textInputAutocapitalization(feld == .isin ? .characters : .never)
                    .autocorrectionDisabled()
                    .multilineTextAlignment(gross ? .leading : .trailing)
                    .focused($fokus, equals: feld)
                    .fixedSize()
                    .accessibilityLabel(zeichen.map { titel + ", " + $0.text } ?? titel)
                if let zeichen, !zeichen.vorn { Text(zeichen.text).accessibilityHidden(true) }
            }
            .font(stil.zahl)
            .monospacedDigit()
            .foregroundStyle(entwurf.unlesbar(feld) ? stil.pruefen : stil.tinte)
        }
        .contentShape(Rectangle())
        .onTapGesture { fokus = feld }
    }

    /// Der Name darf umbrechen; die Eingabetaste schließt die Tastatur, statt eine neue Zeile zu beginnen.
    private var namensFeld: some View {
        // Oben ausgerichtet: Ein leeres mehrzeiliges Feld hat keine brauchbare Grundlinie.
        FlexZeile(ausrichtung: .top) {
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
                .font(stil.zahl)
                .foregroundStyle(stil.tinte)
        }
        .contentShape(Rectangle())
        .onTapGesture { fokus = .name }
    }

    /// Eine Auswahl gilt als Bestätigung, wie beim Tippen in ein Feld.
    private var artWahl: some View {
        menue(T("field.kind"), entwurf.art.titel) {
            Picker(T("field.kind"), selection: Binding(get: { entwurf.art }, set: { entwurf.art = $0; entwurf.bestaetigt.insert(.art); zuletzt = .art })) {
                ForEach(BuchungsArt.allCases) { Text($0.titel).tag($0) }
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

    private func menue<Wahl: View>(_ titel: String, _ wert: String, @ViewBuilder _ wahl: () -> Wahl) -> some View {
        // Vorab bauen: `FlexZeile` hebt ihren Inhalt auf, die übergebene Funktion darf das nicht.
        let auswahl = wahl()
        return FlexZeile(ausrichtung: .center) {
            beschriftung(titel)
            FlexLuecke()
            Menu { auswahl } label: {
                HStack(spacing: 6) {
                    Text(wert).font(stil.zahl).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 40)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(titel)
            .accessibilityValue(wert)
        }
    }

    private var datumWahl: some View {
        Button {
            fokus = nil
            zuletzt = .datum
            withAnimation(ruhig ? nil : .easeInOut(duration: 0.2)) { datumOffen.toggle() }
        } label: {
            FlexZeile(ausrichtung: .firstTextBaseline) {
                beschriftung(T("field.date"))
                FlexLuecke()
                Text(entwurf.datum.local(date: .numeric, time: .omitted)).font(stil.zahl).monospacedDigit().foregroundStyle(stil.tinte)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var kalender: some View {
        DatePicker(T("field.date"), selection: Binding(get: { entwurf.datum }, set: { neu in
            entwurf.datum = neu
            entwurf.bestaetigt.insert(.datum)
            datumOffen = false
        }), displayedComponents: .date)
            .datePickerStyle(.graphical)
            .labelsHidden()
            .tint(stil.akzent)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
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
                .padding(.top, 16)
                .accessibilityLabel(T("check.math.title") + ": " + probe.text)
        }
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
                    Pfeil(nach: mehrOffen ? "chevron.up" : "chevron.down", farbe: stil.akzent)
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
            FlexZeile(ausrichtung: .center) {
                beschriftung(T("field.time"))
                FlexLuecke()
                DatePicker(T("field.time"), selection: Binding(get: { entwurf.datum }, set: { entwurf.datum = $0; entwurf.mitUhrzeit = true }),
                           displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .frame(minHeight: 44)
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 6)
        .papier()
    }

    @ViewBuilder
    private var nebenwege: some View {
        if !korrektur {
            VStack(alignment: .leading, spacing: 0) {
                if entwurf.quelle == .hand {
                    nebenweg(T("capture.save.next"), darfSpeichern ? stil.akzent : stil.gedaempft) { onSpeichern(entwurf, true) }
                        .disabled(!darfSpeichern)
                }
                nebenweg(nochOffen > 0 ? T("capture.skip") : T("capture.discard"), stil.minus, aktion: onVerwerfen)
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
