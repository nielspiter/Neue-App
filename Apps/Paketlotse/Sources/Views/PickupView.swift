import SwiftUI
import SwiftData
import PhotoCore

/// „Abholen“: Name, Ort und der Code, aus einem Meter lesbar; darunter die Frist als Klebeband und „Abgeholt“.
struct PickupView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Query private var shipments: [Shipment]
    /// „Abgeholt“ getippt: erst reißt das Band, dann gleitet der Kopf weg, dann erst gilt es.
    @State private var gerissen = false
    @State private var weg = false
    @State private var bearbeiten: Bearbeitung?
    @AccessibilityFocusState private var fokus: Bool

    private var gross: Bool { stufe.isAccessibilitySize }

    var body: some View {
        @Bindable var nav = nav
        let alle = Ledger.abholfolge(shipments.filter(\.needsPickup), now: nav.heute)
        let oben = alle.first { $0.uuid == nav.pickupID } ?? alle.first
        NavigationStack(path: $nav.pickupPath) {
            TabSeite(oben: oben?.uuid) {
                if let s = oben {
                    kopf(s, offen: alle.map(\.uuid))
                        .offset(x: weg && !ruhig ? -40 : 0)
                        .opacity(weg ? 0 : 1)
                        .id(s.uuid)
                        .transition(.opacity)
                    weitere(alle.filter { $0.uuid != s.uuid })
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        Getrennt(T("pickup.empty.title")).foregroundStyle(Palette.text).accessibilityAddTraits(.isHeader)
                        Text(T("pickup.empty.text")).schrift(.unterzeile).foregroundStyle(Palette.neben)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 52)
                }
            }
            .navigationDestination(for: AppNav.Ziel.self) { Zielseite(ziel: $0) }
            .modifier(BrightWhileVisible(active: !alle.isEmpty))
        }
        .sheet(item: $bearbeiten) { PickupEditor(shipment: $0.sendung, mitCode: $0.code) }
        // Nur für Bildschirmfotos: `-shotEdit YES` öffnet „Angaben ändern“, mit `-shotCode YES` gleich im Codefeld.
        .onChange(of: alle.count, initial: true) { _, _ in
            guard UserDefaults.standard.bool(forKey: "shotEdit") else { return }
            Task {
                // Ein Blatt, das schon beim ersten Zeichnen aufgehen soll, verschluckt iOS manchmal.
                try? await Task.sleep(for: .milliseconds(600))
                bearbeiten = oben.map { Bearbeitung(sendung: $0, code: UserDefaults.standard.bool(forKey: "shotCode")) }
            }
        }
    }

    @ViewBuilder
    private func kopf(_ s: Shipment, offen: [UUID]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if gross {
                name(s).padding(.top, 16)
                code(s).padding(.top, 8)
                frist(s).padding(.top, 8)
                abgeholt(s).padding(.top, 24)
                Text(s.placeText).schrift(.unterzeile).foregroundStyle(Palette.neben).padding(.top, 24).accessibilityHidden(true)
                if !s.codeNoetig { TextKnopf(T("pickup.edit")) { aendern(s) }.padding(.top, 24) }
            } else {
                PaketBild(s, breite: 88, hoehe: 88).frame(height: 88, alignment: .bottomLeading).padding(.top, 12).padding(.bottom, 16)
                name(s)
                code(s).padding(.top, 20)
                frist(s).padding(.top, 12)
                if let band = FristBand.make(bis: s.pickupDeadline, now: nav.heute) { klebeband(band, s, offen: offen).padding(.top, 16) }
                abgeholt(s).padding(.top, 28)
                if !s.codeNoetig { TextKnopf(T("pickup.edit"), farbe: Palette.neben) { aendern(s) }.padding(.top, 16) }
            }
        }
    }

    /// Beim ersten Blick an einem neuen Tag reißt das Feld von gestern ab; mit „Bewegung reduzieren“ ist das Band gleich kurz.
    private func klebeband(_ band: FristBand, _ s: Shipment, offen: [UUID]) -> some View {
        FristBandAnsicht(band: band, gerissen: gerissen && !ruhig, neuerTag: !ruhig && BandMerker.istNeuerTag(s.uuid, now: nav.heute))
            .onAppear { BandMerker.merke(s.uuid, offen: offen, now: nav.heute) }
            .id(band.tage.first)
    }

    private func aendern(_ s: Shipment, code: Bool = false) { bearbeiten = Bearbeitung(sendung: s, code: code) }

    /// Name und Ort. Tippen öffnet alle Angaben zur Sendung; VoiceOver liest hier Code und Frist gleich mit.
    private func name(_ s: Shipment) -> some View {
        Button { nav.pickupPath = [.sendung(s.uuid)] } label: {
            VStack(alignment: .leading, spacing: 0) {
                Getrennt(s.displayTitle).foregroundStyle(Palette.text)
                if !gross { Text(s.placeText).schrift(.unterzeile).foregroundStyle(Palette.neben) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s.vorlesenAbholung(now: nav.heute))
        .accessibilityAddTraits(.isHeader)
        .accessibilityFocused($fokus)
        .accessibilityIdentifier("pickupName")
        .modifier(SendungsMenue(sendung: s))
    }

    @ViewBuilder
    private func code(_ s: Shipment) -> some View {
        if s.codeText.isEmpty {
            Button { aendern(s, code: true) } label: {
                Getrennt(T("ticket.noCode")).foregroundStyle(Palette.text).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("pickup.edit"))
        } else {
            GrosserCode(code: s.codeText).accessibilityHidden(true)
        }
    }

    /// Ohne eingetragenen Tag steht hier die Frage danach, nie ein angenommenes Datum.
    @ViewBuilder
    private func frist(_ s: Shipment) -> some View {
        if let satz = s.fristSatz(kurz: gross, now: nav.heute) {
            Text(satz).schrift(.stark).foregroundStyle(Frist(s.pickupDeadline, now: nav.heute).knapp ? Palette.knapp : Palette.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
        } else {
            FristFehlt { aendern(s) }
        }
    }

    /// Fehlt der Code, ist er der nächste Schritt; „Abgeholt“ bleibt darunter erreichbar.
    @ViewBuilder
    private func abgeholt(_ s: Shipment) -> some View {
        if s.codeNoetig {
            VStack(spacing: 0) {
                Button(T("pickup.enterCode")) { aendern(s, code: true) }
                    .buttonStyle(KnopfStil())
                    .accessibilityIdentifier("enterCode")
                TextKnopf(T("pickup.done")) { abholen(s) }
                    .disabled(gerissen || weg)
                    .accessibilityIdentifier("pickedUp")
                    .padding(.top, gross ? 12 : 16)
            }
        } else {
            Button(T("pickup.done")) { abholen(s) }
                .buttonStyle(KnopfStil())
                .disabled(gerissen || weg)
                .accessibilityIdentifier("pickedUp")
        }
    }

    private func abholen(_ s: Shipment) {
        Haptics.success()
        Task { @MainActor in
            if ruhig {
                withAnimation(.easeInOut(duration: 0.2)) { weg = true }
                try? await Task.sleep(for: .milliseconds(200))
            } else {
                withAnimation(.easeIn(duration: 0.25)) { gerissen = true }
                try? await Task.sleep(for: .milliseconds(200))
                withAnimation(.easeInOut(duration: 0.25)) { weg = true }
                try? await Task.sleep(for: .milliseconds(250))
            }
            nav.pickupID = nil
            withAnimation(ruhig ? .easeInOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 0.9)) {
                nav.angekommen(s, text: T("pickup.done"), in: context)
                gerissen = false
                weg = false
            }
            fokus = true
        }
    }

    /// Weitere Abholungen; Tippen tauscht sie nach oben.
    @ViewBuilder
    private func weitere(_ liste: [Shipment]) -> some View {
        if !liste.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(liste) { s in
                    Button {
                        Haptics.tick()
                        withAnimation(ruhig ? .easeInOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 0.9)) { nav.pickupID = s.uuid }
                    } label: {
                        SendungsZeile(sendung: s, art: .abholliste)
                    }
                    .buttonStyle(.plain)
                    .modifier(SendungsMenue(sendung: s))
                }
            }
            .padding(.top, 16)
        }
    }
}

