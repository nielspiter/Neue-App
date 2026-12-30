import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Eine Sendung: Bild, Lage, nächster Schritt, Geschichte. Links in der Geschichte steht der Tag, wie auf dem Start.
struct ShipmentDetailView: View {
    @Bindable var shipment: Shipment
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @State private var copied = false
    @State private var abholung: Bearbeitung?
    /// Der Name wird erst beim Antippen zum Feld: In einem Feld kann iOS weder nach Silben trennen noch neben dem Bild umbrechen.
    @State private var nameOffen = false
    @FocusState private var schreibtName: Bool
    @State private var notiz = false
    @State private var tagOffen = false
    /// „Ich hab’s abgeholt“ getippt: Erst reißt das Band, dann geht der Karton auf und bleibt es, solange man hier ist.
    @State private var abriss = Abriss()

    private var gross: Bool { stufe.isAccessibilitySize }
    /// Ein erwarteter Tag gehört nur zu dem, was noch kommt.
    private var kommtNoch: Bool { shipment.isOpen && !shipment.needsPickup }

    var body: some View {
        Unterseite {
            menue
        } inhalt: {
            VStack(alignment: .leading, spacing: gross && shipment.needsPickup ? 20 : Mass.luecke) {
                kopf
                if shipment.isOpen { wege }
                verlauf
                nummer
                if dienstAlsZeile, let url = dienstSeite { dienstZeile(url) }
                if !shipment.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { notizZeile }
            }
            .padding(.top, Mass.titelUnterKopf)
        }
        .sheet(item: $abholung) { PickupEditor(shipment: $0.sendung, mitCode: $0.code) }
        .sheet(isPresented: $notiz) { NotizBlatt(shipment: shipment) }
        .sheet(isPresented: $tagOffen) { TagWaehler(titel: T("detail.expected"), tag: $shipment.expectedDate, entfernbar: true) }
        // „Rückgängig“ oder ein neuer Stand: Der Karton ist wieder zu.
        .onChange(of: shipment.isOpen) { _, offen in if offen { withAnimation(.easeInOut(duration: 0.2)) { abriss = Abriss() } } }
        // Dienst und erwarteter Tag gelten sofort.
        .onChange(of: shipment.carrierID) { _, _ in context.sichern() }
        .onChange(of: shipment.expectedDate) { _, _ in context.sichern() }
        .onDisappear { context.sichern() }
    }

    // MARK: Kopf

    /// Tippen auf den Namen ändert ihn, auf die Lagezeile den erwarteten Tag oder die Angaben zur Abholung.
    @ViewBuilder
    private var kopf: some View {
        let lage = shipment.lage(now: nav.heute), unter = unterzeile
        if nameOffen || schreibtName {
            VStack(alignment: .leading, spacing: Mass.eng) {
                nameFeld
                LageText(lage: lage)
            }
        } else {
            // Bei sehr großer Schrift stehen Frist und Ort einer Abholung unter dem Code.
            let unterCode = gross && shipment.needsPickup && !shipment.codeNoetig
            Kopf(titel: shipment.displayTitle, lage: unterCode && !shipment.status.isException ? nil : lage, unter: unterCode ? "" : unter,
                 motiv: KopfMotiv(shipment))
                .environment(\.abriss, abriss)
                .environment(\.kopfTippen, KopfTippen(titel: { nameOffen = true }, lage: lageTippen))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(shipment.vorlesenEinzeln(unter: unter, now: nav.heute))
                .accessibilityAddTraits(.isHeader)
                .accessibilityHint(lageTippen == nil ? "" : kommtNoch ? T("detail.expected") : T("pickup.edit"))
                .accessibilityAction { nameOffen = true }
                .accessibilityActions {
                    if let lageTippen { Button(kommtNoch ? T("detail.expected") : T("pickup.edit"), action: lageTippen) }
                }
                .modifier(CodeKopieren(sendung: shipment))
                .accessibilityIdentifier("shipmentName")
        }
    }

    private var lageTippen: (() -> Void)? {
        if kommtNoch { return { tagOffen = true } }
        if shipment.needsPickup { return { abholung = Bearbeitung(sendung: shipment) } }
        return nil
    }

