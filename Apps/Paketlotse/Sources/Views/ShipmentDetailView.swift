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
            if shipment.hasName { Text(shipment.carrier.displayName).schrift(.unterzeile).foregroundStyle(Palette.neben) }
            if shipment.needsPickup { liegtBereit } else { standZeile.padding(.top, 16) }
            wege.padding(.top, 24)
            angaben.padding(.top, 24)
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

    /// Drei Punkte: was man selten braucht.
    private var menue: some View {
        Menu {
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

    /// Liegt zur Abholung: Code und Frist statt des Stands.
    private var liegtBereit: some View {
        VStack(alignment: .leading, spacing: 0) {
            CodeText(sendung: shipment).padding(.top, 16)
            if let frist = shipment.fristKurz(now: nav.heute) {
                ZusatzText(vorn: gross ? "" : shipment.placeShort, zusatz: frist).schrift(.unterzeile)
                if gross { Text(shipment.placeShort).schrift(.unterzeile).foregroundStyle(Palette.neben) }
            } else {
                Text(shipment.placeShort).schrift(.unterzeile).foregroundStyle(Palette.neben)
                FristFehlt { abholung = Bearbeitung(sendung: shipment) }.padding(.top, 12)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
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
                    WahlWert(text: T(shipment.status.titleKey), stil: .stark, farbe: shipment.status.isException ? Palette.problem : Palette.text)
                }
                .accessibilityLabel(T("detail.status"))
                .accessibilityValue(T(shipment.status.titleKey) + ", " + herkunft)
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
                nav.eintragen(neu, fuer: shipment, in: context)
            }
        }
    }

    // MARK: Knöpfe

    /// Genau ein gefüllter Knopf: Code eintragen, Abgeholt, Heute wieder in Zustellung oder der Weg zum Dienst.
    private var wege: some View {
        VStack(spacing: 0) {
            if shipment.needsPickup {
                if shipment.codeNoetig {
                    Button(T("pickup.enterCode")) { abholung = Bearbeitung(sendung: shipment, code: true) }
                        .buttonStyle(KnopfStil())
                        .accessibilityIdentifier("detailEnterCode")
                    TextKnopf(T("pickup.done"), aktion: abgeholt).padding(.top, 20).accessibilityIdentifier("detailPickedUp")
                } else {
                    Button(T("pickup.done"), action: abgeholt)
                        .buttonStyle(KnopfStil())
                        .accessibilityIdentifier("detailPickedUp")
                }
            } else if shipment.canRepeatDelivery(now: nav.heute) {
                Button(T("detail.againToday")) { setze(.outForDelivery) }
                    .buttonStyle(KnopfStil())
                    .accessibilityIdentifier("againToday")
            }
            if let url = shipment.carrier.trackingURL(for: shipment.number) {
                let titel = T("detail.open", shipment.carrier.displayName)
                if shipment.needsPickup || shipment.canRepeatDelivery(now: nav.heute) {
                    TextKnopf(titel) { openURL(url) }.padding(.top, 20)
                } else if shipment.isOpen {
                    Button(titel) { openURL(url) }.buttonStyle(KnopfStil())
                } else {
                    TextKnopf(titel) { openURL(url) }
                }
                // Die Nummer steht in der Adresse der Seite. Die Zwischenablage bleibt unberührt, kopiert wird nur auf Tippen (Nummer-Zeile).
                Text(T("detail.open.footer", shipment.carrier.displayName)).schrift(.klein).foregroundStyle(Palette.neben)
                    .multilineTextAlignment(gross ? .leading : .center).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: gross ? .leading : .center)
                    .padding(.top, 8)
            }
            if shipment.needsPickup {
                if !shipment.codeNoetig {
                    TextKnopf(T("pickup.edit"), farbe: Palette.neben) { abholung = Bearbeitung(sendung: shipment) }.padding(.top, 16)
                }
            } else if shipment.isOpen {
                TextKnopf(T("detail.arrived")) { setze(.delivered) }.padding(.top, 16).accessibilityIdentifier("arrived")
            }
        }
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
            if shipment.isOpen, !shipment.needsPickup {
                DatumZeile(titel: T("detail.expected"), leer: T("detail.addExpected"), tag: $shipment.expectedDate)
            }
            verlauf
            if !shipment.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { notizZeile }
        }
    }

    /// Tippen kopiert die Nummer, ohne Leerzeichen.
    private var nummer: some View {
        Button {
            UIPasteboard.general.string = shipment.number
            Haptics.tick()
            copied = true
        } label: {
            Zeile {
                Text(T("detail.numberShort"))
                FlexGap()
                HStack(spacing: 8) {
                    Text(copied ? T("detail.copied") : Carriers.grouped(shipment.number))
                        .multilineTextAlignment(gross ? .leading : .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: copied ? "checkmark" : "square.on.square").font(.system(size: 15)).foregroundStyle(Palette.neben)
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

    /// Was vor dem aktuellen Stand war, neueste zuerst.
    @ViewBuilder
    private var verlauf: some View {
        let liste = shipment.frueher
        if !liste.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(liste.enumerated()), id: \.element.id) { i, eintrag in
                    VerlaufZeile(eintrag: eintrag).frame(minHeight: i == 0 ? 52 : 28)
                }
            }
            .padding(.bottom, 12)
            .overlay(alignment: .top) { Linie() }
        }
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
