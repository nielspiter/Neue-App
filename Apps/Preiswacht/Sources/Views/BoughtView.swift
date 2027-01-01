import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// „Gekauft“: oben groß der Kauf, bei dem Geld zurückzuholen ist, darunter die anderen als Zeilen.
struct BoughtView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(\.jetzt) private var now
    @Environment(\.rand) private var rand
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]
    @State private var showAdd = false
    /// Mitteilungen in den iPhone-Einstellungen abgeschaltet.
    @State private var notificationsOff = false
    @State private var path: [UUID] = []
    /// Kauf, für den gerade ein Link eingetragen wird.
    @State private var linkFuer: Watch?
    @State private var preisFuer: Watch?

    private var big: Bool { typeSize.isAccessibilitySize }
    private var bought: [Watch] { Claim.sortiert(all.filter { $0.isPurchased && !$0.archived }, now: now) }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if let erster = bought.first { liste(erster) } else { empty }
            }
            .ueberLeiste()
            .navigationDestination(for: UUID.self) { id in
                if let w = all.first(where: { $0.uuid == id }) { WatchDetailView(watch: w) }
            }
            .onChange(of: path) { _, neu in if !neu.isEmpty { nav.rueck = nil } }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { BoughtSheet(watch: nil).modifier(FotoRuhe { nav.fotoBereit = true }) }
            .modifier(Mitteilungsstand(aus: $notificationsOff))
            .modifier(Behebung(linkFuer: $linkFuer, preisFuer: $preisFuer))
            .task { await oeffneFuersFoto() }
        }
    }

    private func liste(_ erster: Watch) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(Claim.titel(erster, now: now))
                Pruefzeile(watches: bought).padding(.top, 4)
                if Claim.erinnerungFaelltAus(bought, mitteilungenAus: notificationsOff, now: now) {
                    MitteilungenAus(text: T("bought.notif.off")).padding(.top, 12)
                }
                KaufKarte(watch: erster, now: now, mehrere: bought.count > 1, sagtWahl: !Pruefstand.wartetAufWahl(bought), erledigt: { erledigt(erster) }, zumLink: { linkFuer = erster },
                          behebe: { behebe(erster, $0) })
                    .contextMenu { menu(erster) }
                if bought.count > 1 { andere.padding(.top, 16) }
                TextKnopf(title: T("bought.add")) { showAdd = true }
                    .padding(.top, bought.count > 1 || Claim.zeigtVerlauf(erster, now: now) ? 0 : 8)
                    .accessibilityIdentifier("addPurchase")
            }
            .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, 16)
        }
    }

    private var andere: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(bought.dropFirst()) { w in
                NavigationLink(value: w.uuid) { KaufZeile(watch: w, now: now) }
                    .buttonStyle(.plain)
                    .contextMenu { menu(w) }
                if let stoerung = Claim.stoerung(w, now: now) {
                    StoerungsZeile(stoerung: stoerung, name: w.name) { behebe(w, stoerung) }.padding(.top, big ? 0 : -6).padding(.bottom, big ? 12 : 8)
                }
            }
            GaugeRule()
        }
    }

    private func behebe(_ w: Watch, _ stoerung: Stoerung) {
        // Die Seite des Kaufs lädt den Shop noch einmal und stellt die Ausführungen zur Wahl.
        guard stoerung == .ausfuehrung else { return preisFuer = w }
        nav.waehltFuer = w.uuid
        path = [w.uuid]
    }

    @ViewBuilder private func menu(_ w: Watch) -> some View {
        Button { erledigt(w) } label: { Label(T("bought.done"), systemImage: "checkmark") }
        Button(role: .destructive) { nimm(Entfernen.loesche(w, aus: context)) } label: { Label(T("action.delete"), systemImage: "trash") }
    }

    /// Noch kein Kauf: was die Seite tut, als Frage, Satz, Bild und ein Knopf.
    private var empty: some View {
        ViewThatFits(in: .vertical) {
            leer(mindest: 130)
            ScrollView { leer(mindest: 160) }
        }
    }

    private func leer(mindest: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Titel(T("bought.empty.title"))
            Text(T("bought.empty")).schrift(.text).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            EmptyBought().frame(minHeight: mindest, idealHeight: mindest, maxHeight: 260)
                .padding(.top, 32).padding(.bottom, 32)
                .frame(maxHeight: .infinity, alignment: .top)
            BlockButton(title: T("bought.add")) { showAdd = true }.accessibilityIdentifier("addPurchase")
        }
        .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private func erledigt(_ w: Watch) { nimm(Entfernen.legeAb(w, in: context)) }

    private func nimm(_ angebot: Entfernen.Angebot?) {
        nav.rueck = angebot
        Task { await WatchService.replanDeadlines(context) }
    }

    /// Nur für Bildschirmfotos.
    private func oeffneFuersFoto() async {
        guard ShotDemo.sheet == "kauf" || ShotDemo.detail != nil else { return }
        try? await Task.sleep(for: .milliseconds(900))
        if ShotDemo.sheet == "kauf" { showAdd = true } else if path.isEmpty, let w = bought.first { path = [w.uuid] }
    }
}