/// Der Code zum Vorzeigen, 88 hoch, immer in einer Zeile.
struct GrosserCode: View {
    let code: String

    var body: some View {
        // Etwas breitere Lücke: Aus einem Meter sollen zwei Gruppen zu sehen sein.
        Text(code.replacingOccurrences(of: " ", with: "\u{2004}")).schrift(.codeGross).foregroundStyle(Palette.text)
            .lineLimit(1).minimumScaleFactor(0.5)
            .padding(.leading, -4)
            .frame(height: 88)
    }
}

/// Welche Abholung gerade geändert wird und ob es dabei um den Code geht.
struct Bearbeitung: Identifiable {
    let sendung: Shipment
    var code = false
    var id: UUID { sendung.uuid }
}

/// „Angaben ändern“: Code, Ort, Adresse und Frist. Gilt erst mit „Speichern“.
struct PickupEditor: View {
    let shipment: Shipment
    /// Gleich im Feld „Abholcode“ beginnen.
    let mitCode: Bool
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var code: String
    @State private var ort: PickupPlace
    @State private var adresse: String
    @State private var frist: Date?
    @FocusState private var schreibtCode: Bool

    init(shipment: Shipment, mitCode: Bool = false) {
        self.shipment = shipment
        self.mitCode = mitCode
        _code = State(initialValue: shipment.pickupCode)
        _ort = State(initialValue: shipment.pickupPlace)
        _adresse = State(initialValue: shipment.pickupAddress)
        _frist = State(initialValue: shipment.pickupDeadline)
    }

