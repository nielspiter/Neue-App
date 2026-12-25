import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Was unter dem Kopf einer Abholung steht, auf „Abholen“ und in der Einzelansicht gleich: Code, Klebeband, Knöpfe.
/// Fehlt der Code, ist er der nächste Schritt; „Ich hab’s abgeholt“ bleibt darunter erreichbar.
struct AbholTeil: View {
    let sendung: Shipment
    var zweizeilig = false
    var luecke = Mass.luecke
    var gerissen = false
    var weg = false
    /// In der Einzelansicht öffnet der Code die Angaben, auf „Abholen“ nicht: Dort hält man ihn jemandem hin.
    var codeTippen: (() -> Void)? = nil
    let aendern: (_ code: Bool) -> Void
    let abholen: () -> Void
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    private var gross: Bool { stufe.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: gross ? 20 : luecke) {
            if sendung.codeNoetig { ohneCode } else { mitCode }
        }
    }

    @ViewBuilder
    private var mitCode: some View {
        if !sendung.codeText.isEmpty {
            GrosserCode(code: sendung.codeText, zweizeilig: zweizeilig, weg: weg)
                .id(zweizeilig)
                .transition(.opacity)
                .contentShape(Rectangle())
                .onTapGesture { codeTippen?() }
                .contextMenu {
                    Button { UIPasteboard.general.string = sendung.codeZumKopieren } label: { Label(T("action.copy"), systemImage: "square.on.square") }
                }
                .accessibilityHidden(true)
        }
        if sendung.pickupDeadline == nil {
            FristFehlt { aendern(false) }
        } else {
            if !gross, let satz = sendung.fristNebenProblem(now: nav.heute) { LageText(lage: satz).fixedSize(horizontal: false, vertical: true).accessibilityHidden(true) }
            // Bei sehr großer Schrift steht der Satz hier unter dem Code, damit Code und Knopf ohne Rollen zu sehen sind.
            if gross, let satz = sendung.fristKurz(now: nav.heute) {
                VStack(alignment: .leading, spacing: Mass.eng) {
                    LageText(lage: satz).fixedSize(horizontal: false, vertical: true).accessibilityHidden(true)
                    band
                }
            } else {
                band
            }
        }
        KnopfZeile(knopf: T("pickup.done.long"), gesperrt: gerissen || weg, dazwischen: gross ? sendung.placeText : "", name: sendung.displayTitle,
                   kennung: "pickedUp", aendern: { aendern(false) }, erledigen: abholen)
    }

    private var band: some View { FristGross(bis: sendung.pickupDeadline, abholung: sendung.uuid, gerissen: gerissen) }

    @ViewBuilder
    private var ohneCode: some View {
        VStack(spacing: Mass.knopf) {
            Button(T("pickup.enterCode")) { aendern(true) }
                .buttonStyle(KnopfStil())
                .accessibilityIdentifier("enterCode")
            Button(T("pickup.done.long"), action: abholen)
                .buttonStyle(UmrissStil())
                .allowsHitTesting(!gerissen && !weg)
                .accessibilityLabel(T("action.named", sendung.displayTitle, T("pickup.done.long")))
                .accessibilityIdentifier("pickedUp")
        }
        // Ist die Frist bekannt, steht sie schon im Kopf.
        if sendung.pickupDeadline == nil { FristFehlt { aendern(false) } }
    }
}