/// Was ein Kauf noch wert ist: Ersparnis, Frist, Reihenfolge und die Sätze dazu.
enum Claim {
    static func saving(_ w: Watch) -> Double? {
        guard let paid = w.purchasePrice, let now = w.current, now < paid - 0.004 else { return nil }
        return paid - now
    }

    static func expired(_ w: Watch, now: Date = Date()) -> Bool {
        guard let d = w.deadlineDay() else { return false }
        return PriceRules.daysLeft(until: d, now: now) < 0
    }

    /// Billiger geworden und die Frist läuft noch.
    static func lohnt(_ w: Watch, now: Date) -> Bool { !expired(w, now: now) && saving(w) != nil }

    /// Mit Erstattung zuerst, dann nach Frist, abgelaufene zuletzt.
    static func sortiert(_ watches: [Watch], now: Date) -> [Watch] {
        func rang(_ w: Watch) -> Int { expired(w, now: now) ? 2 : saving(w) != nil ? 0 : 1 }
        return watches.sorted { a, b in
            let ra = rang(a), rb = rang(b)
            return ra == rb ? (a.deadlineDay() ?? .distantFuture) < (b.deadlineDay() ?? .distantFuture) : ra < rb
        }
    }

    /// Ohne Preis seit dem Kauf weiß die App nicht, ob es billiger geworden ist; dann behauptet sie es auch nicht.
    static func titel(_ w: Watch, now: Date) -> String {
        if expired(w, now: now) { return T("bought.expired") + "." }
        if saving(w) != nil { return T("bought.title.cheaper") }
        return T(kenntHeute(w) ? "bought.title.same" : "bought.title.unknown")
    }

    /// Die Erinnerung vor dem Ende der Rückgabe gibt es auch ohne Plus. Sind Mitteilungen aus, käme sie nicht.
    @MainActor static func erinnerungFaelltAus(_ watches: [Watch], mitteilungenAus: Bool, now: Date) -> Bool {
        mitteilungenAus && watches.contains { WatchService.erinnerung($0, now: now) != nil }
    }

    static func bezahlt(_ w: Watch) -> String { T("bought.paidShort", (w.purchasePrice ?? w.current ?? 0).money(w.currency)) }

    /// Der heutige Preis ist bekannt: aus dem Shop oder seit dem Kauf eingetragen. Sonst stünde nur der bezahlte noch einmal da.
    static func kenntHeute(_ w: Watch) -> Bool {
        w.links.contains { $0.readAt != nil } || w.marks.contains { $0.date > (w.purchasedAt ?? .distantPast) }
    }