    var body: some View {
        VStack(spacing: 0) {
            Kopfzeile(links: .schliessen) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Getrennt(T("pickup.edit")).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 8).padding(.bottom, 24)
                    Zeile {
                        Text(T("pickup.code")).accessibilityHidden(true)
                        ClearField(T("ticket.noCode"), text: $code)
                            .textInputAutocapitalization(.characters).autocorrectionDisabled()
                            .modifier(RechtsImFeld())
                            .focused($schreibtCode)
                            .accessibilityLabel(T("pickup.code"))
                            .accessibilityIdentifier("pickupCode")
                    }
                    AuswahlZeile(T("pickup.place"), wahl: $ort, werte: PickupPlace.allCases) { T($0.titleKey) }
                    Zeile { ClearField(T("pickup.address"), text: $adresse, axis: .vertical) }
                    DatumZeile(titel: T("pickup.deadline"), leer: T("pickup.setDeadline"), tag: $frist)
                    Linie()
                    Text(zuSpaet ? T("remind.tooLate") : T("pickup.footer")).schrift(.klein).foregroundStyle(Palette.neben)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 12)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            Button(T("action.save"), action: sichern).buttonStyle(KnopfStil()).padding(.vertical, 12)
                .accessibilityIdentifier("savePickup")
        }
        .padding(.horizontal, Mass.rand)
        .padding(.top, 8)
        .background(Palette.grund.ignoresSafeArea())
        .environment(\.locale, AppLang.locale)
        // Getipptes geht nicht durch ein Wischen verloren; schließen lässt sich das Blatt dann über das X.
        .interactiveDismissDisabled(geaendert)
        .task {
            guard mitCode else { return }
            // Solange das Blatt noch hochfährt, nimmt iOS den Zeiger nicht an.
            try? await Task.sleep(for: .milliseconds(450))
            schreibtCode = true
        }
    }

    private var geaendert: Bool {
        code != shipment.pickupCode || ort != shipment.pickupPlace || adresse != shipment.pickupAddress || frist != shipment.pickupDeadline
    }

    private var zuSpaet: Bool { frist.map { ReminderPlanner.pickupDate($0) == nil } ?? false }

    private func sichern() {
        shipment.pickupCode = code.trimmingCharacters(in: .whitespacesAndNewlines)
        shipment.pickupPlace = ort
        shipment.pickupAddress = adresse.trimmingCharacters(in: .whitespacesAndNewlines)
        shipment.pickupDeadline = frist
        try? context.save()
        Haptics.success()
        dismiss()
    }
}

/// Eingabe rechtsbündig neben ihrer Beschriftung, bei sehr großer Schrift darunter und links.
struct RechtsImFeld: ViewModifier {
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        content.multilineTextAlignment(stufe.isAccessibilitySize ? .leading : .trailing)
    }
}
