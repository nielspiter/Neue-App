import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Retouren: oben die eine Sache, die als Nächstes zu tun ist, darunter je Retoure Laden, Betrag und Schritt mit ihrem Knopf.
struct ReturnsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Query(sort: \ReturnCase.createdAt, order: .reverse) private var cases: [ReturnCase]
    @State private var editing: ReturnCase?
    @State private var erledigteOffen = UserDefaults.standard.bool(forKey: "shotDone")
    /// „Ich hab’s abgeschickt“ getippt: Das Band reißt, der Karton geht zu, dann erst gilt es.
    @State private var riss: CGFloat = 0

    private var gross: Bool { stufe.isAccessibilitySize }

    var body: some View {
        let oben = RetourenKopf.make(cases, now: nav.heute)
        let weitere = RetourenKopf.reihenfolge(cases).filter { $0.uuid != oben.retoure?.uuid }
        let erledigt = cases.filter { $0.phase == .done }.sorted { ($0.refundedAt ?? .distantPast) > ($1.refundedAt ?? .distantPast) }
        TabSeite {
            VStack(alignment: .leading, spacing: 0) {
                oberes(oben)
                if !weitere.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        Trennung()
                        ForEach(weitere) { zeile($0) }
                    }
                    // 24 danach; 12 davon bringt die letzte Zeile mit.
                    .padding(.bottom, 12)
                } else {
                    Color.clear.frame(height: Mass.luecke)
                }
                if let summe = RetourenKopf.summenZeile(cases, now: nav.heute) { summenZeile(summe) }
                if !erledigt.isEmpty { erledigtes(erledigt) }
            }
            .padding(.top, Mass.titelOben)
        }
        .fullScreenCover(item: $editing) { ReturnEditor(existing: $0) }
    }

    // MARK: Oben

    @ViewBuilder
    private func oberes(_ oben: RetourenKopf) -> some View {
        switch oben {
        case .schicken(let r), .ohneFrist(let r), .verpasst(let r): eine(r, knopf: T("returns.done.sent")) { schicken(r) }
        case .geldFehlt(let r): eine(r, knopf: T("returns.done.money")) { geld(r) }
        case .summe(let betrag, let anzahl): summe(betrag, anzahl)
        case .leer:
            LeerSeite(titel: T("returns.empty.title"), satz: T("returns.empty.text"), knopf: T("returns.add"),
                      motiv: .paket(PaketForm(.breit), art: .leer), kennung: "addReturn") {
                nav.anlegen(shipments: [], returns: cases, plus: core.purchases.hasAccess)
            }
        }
    }

    private func eine(_ r: ReturnCase, knopf: String, _ erledigen: @escaping () -> Void) -> some View {
        let schritt = RetourenSchritt(r, now: nav.heute)
        let laeuft = r.phase == .toSend && FristBand.make(bis: r.returnBy, now: nav.heute) != nil
        return VStack(alignment: .leading, spacing: gross ? 20 : Mass.luecke) {
            VStack(alignment: .leading, spacing: gross ? 20 : Mass.luecke) {
                kopf(r, schritt)
                if gross {
                    VStack(alignment: .leading, spacing: Mass.eng) {
                        LageText(lage: schritt.lage).fixedSize(horizontal: false, vertical: true)
                        if !schritt.zusatz.isEmpty { Text(schritt.zusatz).schrift(.unterzeile).foregroundStyle(Palette.neben) }
                        if !schritt.rat.isEmpty { Text(schritt.rat).schrift(.unterzeile).foregroundStyle(Palette.text) }
                        if laeuft { FristGross(bis: r.returnBy, riss: riss) }
                    }
                } else if laeuft {
                    FristGross(bis: r.returnBy, riss: riss)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { editing = r }
            .modifier(RetourenMenue(loeschen: { loeschen(r) }))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(vorlesen(r, schritt))
            .accessibilityAddTraits([.isHeader, .isButton])
            .accessibilityAction { editing = r }
            .accessibilityAction(named: T("action.delete")) { loeschen(r) }
            .accessibilityIdentifier("returnsHeader")
            KnopfZeile(knopf: knopf, gesperrt: riss > 0, name: r.title, kennung: "returnDone", aendern: { editing = r }, erledigen: erledigen)
        }
        .id(r.uuid)
        .transition(.opacity)
    }

    private func kopf(_ r: ReturnCase, _ schritt: RetourenSchritt) -> some View {
        // Beim Abschicken geht der Karton schon zu, während das Band reißt.
        let motiv: KopfMotiv = riss > 0 ? .paket(PaketForm(r.uuid)) : KopfMotiv(r)
        return Group {
            if gross {
                Kopf(titel: r.title, unter: schritt.angaben.joined(separator: "\n"), motiv: nil)
            } else {
                Kopf(titel: r.title, lage: schritt.lage, unter: schritt.unter, rat: schritt.rat, motiv: motiv, hoechstens: 3)
            }
        }
    }

    private func vorlesen(_ r: ReturnCase, _ schritt: RetourenSchritt) -> String {
        ([KopfWorte.satz(titel: r.title, lage: schritt.lage, unter: schritt.unter, rat: schritt.rat)] + r.tageGesprochen(now: nav.heute)).joined(separator: ", ")
    }

    /// Alles ist unterwegs zurück: das Geld, das noch kommt. Ohne einen einzigen Betrag die Zahl der offenen, nie eine Summe von null.
    private func summe(_ betrag: Double, _ anzahl: Int) -> some View {
        let titel = betrag > 0 ? betrag.money() : Mehrzahl("returns.open", anzahl)
        let lage = Lage(text: T(betrag > 0 ? "returns.sum.row" : "returns.next.waiting"))
        let offen = RetourenKopf.reihenfolge(cases)
        return Kopf(titel: titel, lage: lage, motiv: offen.count == 1 ? offen.first.map { KopfMotiv($0) } : .stapel(anzahl))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(KopfWorte.satz(titel: titel, lage: lage))
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("returnsSum")
    }

    // MARK: Zeilen

    private func zeile(_ r: ReturnCase) -> some View {
        let schritt = RetourenSchritt(r, now: nav.heute).zeile
        let schicken = r.phase == .toSend
        // Höchstens drei Zeilen: Name, Laden und Betrag, was als Nächstes kommt.
        return NebenZeile(name: r.title, knopf: T(schicken ? "returns.done.sent.short" : "returns.done.money"), breitester: r.ladenUndBetrag,
                          vorlesen: r.vorlesen(now: nav.heute), tippen: { editing = r }, erledigen: { schicken ? zeileSchicken(r) : geld(r) }) {
            EmptyView()
        } daneben: {
            Text(r.title.zahlBleibt).schrift(.text).foregroundStyle(Palette.text).lineLimit(gross ? nil : 1)
            if gross {
                ForEach([r.shop, r.amountText].filter { !$0.isEmpty }, id: \.self) { Text($0).schrift(.neben).foregroundStyle(Palette.neben) }
            } else {
                LadenZeile(laden: r.shop, betrag: r.amountText)
            }
        } unten: {
            if schicken, let frist = FristZeile.make(r.returnBy, now: nav.heute) {
                FristText(zeile: frist)
            } else {
                Text(schritt.text).schrift(schritt.ton == .warnt ? .nebenStark : .neben).foregroundStyle(LageText.farbe(schritt.ton))
            }
        }
        .modifier(RetourenMenue(loeschen: { loeschen(r) }))
        .accessibilityAction(named: T("action.delete")) { loeschen(r) }
    }

    private func summenZeile(_ summe: String) -> some View {
        Zeile {
            Text(T("returns.sum.row")).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            Text(summe).fontWeight(.semibold)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("returnsPending")
    }

    private func erledigtes(_ liste: [ReturnCase]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.easeInOut(duration: 0.2)) { erledigteOffen.toggle() } } label: {
                HStack(spacing: 12) {
                    Text(T("returns.done", liste.count)).schrift(.zeile).foregroundStyle(Palette.text)
                    Spacer(minLength: 0)
                    Pfeil(name: erledigteOffen ? "chevron.up" : "chevron.down")
                }
                .frame(minHeight: 52)
                .overlay(alignment: .top) { Linie() }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(T(erledigteOffen ? "state.open" : "state.closed"))
            .accessibilityIdentifier("returnsDone")
            if erledigteOffen {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(liste) { erledigteZeile($0) }
                }
                // Acht unter der Überschrift; die Zeile bringt 12 mit.
                .padding(.top, -4)
            }
        }
    }

    private func erledigteZeile(_ r: ReturnCase) -> some View {
        Button { editing = r } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(r.title.zahlBleibt).schrift(.text).foregroundStyle(Palette.text)
                if !r.ladenUndBetrag.isEmpty { Text(r.ladenUndBetrag).schrift(.neben).foregroundStyle(Palette.neben) }
                Text(RetourenSchritt(r, now: nav.heute).zeile.text).schrift(.neben).foregroundStyle(Palette.neben)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(r.vorlesen(now: nav.heute))
        .modifier(RetourenMenue(loeschen: { loeschen(r) }))
        .accessibilityAction(named: T("action.delete")) { loeschen(r) }
    }

    // MARK: Erledigen

    /// Der große Knopf: Das Band reißt, der offene Karton blendet zum geschlossenen.
    private func schicken(_ r: ReturnCase) {
        guard riss == 0, nav.tippFrei(dauer: AppNav.bewegungsPause) else { return }
        Haptics.tap()
        Task { @MainActor in
            withAnimation(ruhig ? .easeInOut(duration: 0.2) : .easeIn(duration: 0.45)) { riss = 1 }
            try? await Task.sleep(for: .milliseconds(ruhig ? 250 : 500))
            abgeschickt(r)
            riss = 0
            nav.tippPauseNeu()
        }
    }

    /// Ohne Nachfrage: „Rückgängig“ steht danach zehn Sekunden da.
    private func loeschen(_ r: ReturnCase) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { nav.loeschen(r, in: context) }
    }

    private func zeileSchicken(_ r: ReturnCase) {
        guard nav.tippFrei() else { return }
        Haptics.success()
        abgeschickt(r)
    }

    private func abgeschickt(_ r: ReturnCase) {
        withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { nav.abgeschickt(r, in: context) }
    }

    private func geld(_ r: ReturnCase) {
        guard nav.tippFrei() else { return }
        Haptics.success()
        withAnimation(.easeInOut(duration: ruhig ? 0.2 : 0.3)) { nav.geldIstDa(r, in: context) }
    }
}

