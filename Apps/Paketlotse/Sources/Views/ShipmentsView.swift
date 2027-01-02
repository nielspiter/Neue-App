import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Startseite „Sendungen“: ein Kopf, darunter die Liste mit dem Wann links, am Ende der Weg zum Archiv.
struct ShipmentsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.openURL) private var openURL
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Query(sort: \Shipment.createdAt, order: .reverse) private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    /// „Ich hab’s abgeholt“ getippt: Das Band reißt, der Karton geht auf, dann erst gilt es.
    @State private var abriss = Abriss()

    /// Liegt Text in der Zwischenablage? Nur nachsehen, gelesen wird erst beim Tippen auf „Einfügen“ (keine Rückfrage von iOS).
    @State private var kannEinfuegen = ShipmentsView.textDa
    @Environment(\.scenePhase) private var phase

    private var gross: Bool { stufe.isAccessibilitySize }

    @AppStorage(LookVariant.storageKey) private var gestaltung = LookVariant.classic.rawValue
    /// Neue Gestaltung: Höhe von Überschrift und Stapel und wo die Leiste beginnt, damit „Zugestellt“ nie halb darunter liegt.
    @State private var stapelHoehe: CGFloat = 0
    @State private var leisteOben: CGFloat = .infinity

    /// Neue Gestaltung (`StapelStart`), in jeder Schriftgröße und auch ohne Pakete.
    private var zeigtStapel: Bool { LookVariant.shown(gestaltung) == .bold }

    /// Bildschirmfotos zeigen den Knopf nur mit `-shotPaste`, gleich was vom vorigen Foto noch kopiert ist.
    private static var textDa: Bool {
        let werte = UserDefaults.standard
        guard werte.object(forKey: "shotStage") == nil else { return werte.object(forKey: "shotPaste") != nil }
        return UIPasteboard.general.hasStrings
    }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.path) {
            seite.navigationDestination(for: AppNav.Ziel.self) { Zielseite(ziel: $0) }
        }
        .onChange(of: shipments.count, initial: true) { _, _ in oeffneFuerFoto() }
        .onChange(of: phase) { _, neu in if neu == .active { kannEinfuegen = ShipmentsView.textDa } }
        .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in kannEinfuegen = ShipmentsView.textDa }
    }

    private var seite: some View {
        let offen = shipments.filter(\.isOpen)
        let archiv = shipments.count - offen.count
        let inhalt = StartInhalt.make(open: offen, now: nav.heute)
        return TabSeite(platzBis: { leisteOben = $0 }) {
            kopfzeile
            if zeigtStapel { stapel(offen, archiv: archiv) } else { kopfUndListe(inhalt, archiv: archiv) }
        }
    }

    private func kopfUndListe(_ inhalt: StartInhalt, archiv: Int) -> some View {
        // Auf dem kleinen iPhone enger, damit „Zugestellt“ ohne Rollen zu sehen bleibt.
        VStack(alignment: .leading, spacing: gross ? Mass.luecke : 2 * Mass.zeileHalb) {
            kopf(inhalt.kopf)
            liste(inhalt)
            if archiv > 0 { pfeilZeile(T("start.archive", archiv), kennung: "archive") { nav.path.append(.archiv) } }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Mass.titelUnterKopf)
    }

    /// Neue Gestaltung: ein großes Paket und flache darunter, danach der Weg zum Archiv.
    private func stapel(_ offen: [Shipment], archiv: Int) -> some View {
        let abstand: CGFloat = Mass.niedrig ? 18 : 30
        let beginn: CGFloat = Mass.statusleiste + Mass.kopfOben + 44 + Mass.titelUnterKopf
        let luft = StapelRechnung.luft(oben: beginn + stapelHoehe + abstand, hoehe: Stil.unterzeile.satz(stufe).zeile, leiste: leisteOben)
        return VStack(alignment: .leading, spacing: 0) {
            StapelStart(offen: offen, riss: abriss.riss, angekommen: { istDa($0) }, abgeholt: { abgeholt($0) }) {
                nav.anlegen(shipments: shipments, returns: returns, plus: core.purchases.hasAccess)
            }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { stapelHoehe = $0 }
            if archiv > 0 {
                pfeilZeile(T("start.archive", archiv), kennung: "archive") { nav.path.append(.archiv) }
                    .padding(.top, abstand + luft)
            }
        }
        // Statt einer Lücke darunter wächst das große Paket.
        .frame(minHeight: gross ? nil : StapelRechnung.fuellung(beginn: beginn, leiste: leisteOben), alignment: .top)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Mass.titelUnterKopf)
    }

    private func istDa(_ s: Shipment) {
        guard nav.tippFrei() else { return }
        Haptics.success()
        withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { _ = nav.angekommen(s, in: context) }
    }

    private var kopfzeile: some View {
        HStack(spacing: 12) {
            // Bei sehr großer Schrift zählt der Satz darunter.
            // Neben „Einfügen“ ist nur für das kurze Datum Platz.
            if !gross { Text(kannEinfuegen ? nav.heute.shortDay : nav.heute.fullDay).schrift(.neben).foregroundStyle(Palette.neben).lineLimit(1) }
            Spacer(minLength: 0)
            // Nummer kopiert: ein Tipp, und sie steht mit ihrem Dienst zum Speichern da.
            if kannEinfuegen {
                PasteBar { nav.anlegen(shipments: shipments, returns: returns, plus: core.purchases.hasAccess, text: $0) }
                    .fixedSize()
                    .accessibilityIdentifier("startPaste")
            }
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
        .padding(.top, Mass.kopfOben)
    }

    // MARK: Kopf

    @ViewBuilder
    private func kopf(_ k: StartKopf) -> some View {
        switch k {
        case .heute(let liste): heute(liste)
        case .abholen(let s): abholen(s)
        case .ausnahme(let s): ausnahme(s)
        case .offen(let n): offen(n)
        case .leer: leerseite
        }
    }

    /// Eins heute: „Heute: Laufschuhe“ und gleich der Knopf dazu. Mehrere stehen als Stapel da und einzeln unter „Heute“ in der Liste.
    @ViewBuilder
    private func heute(_ liste: [Shipment]) -> some View {
        if liste.count == 1, let s = liste.first {
            VStack(alignment: .leading, spacing: knopfAbstand) {
                kopfKnopf(s, titel: T("start.today.one", s.displayTitle).nachDoppelpunkt, unter: s.hasName ? s.carrier.displayName : "")
                hauptknopf(s, T("detail.arrived"), kennung: "startArrived") {
                    guard nav.tippFrei() else { return }
                    Haptics.success()
                    withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { _ = nav.angekommen(s, in: context) }
                }
            }
        } else {
            let titel = Mehrzahl("start.today", liste.count)
            Kopf(titel: titel.nachDoppelpunkt.zahlMitWort, motiv: KopfMotiv(liste))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(titel)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("todayHeader")
        }
    }

    /// Vom Text oder Klebeband zum Hauptknopf.
    private var knopfAbstand: CGFloat { gross ? 20 : Mass.niedrig ? 12 : Mass.luecke }

    /// Der eine Knopf im Kopf, immer über die ganze Breite.
    private func hauptknopf(_ s: Shipment, _ titel: String, kennung: String, _ aktion: @escaping () -> Void) -> some View {
        Button(titel, action: aktion)
            .buttonStyle(KnopfStil())
            .modifier(BlassNachTipp())
            .accessibilityLabel(T("action.named", s.displayTitle, titel))
            .accessibilityIdentifier(kennung)
    }

    /// Ist die Abholung das Thema des Starts, stehen Code und Klebeband groß da, dorthin führt auch das Tippen, und darunter „Ich hab’s abgeholt“.
    private func abholen(_ s: Shipment) -> some View {
        VStack(alignment: .leading, spacing: gross ? 20 : 2 * Mass.zeileHalb) {
            kopfKnopf(s, titel: T("start.pickup", s.displayTitle).nachDoppelpunkt, lage: s.abholLage(kurz: true, now: nav.heute), unter: s.abholUnterzeile(kurz: true, now: nav.heute))
                .environment(\.abriss, abriss)
            if !s.codeText.isEmpty { codeUndFrist(s) }
            // Fehlt der Code, ist er der nächste Schritt: Den trägt man auf „Abholen“ ein.
            if !s.codeNoetig { hauptknopf(s, T("pickup.done.long"), kennung: "startPickedUp") { abgeholt(s) } }
        }
        .id(s.uuid)
        .transition(.opacity)
    }

    /// Dasselbe wie auf „Abholen“: Band, Karton, dann erst der Eintrag mit „Rückgängig“.
    private func abgeholt(_ s: Shipment) {
        guard abriss == Abriss(), nav.tippFrei(dauer: AppNav.bewegungsPause) else { return }
        Haptics.tap()
        Task { @MainActor in
            await Abriss.spiele($abriss, ruhig: ruhig, bild: !gross && !zeigtStapel)
            withAnimation(.easeInOut(duration: 0.2)) {
                nav.angekommen(s, in: context)
                abriss = Abriss()
            }
            nav.tippPauseNeu()
        }
    }

    private func codeUndFrist(_ s: Shipment) -> some View {
        Button {
            Haptics.tick()
            nav.waehle(.pickup)
            nav.pickupID = s.uuid
        } label: {
            VStack(alignment: .leading, spacing: Mass.luecke) {
                GrosserCode(code: s.codeText)
                FristGross(bis: s.pickupDeadline, abholung: s.uuid, riss: abriss.riss)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(([s.codeGesprochen] + s.fristGesprochen(now: nav.heute)).joined(separator: ", "))
        .accessibilityHint(T("tab.pickup"))
        .accessibilityIdentifier("startCode")
    }

    /// Überfällig oder gescheitert: Der Knopf darunter sagt, was zu tun ist, und nennt den Dienst. Ohne Knopf steht der Dienst als Unterzeile.
    @ViewBuilder
    private func ausnahme(_ s: Shipment) -> some View {
        let schritt = s.problemSchritt(now: nav.heute)
        kopfKnopf(s, titel: s.displayTitle, lage: s.lage(now: nav.heute), unter: schritt == nil && s.hasName ? s.carrier.displayName : "")
        if let schritt {
            Button(schritt.titel) {
                if let seite = schritt.seite { openURL(seite) } else { nav.path.append(.sendung(s.uuid)) }
            }
            .buttonStyle(KnopfStil())
            .accessibilityHint(schritt.seite == nil ? "" : T("detail.open.footer", s.carrier.displayName))
            .accessibilityIdentifier("startProblem")
        }
    }

    private func offen(_ n: Int) -> some View {
        let titel = Mehrzahl("start.open", n)
        // „4 Pakete“ bleibt zusammen, „offen“ steht darunter.
        return Kopf(titel: titel.zahlMitWort.zweizeilig, motiv: KopfMotiv(shipments.filter(\.isOpen)))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(titel)
            .accessibilityAddTraits(.isHeader)
    }

    private func kopfKnopf(_ s: Shipment, titel: String, lage: Lage? = nil, unter: String = "") -> some View {
        Button { nav.path.append(.sendung(s.uuid)) } label: {
            Kopf(titel: titel, lage: lage, unter: unter, motiv: KopfMotiv(s), hoechstens: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(KopfWorte.satz(titel: titel, lage: lage, unter: unter))
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("startHeader")
        .modifier(SendungsMenue(sendung: s))
    }

    private var leerseite: some View {
        LeerSeite(titel: T("head.none"), satz: T("empty.text"), knopf: T("add.title"), motiv: .paket(PaketForm(.breit), art: .leer), kennung: "addFirst") {
            nav.anlegen(shipments: shipments, returns: returns, plus: core.purchases.hasAccess)
        }
    }

    // MARK: Liste

    /// Zwischen allen Zeilen gleich viel Abstand, auch zwischen Gruppen: Das Wort links trennt sie.
    @ViewBuilder
    private func liste(_ i: StartInhalt) -> some View {
        let gruppen = i.gruppen(now: nav.heute)
        if !gruppen.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(gruppen) { gruppe in
                    ForEach(gruppe.sendungen) { s in zeile(s, mitWann: s.uuid == gruppe.sendungen.first?.uuid) }
                    if gruppe.weitere > 0 { weitere(gruppe) }
                }
            }
            // Die erste und die letzte Zeile bringen ihren halben Abstand schon mit.
            .padding(.vertical, gross ? -16 : -Mass.zeileHalb)
        }
    }

    private func zeile(_ s: Shipment, mitWann: Bool) -> some View {
        Button { nav.path.append(.sendung(s.uuid)) } label: { StartZeile(sendung: s, mitWann: mitWann) }
            .buttonStyle(.plain)
            .modifier(SendungsMenue(sendung: s))
    }

    private func weitere(_ gruppe: StartGruppe) -> some View {
        let n = gruppe.weitere
        return SpaltenZeile(links: gruppe.sendungen.isEmpty ? gruppe.wann.text : "") {
            pfeilZeile(n == 1 ? T("start.pickup.more.one") : T("start.pickup.more", n), kennung: "morePickups") { nav.waehle(.pickup) }
        }
        .padding(.vertical, gross ? 16 : Mass.zeileHalb)
    }

    /// Weg zu mehr: Text in Nebentextfarbe und Pfeil, ohne Linie. 44 hoch, Abstände zählen ab dem Text.
    private func pfeilZeile(_ text: String, kennung: String, _ aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            HStack(alignment: .center, spacing: 12) {
                Text(text).schrift(.unterzeile).foregroundStyle(Palette.neben).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Pfeil()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, gross ? 0 : -11)
        .accessibilityIdentifier(kennung)
    }

    /// Nur für Bildschirmfotos: `-shotDetail pickup|today|repeat|problem|delivered|way|day` öffnet eine Beispiel-Sendung.
    private func oeffneFuerFoto() {
        let werte = UserDefaults.standard
        guard nav.path.isEmpty, let wunsch = werte.string(forKey: "shotDetail") else { return }
        let treffer = shipments.filter { $0.isOpen != (wunsch == "delivered") }.first {
            switch wunsch {
            case "pickup": return $0.needsPickup
            case "repeat": return $0.canRepeatDelivery()
            case "problem": return $0.status.isException
            case "delivered": return true
            case "way": return Ledger.group(of: $0) == .onTheWay && $0.expectedDate == nil && $0.status == .inTransit
            case "day": return Ledger.group(of: $0) == .onTheWay && $0.expectedDate != nil
            default: return Ledger.group(of: $0) == .today
            }
        }
        if let treffer { nav.path = [.sendung(treffer.uuid)] }
    }
}

/// Leere Seite: Titel in zwei Zeilen, gestrichelter Karton, ein Satz, ein Knopf. Auf allen drei Reitern gleich gebaut.
struct LeerSeite: View {
    let titel: String
    let satz: String
    let knopf: String
    let motiv: KopfMotiv
    let kennung: String
    let aktion: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Mass.luecke) {
            Kopf(titel: titel.zweizeilig, motiv: motiv)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(titel)
                .accessibilityAddTraits(.isHeader)
            Text(satz).schrift(.unterzeile).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true)
            Button(knopf, action: aktion).buttonStyle(KnopfStil()).accessibilityIdentifier(kennung)
        }
    }
}

