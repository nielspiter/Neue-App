import SwiftUI
import SwiftData
import PhotoCore

/// Retouren: oben das Geld, das noch kommt, darunter je Retoure Betrag, Laden und nächster Schritt.
struct ReturnsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var stufe
    @Query(sort: \ReturnCase.createdAt, order: .reverse) private var cases: [ReturnCase]
    @State private var editing: ReturnCase?
    @State private var fragt: ReturnCase?
    @State private var erledigteOffen = UserDefaults.standard.bool(forKey: "shotDone")

    private var gross: Bool { stufe.isAccessibilitySize }

    var body: some View {
        let offen = RetourenKopf.reihenfolge(cases)
        let erledigt = cases.filter { $0.phase == .done }.sorted { ($0.refundedAt ?? .distantPast) > ($1.refundedAt ?? .distantPast) }
        let mitBand = RetourenBand.traeger(cases, now: nav.heute)
        // Ist nichts offen, steht auf der Seite schon der Knopf zum Eintragen: Das Plus wäre derselbe Weg noch einmal.
        TabSeite(mitPlus: !offen.isEmpty) {
            if offen.isEmpty, !gross { LeerBild(form: PaketForm(.breit), art: .leerOffen).padding(.top, 12) }
            // Der Betrag beginnt auf derselben Höhe wie das Paket auf „Abholen“.
            kopf.padding(.top, gross ? 16 : offen.isEmpty ? 0 : 2)
            if offen.isEmpty {
                Text(T("returns.empty.text")).schrift(.unterzeile).foregroundStyle(Palette.neben)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                Button(T("returns.add")) { nav.anlegen(shipments: [], returns: cases, plus: core.purchases.hasAccess) }
                    .buttonStyle(KnopfStil()).padding(.top, 28)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(offen) { r in knopf(r) { ReturnRow(item: r, mitBand: r.uuid == mitBand) } }
                }
                .padding(.top, 18)
            }
            if !erledigt.isEmpty { erledigtes(erledigt).padding(.top, offen.isEmpty ? 32 : 14) }
        }
        .fullScreenCover(item: $editing) { ReturnEditor(existing: $0) }
        .confirmationDialog(T("returns.delete.confirm"), isPresented: Binding(get: { fragt != nil }, set: { if !$0 { fragt = nil } }),
                            titleVisibility: .visible, presenting: fragt) { r in
            Button(T("action.delete"), role: .destructive) { loeschen(r) }
        }
    }

    /// Summe nur aus Abgeschicktem. VoiceOver liest alle drei Zeilen als eine.
    private var kopf: some View {
        let k = RetourenKopf.make(cases)
        return VStack(alignment: .leading, spacing: 0) {
            Getrennt(k.titel).foregroundStyle(Palette.text)
            if !k.satz.isEmpty { Text(k.satz).schrift(.unterzeile).foregroundStyle(Palette.text) }
            if !k.zusatz.isEmpty { Text(k.zusatz).schrift(.neben).foregroundStyle(Palette.neben) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("returnsSum")
    }

    private func knopf<V: View>(_ r: ReturnCase, @ViewBuilder _ inhalt: () -> V) -> some View {
        let zeile = inhalt()
        return Button { editing = r } label: { zeile }
            .buttonStyle(.plain)
            .contextMenu {
                Button(role: .destructive) { fragt = r } label: { Label(T("action.delete"), systemImage: "trash") }
            }
            .accessibilityAction(named: T("action.delete")) { fragt = r }
    }

    private func loeschen(_ r: ReturnCase) {
        context.delete(r)
        try? context.save()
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
                ForEach(liste) { r in knopf(r) { ReturnRow(item: r) } }
            }
        }
    }
}

/// Eine Retoure: Bild, Name und Betrag, Laden, nächster Schritt. Erledigte ohne Bild.
struct ReturnRow: View {
    let item: ReturnCase
    /// Die nächste, die noch wegmuss: Ihre Frist zeigt das Klebeband.
    var mitBand = false
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    private var gross: Bool { stufe.isAccessibilitySize }
    private var fertig: Bool { item.phase == .done }

