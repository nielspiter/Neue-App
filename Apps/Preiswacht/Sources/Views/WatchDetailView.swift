import SwiftUI
import SwiftData
import PhotoCore
import UIKit

/// Eine Wache: Preis, Treppe mit Goldlinie zum Ziehen, Shops, Preisverlauf, Angaben. Nach dem Kauf stehen oben Betrag, Frist und Erstattung.
struct WatchDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Bindable var watch: Watch
    @State private var showManual = false
    @State private var showBought = false
    @State private var input = ""
    @State private var fragtVersand = false
    @State private var zeigtWunsch = false
    @State private var zeigtName = false
    /// Hier wird gerade ein Shop-Link eingetragen.
    @State private var linkFuer: Watch?
    @State private var range: ChartRange = .all
    @State private var variantChoice: VariantChoice?
    @State private var allShops = false
    /// Die Seite wird gerade nach ihren Ausführungen gefragt; sie war nicht zu erreichen.
    @State private var fragtSeite = false
    @State private var ohneNetz = false
    /// Gerade gelöscht oder abgelegt: Ein zweiter Tipp zählt nicht mehr.
    @State private var geht = false
    /// Auf Bildschirmfotos bleibt die Seite leer, bis das gewünschte Blatt offen ist.
    @State private var wartetAufsFoto = ShotDemo.sheet != nil
    /// Gerade gelöschte Messung, solange die Zeile „Rückgängig“ steht.
    @State private var deleted: Watch.RemovedMark?
    @AccessibilityFocusState private var undoFocus: Bool
    @Environment(\.jetzt) private var clock
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Neue Gestaltung: ein Hauptknopf, alles andere als ruhige Zeilen. Nach dem Kauf bleibt die Seite, wie sie ist.
    private var neu: Bool { !watch.isPurchased && LookVariant.shown(lookRaw) == .bold }
    /// Nie früher als die letzte Prüfung, sonst läge sie in der Zukunft.
    private var now: Date { max(clock, watch.links.compactMap(\.checkedAt).max() ?? clock) }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var checking: Bool { Laufend.shared.laeuft([watch]) }

    var body: some View {
        Unterseite(titel: watch.name, wert: kopfWert, rolle: rolleFuersFoto) {
            if watch.isPurchased { kaufTeil } else if neu { neuerWacheTeil } else { wacheTeil }
            marksList.padding(.top, big ? 32 : neu ? 24 : knopfOben ? 20 : 8)
            details.padding(.top, big ? 32 : 28)
            Text(T(watch.isPurchased ? "detail.disclaimer.bought" : "detail.disclaimer")).schrift(.klein).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
        } fuss: {
            undoStrip
        }
        .task(id: deleted?.mark.id) { await closeUndo() }
        .task(id: wartetAufsFoto) { await oeffneFuersFoto() }
        .opacity(wartetAufsFoto ? 0 : 1)
        .onChange(of: watch.isPurchased) { _, _ in deleted = nil }
        .modifier(VersandFrage(watch: watch, offen: $fragtVersand, eingabe: $input))
        .modifier(Behebung(linkFuer: $linkFuer, preisFuer: .constant(nil)))
        .sheet(isPresented: $showManual) { ManualPriceSheet(watch: watch).modifier(FotoRuhe { wartetAufsFoto = false }) }
        .sheet(isPresented: $showBought) { BoughtSheet(watch: watch).modifier(FotoRuhe { wartetAufsFoto = false }) }
        .sheet(isPresented: $zeigtWunsch) { wunschBlatt.modifier(FotoRuhe { wartetAufsFoto = false }) }
        .sheet(isPresented: $zeigtName) { NameSheet(watch: watch).modifier(FotoRuhe { wartetAufsFoto = false }) }
        .modifier(WahlHilfe(ohneNetz: $ohneNetz, start: waehleGleich))
        .sheet(item: $variantChoice) { choice in
            VariantSheet(variants: choice.variants, gewaehlt: watch.links.first { $0.id == choice.link }?.variantKey ?? "") { picked in choose(picked, for: choice.link) }
        }
    }

    /// Was in der Kopfleiste neben dem Namen steht.
    private var kopfWert: String? {
        if watch.isPurchased, let zurueck = Claim.kopfWert(watch, now: now) { return zurueck }
        return watch.sortedMarks.last.map { watch.betrag($0).money(watch.currency) }
    }

    // MARK: Wache

    /// Der Wunschpreis ist da, genau wie auf dem Start.
    private var trifft: Bool { !watch.isPurchased && PriceRules.status(watch) == .reached }
    /// Beim Treffer steht der Weg zum Shop gleich unter dem Bild. Bei sehr großer Schrift steht er immer schon darüber.
    private var knopfOben: Bool { !big && ((trifft && watch.shopURL != nil) || wahl != nil) }
    /// Bis hier gewählt ist, prüft die App nichts: Dann ist das der volle Knopf, außer es gibt schon Geld zurückzuholen.
    private var wahl: ShopLink? {
        if watch.isPurchased, !Claim.wartetAufWahl(watch, now: now) { return nil }
        return Pruefstand.offeneWahl(watch)
    }
    /// Der volle Knopf fragt genau den einen Shop: In dessen Zeile steht die Frage nicht noch einmal.
    private var nurDieWahl: Bool { wahl != nil && watch.links.count == 1 }

    @ViewBuilder private var wacheTeil: some View {
        PreisOderSatz(watch: watch)
        if watch.current != nil { GapLine(current: watch.currentTotal, target: shotTarget ?? watch.targetPrice, currency: watch.currency) }
        shippingLine.padding(.top, 2)
        if big {
            // Bei sehr großer Schrift stehen die Knöpfe vor dem Bild.
            if !Pruefstand.hatLink(watch) { ohneLinkSatz(.text).padding(.top, 8) }
            mainAction.padding(.top, 24)
            boughtAction.padding(.top, 8)
        }
        if !watch.marks.isEmpty { bild.padding(.top, big ? 24 : 12) }
        if knopfOben {
            mainAction.padding(.top, wahl == nil ? 8 : 24)
            boughtAction
        }
        // Bei sehr großer Schrift steht der Satz ohne Link schon oben.
        if Pruefstand.hatLink(watch) || !big { shopsKopf.padding(.top, big ? 32 : knopfOben ? 16 : 0) }
        if Pruefstand.hatLink(watch) { shopRows }
        if !big, !knopfOben {
            mainAction.padding(.top, Pruefstand.hatLink(watch) ? (Screen.isSmall ? 8 : 12) : 0)
            boughtAction
        }
    }

    @ViewBuilder private var neuerWacheTeil: some View {
        let hatLink: Bool = Pruefstand.hatLink(watch)
        PreisOderSatz(watch: watch)
        if watch.current != nil { GapLine(current: watch.currentTotal, target: shotTarget ?? watch.targetPrice, currency: watch.currency) }
        shippingLine.padding(.top, 2)
        if !hatLink { ohneLinkSatz(big ? .text : .neben).padding(.top, 8) }
        // Bei sehr großer Schrift steht der Knopf vor dem Bild.
        if big { neuerKnopf.padding(.top, 24) }
        if !watch.marks.isEmpty { bild.padding(.top, big ? 24 : 12) }
        if !big { neuerKnopf.padding(.top, watch.marks.isEmpty ? 24 : 8) }
        ruhigeZeilen.padding(.top, big ? 24 : 16)
        if hatLink {
            shopsKopf.padding(.top, big ? 32 : 16)
            shopRows
        }
    }

    /// Der eine Hauptknopf: Ausführung wählen, zum Shop oder Link hinzufügen.
    @ViewBuilder private var neuerKnopf: some View {
        if let wahl {
            BlockButton(title: T("variant.choose"), busy: fragtSeite) { Task { await askVariant(wahl) } }.accessibilityIdentifier("chooseVariant")
        } else {
            mainAction
        }
    }

    /// Was man hier sonst tun kann, alles gleich leise.
    private var ruhigeZeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            if wahl != nil, let url = watch.shopURL {
                ruhig(watch.shopButton) { openURL(url) }.accessibilityIdentifier("openShop")
            }
            if Pruefstand.hatLink(watch), !nurDieWahl {
                ruhig(T(checking ? "detail.checking" : "detail.check"), pfeil: false) { Task { await checkNow() } }
                    .disabled(checking).accessibilityIdentifier("checkNow")
            }
            ruhig(T("detail.manual")) { showManual = true }.accessibilityIdentifier("addPrice")
            ruhig(T("detail.boughtAction")) { showBought = true }.accessibilityIdentifier("markBought")
            GaugeRule()
        }
    }

    private func ruhig(_ title: String, pfeil: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Zeile(titel: title, daneben: true) {
                if pfeil { Zeichen(art: .weiter, size: big ? 22 : 15, dick: 2.4).foregroundStyle(Palette.placeholder) }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var shippingLine: some View {
        let stil: Stil = big ? .text : .neben
        if watch.isSoldOut {
            Text(T("status.soldOut")).schrift(stil, .medium).foregroundStyle(Palette.up)
        } else if watch.shipping == 0 {
            Text(T("detail.freeShipping")).schrift(stil).foregroundStyle(Palette.muted)
        } else {
            ShippingNote(watch: watch, stil: stil)
        }
    }

    private func ohneLinkSatz(_ stil: Stil) -> some View {
        Text(T("check.noLink.long")).schrift(stil).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    /// Gezeigte Messungen des gewählten Zeitraums.
    private var gezeigt: [PriceMark] { PriceRules.marks(watch.sortedMarks, since: range.start(now: now)) }

    private var bild: some View {
        GoldLine(steps: gezeigt.map(watch.stufe),
                 target: Binding(get: { shotTarget ?? watch.targetPrice }, set: { setTarget($0) }), currency: watch.currency, now: now,
                 ort: .wache, mehr: hatVersandzeile ? 0 : 22, trifft: trifft && !neu, einzug: neu ? 24 : 0, before: ShotDemo.dragged ? watch.targetPrice : nil, onType: { zeigtWunsch = true }) { zeitraum }
    }

    /// Unter dem Abstand steht etwas zu Versand oder Lieferbarkeit.
    private var hatVersandzeile: Bool { watch.isSoldOut || watch.shipping == 0 || watch.shippingText != nil }

    private var wunschBlatt: some View {
        WunschSheet(name: watch.name, heute: watch.currentTotal, currency: watch.currency, bisher: watch.targetPrice) { neu in
            if neu != watch.targetPrice { setTarget(neu) }
        }
    }

    /// „Seit 18. Nov.“: der erste gezeigte Tag, antippen wählt den Zeitraum. Unter drei Messungen gibt es nichts zu wählen.
    @ViewBuilder private var zeitraum: some View {
        if let erster = gezeigt.first?.date {
            let text = T("chart.since", erster.tag)
            if watch.marks.count < 3 {
                Text(text).schrift(.neben, .medium).foregroundStyle(Palette.muted).fixedSize()
            } else {
                Menu {
                    Picker(T("chart.range.title"), selection: $range) {
                        ForEach(ChartRange.allCases, id: \.self) { Text($0.label).tag($0) }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(text).schrift(.neben, .medium)
                        Doppelpfeil()
                    }
                    .fixedSize().foregroundStyle(neu ? Palette.muted : Palette.accent).treffbar(12, 8)
                }
                .accessibilityLabel(T("chart.range.title"))
                .accessibilityValue(T("chart.since", erster.spokenDate))
                .accessibilityIdentifier("chartRange")
            }
        }
    }

    /// Nur für das Bildschirmfoto: die Linie wie mitten im Ziehen, ohne etwas zu speichern.
    private var shotTarget: Double? {
        ShotDemo.dragged ? watch.targetPrice.map { $0 - StairGeometry.step($0) * 6 } : nil
    }

    // MARK: Shops

    /// „Shops“, rechts die Handlung, darunter der Zustand: wann geprüft wird und wann zuletzt.
    private var shopsKopf: some View {
        let hatLink = Pruefstand.hatLink(watch)
        return VStack(alignment: .leading, spacing: 0) {
            FlexRow(spacing: 8) {
                Text(T("shops.title")).schrift(.text, .semibold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                FlexGap()
                if hatLink, !big, !neu { pruefen }
            }
            .frame(minHeight: big ? nil : 44)
            if hatLink {
                Pruefzeile(watches: [watch], stil: big ? .neben : .klein, mitPlus: big || watch.isPurchased, ohneZeit: !Pruefstand.gemeinsam(watch) && !checking)
                    .padding(.top, big ? 6 : -6).padding(.bottom, 8)
                if big, !neu { pruefen.padding(.bottom, 12) }
            } else {
                ohneLinkSatz(.klein).padding(.top, -6).padding(.bottom, 12)
            }
        }
    }

    @ViewBuilder private var pruefen: some View {
        if !checking, !nurDieWahl { Handlung(title: T("detail.check")) { Task { await checkNow() } }.accessibilityIdentifier("checkNow") }
    }

    /// Alle Shops zu diesem Produkt, günstigster lieferbarer oben. Mehr als drei klappen auf.
    private var shopRows: some View {
        let links = watch.rankedLinks
        return VStack(alignment: .leading, spacing: 0) {
            if let code = watch.suggestedCurrency { currencyQuestion(code) }
            ForEach(allShops ? links : Array(links.prefix(3))) { shopRow($0) }
            if links.count > 3, !allShops {
                Button { withAnimation { allShops = true } } label: { Zeile(T("shops.all", links.count), farbe: Palette.accent, weight: .medium) }
                    .buttonStyle(.plain)
            }
        }
        // Ziel für das gerollte Bildschirmfoto: die letzte Zeile steht dann unter der Kopfleiste.
        .background(alignment: .bottom) { Color.clear.frame(width: 1, height: 52).id(watch.isPurchased ? "shops" : "gerollt") }
    }

    private func shopRow(_ link: ShopLink) -> some View {
        // Der günstigste steht oben und ist kräftiger gesetzt.
        let first = watch.links.count > 1 && watch.rankedLinks.first?.id == link.id
        return HStack(spacing: 12) {
            FlexRow {
                VStack(alignment: .leading, spacing: 2) {
                    Text(link.displayShop).schrift(.text, first ? .semibold : .regular).foregroundStyle(Palette.ink)
                        .lineLimit(big ? nil : 2).fixedSize(horizontal: false, vertical: true)
                    shopZustand(link)
                }
                FlexGap()
                if !nurDieWahl {
                    Text(shopPreis(link))
                        .schrift(.text, first ? .semibold : .regular).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
                }
            }
            Menu {
                if let url = link.url { Button { openURL(url) } label: { Label(T("detail.open"), systemImage: "safari") } }
                Button(role: .destructive) { nav.rueck = Entfernen.loescheShop(link, von: watch, in: context, now: now) } label: { Label(T("shops.remove"), systemImage: "trash") }
            } label: {
                Zeichen(art: .mehr, size: 22, dick: 3.5).foregroundStyle(Palette.muted).treffbar(11, 11)
            }
            .accessibilityLabel(link.displayShop)
        }
        .padding(.vertical, big ? 12 : 4)
        .frame(minHeight: Screen.isSmall ? 48 : 52)
        .overlay(alignment: .top) { GaugeRule() }
    }

    /// Nach dem Kauf ohne Versand, wie der bezahlte Preis und der Verlauf.
    private func shopPreis(_ link: ShopLink) -> String {
        guard link.error != "from", let betrag = watch.isPurchased ? link.price : watch.linkTotal(link) else { return "–" }
        return betrag.money(link.currency ?? watch.currency)
    }

    @ViewBuilder private func shopZustand(_ link: ShopLink) -> some View {
        let zustand = watch.zustand(link)
        if zustand == "variants" {
            if !nurDieWahl { Handlung(title: T("variant.choose")) { Task { await askVariant(link) } }.frame(minHeight: 32) }
        } else if zustand == "from" {
            hinweis(T("status.error.from"), Palette.up)
            Handlung(title: T("detail.manual")) { showManual = true }.frame(minHeight: 32)
        } else if zustand == "currency" {
            hinweis(T("shops.otherCurrency"), Palette.muted)
        } else if !zustand.isEmpty {
            hinweis(PriceRules.errorText(zustand), Palette.up)
        } else if link.inStock == false {
            hinweis(T("status.soldOut"), Palette.up)
        } else if let at = link.checkedAt, !Pruefstand.gemeinsam(watch) {
            hinweis(at.checkedText(now), Palette.muted)
        }
    }

    private func hinweis(_ text: String, _ color: Color) -> some View {
        Text(text).schrift(.klein).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
    }

    /// Der eine große Knopf: zum günstigsten lieferbaren Shop, voll erst, wenn der Wunschpreis da ist. Vorher ist Warten das Richtige, und
    /// der Weg zum Shop bleibt als Umriss. Ohne Link führt er zum Link und ohne Ausführung zu ihrer Wahl, denn sonst wird nie geprüft.
    @ViewBuilder private var mainAction: some View {
        if let wahl {
            wahlKnopf(wahl)
        } else if let url = watch.shopURL {
            BlockButton(title: watch.shopButton, oneLine: true, umriss: !trifft) { openURL(url) }.accessibilityIdentifier("openShop")
        } else {
            BlockButton(title: T("shops.addLink"), action: tippeShop).accessibilityIdentifier("addShop")
        }
    }

    private func wahlKnopf(_ link: ShopLink) -> some View {
        VStack(spacing: 0) {
            BlockButton(title: T("variant.choose"), busy: fragtSeite) { Task { await askVariant(link) } }.accessibilityIdentifier("chooseVariant")
            if !watch.isPurchased, let url = watch.shopURL {
                TextKnopf(title: watch.shopButton) { openURL(url) }.padding(.top, 8).accessibilityIdentifier("openShop")
            }
        }
    }

    private var boughtAction: some View {
        TextKnopf(title: T("detail.boughtAction")) { showBought = true }.accessibilityIdentifier("markBought")
    }

    private func tippeShop() { linkFuer = watch }

    /// Der Shop rechnet anders: fragen statt still nichts zu melden.
    private func currencyQuestion(_ code: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T(watch.shopsLeftCurrency ? "currency.ask.fresh" : "currency.ask", code, watch.currency)).schrift(.neben).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Handlung(title: T(watch.shopsLeftCurrency ? "currency.restart" : "currency.switch", code)) { change(currency: code) }
                .accessibilityIdentifier("switchCurrency")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .overlay(alignment: .top) { GaugeRule() }
    }

    // MARK: Nach dem Kauf

    @ViewBuilder private var kaufTeil: some View {
        // Mit Link steht die Prüfzeile unter „Shops“, und nur dort.
        let mitShop = watch.shopURL != nil
        if !mitShop { Pruefzeile(watches: [watch]).padding(.top, 4) }
        KaufBetrag(watch: watch, now: now).padding(.top, mitShop ? (big ? 8 : 0) : big ? 24 : 8)
        // Bei sehr großer Schrift steht der Knopf vor dem Bild.
        if big, let wahl { wahlKnopf(wahl).padding(.top, 24) }
        KaufBild(watch: watch, now: now, hoch: Screen.isSmall ? 196 : 280)
            // Ziel für das gerollte Bildschirmfoto: der Knopf steht dann unter der Kopfleiste.
            .background(alignment: .bottom) { Color.clear.frame(width: 1, height: 47).id("gerollt") }
        if !big, let wahl { wahlKnopf(wahl).padding(.top, 24) }
        if Claim.lohnt(watch, now: now) {
            ClaimButton(watch: watch).padding(.top, big ? 24 : 16)
            ClaimHint(watch: watch).padding(.top, 8)
        }
        if Claim.brauchtLink(watch, now: now) {
            BlockButton(title: T("shops.addLink"), action: tippeShop).padding(.top, 24).accessibilityIdentifier("addShop")
        } else if !mitShop, Claim.lohnt(watch, now: now) {
            TextKnopf(title: T("shops.addLink"), action: tippeShop).padding(.top, 8).accessibilityIdentifier("addShop")
        }
        if let url = watch.shopURL {
            TextKnopf(title: watch.shopButton) { openURL(url) }.padding(.top, 8).accessibilityIdentifier("openShop")
            shopsKopf.padding(.top, big ? 32 : 0)
            shopRows
        } else if let code = watch.suggestedCurrency {
            currencyQuestion(code)
        }
    }

    // MARK: Preisverlauf

    private var marksList: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlexRow(spacing: 8) {
                Text(T("detail.history")).schrift(.text, .semibold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                FlexGap()
                if !neu { Handlung(title: T("detail.manual")) { showManual = true }.accessibilityIdentifier("addPrice") }
            }
            .frame(minHeight: 44).padding(.bottom, big ? 12 : 0)
            // Gleicht der tiefste Preis dem heutigen, sagt die Zeile nichts Neues.
            if let stats = watch.stats, stats.count >= 2, let heute = watch.sortedMarks.last.map(watch.betrag), stats.lowest < heute - 0.004 {
                Text(T("stats.lowest", stats.lowest.money(watch.currency)))
                    .schrift(.neben).foregroundStyle(Palette.muted).padding(.bottom, 8)
            }
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(watch.sortedMarks.reversed())) { m in
                    MarkRow(mark: m, total: watch.betrag(m), currency: watch.currency, now: now,
                            onDelete: watch.marks.count > 1 ? { delete(m) } : nil)
                }
            }
        }
    }

    private func delete(_ mark: PriceMark) {
        guard let gone = watch.take(mark.id), context.halteFest() else { return }
        Haptics.tick()
        withAnimation(ShotDemo.isShot ? nil : .easeOut(duration: 0.2)) { deleted = gone }
        UIAccessibility.post(notification: .announcement, argument: T("detail.markDeleted"))
        undoFocus = true
    }

    /// Fünf Sekunden Zeit, mit VoiceOver zwanzig.
    private func closeUndo() async {
        guard deleted != nil, !ShotDemo.undo else { return }
        try? await Task.sleep(for: .seconds(voiceOver ? 20 : 5))
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.2)) { deleted = nil }
    }

    /// Angedockte Zeile über der Leiste: Der Inhalt rollt ganz darüber, nichts wird verdeckt.
    @ViewBuilder private var undoStrip: some View {
        // Hat sich inzwischen etwas anderes geändert, passt die Messung nicht mehr: Die Zeile verschwindet.
        if let gone = deleted, watch.canUndo(gone) {
            HStack(spacing: 12) {
                Text(T("detail.markDeleted")).schrift(.griff).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Handlung(title: T("action.undo"), stil: .griff) {
                    watch.undo(gone)
                    guard context.halteFest() else { return }
                    withAnimation(.easeOut(duration: 0.2)) { deleted = nil }
                }
                .accessibilityFocused($undoFocus)
                .accessibilityIdentifier("undoDelete")
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 52)
            .background(Palette.paper)
            .overlay(alignment: .top) { GaugeRule() }
            .transition(reduceMotion ? .opacity : .move(edge: .bottom))
        }
    }

    // MARK: Angaben

    /// Produkt, Versand, Währung, weiterer Shop, Löschen.
    private var details: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { zeigtName = true } label: {
                Zeile(titel: T("add.product")) {
                    Text(watch.name).schrift(.text).foregroundStyle(Palette.accent).lineLimit(big ? 2 : 1).truncationMode(.tail)
                        .multilineTextAlignment(.leading)
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("productName")
            Button {
                input = watch.shipping.map(\.editable) ?? ""
                fragtVersand = true
            } label: {
                Zeile(titel: T("add.shipping")) {
                    Text(watch.shipping.map { $0.money(watch.currency) } ?? T("shops.shipping.unknown")).schrift(.text).foregroundStyle(Palette.accent)
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("shippingField")
            Zeile(titel: T("currency.title")) {
                if watch.canChangeCurrency {
                    CurrencyMenu(code: Binding(get: { watch.currency }, set: { change(currency: $0) }), weight: .regular)
                } else {
                    Text(watch.currency).schrift(.text).foregroundStyle(Palette.muted)
                }
            }
            if watch.isPurchased {
                taste(T("bought.done"), Palette.accent) { verlasse { Entfernen.legeAb($0, in: $1) } }.accessibilityIdentifier("archivePurchase")
            } else {
                sucheAnderswo
            }
            if !watch.isPurchased, Pruefstand.hatLink(watch) {
                taste(T("shops.add"), neu ? Palette.ink : Palette.accent, action: tippeShop).accessibilityIdentifier("addShop")
            }
            taste(T(watch.isPurchased ? "bought.delete" : "watch.delete"), Palette.up) { verlasse { Entfernen.loesche($0, aus: $1) } }.accessibilityIdentifier("deleteWatch")
            GaugeRule()
        }
    }

    /// Ein Tipp öffnet die Suche nach dem Produkt im Browser; eine von dort geteilte Seite kommt zu dieser Wache.
    @ViewBuilder private var sucheAnderswo: some View {
        if let suche = Nachbarsuche.url(watch) {
            Button {
                Nachbarsuche.merke(watch.uuid)
                openURL(suche)
            } label: {
                Zeile(titel: T("search.button"), zusatz: T("search.hint"), farbe: neu ? Palette.ink : Palette.accent, weight: neu ? .regular : .medium) { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("searchShops")
        }
    }

    private func taste(_ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) { Zeile(title, farbe: color, weight: neu ? .regular : .medium) }.buttonStyle(.plain)
    }

    /// Erst zurück zur Liste, dann ändern: Eine gelöschte Wache darf nicht mehr gezeichnet werden. Dort steht dann „Rückgängig“.
    private func verlasse(_ danach: @escaping @MainActor (Watch, ModelContext) -> Entfernen.Angebot?) {
        guard !geht else { return }
        geht = true
        let context = self.context, watch = self.watch, nav = self.nav
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            nav.rueck = danach(watch, context)
            await WatchService.replanDeadlines(context)
        }
    }

    // MARK: Fotos

    /// Nur für Bildschirmfotos: nach unten rollen, eine Messung löschen.
    private func rolleFuersFoto(_ scroll: ScrollViewProxy) async {
        guard ShotDemo.scrolled else { return }
        try? await Task.sleep(for: .milliseconds(900))
        scroll.scrollTo("gerollt", anchor: .top)
        if ShotDemo.undo, watch.marks.count > 3, deleted == nil { delete(watch.sortedMarks[2]) }
    }

    private func oeffneFuersFoto() async {
        guard wartetAufsFoto, let blatt = ShotDemo.sheet else { return nav.fotoBereit = true }
        // Ein Blatt, das schon während des Seitenwechsels aufgehen soll, verschluckt iOS.
        try? await Task.sleep(for: .milliseconds(2500))
        switch blatt {
        case "preis": showManual = true
        case "kauf": showBought = true
        case "wunsch": zeigtWunsch = true
        case "name": zeigtName = true
        default: break
        }
    }

    // MARK: Ändern

    private func change(currency code: String) {
        let fresh = watch.shopsLeftCurrency
        deleted = nil
        Task {
            await WatchService.setCurrency(code, for: watch)
            guard context.halteFest() else { return }
            // Neue Währung, neuer Wunschpreis: Der Vorschlag steht schon im Feld.
            if fresh, !watch.isGone, watch.targetPrice != nil { zeigtWunsch = true }
        }
    }

    private func setTarget(_ value: Double?) {
        watch.targetPrice = value
        watch.notifiedPrice = nil
        context.halteFest()
    }

    private func checkNow() async {
        deleted = nil
        guard !watch.isGone else { return }
        await WatchService.check(watch)
        try? context.save()
    }

    /// Seite noch einmal laden und die Ausführungen zur Wahl stellen.
    private func askVariant(_ link: ShopLink) async {
        guard !fragtSeite, let url = link.url else { return }
        fragtSeite = true
        defer { fragtSeite = false }
        do {
            var found = try await PriceFetcher().fetch(url)
            // Nur noch eine Ausführung da, und nicht die gewählte: Auch dann wird gefragt, sonst käme man hier nie weiter.
            if !found.needsChoice, !link.variantKey.isEmpty { found = try await PriceFetcher().fetch(url, variantKey: link.variantKey) }
            if found.needsChoice { variantChoice = VariantChoice(link: link.id, variants: found.variants) } else { await checkNow() }
        } catch {
            // Den neuen Grund zeigt die Seite. War nur kein Netz da, bliebe alles, wie es ist: Dann sagt es ein Fenster.
            let fehler = (error as? PriceFetcher.Failure) ?? .network
            _ = await WatchService.apply(.failure(fehler), link: link.id, to: watch, center: SystemAlertCenter())
            try? context.save()
            ohneNetz = fehler != .cancelled && fehler.code == "network"
        }
    }

    /// In der Liste wurde schon „Ausführung wählen“ getippt: hier nicht noch einmal danach fragen.
    private func waehleGleich() async {
        guard nav.waehltFuer == watch.uuid else { return }
        nav.waehltFuer = nil
        // Ein Blatt, das schon während des Seitenwechsels aufgehen soll, verschluckt iOS.
        try? await Task.sleep(for: .milliseconds(600))
        if let link = Pruefstand.offeneWahl(watch) { await askVariant(link) }
    }

    private func choose(_ variant: PriceParser.Variant, for link: UUID) {
        watch.waehle(variant.key, for: link)
        guard context.halteFest() else { return }
        Task { await checkNow() }
    }
}

/// Beim Öffnen gleich nach der Ausführung fragen, und sagen, wenn die Seite dafür nicht zu erreichen war.
private struct WahlHilfe: ViewModifier {
    @Binding var ohneNetz: Bool
    let start: () async -> Void

    func body(content: Content) -> some View {
        content
            .task { await start() }
            .alert(T("status.error.network"), isPresented: $ohneNetz) { Button {} label: { Text(verbatim: "OK") } }
    }
}

/// Eine Messung: Zeitpunkt, Herkunft nur bei eigenen Angaben, Preis. Löschen steht im Menü „…“ wie bei den Shops, dazu Wischen nach links und langes
/// Drücken; ohne `onDelete` nur zum Lesen.
struct MarkRow: View {
    let mark: PriceMark
    let total: Double
    let currency: String
    let now: Date
    var onDelete: (() -> Void)? = nil
    @State private var offset: CGFloat = 0
    @State private var base: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Breite der Fläche „Löschen“ hinter der Zeile.
    private static let reveal: CGFloat = 104

    var body: some View {
        FlexRow(spacing: 8) {
            zeit.schrift(.neben)
            FlexGap()
            HStack(spacing: 12) {
                Text(total.money(currency)).schrift(.neben, .medium).foregroundStyle(Palette.ink)
                if let onDelete {
                    Menu {
                        Button(role: .destructive, action: onDelete) { Label(T("action.delete"), systemImage: "trash") }
                    } label: {
                        Zeichen(art: .mehr, size: 22, dick: 3.5).foregroundStyle(Palette.muted).treffbar(11, 11)
                    }
                }
            }
        }
        .padding(.vertical, typeSize.isAccessibilitySize ? 12 : 0)
        .frame(minHeight: 48)
        .background(Palette.paper)
        .contentShape(Rectangle())
        .offset(x: offset)
        .background(alignment: .trailing) { if offset < 0 { deleteArea } }
        .clipped()
        .overlay(alignment: .top) { GaugeRule() }
        .simultaneousGesture(swipe, including: onDelete == nil ? .subviews : .all)
        .contextMenu {
            if let onDelete { Button(role: .destructive, action: onDelete) { Label(T("action.delete"), systemImage: "trash") } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([mark.date.spokenTime, mark.source == .web ? nil : mark.source.label, total.money(currency)].compactMap { $0 }.joined(separator: ", "))
        .modifier(DeleteAction(action: onDelete))
    }

    /// „22. Dez., 08:10 · von Hand“.
    private var zeit: Text {
        let wann = Text(mark.date.markTime(now)).foregroundStyle(Palette.ink)
        guard mark.source != .web else { return wann }
        return wann + Text(verbatim: " · " + mark.source.label).foregroundStyle(Palette.muted)
    }

    private var deleteArea: some View {
        Button { onDelete?() } label: {
            Text(T("action.delete")).schrift(.griff, .medium).foregroundStyle(Palette.paper).lineLimit(1)
                .frame(width: Self.reveal).frame(maxHeight: .infinity)
                .background(Palette.up)
        }
        .buttonStyle(.plain)
    }

    /// Nur waagerechtes Wischen zählt, senkrecht rollt die Seite weiter.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { move in
                guard abs(move.translation.width) > abs(move.translation.height) else { return }
                offset = min(0, max(-Self.reveal, base + move.translation.width))
            }
            .onEnded { _ in
                base = offset < -Self.reveal / 2 ? -Self.reveal : 0
                withAnimation(.snappy) { offset = base }
            }
    }

    private struct DeleteAction: ViewModifier {
        let action: (() -> Void)?
        func body(content: Content) -> some View {
            if let action { content.accessibilityAction(named: Text(T("action.delete")), action) } else { content }
        }
    }
}

/// Ausführungen einer Shop-Seite, zwischen denen der Nutzer wählen muss.
struct VariantChoice: Identifiable {
    let id = UUID()
    /// Betroffener Shop-Link (beim Anlegen noch ohne Bedeutung).
    var link = UUID()
    let variants: [PriceParser.Variant]
}

/// Die Seite nennt mehrere Preise, der Link sagt nicht, welche Ausführung gemeint ist. Tippen wählt.
struct VariantSheet: View {
    @Environment(\.dismiss) private var dismiss
    let variants: [PriceParser.Variant]
    /// Schlüssel der Ausführung, die schon gilt.
    var gewaehlt = ""
    let pick: (PriceParser.Variant) -> Void

    var body: some View {
        KleinesBlatt(titel: T("variant.question"), kreuz: true) {
            VariantenListe(variants: variants, gewaehlt: gewaehlt) { v in
                pick(v)
                dismiss()
            }
            .padding(.top, 16)
        }
    }
}

/// Je Ausführung eine Zeile mit Kreis und Preis, im Blatt und direkt beim Anlegen. Ein Tipp wählt und geht weiter.
struct VariantenListe: View {
    let variants: [PriceParser.Variant]
    var gewaehlt = ""
    let pick: (PriceParser.Variant) -> Void
    /// Gerade angetippt: Der Kreis füllt sich kurz, bevor es weitergeht.
    @State private var getippt: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            ForEach(variants) { v in
                Button { waehle(v) } label: { zeile(v) }.buttonStyle(.plain)
                    .accessibilityAddTraits(an(v) ? .isSelected : []).accessibilityIdentifier("variantRow")
            }
            GaugeRule()
        }
    }

    private func an(_ v: PriceParser.Variant) -> Bool { v.key == (getippt ?? gewaehlt) }

    private func waehle(_ v: PriceParser.Variant) {
        guard getippt == nil else { return }
        getippt = v.key
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(180))
            pick(v)
            getippt = nil
        }
    }

    private func zeile(_ v: PriceParser.Variant) -> some View {
        HStack(spacing: 12) {
            Auswahlkreis(an: an(v))
            FlexRow {
                VStack(alignment: .leading, spacing: 0) {
                    Text(v.anzeige).schrift(.text).foregroundStyle(Palette.ink)
                    if v.inStock == false { Text(T("status.soldOut")).schrift(.neben).foregroundStyle(Palette.up) }
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                Text(v.price.money(v.currency ?? "EUR")).schrift(.text, .medium).foregroundStyle(Palette.ink).fixedSize()
            }
        }
        .padding(.vertical, typeSize.isAccessibilitySize ? 12 : 4).frame(minHeight: 52)
        .overlay(alignment: .top) { GaugeRule() }
        .contentShape(Rectangle())
    }
}