/// Langes Drücken auf eine Sendung, dieselben Wege als VoiceOver-Aktionen.
struct SendungsMenue: ViewModifier {
    let sendung: Shipment
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context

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
                Button(role: .destructive) { loeschen() } label: { Label(T("action.delete"), systemImage: "trash") }
            }
            .accessibilityActions {
                if sendung.isOpen {
                    Button(ankunft) { angekommen() }
                } else {
                    Button(T("action.restore")) { nav.wiederherstellen(sendung, in: context) }
                }
                Button(T("action.delete")) { loeschen() }
            }
    }

    private var ankunft: String { T(sendung.needsPickup ? "pickup.done.long" : "detail.arrived") }

    /// Ohne Nachfrage: „Rückgängig“ steht danach zehn Sekunden da.
    private func loeschen() {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.3)) { nav.loeschen(sendung, in: context) }
    }

    private func nochmal() { nav.eintragen(.outForDelivery, fuer: sendung, in: context) }

    private func angekommen() {
        Haptics.success()
        withAnimation(.easeInOut(duration: 0.3)) { _ = nav.angekommen(sendung, in: context) }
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
        case .offene: OffeneView()
        case .ich: ProfileView()
        case .datenblatt: DataSheetView()
        }
    }
}

/// „3 weitere Pakete“ auf dem neuen Start führt hierher: alle offenen Sendungen, Abholungen mit Code, Ort und Frist.
struct OffeneView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Query private var shipments: [Shipment]

    var body: some View {
        let alle = Stapel.reihenfolge(shipments.filter(\.isOpen), now: nav.heute)
        let worte: [String] = alle.map { $0.wann(now: nav.heute).text }
        Unterseite(titel: Mehrzahl("start.open", alle.count)) { EmptyView() } inhalt: {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(alle.enumerated()), id: \.element.uuid) { i, s in
                    // Das Wort links steht nur, wo es wechselt.
                    Button { nav.path.append(.sendung(s.uuid)) } label: { StartZeile(sendung: s, mitWann: i == 0 || worte[i - 1] != worte[i]) }
                        .buttonStyle(.plain)
                        .modifier(SendungsMenue(sendung: s))
                }
            }
            .padding(.top, 12)
        }
        // Das Letzte angekommen oder gelöscht: zurück zum Start.
        .onChange(of: alle.isEmpty) { _, leer in if leer { dismiss() } }
    }
}

/// Archiv „Zugestellt“: je Monat Name, Dienst und Tag der Zustellung.
struct ArchiveView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Query private var shipments: [Shipment]

    private var archiv: [Shipment] { shipments.filter { !$0.isOpen } }

    var body: some View {
        let monate = ArchivMonat.make(archiv), erster = monate.first?.id
        Unterseite(titel: T("group.delivered")) { EmptyView() } inhalt: {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(monate) { monat in
                    // Die Zeilen bringen oben und unten 12 mit: So sind es 24 davor und 12 danach.
                    Text(monat.titel(now: nav.heute)).schrift(.unterzeile).foregroundStyle(Palette.neben)
                        .padding(.top, monat.id == erster ? 24 : 12)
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
                NamenZeile(name: s.displayTitle, breite: Mass.textBreite)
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