    var body: some View {
        let schritt = RetourenSchritt(item, now: nav.heute)
        HStack(alignment: .center, spacing: 0) {
            if !gross, !fertig { PaketBild(item).frame(width: 72, alignment: .leading) }
            VStack(alignment: .leading, spacing: 0) {
                FlexRow(alignment: .firstTextBaseline) {
                    Getrennt(item.title, .text).foregroundStyle(Palette.text)
                    FlexGap()
                    // Halbfett ist genau, was oben in der Summe steht.
                    if !item.amountText.isEmpty {
                        Text(item.amountText).schrift(item.phase == .waitingRefund ? .stark : .zeile)
                            .foregroundStyle(item.phase == .waitingRefund ? Palette.text : Palette.neben)
                    }
                }
                if !item.shop.isEmpty { Text(item.shop).schrift(.neben).foregroundStyle(Palette.neben) }
                if mitBand {
                    AbholFrist(retoure: item)
                } else {
                    Text(schritt.text).schrift(schritt.stark ? .stark : fertig ? .neben : .zeile)
                        .foregroundStyle(schritt.knapp ? Palette.knapp : fertig ? Palette.neben : Palette.text)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        // Vierzehn oben und unten: 28 Abstand zwischen den Zeilen, und die ganze Fläche lässt sich antippen.
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.vorlesen(now: nav.heute) + (mitBand ? ", " + RetourenBand.gesprochen(item, now: nav.heute) : ""))
    }
}

/// Neue Retoure oder bestehende ändern. Gilt erst mit „Speichern“.
struct ReturnEditor: View {
    let existing: ReturnCase?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var stufe
    @State private var title = ""
    @State private var shop = ""
    /// `-shotAmount` nur für Bildschirmfotos.
    @State private var amount = UserDefaults.standard.string(forKey: "shotAmount") ?? ""
    /// Leer, bis der Nutzer einen Tag wählt: Eine Rücksendefrist wird nie angenommen.
    @State private var returnBy: Date?
    @State private var sent = false
    @State private var sentAt = Date()
    @State private var refundBy = Ledger.defaultRefundBy(sentAt: .now)
    @State private var refunded = false
    @State private var number = ""
    @State private var loaded = false
    @State private var form = PaketForm(.breit)
    @State private var fragtLoeschen = false

    private var ready: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && MoneyInput.lesbar(amount) }

    var body: some View {
        VStack(spacing: 0) {
            Kopfzeile(links: .schliessen) { dismiss() }.padding(.horizontal, Mass.rand)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !stufe.isAccessibilitySize, !Mass.niedrig {
                        PaketBild(form: form, art: sent ? .zu : .offen, breite: 150, hoehe: 96)
                            .frame(width: 150, height: 96, alignment: .bottomLeading)
                            .padding(.top, 8).padding(.bottom, 8)
                    }
                    Getrennt(T(existing == nil ? "returns.new" : "returns.edit")).foregroundStyle(Palette.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 8).padding(.bottom, 24)
                    felder
                    if existing != nil {
                        TextKnopf(T("action.delete"), farbe: Palette.neben) { fragtLoeschen = true }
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
            Button(T("action.save"), action: save)
                .buttonStyle(KnopfStil())
                .disabled(!ready)
                .accessibilityIdentifier("saveReturn")
                .modifier(BlattFuss())
                .padding(.horizontal, Mass.rand)
                .frame(maxWidth: Mass.breiteste)
        }
        .background(Palette.grund.ignoresSafeArea())
        .onAppear(perform: load)
        .confirmationDialog(T("returns.delete.confirm"), isPresented: $fragtLoeschen, titleVisibility: .visible) {
            Button(T("action.delete"), role: .destructive, action: loeschen)
        }
    }

    private func loeschen() {
        guard let r = existing else { return }
        dismiss()
        context.delete(r)
        try? context.save()
    }

    @ViewBuilder
    private var felder: some View {
        Zeile { ClearField(T("returns.field.title"), text: $title).accessibilityIdentifier("returnTitle") }
        Zeile { ClearField(T("returns.field.shop"), text: $shop) }
        Zeile {
            Text(T("returns.field.amount")).accessibilityHidden(true)
            TextField(T("returns.field.amount"), text: $amount, prompt: Text(MoneyInput.zero).foregroundStyle(Palette.neben))
                .keyboardType(.decimalPad)
                .modifier(RechtsImFeld())
                .accessibilityIdentifier("returnAmount")
        }
        // Lieber fragen, als still nichts zu speichern: Der Betrag fehlte sonst in der Summe.
        if !MoneyInput.lesbar(amount) {
            Text(T("returns.amount.invalid", MoneyInput.text(49.95))).schrift(.neben).foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 14)
                .accessibilityIdentifier("amountInvalid")
        }
        DatumZeile(titel: T("returns.step.by"), leer: T("returns.next.setDeadline"), tag: $returnBy)
        if let returnBy, !sent, ReminderPlanner.returnDate(returnBy) == nil { note(T("remind.tooLate")) }
        SchalterZeile(T("returns.field.sent"), an: $sent.animation(.easeInOut(duration: 0.2)))
        if sent {
            DatumZeile(titel: T("returns.step.sent"), leer: "", tag: Binding(get: { sentAt }, set: { neu in
                guard let neu else { return }
                sentAt = neu
                refundBy = Ledger.defaultRefundBy(sentAt: neu)
            }), entfernbar: false)
            Zeile { ClearField(T("returns.field.number"), text: $number).textInputAutocapitalization(.characters).autocorrectionDisabled() }
            DatumZeile(titel: T("returns.field.refundBy"), leer: "", tag: Binding(get: { refundBy }, set: { if let neu = $0 { refundBy = neu } }), entfernbar: false)
            SchalterZeile(T("returns.field.refunded"), an: $refunded)
        }
        Linie()
        if sent { note(T("returns.footer")).padding(.top, 4) }
    }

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
        try? context.save()
        Haptics.success()
        Task { await ReminderPlanner.askAndRefresh(context) }
        dismiss()
    }
}