    private var nameFeld: some View {
        TextField(T("add.name"), text: $shipment.title, prompt: Text(shipment.displayTitle).foregroundStyle(Palette.neben), axis: .vertical)
            .schrift(.titel)
            .foregroundStyle(Palette.text)
            .submitLabel(.done)
            .focused($schreibtName)
            .onAppear { schreibtName = true }
            .onChange(of: schreibtName) { _, an in if !an { nameOffen = false } }
            .onChange(of: shipment.title) { _, neu in
                if neu.contains("\n") {
                    shipment.title = neu.replacingOccurrences(of: "\n", with: "")
                    schreibtName = false
                }
            }
            .accessibilityIdentifier("shipmentNameField")
    }

    /// Der Ort einer Abholung. Der Dienst steht nur da, wenn ihn kein Knopf nennt, weil die Nummer fehlt.
    private var unterzeile: String {
        let dienst = dienstSeite == nil && shipment.hasName ? shipment.carrier.displayName : ""
        let ort = shipment.needsPickup ? shipment.abholUnterzeile(now: nav.heute) : ""
        return [dienst, ort].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Drei Punkte: was man selten braucht.
    private var menue: some View {
        Menu {
            if kommtNoch {
                Button { tagOffen = true } label: { Label(T("detail.expected"), systemImage: "calendar") }.accessibilityIdentifier("expected")
            }
            if shipment.needsPickup {
                Button { abholung = Bearbeitung(sendung: shipment) } label: { Label(T("pickup.edit"), systemImage: "pencil") }
                    .accessibilityIdentifier("editPickup")
            }
            if !shipment.isOpen {
                Button { nav.wiederherstellen(shipment, in: context) } label: { Label(T("action.restore"), systemImage: "arrow.uturn.left") }
            }
            Menu(T("detail.changeCarrier")) {
                Picker(T("detail.carrier"), selection: $shipment.carrierID) {
                    ForEach(Carriers.all) { Text($0.displayName).tag($0.id) }
                }
            }
            Button { notiz = true } label: { Label(T("detail.note"), systemImage: "square.and.pencil") }
            Button(role: .destructive) { loeschen() } label: { Label(T("action.delete"), systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis").font(.system(size: 20, weight: .medium)).foregroundStyle(Palette.text)
                .frame(width: 44, height: 44, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("detail.more"))
        .accessibilityIdentifier("more")
    }

    /// Ohne Nachfrage: Auf der Seite davor steht danach zehn Sekunden „Rückgängig“.
    private func loeschen() {
        Haptics.tap()
        nav.loeschen(shipment, in: context)
        dismiss()
    }

    // MARK: Nächster Schritt

    /// Genau ein gefüllter Knopf: Code eintragen, abgeholt, heute wieder in Zustellung, heute angekommen oder der Weg zum Dienst.
    @ViewBuilder
    private var wege: some View {
        if shipment.needsPickup {
            AbholTeil(sendung: shipment, riss: abriss.riss, codeTippen: { abholung = Bearbeitung(sendung: shipment) },
                      aendern: { abholung = Bearbeitung(sendung: shipment, code: $0) }, abholen: abgeholt)
        } else if shipment.canRepeatDelivery(now: nav.heute) {
            VStack(spacing: Mass.knopf) {
                Button(T("detail.againToday")) { nav.tippe { setze(.outForDelivery) } }
                    .buttonStyle(KnopfStil())
                    .modifier(BlassNachTipp())
                    .accessibilityIdentifier("againToday")
                angekommen
            }
        } else if shipment.kommtHeute(now: nav.heute) {
            Button(T("detail.arrived")) { nav.tippe { setze(.delivered) } }.buttonStyle(KnopfStil()).modifier(BlassNachTipp()).accessibilityIdentifier("arrived")
        } else {
            if let url = dienstSeite {
                VStack(alignment: .leading, spacing: Mass.eng) {
                    Button(dienstTitel) { openURL(url) }.buttonStyle(KnopfStil()).accessibilityIdentifier("openCarrier")
                    // Die Nummer steht in der Adresse der Seite. Die Zwischenablage bleibt unberührt, kopiert wird nur auf Tippen (Nummer-Zeile).
                    Text(dienstHinweis).schrift(.klein).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true)
                }
            }
            angekommen
        }
    }

    private var angekommen: some View {
        Button(T("detail.arrived")) { nav.tippe { setze(.delivered) } }.buttonStyle(UmrissStil()).modifier(BlassNachTipp()).accessibilityIdentifier("arrived")
    }

    private var stand: Binding<ShipmentStatus> {
        Binding(get: { shipment.status }, set: { neu in
            guard neu != shipment.status else { return }
            setze(neu)
            // Zum Abholen fehlen jetzt Code und Frist: danach fragen statt etwas anzunehmen.
            if neu == .pickupReady, shipment.codeText.isEmpty || shipment.pickupDeadline == nil { abholung = Bearbeitung(sendung: shipment) }
        })
    }

    private func setze(_ neu: ShipmentStatus) {
        withAnimation(ruhig ? .easeInOut(duration: 0.2) : .easeOut(duration: 0.3)) {
            if neu == .delivered {
                Haptics.success()
                _ = nav.angekommen(shipment, in: context)
            } else {
                Haptics.tap()
                nav.waehleStand(neu, fuer: shipment, in: context)
            }
        }
    }

    private func abgeholt() {
        guard abriss == Abriss(), nav.tippFrei(dauer: AppNav.bewegungsPause) else { return }
        Haptics.tap()
        Task { @MainActor in
            await Abriss.spiele($abriss, ruhig: ruhig, bild: !gross)
            withAnimation(.easeInOut(duration: 0.2)) {
                // Nicht gesichert: Der Karton ist wieder zu, der Code gilt noch.
                if !nav.angekommen(shipment, in: context) { abriss = Abriss() }
            }
            nav.tippPauseNeu()
        }
    }

    // MARK: Geschichte

    /// Oben der jetzige Stand, tippbar; darunter was davor war, neueste zuerst.
    private var verlauf: some View {
        VStack(alignment: .leading, spacing: gross ? Mass.luecke : Mass.knopf) {
            jetzt
            ForEach(shipment.frueher) { VerlaufZeile(eintrag: $0) }
        }
    }

    private var herkunft: String { T(aktuell?.source == .carrier ? "source.carrier" : "source.user") }

    /// Der Eintrag zum jetzigen Stand. Fehlt er in alten Daten, steht der Stand ohne Tag da.
    private var aktuell: TrackEvent? { shipment.events.last.flatMap { $0.status == shipment.status ? $0 : nil } }

    private var jetzt: some View {
        let tag = aktuell.map { VerlaufTag(tag: $0.date) }
        let wann = tag?.text(now: nav.heute) ?? "", uhrzeit = tag?.uhrzeit(now: nav.heute) ?? "", name = T(shipment.status.titleKey)
        return SpaltenZeile(links: wann, kurz: tag?.kurz(now: nav.heute)) {
            VStack(alignment: .leading, spacing: 0) {
                FlexRow(alignment: .firstTextBaseline, spacing: 0) {
                    Menu {
                        Picker(T("detail.status"), selection: stand) {
                            if !ShipmentStatus.selectable.contains(shipment.status) { Text(name).tag(shipment.status) }
                            ForEach(ShipmentStatus.selectable) { Text(T($0.titleKey)).tag($0) }
                        }
                    } label: {
                        WahlWert(text: name, stil: .stark, farbe: shipment.status.isException ? Palette.problem : Palette.text, links: true)
                    }
                    // Tippfläche 44, Abstände zählen ab dem Text.
                    .padding(.vertical, -11)
                    .accessibilityLabel(T("detail.status"))
                    .accessibilityValue([name, wann, uhrzeit, herkunft, notizJetzt].filter { !$0.isEmpty }.joined(separator: ", "))
                    .accessibilityIdentifier("status")
                    FlexGap()
                    ZeitText(text: uhrzeit)
                }
                Text([herkunft, notizJetzt].filter { !$0.isEmpty }.joined(separator: " · ")).schrift(.neben).foregroundStyle(Palette.neben)
                    .fixedSize(horizontal: false, vertical: true).accessibilityHidden(true)
            }
        }
    }

    private var notizJetzt: String { aktuell?.note ?? "" }

    /// Tippen kopiert die Nummer, ohne Leerzeichen.
    private var nummer: some View {
        let text = copied ? T("detail.copied") : Carriers.grouped(shipment.number, dienst: shipment.carrierID)
        return Button {
            UIPasteboard.general.string = shipment.number
            Haptics.tick()
            copied = true
        } label: {
            SpaltenZeile(links: T("detail.numberShort")) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(text).font(.system(size: nummerGroesse(text))).foregroundStyle(Palette.text).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Zeichen(name: copied ? "checkmark" : "square.on.square", groesse: 15).foregroundStyle(Palette.neben)
                }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, gross ? 0 : -11)
        .accessibilityLabel(T("detail.numberShort"))
        .accessibilityValue(copied ? T("detail.copied") : shipment.number.map { String($0) }.joined(separator: " "))
        .accessibilityIdentifier("number")
        .task(id: copied) {
            guard copied else { return }
            try? await Task.sleep(for: .seconds(2))
            copied = false
        }
    }

    /// 17, und erst wenn die Nummer damit nicht in die Zeile passt, 15 oder weniger.
    private func nummerGroesse(_ text: String) -> CGFloat {
        let voll = Stil.zeile.satz(stufe).groesse
        guard !gross else { return voll }
        let platz = Mass.textBreite - Mass.spalte - 8 - 22
        for g in [voll, voll - 2, voll - 3, voll - 4] {
            if ceil((text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: g)]).width) <= platz { return g }
        }
        return voll - 2
    }