/// Langes Drücken auf eine Retoure.
private struct RetourenMenue: ViewModifier {
    let loeschen: () -> Void

    func body(content: Content) -> some View {
        content.contextMenu {
            Button(role: .destructive, action: loeschen) { Label(T("action.delete"), systemImage: "trash") }
        }
    }
}

/// Neue Retoure oder bestehende ändern. Gilt erst mit „Speichern“.
struct ReturnEditor: View {
    let existing: ReturnCase?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppNav.self) private var nav
    /// `-shotAmount` nur für Bildschirmfotos: ein halb ausgefülltes Blatt mit diesem Betrag.
    @State private var title = Foto.betrag == nil ? "" : T("demo.dress")
    @State private var shop = Foto.betrag == nil ? "" : "Modehaus Lindner"
    @State private var amount = Foto.betrag ?? ""
    /// Leer, bis der Nutzer einen Tag wählt: Eine Rücksendefrist wird nie angenommen.
    @State private var returnBy: Date?
    @State private var sent = false
    @State private var sentAt = Date()
    @State private var refundBy = Ledger.defaultRefundBy(sentAt: .now)
    @State private var refunded = false
    @State private var number = ""
    @State private var loaded = false
    @State private var form = PaketForm(.breit)
    @State private var nichtGesichert = false
    /// Gespeichert oder gelöscht, das Blatt schließt gerade: Ein zweiter Tipp gilt nicht mehr.
    @State private var fertig = false

    private enum Foto { static var betrag: String? { UserDefaults.standard.string(forKey: "shotAmount") } }

    private var ready: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && MoneyInput.lesbar(amount) }

    var body: some View {
        VStack(spacing: 0) {
            Kopfzeile(links: .schliessen) { dismiss() }.padding(.horizontal, Mass.rand)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf.padding(.top, Mass.titelUnterKopf).padding(.bottom, Mass.luecke)
                    felder
                    Button(T("action.save"), action: save)
                        .buttonStyle(KnopfStil())
                        .disabled(!ready)
                        .accessibilityIdentifier("saveReturn")
                        .padding(.top, Mass.luecke)
                    if existing != nil {
                        TextKnopf(T("action.delete")) { loeschen() }
                            .accessibilityIdentifier("deleteReturn")
                            .padding(.top, 24)
                    }
                }
                .padding(.horizontal, Mass.rand)
                .padding(.bottom, 24)
                .frame(maxWidth: Mass.breiteste, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Palette.grund.ignoresSafeArea())
        .onAppear(perform: load)
        .sicherHinweis($nichtGesichert)
    }

    /// Ohne Nachfrage: Auf „Retouren“ steht danach zehn Sekunden „Rückgängig“.
    private func loeschen() {
        guard !fertig, let r = existing else { return }
        fertig = true
        dismiss()
        nav.loeschen(r, in: context)
    }

    /// Bei einer bestehenden steht unter dem Titel, was los ist.
    private var kopf: some View {
        let titel = T(existing == nil ? "returns.new" : "returns.edit")
        let schritt = existing.map { RetourenSchritt($0, now: nav.heute) }
        let lage = schritt?.lage
        // „Schätzung: 14 Tage“ steht nur hier, in der Liste genügt „bis etwa“.
        let unter = schritt.map { $0.zusatz.isEmpty ? $0.schaetzung : $0.zusatz } ?? ""
        return Kopf(titel: titel.zweizeilig, lage: lage, unter: unter, motiv: .paket(form, art: sent ? .zu : .offen))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(KopfWorte.satz(titel: titel, lage: lage, unter: unter))
            .accessibilityAddTraits(.isHeader)
    }

    /// Feldname links, bleibt immer stehen; der Wert rechts.
    private func feld<V: View>(_ name: String, @ViewBuilder _ eingabe: () -> V) -> some View {
        let wert = eingabe()
        return Zeile {
            Text(name).fixedSize(horizontal: false, vertical: true).layoutPriority(1).accessibilityHidden(true)
            wert.modifier(RechtsImFeld()).accessibilityLabel(name)
        }
    }

    @ViewBuilder
    private var felder: some View {
        let lesbar = MoneyInput.lesbar(amount)
        feld(T("returns.label.item")) { ClearField(T("returns.field.title"), text: $title, axis: .vertical).accessibilityIdentifier("returnTitle") }
            .onChange(of: title) { _, neu in if neu.contains("\n") { title = neu.replacingOccurrences(of: "\n", with: "") } }
        feld(T("returns.field.shop")) { ClearField(T("returns.placeholder.optional"), text: $shop, axis: .vertical).accessibilityIdentifier("returnShop") }
            .onChange(of: shop) { _, neu in if neu.contains("\n") { shop = neu.replacingOccurrences(of: "\n", with: "") } }
        feld(T("returns.field.amount")) {
            ClearField(MoneyInput.zero, text: $amount).keyboardType(.decimalPad).accessibilityIdentifier("returnAmount")
        }
        .overlay(alignment: .bottom) { if !lesbar { FehlerLinie() } }
        // Der Wechsel zu „nicht lesbar“ wird angesagt: Sonst wäre „Speichern“ mit VoiceOver ohne Grund gesperrt.
        .onChange(of: lesbar) { _, neu in if !neu { UIAccessibility.post(notification: .announcement, argument: betragHinweis) } }
        // Lieber fragen, als still nichts zu speichern: Der Betrag fehlte sonst in der Summe.
        if !lesbar { FehlerText(text: betragHinweis).padding(.top, Mass.eng).padding(.bottom, Mass.knopf).accessibilityIdentifier("amountInvalid") }
        DatumZeile(titel: T("returns.step.by"), leer: T("pickup.setDeadline"), tag: $returnBy)
        if let returnBy, !sent, ReminderPlanner.returnDate(returnBy) == nil { note(T("remind.tooLate")) }
        SchalterZeile(T("returns.field.sent"), an: $sent.animation(.easeInOut(duration: 0.2)))
        if sent {
            DatumZeile(titel: T("returns.step.sent"), leer: "", tag: Binding(get: { sentAt }, set: { neu in
                guard let neu else { return }
                refundBy = Ledger.refundBy(bisher: refundBy, alterVersand: sentAt, neuerVersand: neu)
                sentAt = neu
            }), entfernbar: false)
            feld(T("add.number")) {
                ClearField(T("returns.placeholder.optional"), text: $number).textInputAutocapitalization(.characters).autocorrectionDisabled()
            }
            DatumZeile(titel: T("returns.field.refundBy"), leer: "", tag: Binding(get: { refundBy }, set: { if let neu = $0 { refundBy = neu } }), entfernbar: false)
            SchalterZeile(T("returns.field.refunded"), an: $refunded)
        }
        if sent { note(T("returns.footer")) }
    }

    private var betragHinweis: String { T("returns.amount.invalid", MoneyInput.text(49.95)) }

    private func note(_ text: String) -> some View {
        Text(text).schrift(.klein).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true).padding(.vertical, 8)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let r = existing else { return }
        form = PaketForm(r.uuid)
        title = r.title; shop = r.shop; amount = MoneyInput.text(r.amount)
        returnBy = r.returnBy
        sent = r.sentAt != nil
        if let d = r.sentAt { sentAt = d }
        if let d = r.refundBy { refundBy = d }
        refunded = r.refundedAt != nil
        number = r.number
    }

    private func save() {
        guard !fertig else { return }
        let r = existing ?? ReturnCase(title: title)
        r.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        r.shop = shop.trimmingCharacters(in: .whitespacesAndNewlines)
        r.amount = MoneyInput.value(amount) ?? 0
        r.returnBy = returnBy
        r.sentAt = sent ? sentAt : nil
        r.refundBy = sent ? refundBy : nil
        r.refundedAt = sent && refunded ? (r.refundedAt ?? .now) : nil
        r.number = Carriers.normalize(number)
        r.carrierID = Carriers.detect(r.number).first?.id ?? ""
        if existing == nil { context.insert(r) }
        guard context.sichern(meldet: false) else { return nichtGesichert = true }
        // Ein älteres „Rückgängig“ dieser Retoure überschriebe die neuen Angaben.
        nav.vergessen(r.uuid)
        fertig = true
        Haptics.success()
        dismiss()
    }
}