/// Zeitraum der Preistreppe.
enum ChartRange: CaseIterable {
    case month1, month3, all

    var label: String {
        switch self {
        case .month1: return T("chart.range.1m")
        case .month3: return T("chart.range.3m")
        case .all: return T("chart.range.all")
        }
    }

    func start(now: Date = Date(), calendar: Calendar = TextLanguage.calendar) -> Date? {
        switch self {
        case .month1: return calendar.date(byAdding: .month, value: -1, to: now)
        case .month3: return calendar.date(byAdding: .month, value: -3, to: now)
        case .all: return nil
        }
    }
}

/// Preis von Hand eintragen oder korrigieren.
struct ManualPriceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let watch: Watch
    @State private var text: String
    @State private var currency: String
    @State private var tippt = false
    @State private var gesichert = false
    @State private var nichtGesichert = false
    @Environment(\.dynamicTypeSize) private var typeSize

    init(watch: Watch) {
        self.watch = watch
        _currency = State(initialValue: watch.currency)
        _text = State(initialValue: ShotDemo.sheet == "preis" ? "72" : "")
    }

    var body: some View {
        KleinesBlatt(titel: T("detail.manual")) {
            Text(T("add.price")).schrift(.neben).foregroundStyle(Palette.muted).padding(.top, 16)
            PreisFeld(titel: T("add.price"), text: $text, currency: $currency, fest: !watch.canChangeCurrency, tippt: $tippt)
            // Bei sehr großer Schrift braucht der Knopf den Platz über der Tastatur; den Hinweis liest VoiceOver am Knopf vor.
            if !typeSize.isAccessibilitySize { hinweis.padding(.top, 8) }
            BlockButton(title: T("action.save"), flach: true, action: save).disabled(PriceParser.number(text) == nil)
                .accessibilityHint(T("manual.hint")).padding(.top, 16).accessibilityIdentifier("savePrice")
        }
        .interactiveDismissDisabled(!text.isEmpty)
        .meldetNichtGesichert($nichtGesichert)
        .task { await Fokus.halte($tippt) }
    }

    private var hinweis: some View {
        Text(T("manual.hint")).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    private func save() {
        guard !gesichert, let v = PriceParser.number(text) else { return }
        watch.changeCurrency(to: currency)
        watch.add(price: v, source: .manual)
        if watch.targetPrice == nil, !watch.isPurchased, watch.marks.count == 1 {
            watch.targetPrice = watch.currentTotal.map(PriceRules.suggestedTarget)
        }
        guard context.halteFest(sagt: false) else { return nichtGesichert = true }
        gesichert = true
        Task { await WatchService.notifyIfNeeded(watch, price: v) }
        dismiss()
    }
}

