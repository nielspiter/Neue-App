import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Sendungen“: ein Blickfang oben, darunter die Liste nach Dringlichkeit, am Ende der Weg zum Archiv.
struct ShipmentsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(\.openURL) private var openURL
    @Query(sort: \Shipment.createdAt, order: .reverse) private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @State private var heuteOffen = false
    @AccessibilityFocusState private var kopfFokus: Bool
    /// Hier gleiten die Pakete zwischen Kopf und Liste.
    @Namespace private var raum

    private var gross: Bool { stufe.isAccessibilitySize }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.path) {
            seite.navigationDestination(for: AppNav.Ziel.self) { Zielseite(ziel: $0) }
        }
        .onChange(of: shipments.count, initial: true) { _, _ in oeffneFuerFoto() }
    }

    private var seite: some View {
        let offen = shipments.filter(\.isOpen)
        let archiv = shipments.count - offen.count
        let inhalt = StartInhalt.make(open: offen, now: nav.heute)
        return TabSeite(mitPlus: !offen.isEmpty) {
            kopfzeile
            VStack(alignment: .leading, spacing: 0) {
                if inhalt.kopf == .leer {
                    leerseite
                } else {
                    kopf(inhalt.kopf)
                    liste(inhalt)
                }
                if archiv > 0 { archivZeile(archiv).padding(.top, inhalt.kopf == .leer ? 20 : 0) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // „Bewegung reduzieren“: Beim Aufklappen blendet die ganze Liste über, nichts verschiebt sich.
            .id(ruhig && heuteOffen)
            .transition(.opacity)
        }
    }

    private var kopfzeile: some View {
        HStack(spacing: 12) {
            // Bei sehr großer Schrift zählt der Satz darunter.
            if !gross { Text(nav.heute.fullDay).schrift(.neben).foregroundStyle(Palette.neben).lineLimit(1) }
            Spacer(minLength: 0)
            Button { nav.path.append(.ich) } label: {
                Image(systemName: "person").font(.system(size: 21, weight: .regular)).foregroundStyle(Palette.text)
                    .frame(width: 44, height: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.me"))
            .accessibilityIdentifier("meButton")
        }
        .frame(minHeight: 44)
    }

    // MARK: Blickfang

    @ViewBuilder
    private func kopf(_ k: StartKopf) -> some View {
        switch k {
        case .heute(let liste):
            if let erste = liste.first { heute(liste, erste) }
        case .abholen(let s):
            kopfKnopf(s) {
                KopfTitel(bilder: [s], titel: T("start.pickup", s.displayTitle)) {
                    if gross {
                        AbholAngaben(sendung: s)
                    } else {
                        Text(s.placeShort).schrift(.unterzeile).foregroundStyle(Palette.neben)
                        if s.codeText.isEmpty { CodeText(sendung: s).padding(.top, 8) }
                    }
                }
            }
            if !gross, !s.codeText.isEmpty || s.pickupDeadline != nil { codeUndFrist(s) }
        case .ausnahme(let s): ausnahme(s, s.problemSchritt(now: nav.heute))
        case .offen(let n):
            KopfTitel(titel: n == 1 ? T("start.open.one") : T("start.open.many", n)) { EmptyView() }.accessibilityAddTraits(.isHeader)
        case .leer:
            EmptyView()
        }
    }

    /// Überfällig oder gescheitert: Der Knopf darunter sagt, was zu tun ist, dann braucht es den Hinweis „Stand prüfen“ nicht.
    @ViewBuilder
    private func ausnahme(_ s: Shipment, _ schritt: ProblemSchritt?) -> some View {
        let alles = s.zusatz(now: nav.heute)
        let zusatz = schritt == nil ? alles : Zusatz(wort: alles.wort, ton: alles.ton)
        kopfKnopf(s) {
            KopfTitel(bilder: [s], titel: s.displayTitle) {
                ZusatzText(vorn: s.hasName ? s.carrier.displayName : "", zusatz: zusatz).schrift(.unterzeile)
            }
        }
        if let schritt {
            Button(schritt.titel) {
                if let seite = schritt.seite { openURL(seite) } else { nav.path.append(.sendung(s.uuid)) }
            }
            .buttonStyle(KnopfStil())
            .accessibilityHint(schritt.seite == nil ? "" : T("detail.open.footer", s.carrier.displayName))
            .accessibilityIdentifier("startProblem")
            .padding(.top, 20)
        }
    }

    /// Ist die Abholung das Thema des Starts, stehen Code und Klebeband so groß da wie auf „Abholen“; dorthin führt auch das Tippen.
    private func codeUndFrist(_ s: Shipment) -> some View {
        let mitCode = !s.codeText.isEmpty
        let vorlesen = (mitCode ? [s.codeGesprochen] : []) + s.fristGesprochen(now: nav.heute)
        return Button {
            Haptics.tick()
            nav.waehle(.pickup)
            nav.pickupID = s.uuid
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                if mitCode { GrosserCode(code: s.codeText) }
                if s.pickupDeadline != nil { AbholFrist(sendung: s) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(vorlesen.joined(separator: ", "))
        .accessibilityHint(T("tab.pickup"))
        .accessibilityIdentifier("startCode")
        .padding(.top, 16)
    }

    @ViewBuilder
    private func heute(_ liste: [Shipment], _ erste: Shipment) -> some View {
        if liste.count == 1 {
            kopfKnopf(erste) {
                KopfTitel(bilder: [erste], titel: T("start.today.one", erste.displayTitle)) {
                    if erste.hasName { Text(erste.carrier.displayName).schrift(.unterzeile).foregroundStyle(Palette.neben) }
                }
            }
        } else {
            // Aufgeklappt stehen die Pakete in ihren Zeilen, dann entfällt die große Reihe: Jedes ist genau einmal da.
            Button(action: klappen) {
                KopfTitel(bilder: heuteOffen ? [] : liste, titel: T("start.today.many", liste.count), raum: ruhig ? nil : raum,
                          pfeil: gross ? nil : heuteOffen ? "chevron.up" : "chevron.down") {
                    if heuteOffen {
                        if gross { klappWort("start.collapse") }
                    } else {
                        Text(liste.map(\.displayTitle).joined(separator: ", ")).schrift(.unterzeile).foregroundStyle(Palette.neben)
                            .lineLimit(gross ? nil : 2)
                        if gross { klappWort("start.expand") }
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(StartKopf.vorlesenHeute(liste))
            .accessibilityAddTraits(.isHeader)
            .accessibilityValue(T(heuteOffen ? "state.open" : "state.closed"))
            .accessibilityFocused($kopfFokus)
            .accessibilityIdentifier("todayHeader")
            if heuteOffen {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(liste) { zeile($0, raum: ruhig ? nil : raum) }
                }
                .padding(.top, 8)
            }
        }
    }

    /// Bei sehr großer Schrift ist die Zeile mit dem Titel schon voll, ein Pfeil stünde allein darunter: Dort steht es in Worten.
    private func klappWort(_ key: String) -> some View {
        Text(T(key)).schrift(.neben).underline().foregroundStyle(Palette.neben).frame(minHeight: 44, alignment: .leading)
            .padding(.top, 4).accessibilityHidden(true)
    }

    private func klappen() {
        withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { heuteOffen.toggle() }
        guard ruhig else { return }
        // Beim Überblenden entsteht der Kopf neu; VoiceOver soll auf ihm bleiben.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(250))
            kopfFokus = true
        }
    }

    private func kopfKnopf<V: View>(_ s: Shipment, @ViewBuilder _ inhalt: () -> V) -> some View {
        let knopfInhalt = inhalt()
        return Button { nav.path.append(.sendung(s.uuid)) } label: { knopfInhalt }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            .modifier(SendungsMenue(sendung: s))
    }

    // MARK: Liste

    private func liste(_ i: StartInhalt) -> some View {
        // Unter dem Knopf im Kopf rückt die Liste etwas näher: Mit dem Rand der ersten Zeile sind es 28.
        var mitKnopf = false
        if case .ausnahme(let s) = i.kopf { mitKnopf = s.problemSchritt(now: nav.heute) != nil }
        return VStack(alignment: .leading, spacing: 0) {
            if let s = i.abholung { zeile(s, .startAbholung) }
            if i.weitereAbholungen > 0 { weitere(i.weitereAbholungen) }
            ForEach(i.ausnahmen) { zeile($0) }
            ForEach(i.unterwegs) { zeile($0) }
        }
        .padding(.top, mitKnopf ? 16 : 20)
    }

    private func zeile(_ s: Shipment, _ art: SendungsZeile.Art = .start, raum: Namespace.ID? = nil) -> some View {
        Button { nav.path.append(.sendung(s.uuid)) } label: { SendungsZeile(sendung: s, art: art, raum: raum) }
            .buttonStyle(.plain)
            .modifier(SendungsMenue(sendung: s))
    }

    private func weitere(_ n: Int) -> some View {
        Button {
            nav.waehle(.pickup)
        } label: {
            HStack(spacing: 12) {
                Text(n == 1 ? T("start.pickup.more.one") : T("start.pickup.more", n)).schrift(.unterzeile).foregroundStyle(Palette.neben)
                Spacer(minLength: 0)
                Pfeil()
            }
            .padding(.leading, gross ? 0 : Mass.listentext)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("morePickups")
    }

    private func archivZeile(_ n: Int) -> some View {
        Button { nav.path.append(.archiv) } label: {
            HStack(spacing: 12) {
                Text(T("start.archive", n)).schrift(.unterzeile).foregroundStyle(Palette.neben)
                Spacer(minLength: 0)
                Pfeil()
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("archive")
    }

    private var leerseite: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !gross { LeerBild(form: PaketForm(.breit)) }
            Getrennt(T("head.none")).foregroundStyle(Palette.text).accessibilityAddTraits(.isHeader)
            Text(T("empty.text")).schrift(.unterzeile).foregroundStyle(Palette.neben).padding(.top, 8)
            Button(T("add.title")) { nav.anlegen(shipments: shipments, returns: returns, plus: core.purchases.hasAccess) }
                .buttonStyle(KnopfStil())
                .accessibilityIdentifier("addFirst")
                .padding(.top, 28)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 8)
    }

    /// Nur für Bildschirmfotos: `-shotDetail pickup|today|repeat|problem|delivered` öffnet eine Beispiel-Sendung, `-shotToday YES` klappt heute auf.
    private func oeffneFuerFoto() {
        let werte = UserDefaults.standard
        if werte.bool(forKey: "shotToday") { heuteOffen = true }
        guard nav.path.isEmpty, let wunsch = werte.string(forKey: "shotDetail") else { return }
        let treffer = shipments.filter { $0.isOpen != (wunsch == "delivered") }.first {
            switch wunsch {
            case "pickup": return $0.needsPickup
            case "repeat": return $0.canRepeatDelivery()
            case "problem": return $0.status.isException
            case "delivered": return true
            default: return Ledger.group(of: $0) == .today
            }
        }
        if let treffer { nav.path = [.sendung(treffer.uuid)] }
    }
}

/// Titel mit seinem Bild, bei mehreren Paketen heute mit einem Bild je Paket: der eine Blickfang von Start und Sendung.
struct KopfTitel<Darunter: View>: View {
    var bilder: [Shipment] = []
    let titel: String
    /// Gesetzt, wenn die Pakete von hier in die Liste gleiten.
    var raum: Namespace.ID? = nil
    /// Pfeil neben dem Titel, wenn sich darunter etwas auf- und zuklappen lässt.
    var pfeil: String? = nil
    @ViewBuilder let darunter: () -> Darunter

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            KopfBild(sendungen: bilder, raum: raum)
            if let pfeil {
                HStack(spacing: 10) {
                    Getrennt(titel).foregroundStyle(Palette.text)
                    Image(systemName: pfeil).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.neben).accessibilityHidden(true)
                }
            } else {
                Getrennt(titel).foregroundStyle(Palette.text)
            }
            darunter()
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Gestrichelter Karton über „Nichts unterwegs“, „Nichts abzuholen“ und „Keine Retoure offen“: überall gleich hoch, mit gleichem Abstand.
struct LeerBild: View {
    let form: PaketForm
    var art = PaketBild.Art.leer
    var etikett = false

    var body: some View {
        PaketBild(form: form, art: art, etikett: etikett, breite: 168, hoehe: 96).padding(.bottom, 28)
    }
}

/// Ein großes Paket oder bis zu drei nebeneinander, unten bündig, eines allein 96 hoch. Entfällt auf niedrigen Bildschirmen, bei sehr großer Schrift und nach der Ankunft.
struct KopfBild: View {
    let sendungen: [Shipment]
    var raum: Namespace.ID? = nil
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        let offen = sendungen.filter(\.isOpen)
        if !offen.isEmpty, !stufe.isAccessibilitySize, !Mass.niedrig {
            let reihe = PaketReihe(anzahl: offen.count, zeile: Mass.textBreite)
            HStack(alignment: .bottom, spacing: PaketReihe.abstand) {
                ForEach(offen.prefix(reihe.gezeichnet), id: \.uuid) { s in
                    GleitBild(bild: PaketBild(s, breite: reihe.breite, hoehe: reihe.hoehe), id: s.uuid, raum: raum)
                        // „Bewegung reduzieren“: Das Band ist sofort da, statt sich über das Paket zu ziehen.
                        .animation(ruhig ? nil : .easeOut(duration: 0.3), value: s.statusRaw)
                        .transition(.opacity)
                }
                if reihe.mehr > 0 {
                    // Feste Größe wie die Zeichnung daneben; die ganze Zahl steht im Titel darunter und wird dort vorgelesen.
                    Text(verbatim: "+\(reihe.mehr)").font(.system(size: PaketReihe.schrift, weight: .semibold)).foregroundStyle(Palette.text)
                        .fixedSize()
                        .accessibilityHidden(true)
                }
            }
            // Mehrere sind kleiner gezeichnet: Dann ist auch das Feld niedriger, sonst klaffte darüber eine Lücke.
            .frame(height: reihe.hoehe, alignment: .bottomLeading)
            // Kommt eins an, rücken die übrigen nach; mit „Bewegung reduzieren“ ohne Bewegung.
            .transaction { if ruhig { $0.animation = nil } }
            .padding(.top, 8).padding(.bottom, 16)
        } else {
            Color.clear.frame(height: 8)
        }
    }
}

/// Langes Drücken auf eine Sendung, dieselben Wege als VoiceOver-Aktionen.
struct SendungsMenue: ViewModifier {
    let sendung: Shipment
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @State private var fragtLoeschen = false

    func body(content: Content) -> some View {
        content
            .contextMenu {
                if sendung.canRepeatDelivery(now: nav.heute) {
                    Button { nochmal() } label: { Label(T("detail.againToday"), systemImage: "box.truck") }
                }
                if sendung.isOpen {
                    Button { angekommen() } label: { Label(ankunft, systemImage: "checkmark") }
                } else {
                    Button { nav.wiederherstellen(sendung, in: context) } label: { Label(T("action.restore"), systemImage: "arrow.uturn.left") }
                }
                Button(role: .destructive) { fragtLoeschen = true } label: { Label(T("action.delete"), systemImage: "trash") }
            }
            .accessibilityActions {
                if sendung.isOpen {
                    Button(ankunft) { angekommen() }
                } else {
                    Button(T("action.restore")) { nav.wiederherstellen(sendung, in: context) }
                }
                Button(T("action.delete")) { fragtLoeschen = true }
            }
            .confirmationDialog(T("delete.confirm"), isPresented: $fragtLoeschen, titleVisibility: .visible) {
                Button(T("action.delete"), role: .destructive) { nav.loeschen(sendung, in: context) }
            }
    }

    private var ankunft: String { T(sendung.needsPickup ? "pickup.done" : "detail.arrived") }

    private func nochmal() { nav.eintragen(.outForDelivery, fuer: sendung, in: context) }

    private func angekommen() {
        Haptics.success()
        let text = T(sendung.needsPickup ? "pickup.done" : "status.delivered")
        withAnimation(.easeInOut(duration: 0.2)) { nav.angekommen(sendung, text: text, in: context) }
    }
}

/// Unterseiten beider Reiter mit Sendungen.
struct Zielseite: View {
    let ziel: AppNav.Ziel
    @Query private var shipments: [Shipment]

    var body: some View {
        switch ziel {
        case .sendung(let id):
            if let s = shipments.first(where: { $0.uuid == id }) { ShipmentDetailView(shipment: s) }
        case .archiv: ArchiveView()
        case .ich: ProfileView()
        case .datenblatt: DataSheetView()
        }
    }
}

/// Archiv „Zugestellt“: je Monat Name, Dienst und Tag der Zustellung.
struct ArchiveView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Query private var shipments: [Shipment]

    private var archiv: [Shipment] { shipments.filter { !$0.isOpen } }

    var body: some View {
        Unterseite(titel: T("group.delivered")) { EmptyView() } inhalt: {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(ArchivMonat.make(archiv)) { monat in
                    Text(monat.titel(now: nav.heute)).schrift(.unterzeile).foregroundStyle(Palette.neben)
                        .padding(.top, 32).padding(.bottom, 4)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(monat.sendungen) { zeile($0) }
                }
            }
        }
        // Das Letzte wiederhergestellt oder gelöscht: zurück zum Start.
        .onChange(of: archiv.isEmpty) { _, leer in if leer { dismiss() } }
    }

    private func zeile(_ s: Shipment) -> some View {
        let unter: [String] = [s.hasName ? s.carrier.displayName : "", s.zugestelltAm?.shortDay ?? ""].filter { !$0.isEmpty }
        return Button { nav.path.append(.sendung(s.uuid)) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Getrennt(s.displayTitle, .text).foregroundStyle(Palette.text)
                if !unter.isEmpty { Text(unter.joined(separator: " · ")).schrift(.neben).foregroundStyle(Palette.neben) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(([s.displayTitle] + unter).joined(separator: ", "))
        }
        .buttonStyle(.plain)
        .modifier(SendungsMenue(sendung: s))
    }
}