    private var dienstSeite: URL? { shipment.dienstSeite }
    private var dienstTitel: String { T("detail.open", shipment.carrier.displayName) }
    private var dienstHinweis: String { T("detail.open.footer", shipment.carrier.displayName) }
    /// Ist der Weg zum Dienst nicht der Hauptknopf, steht er als Zeile unter der Nummer.
    private var dienstAlsZeile: Bool {
        !shipment.isOpen || shipment.needsPickup || shipment.canRepeatDelivery(now: nav.heute) || shipment.kommtHeute(now: nav.heute)
    }

    private func dienstZeile(_ url: URL) -> some View {
        Button { openURL(url) } label: {
            SpaltenZeile(links: "") {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(dienstTitel).schrift(.zeile).foregroundStyle(Palette.text)
                        Text(dienstHinweis).schrift(.klein).foregroundStyle(Palette.neben)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Pfeil()
                }
            }
            .contentShape(Rectangle().inset(by: -4))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("openCarrier")
    }

    /// Steht ohne Beschriftung da; Tippen ändert sie.
    private var notizZeile: some View {
        Button { notiz = true } label: {
            Text(shipment.note).schrift(.zeile).foregroundStyle(Palette.text).multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle().inset(by: -11))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("detail.note") + ", " + shipment.note)
        .accessibilityIdentifier("note")
    }
}