    /// Die große Zahl: was es zurückzuholen gibt, sonst der heutige Preis, nach der Frist der bezahlte.
    static func betrag(_ w: Watch, now: Date) -> String {
        if expired(w, now: now) { return bezahlt(w) }
        if let saving = saving(w) { return T("bought.claimable", saving.money(w.currency)) }
        guard kenntHeute(w), let current = w.current else { return bezahlt(w) }
        return T("bought.nowShort", current.money(w.currency))
    }

    /// „30 € zurück“ in der Kopfleiste: Ohne das Wort läse es sich neben dem Namen wie der Kaufpreis.
    static func kopfWert(_ w: Watch, now: Date) -> String? {
        lohnt(w, now: now) ? saving(w).map { T("bought.headerBack", $0.money(w.currency)) } : nil
    }

    /// Steht der bezahlte Preis schon groß darüber, braucht ihn das Bild nicht noch einmal.
    static func nenntBezahlt(_ w: Watch, now: Date) -> Bool { betrag(w, now: now) == bezahlt(w) }

    /// Ohne Link prüft die App den Kauf nicht. Solange die Frist läuft, ist der Link der nächste Schritt, außer es gibt schon Geld zurückzuholen.
    static func brauchtLink(_ w: Watch, now: Date) -> Bool { w.url == nil && !expired(w, now: now) && !lohnt(w, now: now) }

    /// Warum die App den heutigen Preis nicht selbst findet, solange die Frist läuft. Nach dem fehlenden Link fragt schon der Knopf.
    static func stoerung(_ w: Watch, now: Date) -> Stoerung? {
        guard !expired(w, now: now), let stoerung = Pruefstand.stoerung(w), stoerung != .link else { return nil }
        return stoerung
    }

    /// Der Shop rechnet anders: Bis die Währung geklärt ist, vergleicht die App nichts. Steht bei jedem Kauf, groß wie als Zeile. Nach der
    /// Frist gibt es nichts mehr zu vergleichen.
    static func waehrung(_ w: Watch, now: Date) -> String? {
        expired(w, now: now) ? nil : w.suggestedCurrency.map { T("status.currency", $0) }
    }

    /// Bis zur Wahl der Ausführung prüft die App nichts: Dann ist sie der nächste Schritt, außer es gibt schon Geld zurückzuholen.
    static func wartetAufWahl(_ w: Watch, now: Date) -> Bool { stoerung(w, now: now) == .ausfuehrung && !lohnt(w, now: now) }

    /// Seit dem Kauf hat sich nichts bewegt, oder die App weiß es nicht: Dann gibt es nichts zu zeichnen als die Frist.
    static func nurFrist(_ w: Watch) -> Bool {
        let bezahlt = w.purchasePrice ?? w.current ?? 0
        return BoughtStairs.steps(w).allSatisfy { abs($0.price - bezahlt) <= 0.004 }
    }

    /// Unter dem Bild die letzten Messungen, solange nichts zurückzuholen ist. Ohne Link sagt der bezahlte Preis allein nichts Neues.
    static func zeigtVerlauf(_ w: Watch, now: Date) -> Bool {
        !expired(w, now: now) && saving(w) == nil && !w.marks.isEmpty && (w.url != nil || w.marks.count > 1)
    }

    /// Die Tage, die noch bleiben. Nach der Frist nichts, das sagt dann der Titel.
    static func remaining(_ w: Watch, now: Date) -> String? {
        guard let d = w.deadlineDay(), !expired(w, now: now) else { return nil }
        return daysText(d, now: now)
    }

    /// „Rückgabe bis Fr. 1. Jan.“, umbrochen wird nur vor dem Datum. Nach der Frist nichts.
    static func returnUntil(_ w: Watch, now: Date) -> String? {
        guard let d = w.deadlineDay(), !expired(w, now: now) else { return nil }
        return returnUntil(d)
    }

    static func returnUntil(_ deadline: Date) -> String {
        T("bought.returnUntil", deadline.shortDay.replacingOccurrences(of: " ", with: "\u{00A0}"))
    }