/// Wunschpreis eintippen: dasselbe Blatt und dasselbe Preisfeld wie „Preis eintragen“. Der Satz darunter rechnet beim Tippen mit;
/// geändert wird erst mit dem Knopf.
struct WunschSheet: View {
    let name: String
    /// Preis mit Versand, wie er auf der Seite dahinter steht.
    let heute: Double?
    let currency: String
    let bisher: Double?
    /// Beim Anlegen: Er gilt, wenn das Feld leer bleibt.
    var vorschlag: Double?
    let sichere: (Double?) -> Void
    @State private var text: String
    @State private var tippt = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    init(name: String, heute: Double?, currency: String, bisher: Double?, vorschlag: Double? = nil, sichere: @escaping (Double?) -> Void) {
        self.name = name
        self.heute = heute
        self.currency = currency
        self.bisher = bisher
        self.vorschlag = vorschlag
        self.sichere = sichere
        _text = State(initialValue: ShotDemo.wunsch ?? bisher?.editable ?? "")
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let wunsch = Wunsch(text, heute: heute, bisher: bisher, vorschlag: vorschlag)
        return KleinesBlatt(titel: T("detail.target")) {
            ware.padding(.top, 2)
            PreisFeld(titel: T("detail.target"), text: $text, currency: .constant(currency), fest: true, tippt: $tippt).padding(.top, 4)
            satz(wunsch).padding(.top, 4)
            BlockButton(title: wunsch.knopf, flach: true) {
                sichere(wunsch.ziel)
                dismiss()
            }
            .disabled(!wunsch.gueltig)
            .padding(.top, 16)
            .accessibilityIdentifier("saveTarget")
        }
        .interactiveDismissDisabled(text != (bisher?.editable ?? ""))
        .task { await Fokus.halte($tippt) }
    }

