import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Eine Sendung: Bild und Name, Stand, der Weg zum Paketdienst, dann Nummer, erwarteter Tag, Verlauf und Notiz.
struct ShipmentDetailView: View {
    @Bindable var shipment: Shipment
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @State private var confirmDelete = false
    @State private var copied = false
    @State private var abholung: Bearbeitung?
    /// Ein Name, der getrennt dasteht, wird erst beim Antippen zum Feld: In einem Feld kann iOS nicht nach Silben trennen.
    @State private var nameOffen = false
    @FocusState private var schreibtName: Bool
    @State private var notiz = false

    private var gross: Bool { stufe.isAccessibilitySize }

    var body: some View {
        Unterseite {
            menue
        } inhalt: {
            KopfBild(sendungen: [shipment])
            name
            if !unterzeile.isEmpty {
                Text(unterzeile).schrift(.unterzeile).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true)
            }
            if shipment.needsPickup { liegtBereit } else { standZeile.padding(.top, 16) }
            if shipment.isOpen { wege.padding(.top, shipment.needsPickup ? 28 : 24) }
            angaben.padding(.top, shipment.isOpen ? 24 : 16)
        }
        .confirmationDialog(T("delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("action.delete"), role: .destructive) {
                nav.loeschen(shipment, in: context)
                dismiss()
            }
        }
        .sheet(item: $abholung) { PickupEditor(shipment: $0.sendung, mitCode: $0.code) }
        .sheet(isPresented: $notiz) { NotizBlatt(shipment: shipment) }
        .onDisappear { try? context.save() }
    }

    /// Der Name steht groß oben und lässt sich dort ändern; ohne Namen steht da, wie die Sendung sonst heißt.
    @ViewBuilder
    private var name: some View {
        let messen = Stil.titel.gemessen(stufe), breite = Mass.textBreite
        let passt = shipment.displayTitle.components(separatedBy: " ").allSatisfy { ($0 as NSString).size(withAttributes: messen).width <= breite }
        if passt || nameOffen || schreibtName {
            nameFeld
        } else {
            Button { nameOffen = true } label: {
                Getrennt(shipment.displayTitle).foregroundStyle(Palette.text).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("shipmentName")
        }
    }

    private var nameFeld: some View {
        TextField(T("add.name"), text: $shipment.title, prompt: Text(shipment.displayTitle).foregroundStyle(Palette.text), axis: .vertical)
            .schrift(.titel)
            .foregroundStyle(Palette.text)
            .submitLabel(.done)
            .focused($schreibtName)
            .onAppear { if nameOffen { schreibtName = true } }
            .onChange(of: schreibtName) { _, an in if !an { nameOffen = false } }
            .onChange(of: shipment.title) { _, neu in
                if neu.contains("\n") { shipment.title = neu.replacingOccurrences(of: "\n", with: "") }
            }
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("shipmentName")
    }

    /// „DHL · Packstation 127“. Bei sehr großer Schrift steht der Ort unter der Frist.
    private var unterzeile: String {
        [shipment.hasName ? shipment.carrier.displayName : "", shipment.needsPickup && !gross ? shipment.placeShort : ""]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Drei Punkte: was man selten braucht.
    private var menue: some View {
        Menu {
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
            Button(role: .destructive) { confirmDelete = true } label: { Label(T("action.delete"), systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis").font(.system(size: 20, weight: .medium)).foregroundStyle(Palette.text)
                .frame(width: 44, height: 44, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("detail.more"))
        .accessibilityIdentifier("more")
    }

    // MARK: Stand

    /// Liegt zur Abholung: Code und Klebeband wie auf „Abholen“ statt des Stands. Antippen öffnet „Angaben ändern“, wie der Eintrag im Menü.
    private var liegtBereit: some View {
        let ohneCode = shipment.codeText.isEmpty
        let vorlesen = ([shipment.codeGesprochen] + shipment.fristGesprochen(now: nav.heute)).filter { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 0) {
            // Beim Nachbarn ohne Code und Frist gibt es hier nichts zu zeigen.
            if !vorlesen.isEmpty {
                Button { abholung = Bearbeitung(sendung: shipment, code: ohneCode) } label: { codeUndFrist(ohneCode: ohneCode) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(vorlesen.joined(separator: ", "))
                    .accessibilityHint(T("pickup.edit"))
                    .accessibilityIdentifier("detailCode")
            }
            if shipment.pickupDeadline == nil { FristFehlt { abholung = Bearbeitung(sendung: shipment) }.padding(.top, 12) }
            if gross { Text(shipment.placeShort).schrift(.unterzeile).foregroundStyle(Palette.neben).padding(.top, 4) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, ohneCode || gross ? 16 : 20)
    }

    private func codeUndFrist(ohneCode: Bool) -> some View {
        VStack(alignment: .leading, spacing: gross ? 4 : 12) {
            if ohneCode || gross { CodeText(sendung: shipment) } else { GrosserCode(code: shipment.codeText) }
            if shipment.pickupDeadline != nil { AbholFrist(sendung: shipment) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var standZeile: some View {
        VStack(alignment: .leading, spacing: 0) {
            Zeile {
                Text(T("detail.status"))
                FlexGap()
                Menu {
                    Picker(T("detail.status"), selection: stand) {
                        if !ShipmentStatus.selectable.contains(shipment.status) { Text(T(shipment.status.titleKey)).tag(shipment.status) }
                        ForEach(ShipmentStatus.selectable) { Text(T($0.titleKey)).tag($0) }
                    }
                } label: {
                    WahlWert(text: shipment.standText(now: nav.heute), stil: .stark, farbe: shipment.status.isException ? Palette.problem : Palette.text)
                }
                .accessibilityLabel(T("detail.status"))
                .accessibilityValue(shipment.standText(now: nav.heute) + ", " + herkunft)
                .accessibilityIdentifier("status")
            }
            Text(herkunft).schrift(.neben).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true).accessibilityHidden(true)
        }
    }

    private var herkunft: String { T(shipment.events.last?.source == .carrier ? "source.carrier" : "source.user") }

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
                nav.angekommen(shipment, text: T("status.delivered"), in: context)
            } else {
                Haptics.tap()
                nav.waehleStand(neu, fuer: shipment, in: context)
            }
        }
    }

    // MARK: Knöpfe

    /// Genau ein gefüllter Knopf: Code eintragen, Abgeholt, Heute wieder in Zustellung oder der Weg zum Dienst. Darunter höchstens eine zweite Aktion.
    private var wege: some View {
        VStack(spacing: 0) {
            if shipment.needsPickup {
                if shipment.codeNoetig {
                    Button(T("pickup.enterCode")) { abholung = Bearbeitung(sendung: shipment, code: true) }
                        .buttonStyle(KnopfStil())
                        .accessibilityIdentifier("detailEnterCode")
                    Button(T("pickup.done"), action: abgeholt).buttonStyle(UmrissStil()).padding(.top, 12).accessibilityIdentifier("detailPickedUp")
                } else {
                    Button(T("pickup.done"), action: abgeholt)
                        .buttonStyle(KnopfStil())
                        .accessibilityIdentifier("detailPickedUp")
                }
            } else if shipment.canRepeatDelivery(now: nav.heute) {
                Button(T("detail.againToday")) { setze(.outForDelivery) }
                    .buttonStyle(KnopfStil())
                    .accessibilityIdentifier("againToday")
                angekommen.padding(.top, 12)
            } else {
                if let url = dienstSeite {
                    Button(dienstTitel) { openURL(url) }.buttonStyle(KnopfStil())
                    // Die Nummer steht in der Adresse der Seite. Die Zwischenablage bleibt unberührt, kopiert wird nur auf Tippen (Nummer-Zeile).
                    Text(dienstHinweis).schrift(.klein).foregroundStyle(Palette.neben)
                        .multilineTextAlignment(gross ? .leading : .center).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: gross ? .leading : .center)
                        .padding(.top, 8)
                }
                angekommen.padding(.top, 16)
            }
        }
    }

    private var angekommen: some View {
        Button(T("detail.arrived")) { setze(.delivered) }.buttonStyle(UmrissStil()).accessibilityIdentifier("arrived")
    }

    private var dienstSeite: URL? { shipment.dienstSeite }
    private var dienstTitel: String { T("detail.open", shipment.carrier.displayName) }
    private var dienstHinweis: String { T("detail.open.footer", shipment.carrier.displayName) }
    /// Ist der Weg zum Dienst nicht der Hauptknopf, steht er als Zeile unter der Nummer.
    private var dienstAlsZeile: Bool { !shipment.isOpen || shipment.needsPickup || shipment.canRepeatDelivery(now: nav.heute) }

    private func dienstZeile(_ url: URL) -> some View {
        Button { openURL(url) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(dienstTitel).schrift(.zeile).foregroundStyle(Palette.text)
                    Text(dienstHinweis).schrift(.klein).foregroundStyle(Palette.neben)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Pfeil()
            }
            .padding(.vertical, 12)
            .overlay(alignment: .top) { Linie() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("openCarrier")
    }

    private func abgeholt() {
        withAnimation(.easeInOut(duration: 0.2)) {
            Haptics.success()
            nav.angekommen(shipment, text: T("pickup.done"), in: context)
        }
    }

    // MARK: Angaben

    private var angaben: some View {
        VStack(alignment: .leading, spacing: 0) {
            if shipment.needsPickup { standZeile.padding(.bottom, 16) }
            nummer
            if dienstAlsZeile, let url = dienstSeite { dienstZeile(url) }
            if shipment.isOpen, !shipment.needsPickup {
                DatumZeile(titel: T("detail.expected"), leer: T("detail.addExpected"), tag: $shipment.expectedDate)
            }
            verlauf
            if !shipment.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { notizZeile }
        }
    }

    /// Tippen kopiert die Nummer, ohne Leerzeichen.
    private var nummer: some View {
        // Zwanzig Ziffern passen auf dem schmalen iPhone nur etwas kleiner in eine Zeile.
        let eng = !gross && Mass.textBreite < 340 && shipment.number.count > 18
        return Button {
            UIPasteboard.general.string = shipment.number
            Haptics.tick()
            copied = true
        } label: {
            Zeile {
                Text(T("detail.numberShort"))
                FlexGap()
                HStack(spacing: 8) {
                    Text(copied ? T("detail.copied") : Carriers.grouped(shipment.number)).schrift(eng ? .neben : .zeile)
                        .multilineTextAlignment(gross ? .leading : .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                    Zeichen(name: copied ? "checkmark" : "square.on.square", groesse: 15).foregroundStyle(Palette.neben)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("detail.numberShort"))
        .accessibilityValue(copied ? T("detail.copied") : shipment.number.map { String($0) }.joined(separator: " "))
        .accessibilityIdentifier("number")
        .task(id: copied) {
            guard copied else { return }
            try? await Task.sleep(for: .seconds(2))
            copied = false
        }
    }

    /// Was vor dem aktuellen Stand war, neueste zuerst. Bei Zugestelltem zuerst der Tag der Zustellung, wie im Archiv.
    @ViewBuilder
    private var verlauf: some View {
        let liste = shipment.frueher
        let zugestellt = shipment.isOpen ? nil : shipment.zugestelltAm
        if !liste.isEmpty || zugestellt != nil {
            VStack(alignment: .leading, spacing: 0) {
                if let zugestellt { zugestelltZeile(zugestellt) }
                ForEach(Array(liste.enumerated()), id: \.element.id) { i, eintrag in
                    VerlaufZeile(eintrag: eintrag).frame(minHeight: i == 0 && zugestellt == nil ? 52 : 28)
                }
            }
            .padding(.bottom, 12)
            .overlay(alignment: .top) { Linie() }
        }
    }

    private func zugestelltZeile(_ tag: Date) -> some View {
        FlexRow(alignment: .firstTextBaseline) {
            Text(T("status.delivered")).schrift(.zeile)
            FlexGap()
            Text(tag.shortDay).schrift(.unterzeile)
        }
        .foregroundStyle(Palette.text)
        .fixedSize(horizontal: false, vertical: true)
        .frame(minHeight: 52)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("status.delivered") + ", " + tag.fullDay)
        .accessibilityIdentifier("deliveredOn")
    }

    private var notizZeile: some View {
        Button { notiz = true } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("detail.note")).schrift(.zeile).foregroundStyle(Palette.text)
                Text(shipment.note).schrift(.neben).foregroundStyle(Palette.neben).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) { Linie() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Ein früherer Stand mit seiner Zeit. Kommt er vom Dienst, steht es dabei.
private struct VerlaufZeile: View {
    let eintrag: TrackEvent
    @Environment(AppNav.self) private var nav

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            FlexRow(alignment: .firstTextBaseline) {
                Text(T(eintrag.status.titleKey)).schrift(.zeile).foregroundStyle(Palette.text)
                FlexGap()
                Text(eintrag.date.dayAndTime(now: nav.heute)).schrift(.unterzeile).foregroundStyle(Palette.neben)
            }
            if !zusatz.isEmpty { Text(zusatz).schrift(.klein).foregroundStyle(Palette.neben) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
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
                .padding(.top, 8)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button(T("action.save")) {
                shipment.note = text.trimmingCharacters(in: .whitespacesAndNewlines)
                try? context.save()
                dismiss()
            }
            .buttonStyle(KnopfStil())
            .padding(.vertical, 12)
        }
        .padding(.horizontal, Mass.rand)
        .padding(.top, 8)
        .background(Palette.grund.ignoresSafeArea())
        .interactiveDismissDisabled(text != shipment.note)
        .onAppear { schreibt = true }
    }
}