    /// Ein Kauf in einem Satz zum Vorlesen.
    static func spoken(_ w: Watch, now: Date) -> String {
        let paid = w.purchasePrice ?? w.current ?? 0
        var parts = [w.name, bezahlt(w)]
        if let price = w.current, abs(price - paid) > 0.004 { parts.append(T("bought.nowShort", price.money(w.currency))) }
        if lohnt(w, now: now), let saving = saving(w) { parts.append(T("bought.claimable", saving.money(w.currency))) }
        if let d = w.deadlineDay() {
            parts.append(daysText(d, now: now))
            if !expired(w, now: now) { parts.append(T("bought.until", d.spokenDay)) }
        }
        if let waehrung = waehrung(w, now: now) { parts.append(waehrung) }
        return parts.joined(separator: ", ")
    }

    static func daysText(_ deadline: Date, now: Date = Date()) -> String {
        let left = PriceRules.daysLeft(until: deadline, now: now)
        return left < 0 ? T("bought.expired") : left == 0 ? T("bought.lastDay") : left == 1 ? T("bought.left.one") : T("bought.left", left)
    }

    /// Fertiger Text für die Nachfrage beim Shop (Kundendienst, Chat oder E-Mail).
    static func message(_ w: Watch) -> String {
        let date = w.purchaseDay(w.purchasedAt ?? Date()).formatted(.appDateTime.day().month(.wide).year().locale(AppLang.locale))
        return T("bought.claim.message", w.name, date, (w.purchasePrice ?? 0).money(w.currency),
                 (w.current ?? 0).money(w.currency), (saving(w) ?? 0).money(w.currency))
    }
}

/// „Erstattung anfragen“: öffnet die Shop-Seite (Text liegt dann in der Zwischenablage) oder teilt den Text.
struct ClaimButton: View {
    let watch: Watch
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let url = watch.url {
            BlockButton(title: T("bought.back")) {
                UIPasteboard.general.string = Claim.message(watch)
                Haptics.success()
                openURL(url)
            }
            .accessibilityIdentifier("claimButton")
        } else {
            ShareLink(item: Claim.message(watch)) { BlockLabel(title: T("bought.back")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("claimButton")
        }
    }
}

/// Was der Knopf tut und wer entscheidet.
struct ClaimHint: View {
    let watch: Watch

    var body: some View {
        Text(T(watch.url == nil ? "bought.claim.share" : "bought.claim.copied")).schrift(.klein).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Betrag und Frist, gleich in der Liste und auf der Seite des Kaufs.
struct KaufBetrag: View {
    let watch: Watch
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigAmount(Claim.betrag(watch, now: now))
            if let text = Claim.remaining(watch, now: now) {
                Text(text).schrift(.text, .semibold).foregroundStyle(Palette.markInk).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
            }
            if let satz = Claim.waehrung(watch, now: now) {
                Text(satz).schrift(.neben).foregroundStyle(Palette.up).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Das Bild mit Klammer und Frist; bei sehr großer Schrift stehen Preise und Datum als Text darüber und darunter.
struct KaufBild: View {
    let watch: Watch
    let now: Date
    let hoch: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let nurFrist = Claim.nurFrist(watch)
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                // Hat sich nichts bewegt, steht der bezahlte Preis oft schon groß darüber.
                if !nurFrist || !Claim.nenntBezahlt(watch, now: now) { Text(Claim.bezahlt(watch)) }
                if let price = watch.current, abs(price - (watch.purchasePrice ?? price)) > 0.004 { Text(T("bought.nowShort", price.money(watch.currency))) }
                BoughtStairs(watch: watch, now: now, silent: true, nurFrist: nurFrist).frame(height: nurFrist ? 20 : 124).padding(.top, 16)
                if let text = Claim.returnUntil(watch, now: now) { Text(text).fixedSize(horizontal: false, vertical: true).padding(.top, 16) }
            }
            .schrift(.text).foregroundStyle(Palette.ink)
            .padding(.top, 16)
            .accessibilityHidden(true)
        } else {
            BoughtStairs(watch: watch, now: now, nurFrist: nurFrist).frame(height: nurFrist ? BoughtLayout.nurFrist : hoch).padding(.top, 16)
        }
    }
}

/// Der oberste Kauf: Name, Betrag, Frist, Bild und höchstens ein voller Knopf.
struct KaufKarte: View {
    let watch: Watch
    let now: Date
    let mehrere: Bool
    /// Die Zeile unter dem Titel gilt anderen Käufen: Dass dieser auf die Wahl wartet, steht dann hier.
    let sagtWahl: Bool
    let erledigt: () -> Void
    let zumLink: () -> Void
    let behebe: (Stoerung) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    private var wartet: Bool { Claim.wartetAufWahl(watch, now: now) }