    @ViewBuilder private func satz(_ wunsch: Wunsch) -> some View {
        if case .fehlt = wunsch.stand {
            GapLine(current: heute, target: wunsch.ziel, currency: currency)
        } else if let satz = wunsch.satz(currency) {
            Text(satz).schrift(.text, wunsch.ziel == nil ? .regular : .semibold).foregroundStyle(wunsch.ziel == nil ? Palette.muted : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Stehleuchte · 76,90 € heute“: Der Name kürzt sich, der Preis nie. Bei sehr großer Schrift untereinander.
    private var ware: some View {
        let preis = heute.map { T("bought.nowShort", $0.money(currency)) }
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            if !name.isEmpty { Text(name).lineLimit(1).truncationMode(.tail) }
            if let preis { Text(big || name.isEmpty ? preis : " · " + preis).lineLimit(1).layoutPriority(1) }
        }
        .schrift(big ? .klein : .neben).foregroundStyle(Palette.muted)
        .accessibilityElement(children: .combine)
    }
}

/// Wie das Produkt heißt. Leer steht dafür der Shop, bis dessen Seite einen Namen nennt.
struct NameSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let watch: Watch
    @State private var name: String
    @State private var nichtGesichert = false
    @FocusState private var tippt: Bool

    init(watch: Watch) {
        self.watch = watch
        _name = State(initialValue: watch.title)
    }

    var body: some View {
        KleinesBlatt(titel: T("add.product")) {
            TextField(T("add.product"), text: $name, prompt: Text(watch.displayShop).foregroundStyle(Palette.placeholder))
                .submitLabel(.done).onSubmit(save)
                .focused($tippt)
                .schrift(.text).foregroundStyle(Palette.ink)
                .accessibilityIdentifier("productField")
                .padding(.horizontal, 16)
                .frame(minHeight: 56)
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
                .padding(.top, 16)
            BlockButton(title: T("action.save"), flach: true, action: save).disabled(!watch.kannHeissen(name))
                .padding(.top, 16).accessibilityIdentifier("saveName")
        }
        .interactiveDismissDisabled(name != watch.title)
        .meldetNichtGesichert($nichtGesichert)
        .task { await Fokus.halte($tippt) }
    }

    private func save() {
        guard watch.kannHeissen(name) else { return }
        watch.benenne(name)
        guard context.halteFest(sagt: false) else { return nichtGesichert = true }
        // Die Erinnerung an die Frist nennt den Namen.
        if watch.isPurchased { Task { await WatchService.replanDeadlines(context) } }
        dismiss()
    }
}