/// „Abholen“: Name, Frist und Ort, darunter der Code, aus einem Meter lesbar, die Frist als Klebeband und „Ich hab’s abgeholt“.
struct PickupView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Query private var shipments: [Shipment]
    /// „Ich hab’s abgeholt“ getippt: erst reißt das Band, dann gleitet der Code weg, dann erst gilt es.
    @State private var gerissen = false
    @State private var weg = false
    /// „Hab’s abgeholt“ in einer Zeile getippt: Ihr kleines Band reißt.
    @State private var reisst: UUID?
    @State private var bearbeiten: Bearbeitung?
    /// „Paket auswählen“ auf der leeren Seite.
    @State private var waehlt = false
    /// Hier beginnt die Leiste oder die Zeile „Rückgängig“ darüber.
    @State private var platzBis = CGFloat.infinity
    @AccessibilityFocusState private var fokus: Bool

    private var gross: Bool { stufe.isAccessibilitySize }
    private var luecke: CGFloat { Mass.niedrig ? 20 : Mass.luecke }

    var body: some View {
        @Bindable var nav = nav
        let alle = Ledger.abholfolge(shipments.filter(\.needsPickup), now: nav.heute)
        let oben = alle.first { $0.uuid == nav.pickupID } ?? alle.first
        NavigationStack(path: $nav.pickupPath) {
            TabSeite(oben: oben?.uuid, platzBis: { platzBis = $0 }) {
                VStack(alignment: .leading, spacing: 0) {
                    if let s = oben {
                        eine(s, allein: alle.count == 1)
                        weitere(alle.filter { $0.uuid != s.uuid })
                    } else {
                        leerseite
                    }
                }
                .padding(.top, Mass.titelOben)
            }
            .navigationDestination(for: AppNav.Ziel.self) { Zielseite(ziel: $0) }
            .modifier(BrightWhileVisible(active: !alle.isEmpty))
        }
        .sheet(item: $bearbeiten) { PickupEditor(shipment: $0.sendung, mitCode: $0.code, bereit: $0.bereit) }
        .sheet(isPresented: $waehlt) { PaketWahl() }
        // Von hier aus neu angelegt: Jetzt fehlt nur noch der Code.
        .onChange(of: nav.codeFuer, initial: true) { _, id in
            guard let id else { return }
            nav.codeFuer = nil
            if let s = shipments.first(where: { $0.uuid == id }) { bearbeiten = Bearbeitung(sendung: s, code: true, bereit: true) }
        }
        // Nur für Bildschirmfotos: `-shotChoose YES` öffnet „Paket auswählen“.
        .task {
            guard UserDefaults.standard.bool(forKey: "shotChoose") else { return }
            try? await Task.sleep(for: .milliseconds(600))
            waehlt = true
        }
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

    /// Nichts abzuholen: Der Knopf führt über die Sendung bis zum Codefeld. Ist nichts unterwegs, wird sie zuerst angelegt.
    private var leerseite: some View {
        let unterwegs = shipments.contains(where: \.isOpen)
        let leer = Ledger.abholLeer(unterwegs: unterwegs)
        return LeerSeite(titel: T("pickup.empty.title"), satz: leer.satz, knopf: leer.knopf,
                         motiv: .paket(PaketForm(.hoch), art: .leer), kennung: "choosePickup") {
            if unterwegs { waehlt = true } else { nav.anlegenZumAbholen(shipments: shipments, plus: core.purchases.hasAccess) }
        }
    }

    private func eine(_ s: Shipment, allein: Bool) -> some View {
        VStack(alignment: .leading, spacing: gross ? 20 : luecke) {
            kopf(s).opacity(weg ? 0 : 1)
            AbholTeil(sendung: s, zweizeilig: allein && passtZweizeilig(s), luecke: luecke, gerissen: gerissen, weg: weg,
                      aendern: { bearbeiten = Bearbeitung(sendung: s, code: $0) }, abholen: { abholen(s) })
        }
        .id(s.uuid)
        .transition(.opacity)
    }

    /// Name, Frist und Ort. Tippen öffnet alle Angaben zur Sendung; VoiceOver liest hier den Code gleich mit.
    private func kopf(_ s: Shipment) -> some View {
        Button { nav.pickupPath = [.sendung(s.uuid)] } label: {
            Group {
                if gross {
                    // Die Frist steht unter dem Code, der Ort unter dem Knopf.
                    Kopf(titel: s.displayTitle, lage: s.codeNoetig ? s.abholLage(now: nav.heute) : nil,
                         unter: s.codeNoetig ? s.abholUnterzeile(now: nav.heute) : "", motiv: nil)
                } else {
                    Kopf(titel: s.displayTitle, lage: s.abholLage(now: nav.heute), unter: s.abholUnterzeile(now: nav.heute), motiv: KopfMotiv(s), hoechstens: 3)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s.vorlesenAbholung(now: nav.heute))
        .accessibilityAddTraits(.isHeader)
        .modifier(CodeKopieren(sendung: s))
        .accessibilityFocused($fokus)
        .accessibilityIdentifier("pickupName")
        .modifier(SendungsMenue(sendung: s))
    }

    /// Zwei Zeilen nur, wenn bis zum Knopf alles über die Leiste passt. Auf dem kleinen iPhone fällt der Code mit langem Namen
    /// oder solange „Rückgängig“ zu sehen ist auf eine Zeile.
    private func passtZweizeilig(_ s: Shipment) -> Bool {
        guard s.codeInZweiZeilen else { return false }
        let breite = Mass.textBreite
        if gross { return passtBeiGrosserSchrift(s, breite) }
        let kopf = KopfSatz(titel: s.displayTitle, lage: s.abholLage(now: nav.heute), unter: s.abholUnterzeile(now: nav.heute), motiv: KopfMotiv(s),
                            breite: breite, stufe: stufe, hoechstens: 3)
        let code = GrosserCode.hoehe(s.codeText, breite: breite, zweizeilig: true)
        let frist = s.pickupDeadline == nil ? 52 : FristGross.hoehe(s.pickupDeadline, now: nav.heute, stufe: stufe)
        let luecken = (frist > 0 ? 3 : 2) * luecke
        return Mass.statusleiste + Mass.titelOben + kopf.hoehe + code + frist + 48 + luecken <= platzBis
    }

    /// Dasselbe bei sehr großer Schrift: „Ich hab’s abgeholt“ steht ganz über der Leiste, mindestens zwölf darüber.
    private func passtBeiGrosserSchrift(_ s: Shipment, _ breite: CGFloat) -> Bool {
        let name = Silben.getrennt(s.displayTitle) { $0.count <= 7 || Stil.titel.breite($0, stufe) <= breite } ?? s.displayTitle
        let titel = CGFloat(Stil.titel.zeilen(name, in: breite, stufe)) * Stil.titel.satz(stufe).zeile
        let code = GrosserCode.hoehe(s.codeText, breite: breite, zweizeilig: true)
        var frist = 2 * Stil.zeile.satz(stufe).zeile + 28
        if let satz = s.fristKurz(now: nav.heute) {
            frist = CGFloat(Stil.lage.zeilen(satz.text, in: breite, stufe)) * Stil.lage.satz(stufe).zeile + Mass.eng + FristGross.hoehe(s.pickupDeadline, now: nav.heute, stufe: stufe)
        }
        let knopf = max(84, CGFloat(Stil.knopf.zeilen(T("pickup.done.long"), in: breite - 40, stufe)) * Stil.knopf.satz(stufe).zeile + 16)
        return Mass.statusleiste + Mass.titelOben + titel + code + frist + knopf + 3 * 20 + 12 <= platzBis
    }

    private func abholen(_ s: Shipment) {
        guard nav.tippFrei() else { return }
        Haptics.tap()
        Task { @MainActor in
            if ruhig {
                withAnimation(.easeInOut(duration: 0.2)) { weg = true }
                try? await Task.sleep(for: .milliseconds(200))
            } else {
                withAnimation(.easeIn(duration: 0.45)) { gerissen = true }
                try? await Task.sleep(for: .milliseconds(450))
                withAnimation(.easeInOut(duration: 0.25)) { weg = true }
                try? await Task.sleep(for: .milliseconds(300))
            }
            nav.pickupID = nil
            withAnimation(.easeInOut(duration: 0.2)) {
                nav.angekommen(s, in: context)
                gerissen = false
                weg = false
            }
            nav.tippPauseNeu()
            fokus = true
        }
    }

    /// Weitere Abholungen: Tippen auf den Text tauscht sie nach oben, der Knopf erledigt genau diese.
    private func weitere(_ liste: [Shipment]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(liste) { s in
                let knopf = T("pickup.done.short")
                NebenZeile(name: s.displayTitle, knopf: knopf, frist: s.fristKurz(now: nav.heute)?.text ?? "", vorlesen: s.vorlesenAbholung(now: nav.heute),
                           tippen: { tauschen(s) }, erledigen: { erledigt(s) }) {
                    Text(s.displayTitle).schrift(.text).foregroundStyle(Palette.text).lineLimit(gross ? nil : 2)
                    AbholAngaben(sendung: s, gerissen: reisst == s.uuid)
                }
                .modifier(SendungsMenue(sendung: s))
            }
        }
        // 24 unter der Knopfzeile; 12 davon bringt die erste Zeile mit.
        .padding(.top, liste.isEmpty ? 0 : 12)
    }

    private func tauschen(_ s: Shipment) {
        Haptics.tick()
        withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { nav.pickupID = s.uuid }
    }

    private func erledigt(_ s: Shipment) {
        guard nav.tippFrei() else { return }
        Haptics.tap()
        Task { @MainActor in
            if !ruhig, !gross, FristBand.kleineFelder(bis: s.pickupDeadline, now: nav.heute) != nil {
                withAnimation(.easeIn(duration: 0.45)) { reisst = s.uuid }
                try? await Task.sleep(for: .milliseconds(450))
            }
            withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { nav.angekommen(s, in: context) }
            reisst = nil
            nav.tippPauseNeu()
        }
    }
}

/// VoiceOver-Aktion „Kopieren“, nur wenn es einen Code gibt: Sonst leerte sie die Zwischenablage.
struct CodeKopieren: ViewModifier {
    let sendung: Shipment

    func body(content: Content) -> some View {
        content.accessibilityActions {
            if sendung.needsPickup, !sendung.codeZumKopieren.isEmpty {
                Button(T("action.copy")) { UIPasteboard.general.string = sendung.codeZumKopieren }
            }
        }
    }
}

/// Welche Abholung gerade geändert wird und ob es dabei um den Code geht.
struct Bearbeitung: Identifiable {
    let sendung: Shipment
    var code = false
    /// Speichern heißt auch: Es liegt zur Abholung.
    var bereit = false
    var id: UUID { sendung.uuid }
}

/// „Paket auswählen“: die offenen Sendungen, nach dem Antippen im selben Blatt „Angaben ändern“ mit dem Zeiger im Codefeld.
/// Ein Blatt statt zweier: So kann iOS das zweite nicht verschlucken. Bis „Speichern“ ändert sich an der Sendung nichts.
struct PaketWahl: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Query private var shipments: [Shipment]
    @State private var gewaehlt: Shipment?

    /// Reihenfolge des Starts, „Neu“ ganz unten.
    private var sortiert: [Shipment] {
        let alle = Ledger.zurAuswahl(shipments, now: nav.heute)
        return alle.filter { $0.wann(now: nav.heute) != .neu } + alle.filter { $0.wann(now: nav.heute) == .neu }
    }

    var body: some View {
        if let s = gewaehlt {
            PickupEditor(shipment: s, mitCode: true, bereit: true)
        } else {
            VStack(spacing: 0) {
                Kopfzeile(links: .schliessen) { dismiss() }
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Getrennt(T("pickup.choose")).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, Mass.eng).padding(.bottom, 12)
                        let liste = sortiert
                        ForEach(Array(liste.enumerated()), id: \.element.uuid) { i, s in
                            Button {
                                Haptics.tick()
                                gewaehlt = s
                            } label: {
                                StartZeile(sendung: s, mitWann: i == 0 || s.wann(now: nav.heute).text != liste[i - 1].wann(now: nav.heute).text)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 24)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .padding(.horizontal, Mass.rand)
            .padding(.top, 8)
            .background(Palette.grund.ignoresSafeArea())
        }
    }
}

/// „Angaben ändern“: Code, Ort, Adresse und Frist. Gilt erst mit „Speichern“. Fehlt der Code noch, heißt das Blatt „Code eintragen“
/// und beginnt mit einem großen Feld dafür.
struct PickupEditor: View {
    let shipment: Shipment
    /// Gleich im Feld „Abholcode“ beginnen.
    let mitCode: Bool
    /// Speichern trägt auch „Liegt zur Abholung“ ein.
    let bereit: Bool
    /// Beim Öffnen festgehalten, damit das Blatt beim Speichern nicht umspringt.
    private let ohneCode: Bool
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var angaben: Abholangaben
    @FocusState private var schreibtCode: Bool

    init(shipment: Shipment, mitCode: Bool = false, bereit: Bool = false) {
        self.shipment = shipment
        self.mitCode = mitCode
        self.bereit = bereit
        ohneCode = shipment.codeNoetig
        _angaben = State(initialValue: Abholangaben(shipment))
    }

    var body: some View {
        VStack(spacing: 0) {
            Kopfzeile(links: .schliessen) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    let titel = T(ohneCode ? "pickup.enterCode" : "pickup.edit")
                    Kopf(titel: titel.zweizeilig, motiv: .paket(PaketForm(shipment.uuid), etikett: true))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(titel)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, Mass.eng).padding(.bottom, ohneCode ? Mass.knopf : Mass.luecke)
                    if ohneCode {
                        codeFeld(T("pickup.code")).schrift(.titel).padding(.vertical, 6).frame(minHeight: 52)
                            // Liegt auf der hellen Linie der nächsten Zeile.
                            .overlay(alignment: .bottom) { Rectangle().fill(Palette.text).frame(height: 1).offset(y: 1).accessibilityHidden(true) }
                            .zIndex(1)
                    } else {
                        Zeile {
                            Text(T("pickup.code")).accessibilityHidden(true)
                            codeFeld(T("pickup.enterCode")).modifier(RechtsImFeld())
                        }
                    }
                    AuswahlZeile(T("pickup.place"), wahl: $angaben.ort, werte: PickupPlace.allCases) { T($0.titleKey) }
                    Zeile {
                        Text(T("pickup.address.short")).accessibilityHidden(true)
                        ClearField(T("pickup.address"), text: $angaben.adresse, axis: .vertical)
                            .modifier(RechtsImFeld())
                            .accessibilityLabel(T("pickup.address"))
                    }
                    DatumZeile(titel: T("pickup.deadline"), leer: T("pickup.setDeadline"), tag: $angaben.frist)
                    // Der Knopf steht vor dem Hinweis: So bleibt er über der Tastatur zu sehen.
                    Button(T("action.save"), action: sichern).buttonStyle(KnopfStil()).padding(.top, Mass.luecke)
                        .accessibilityIdentifier("savePickup")
                    Text(zuSpaet ? T("remind.tooLate") : T("pickup.footer")).schrift(.klein).foregroundStyle(Palette.neben)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, Mass.eng).padding(.bottom, Mass.luecke)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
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

    private func codeFeld(_ platzhalter: String) -> some View {
        ClearField(platzhalter, text: $angaben.code)
            .textInputAutocapitalization(.characters).autocorrectionDisabled()
            .focused($schreibtCode)
            .accessibilityLabel(T("pickup.code"))
            .accessibilityIdentifier("pickupCode")
    }

    private var geaendert: Bool { angaben != Abholangaben(shipment) }

    private var zuSpaet: Bool { angaben.frist.map { ReminderPlanner.pickupDate($0) == nil } ?? false }

    private func sichern() {
        nav.sichere(angaben, fuer: shipment, bereit: bereit, in: context)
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