    private var hoch: CGFloat {
        if Claim.expired(watch, now: now) { return Screen.isSmall ? 196 : 300 }
        if !Claim.lohnt(watch, now: now) { return Screen.isSmall ? 150 : 206 }
        return Screen.isSmall ? 196 : mehrere ? 230 : 290
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: watch.uuid) {
                VStack(alignment: .leading, spacing: 0) {
                    PfeilName(watch.name)
                    KaufBetrag(watch: watch, now: now).padding(.top, 4)
                    // Bei sehr großer Schrift steht der Knopf vor dem Bild.
                    if !big { KaufBild(watch: watch, now: now, hoch: hoch) }
                }
                .contentShape(Rectangle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Claim.spoken(watch, now: now))
            }
            .buttonStyle(.plain)
            .padding(.top, big ? 24 : 16)
            if let stoerung = Claim.stoerung(watch, now: now), !wartet {
                StoerungsZeile(stoerung: stoerung, name: watch.name) { behebe(stoerung) }.padding(.top, big ? 16 : 12)
            }
            if wartet, sagtWahl {
                Text(T("check.noVariant")).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
            if Claim.expired(watch, now: now) {
                BlockButton(title: T("bought.done"), action: erledigt).padding(.top, 16).accessibilityIdentifier("archivePurchase")
            } else if Claim.lohnt(watch, now: now) {
                ClaimButton(watch: watch).padding(.top, big ? 24 : 16)
            } else if Claim.brauchtLink(watch, now: now) {
                BlockButton(title: T("shops.addLink"), action: zumLink).padding(.top, 24).accessibilityIdentifier("addShop")
            } else if wartet {
                BlockButton(title: T("variant.choose")) { behebe(.ausfuehrung) }.padding(.top, 24).accessibilityIdentifier("chooseVariant")
            }
            if big { KaufBild(watch: watch, now: now, hoch: hoch).padding(.top, 8) }
            if Claim.lohnt(watch, now: now) { ClaimHint(watch: watch).padding(.top, 8) }
            if Claim.zeigtVerlauf(watch, now: now) { verlauf.padding(.top, big ? 32 : 16) }
        }
    }

    /// Die letzten höchstens drei echten Messungen, auch aus der Zeit vor dem Kauf. Alle stehen auf der Seite des Kaufs.
    private var verlauf: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("detail.history")).schrift(.text, .semibold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader).padding(.bottom, 10)
            ForEach(Array(watch.sortedMarks.suffix(3).reversed())) { m in
                MarkRow(mark: m, total: m.price, currency: watch.currency, now: now)
            }
            GaugeRule()
        }
    }
}