/// Uhrzeit am jetzigen Stand, nur wenn er von heute ist.
private struct ZeitText: View {
    let text: String

    var body: some View {
        if !text.isEmpty { Text(text).schrift(.neben).foregroundStyle(Palette.neben).lineLimit(1).fixedSize().accessibilityHidden(true) }
    }
}

/// Ein früherer Stand mit seinem Tag. Kommt er vom Dienst, steht es klein darunter.
private struct VerlaufZeile: View {
    let eintrag: TrackEvent
    @Environment(AppNav.self) private var nav

    var body: some View {
        let tag = VerlaufTag(tag: eintrag.date), wann = tag.text(now: nav.heute), name = T(eintrag.status.titleKey)
        SpaltenZeile(links: wann, kurz: tag.kurz(now: nav.heute)) {
            VStack(alignment: .leading, spacing: 0) {
                Text(name).schrift(.zeile).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
                if !zusatz.isEmpty { Text(zusatz).schrift(.klein).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([wann, name, zusatz].filter { !$0.isEmpty }.joined(separator: ", "))
    }

    private var zusatz: String {
        [eintrag.source == .carrier ? T("source.carrier") : "", eintrag.note].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Notiz schreiben oder ändern. Gilt erst mit „Speichern“.
private struct NotizBlatt: View {
    let shipment: Shipment
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var nichtGesichert = false
    @FocusState private var schreibt: Bool

    init(shipment: Shipment) {
        self.shipment = shipment
        _text = State(initialValue: shipment.note)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kopfzeile(links: .schliessen) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Getrennt(T("detail.note")).foregroundStyle(Palette.text).accessibilityAddTraits(.isHeader)
                    ClearField(T("detail.note"), text: $text, axis: .vertical).schrift(.zeile).focused($schreibt)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, Mass.eng)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button(T("action.save")) {
                shipment.note = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if context.sichern(meldet: false) { dismiss() } else { nichtGesichert = true }
            }
            .buttonStyle(KnopfStil())
            .padding(.vertical, 12)
        }
        .padding(.horizontal, Mass.rand)
        .padding(.top, 8)
        .background(Palette.grund.ignoresSafeArea())
        .interactiveDismissDisabled(text != shipment.note)
        .sicherHinweis($nichtGesichert)
        .onAppear { schreibt = true }
    }
}