/// Ein weiterer Kauf als Zeile.
struct KaufZeile: View {
    let watch: Watch
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            angaben
            if let satz = Claim.waehrung(watch, now: now) {
                Text(satz).schrift(.neben).foregroundStyle(Palette.up).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .topLeading)
        .overlay(alignment: .top) { GaugeRule() }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Claim.spoken(watch, now: now))
    }

    private var angaben: some View {
        let big = typeSize.isAccessibilitySize, lohnt = Claim.lohnt(watch, now: now)
        return FlexRow(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                PfeilName(watch.name)
                Text(Claim.bezahlt(watch)).schrift(.neben).foregroundStyle(Palette.muted)
            }
            VStack(alignment: big ? .leading : .trailing, spacing: 4) {
                if lohnt || !Claim.nenntBezahlt(watch, now: now) {
                    Text(Claim.betrag(watch, now: now)).schrift(.text, lohnt ? .semibold : .regular).foregroundStyle(Palette.ink)
                }
                Text(Claim.remaining(watch, now: now) ?? T("bought.expired")).schrift(.neben, .medium)
                    .foregroundStyle(Claim.expired(watch, now: now) ? Palette.muted : Palette.markInk)
            }
            .fixedSize(horizontal: !big, vertical: false)
        }
    }
}

/// Einen Kauf eintragen: aus einer Wache heraus oder neu (`watch == nil`).
struct BoughtSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppNav.self) private var nav
    let watch: Watch?
    @State private var title = ""
    @State private var shop = ""
    @State private var adresse = ""
    @State private var price: String
    /// Zuletzt vorgeschlagener Preis: Steht etwas anderes im Feld, hat der Nutzer getippt, und das bleibt.
    @State private var suggested: String
    @State private var currency: String
    /// `nil` = heute.
    @State private var gewaehlt: Date?
    @State private var kalender = false
    @State private var days = PriceRules.defaultDeadlineDays
    /// In welchem Shop gekauft: Nur dessen Preis zählt danach für die Erstattung.
    @State private var link: UUID?
    @State private var tippt = false
    @State private var gesichert = false
    @State private var nichtGesichert = false

    init(watch: Watch?) {
        self.watch = watch
        let start = watch?.paidAtOpening ?? ""
        _price = State(initialValue: start)
        _suggested = State(initialValue: start)
        _currency = State(initialValue: watch?.currency ?? Currencies.device)
        _link = State(initialValue: watch?.currentLink?.id)
    }

    /// Neuer Vorschlag nach einem Shopwechsel. Was der Nutzer selbst getippt hat, bleibt.
    static func price(typed: String, suggested: String, next: String) -> String { typed == suggested ? next : typed }

    private var date: Date { gewaehlt ?? now }
    private var chosen: ShopLink? { watch?.links.first { $0.id == link } }
    private var ready: Bool { PriceParser.number(price) != nil && (watch != nil || !title.trimmingCharacters(in: .whitespaces).isEmpty) }

    /// Es steht schon etwas da, das beim Schließen verloren ginge.
    private var begonnen: Bool {
        price != suggested || !(title + shop + adresse).trimmingCharacters(in: .whitespaces).isEmpty || gewaehlt != nil
            || days != PriceRules.defaultDeadlineDays || link != watch?.currentLink?.id
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BlattKopf(T("bought.sheet.title"), begonnen: begonnen)
                Text(T("bought.price")).schrift(.neben).foregroundStyle(Palette.muted).padding(.top, 16)
                PreisFeld(titel: T("bought.price"), text: $price, currency: waehrung, fest: watch != nil, tippt: $tippt)
                zeilen.padding(.top, 12)
                frist
                Text(T("bought.hint")).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 16)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FormFuss { BlockButton(title: T("bought.sheet.save"), action: save).disabled(!ready).accessibilityIdentifier("savePurchase") }
        }
        .presentationBackground(Palette.sheet)
        .meldetNichtGesichert($nichtGesichert)
        .onChange(of: link) { _, _ in
            // Anderer Shop, anderer Preis, vielleicht andere Währung. Kommt nur vor, wenn der Nutzer wechselt.
            let next = watch?.paidSuggestion(in: chosen) ?? ""
            price = Self.price(typed: price, suggested: suggested, next: next)
            suggested = next
        }
    }

    /// Aus der Wache steht die Währung fest: die des gewählten Shops.
    private var waehrung: Binding<String> {
        Binding(get: { chosen?.currency ?? currency }, set: { currency = $0 })
    }

    private var zeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            if watch == nil {
                Formzeile(T("add.product")) { Formfeld(titel: T("add.product"), text: $title, platz: T("bought.sheet.what")).accessibilityIdentifier("productField") }
            }
            Formzeile(T("bought.date")) {
                Handlung(title: date.tagMitJahr, stil: .text, weight: .regular) { withAnimation { kalender.toggle() } }
                    .accessibilityLabel(T("bought.date")).accessibilityValue(date.tagMitJahr).accessibilityIdentifier("purchaseDate")
            }
            if kalender {
                DatePicker(T("bought.date"), selection: Binding(get: { date }, set: { gewaehlt = $0 }), in: ...max(now, date), displayedComponents: .date)
                    .datePickerStyle(.graphical).labelsHidden().tint(Palette.accent)
            }
            Formzeile(T("bought.period")) { fristWahl }
            if let watch, watch.links.count > 1 {
                Formzeile(T("add.shop")) { shopWahl(watch) }
            } else if watch == nil {
                Formzeile(T("add.shop")) { Formfeld(titel: T("add.shop"), text: $shop, platz: T("add.optional")) }
                LinkZeile(link: $adresse)
            }
            GaugeRule()
        }
    }

    private var fristWahl: some View {
        let text = days == 1 ? T("bought.period.day") : T("bought.period.days", days)
        return HStack(spacing: 14) {
            Text(text).schrift(.text).foregroundStyle(Palette.ink).accessibilityHidden(true)
            Stepper(value: $days, in: 1...365) { Text(T("bought.period")) }
                .labelsHidden().fixedSize()
                .accessibilityLabel(T("bought.period")).accessibilityValue(text)
        }
    }

    private func shopWahl(_ watch: Watch) -> some View {
        Menu {
            Picker(T("add.shop"), selection: $link) {
                ForEach(watch.rankedLinks) { Text($0.displayShop).tag(Optional($0.id)) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(chosen?.displayShop ?? watch.displayShop).schrift(.text).lineLimit(1).truncationMode(.middle)
                Doppelpfeil()
            }
            .foregroundStyle(Palette.accent).treffbar(11, 0)
        }
        .accessibilityLabel(T("add.shop"))
        .accessibilityValue(chosen?.displayShop ?? "")
    }

    /// Rechnet beim Ändern mit und zeigt so den letzten Tag, der noch zählt.
    @ViewBuilder private var frist: some View {
        if let ende = Watch.deadline(from: date, days: days) {
            Text(Claim.returnUntil(ende)).schrift(.text, .semibold).foregroundStyle(Palette.markInk)
                .contentTransition(.numericText()).animation(.default, value: ende)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
        }
    }

    private func save() {
        // Zwei schnelle Tipps tragen den Kauf nur einmal ein.
        guard !gesichert, let paid = PriceParser.number(price) else { return }
        let kauf: Watch
        if let watch {
            WatchService.buy(watch, paid: paid, date: date, days: days, link: link)
            kauf = watch
        } else {
            kauf = Watch.purchase(title: title.trimmingCharacters(in: .whitespaces), shop: shop.trimmingCharacters(in: .whitespaces),
                                  link: adresse, paid: paid, currency: currency, date: date, days: days)
            context.insert(kauf)
        }
        // Die Eingaben bleiben stehen, wenn es nicht geklappt hat.
        guard context.halteFest(sagt: false) else { return nichtGesichert = true }
        gesichert = true
        Haptics.success()
        dismiss()
        nav.tab = .bought
        let neu = watch == nil
        Task {
            // Ohne Erlaubnis keine Erinnerung an die Frist: hier fragen, dann sofort planen.
            _ = await Reminders.requestPermission()
            await WatchService.replanDeadlines(context)
            if neu, !kauf.isGone, kauf.url != nil {
                await WatchService.check(kauf)
                try? context.save()
            }
        }
    }
}
