import SwiftUI
import StoreKit

public struct PaywallBenefit: Identifiable, Sendable {
    public var id: String { text }
    public let systemImage: String
    public let text: String
    /// Was es ohne Abo gibt (Spalte "Gratis" in der Vergleichs-Variante), z. B. "3×". `nil` = nicht enthalten.
    public let freeValue: String?
    /// Was es mit Abo gibt, z. B. "∞". `nil` = Haken.
    public let premiumValue: String?

    /// Wichtig: `freeValue` muss stimmen. Was ohne Abo nutzbar ist, bekommt hier "✓" oder die Anzahl.
    public init(systemImage: String, text: String, freeValue: String? = nil, premiumValue: String? = nil) {
        self.systemImage = systemImage
        self.text = text
        self.freeValue = freeValue
        self.premiumValue = premiumValue
    }
}

/// Ein Balken im Vergleich der ruhigen Bezahlseite, z. B. „Portal behielte 120 €“.
public struct PaywallBar: Identifiable, Sendable {
    public var id: String { label }
    public let label: String
    public let value: String
    /// Länge 0…1.
    public let fraction: Double
    /// In der Akzentfarbe hervorgehoben.
    public let highlighted: Bool

    public init(label: String, value: String, fraction: Double, highlighted: Bool = false) {
        self.label = label
        self.value = value
        self.fraction = min(max(fraction, 0), 1)
        self.highlighted = highlighted
    }
}

/// Was auf der Bezahlseite einer App steht.
public struct PaywallContent: Sendable {
    public var headline: String
    public var subheadline: String?
    public var benefits: [PaywallBenefit]
    /// Symbol im Kopf der Seite (SF Symbol).
    public var symbol: String
    /// Ein Satz, was ohne Abo gratis bleibt (z. B. „Dein Verlauf und der Export bleiben immer frei.").
    /// `nil` = der Kern nennt die Zahl der Gratis-Auswertungen.
    public var freeNote: String?
    /// Vergleichsbalken unter der Überschrift (nur im ruhigen Aufbau). Leer = keine.
    public var bars: [PaywallBar] = []
    /// Schild am Jahresabo mit dem umgerechneten Monatspreis in Zahlen, z. B. „%@ im Monat“ (Betrag aus StoreKit).
    /// `nil` = „Günstiger pro Monat“ wie bisher. Beides nur, wenn das Jahresabo pro Monat wirklich günstiger ist.
    public var monthlyPriceFormat: String?
    /// Kurzfassung des ruhigen Aufbaus: höchstens drei Vorteile als schlichte Zeilen vor dem Preis; Testdauer, erste
    /// Abbuchung, Verlängerung und Kündigen stehen nur einmal, gleich unter den Preisen und damit vor dem Kaufknopf.
    /// Bei großer Schrift kommen die Preise zuerst. Ab Werk aus (Aufbau wie bisher).
    public var calmBrief: Bool = false
    /// Nur mit `calmBrief`: Die Abos stehen als zwei gleich große Kacheln nebeneinander, darunter der Gratis-Test des
    /// gewählten Abos als Weg mit Datum (heute, Erinnerung, erste Abbuchung mit Betrag) und ein Satz zu Verlängerung und
    /// Kündigen. Statt der Vorteile steht `subheadline` unter der Überschrift, `freeNote` direkt unter dem Kaufknopf.
    /// Ab Werk aus (Aufbau wie bisher).
    public var calmTiles: Bool = false

    public init(headline: String, subheadline: String? = nil, benefits: [PaywallBenefit], symbol: String = "sparkles", freeNote: String? = nil) {
        self.headline = headline
        self.subheadline = subheadline
        self.benefits = benefits
        self.symbol = symbol
        self.freeNote = freeNote
    }
}

/// Ehrliche Bezahlseite: Preis und Laufzeit gut sichtbar, Schließen-Knopf immer da,
/// Gratis-Test genau so, wie er bei Apple eingestellt ist. Aufbau je nach `theme.layout.paywall`.
///
/// Feste Regeln (Messlatte A3, A4), die keine App abschalten kann:
/// - Der groß gezeigte Preis ist immer der Betrag, den Apple abbucht. Umrechnungen ("entspricht ... pro Woche")
///   stehen nur klein daneben.
/// - Vorausgewählt ist das Jahresabo. Wochenabos gibt es nicht.
/// - Mit Gratis-Test steht der Tag der ersten Abbuchung im Text unter dem Knopf.
/// - Wer schließt, bekommt kein zweites Angebot und keinen Rabatt hinterher.
public struct PaywallView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let content: PaywallContent
    let onClose: () -> Void

    @State private var selectedID: String?
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var alert: AlertInfo?
    /// Die Erinnerung vor Testende wird nur zugesagt, wenn sie auch kommen kann (Mitteilungen erlaubt oder noch offen).
    @State private var reminderPromise: Reminders.Promise = .ifAllowed
    @Environment(\.paywallHero) private var paywallHero
    /// Nur Kurzfassung: gemessene Höhen für `briefFit`.
    @State private var briefRoom: CGFloat = 0
    @State private var briefHeadHeight: CGFloat = 0
    @State private var briefBenefitsHeight: CGFloat = 0
    @State private var briefOfferHeight: CGFloat = 0
    @State private var briefNotesHeight: CGFloat = 0

    struct AlertInfo: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    public init(content: PaywallContent, onClose: @escaping () -> Void) {
        self.content = content
        self.onClose = onClose
    }

    private var purchases: Purchases { core.purchases }
    private var selected: PlanOffer? {
        if let selectedID, let chosen = offers.first(where: { $0.id == selectedID }) { return chosen }
        // Reihenfolge Jahr, Monat, Woche: Ein Wochenabo ist nie vorausgewählt, wenn es ein anderes gibt.
        return offers.first
    }
    private var selectedTrialDays: Int { selected?.trialDays ?? 0 }
    /// Längster Gratis-Test unter den angebotenen Abos (für die Zeitleiste).
    private var bestTrialDays: Int { offers.map { $0.trialDays }.max() ?? 0 }
    /// Nur für automatische Bildschirmfotos (`-showPaywall YES`): Lädt Apple im Simulator keine Abos,
    /// zeigt die Seite Beispielpreise, damit Aufbau, Vorauswahl und Preisangaben prüfbar sind.
    /// Dasselbe gilt, wenn der Simulator Testpreise in einer fremden Währung liefert (z. B. Dollar bei deutscher Sprache).
    private var showsSamplePrices: Bool {
        // Nie in der App aus dem App Store: Dort stehen nur Preise, die Apple geliefert hat.
        #if !DEBUG
        return false
        #else
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        if purchases.products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return purchases.products.contains { $0.priceFormatStyle.currencyCode != local }
        #endif
    }
    /// Schon ab großer Schrift (nicht erst bei den Bedienungshilfen-Größen) bleibt unten nur der Kaufknopf fest;
    /// Kleingedrucktes und Verweise scrollen mit. Sonst verdeckt der Kaufbereich den zweiten Tarif.
    private var scrollsPurchaseArea: Bool { dynamicTypeSize >= .xxLarge }
    /// Satz zur Erinnerung vor Testende für den gewählten Tarif. `nil`, wenn nichts zugesagt werden kann
    /// (kein Gratis-Test, Test zu kurz oder Mitteilungen abgelehnt).
    private var reminderText: String? {
        guard selectedTrialDays > 1 else { return nil }
        switch reminderPromise {
        case .sure: return L("paywall.trialNote", Reminders.trialReminderDay(trialDays: selectedTrialDays))
        case .ifAllowed: return L("paywall.trialNote.ask", Reminders.trialReminderDay(trialDays: selectedTrialDays))
        case .none: return nil
        }
    }
    /// Angebote in der Reihenfolge Jahr, Monat, Woche.
    private var offers: [PlanOffer] {
        if showsSamplePrices { return PlanOffer.samples(for: purchases.config, monthlyPriceFormat: content.monthlyPriceFormat) }
        let config = purchases.config
        var subscriptions = [purchases.yearly, purchases.monthly].compactMap { $0 }.map { product in
            PlanOffer(product: product, isYearly: product.id == config.yearlyID, trialDays: purchases.trialDays(for: product))
        }
        // „Günstiger pro Monat" steht nur da, wenn das Jahr geteilt durch zwölf wirklich unter dem Monatspreis liegt.
        if let yearly = purchases.yearly, let monthly = purchases.monthly,
           PlanOffer.yearlyIsCheaperPerMonth(yearly: yearly.price, monthly: monthly.price),
           let index = subscriptions.firstIndex(where: { $0.isYearly }) {
            subscriptions[index].badge = PlanOffer.yearlyBadge(
                perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), format: content.monthlyPriceFormat)
        }
        // Käufe ohne Verlängerung: Zugang auf Zeit, Paket, Einmalkauf.
        var oneTime: [PlanOffer] = []
        if let product = purchases.pass { oneTime.append(PlanOffer(oneTime: .pass(days: config.oneTime.passDays), id: product.id, price: product.textPrice, product: product)) }
        if let product = purchases.pack { oneTime.append(PlanOffer(oneTime: .pack(scans: config.oneTime.packScans), id: product.id, price: product.textPrice, product: product)) }
        if let product = purchases.lifetime { oneTime.append(PlanOffer(oneTime: .lifetime, id: product.id, price: product.textPrice, product: product)) }
        return config.oneTime.listedFirst ? oneTime + subscriptions : subscriptions + oneTime
    }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            ScrollView {
                if isBriefPage {
                    briefPage
                        .padding(.horizontal, 22)
                        .padding(.bottom, Self.briefGap)
                        .readableWidth()
                } else {
                VStack(spacing: 24) {
                    switch theme.layout.paywall {
                    // In allen Ausführungen stehen die Abos mit Preis direkt unter dem Kopf, also ohne Scrollen
                    // sichtbar. Die Vorteile folgen darunter.
                    case .timeline:
                        hero
                        plans(sideBySide: false)
                        // Zeitleiste und Erinnerung gelten für den gewählten Tarif und wechseln mit ihm.
                        if selectedTrialDays > 0 { TrialTimeline(days: selectedTrialDays, promise: reminderPromise) }
                        benefitList
                    case .comparison:
                        hero
                        plans(sideBySide: false)
                        trialNote
                        comparisonTable
                    case .spotlight:
                        // Kopf, Vorteile und Abo-Anordnung richten sich nach Knopfform und Menüleiste der App,
                        // damit Apps mit derselben Variante trotzdem verschieden aussehen.
                        spotlightTop
                        plans(sideBySide: theme.layout.shell != .classic)
                        trialNote
                        if theme.layout.shell == .floating {
                            Card { benefitList }
                        } else {
                            benefitTiles
                        }
                    case .calm:
                        // Preis, Abbuchungstag und „was gratis bleibt" stehen ohne Scrollen sichtbar oben.
                        if usesTiles { tilesTop } else { calmTop }
                        if content.calmBrief {
                            ForEach(Self.briefParts(largeType: scrollsPurchaseArea), id: \.self) { briefPart($0) }
                        } else {
                            plans(sideBySide: false)
                            calmFacts
                            calmBenefits
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, theme.layout.paywall == .spotlight ? 0 : 56)
                .padding(.bottom, 24)
                // iPad: Tarife und Text in einer lesbaren Spalte, nicht über die ganze Breite.
                .readableWidth()
                }
                // Bei sehr großer Schrift scrollt der Kaufbereich mit, statt die halbe Seite zu verdecken.
                if scrollsPurchaseArea {
                    VStack(spacing: 12) {
                        if !isBrief { finePrintText }
                        linksRow
                    }
                        .padding(.horizontal, 22)
                        .padding(.bottom, 16)
                        .readableWidth()
                }
            }
            .background {
                // Höhe zwischen Uhrzeit und Kaufleiste.
                GeometryReader { area in
                    Color.clear.onChange(of: area.size.height, initial: true) { _, new in briefRoom = new }
                }
            }
            .defaultScrollAnchor(Self.shotAnchor(UserDefaults.standard.string(forKey: "shotPaywallScroll")))
            .safeAreaInset(edge: .bottom) {
                if scrollsPurchaseArea { compactBuyBar } else { bottomBar }
            }

            Button {
                Haptics.tap()
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(theme.text(.body, weight: .bold))
                    .foregroundStyle(Color.readableSecondary)
                    // Das Kreuz wächst nur so weit, wie es in den Kreis passt.
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .frame(width: 44, height: 44)
                    .background(.thinMaterial, in: Circle())
            }
            .padding(.leading, 16)
            .padding(.top, 8)
            .accessibilityLabel(L("common.close"))
        }
        .screenBackground()
        .task { await purchases.loadProducts() }
        .task { reminderPromise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(item: $alert) { info in
            Alert(title: Text(info.title), message: Text(info.message), dismissButton: .cancel(Text(L("common.ok"))))
        }
    }

    /// Nur für Bildschirmfotos (`-shotPaywallScroll middle|end`, größte Schrift): Seite beginnt weiter unten. Ohne das
    /// Startargument `nil`, also wie immer oben.
    static func shotAnchor(_ raw: String?) -> UnitPoint? {
        switch raw {
        case "middle": return .center
        case "end": return .bottom
        default: return nil
        }
    }

    // MARK: Kopf

    private var hero: some View {
        VStack(spacing: 12) {
            Image(systemName: content.symbol)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(theme.onAccent)
                .frame(width: 76, height: 76)
                .background(theme.gradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: theme.accent.opacity(0.35), radius: 18, y: 8)
            headlineTexts
        }
    }

    private var headlineTexts: some View {
        VStack(spacing: 10) {
            headlineText
                .multilineTextAlignment(isBrief ? .leading : .center)
                .frame(maxWidth: isBrief ? .infinity : nil, alignment: isBrief ? .leading : .center)
            // Mit Kacheln steht der Satz an der Stelle der Vorteile.
            if let subheadline = content.subheadline, !usesTiles {
                Text(subheadline)
                    .font(theme.font(.body))
                    .foregroundStyle(Color.readableSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Mit Kacheln und Bild: in einer Zeile, wenn sie dort noch groß genug steht; der Platz geht an das Bild.
    @ViewBuilder private var headlineText: some View {
        let full = Text(content.headline).font(theme.heading(.title)).fixedSize(horizontal: false, vertical: true)
        if usesTiles, !dynamicTypeSize.isAccessibilitySize {
            ViewThatFits(in: .horizontal) {
                Text(content.headline).font(theme.heading(.title)).lineLimit(1)
                Text(content.headline).font(.system(size: 26, weight: .bold)).lineLimit(1).dynamicTypeSize(.large)
                full
            }
        } else {
            full
        }
    }

    // MARK: Ruhiger Aufbau

    /// Kleines Zeichen in der Akzentfarbe, Überschrift, sonst nichts.
    private var calmTop: some View {
        VStack(spacing: 16) {
            if let hero = paywallHero {
                hero.accessibilityHidden(true)
            } else if !content.symbol.isEmpty {
                Image(systemName: content.symbol)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
            }
            headlineTexts
            if !content.bars.isEmpty { comparisonBars }
        }
        .padding(.top, -12)
    }

    /// Kopf mit Kacheln bei großer Schrift: frei unter dem Schließen-Knopf; ab den Bedienungshilfe-Größen ohne Bild,
    /// damit der Preis im ersten Bild steht.
    private var tilesTop: some View {
        VStack(spacing: 16) {
            if let hero = paywallHero, !dynamicTypeSize.isAccessibilitySize {
                hero.frame(height: 140).accessibilityHidden(true)
            }
            headlineTexts
        }
        .padding(.top, 4)
    }

    /// Zwei oder mehr Balken (12 pt) mit Beschriftung und Betrag.
    private var comparisonBars: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(content.bars) { bar in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(bar.label).font(theme.font(.subheadline)).foregroundStyle(Color.readableSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Text(bar.value).font(theme.font(.subheadline, weight: .semibold)).monospacedDigit()
                    }
                    GeometryReader { geo in
                        Capsule().fill(bar.highlighted ? theme.accent : Color.readableSecondary.opacity(0.35))
                            .frame(width: max(geo.size.width * CGFloat(bar.fraction), 12), height: 12)
                    }
                    .frame(height: 12)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Vorteile als schlichte Zeilen mit Trennlinien, wie eine Liste in den iPhone-Einstellungen.
    private var calmBenefits: some View {
        VStack(spacing: 0) {
            ForEach(Array(content.benefits.enumerated()), id: \.element.id) { index, benefit in
                if index > 0 { Divider().padding(.leading, 44) }
                HStack(spacing: 14) {
                    Image(systemName: benefit.systemImage)
                        .font(theme.text(.body, weight: .medium))
                        .foregroundStyle(theme.accent)
                        .frame(width: 30)
                    Text(benefit.text)
                        .font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 12)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .cardSurface()
    }

    // MARK: Kurzfassung auf einer Seite

    /// Kurzfassung mit eigenem Bild in üblicher Schrift; sonst rollt alles in der Reihenfolge von `briefParts`.
    private var isBriefPage: Bool { isBrief && !scrollsPurchaseArea && paywallHero != nil && content.bars.isEmpty }

    static let briefGap: CGFloat = 14
    /// Kleinstes und größtes Bild über der Überschrift.
    static let briefHeroRange: ClosedRange<CGFloat> = 88...171
    /// Größtes Bild im Aufbau mit Kacheln.
    static let tilesHeroMax: CGFloat = 250

    /// Aufteilung der ersten Seite: Preise und Bedingungen sind ohne Rollen ganz zu lesen, das Bild nimmt den Rest.
    struct BriefFit: Equatable {
        /// Höhe des Bildes; 0 = kein Bild.
        var hero: CGFloat
        /// Für die Vorteile ist vor den Preisen kein Platz: sie folgen darunter.
        var priceFirst: Bool
        /// Auch die Hinweise am Ende passen; nichts rollt unter der Kaufleiste durch.
        var showsAll: Bool
        /// Abstand über dem ersten Teil (ohne Bild unter dem Schließen-Knopf).
        var top: CGFloat { hero > 0 ? 8 : 56 }
    }

    static func briefFit(room: CGFloat, head: CGFloat, benefits: CGFloat, offer: CGFloat, notes: CGFloat,
                         heroMax: CGFloat = 171) -> BriefFit {
        guard room > 0, offer > 0 else { return BriefFit(hero: 0, priceFirst: false, showsAll: true) }
        let gap: CGFloat = briefGap
        let main: CGFloat = head + gap + benefits + gap + offer
        /// Was für das Bild samt Abstand bleibt, wenn darunter `content` und ein Abstand zur Leiste stehen.
        func hero(_ content: CGFloat) -> CGFloat {
            let free: CGFloat = room - 8 - gap - content - gap
            return free >= briefHeroRange.lowerBound ? min(free, heroMax) : 0
        }
        let whole: CGFloat = hero(main + gap + notes)
        if whole > 0 { return BriefFit(hero: whole, priceFirst: false, showsAll: true) }
        let first: CGFloat = hero(main)
        if first > 0 { return BriefFit(hero: first, priceFirst: false, showsAll: false) }
        if 56 + main + gap <= room {
            return BriefFit(hero: 0, priceFirst: false, showsAll: 56 + main + gap + notes + gap <= room)
        }
        return BriefFit(hero: hero(head + gap + offer), priceFirst: true, showsAll: false)
    }

    private var currentBriefFit: BriefFit {
        Self.briefFit(room: briefRoom, head: briefHeadHeight, benefits: briefBenefitsHeight, offer: briefOfferHeight,
                      notes: briefNotesHeight, heroMax: usesTiles ? Self.tilesHeroMax : Self.briefHeroRange.upperBound)
    }

    private var briefPage: some View {
        let fit: BriefFit = currentBriefFit
        return VStack(spacing: Self.briefGap) {
            VStack(spacing: Self.briefGap) {
                if fit.hero > 0, let hero = paywallHero {
                    hero.frame(height: fit.hero).accessibilityHidden(true)
                }
                headlineTexts.onHeight { briefHeadHeight = $0 }
                if !fit.priceFirst { measuredBriefBenefits }
                VStack(spacing: Self.briefGap) {
                    briefPlans
                    briefTerms
                }
                .onHeight { briefOfferHeight = $0 }
            }
            // Was nicht mehr passt, beginnt erst unter der Kaufleiste: keine Zeile wird durchgeschnitten.
            .frame(minHeight: fit.showsAll ? nil : max(briefRoom - fit.top, 0), alignment: .top)
            if fit.priceFirst { measuredBriefBenefits }
            briefNotes.onHeight { briefNotesHeight = $0 }
        }
        .padding(.top, fit.top)
    }

    private var measuredBriefBenefits: some View { briefBenefits.onHeight { briefBenefitsHeight = $0 } }

    /// Teile der Kurzfassung unter dem Kopf.
    enum BriefPart: Hashable { case benefits, plans, terms, notes }

    /// Reihenfolge der Kurzfassung. Die Bedingungen des Abos stehen immer direkt unter den Preisen; bei großer Schrift
    /// kommen beide vor den Vorteilen, damit niemand kauft, ohne an Testende und Verlängerung vorbeizukommen.
    static func briefParts(largeType: Bool) -> [BriefPart] {
        largeType ? [.plans, .terms, .benefits, .notes] : [.benefits, .plans, .terms, .notes]
    }

    private var isBrief: Bool { theme.layout.paywall == .calm && content.calmBrief }

    @ViewBuilder private func briefPart(_ part: BriefPart) -> some View {
        switch part {
        case .benefits: briefBenefits
        case .plans: briefPlans
        case .terms: briefTerms
        case .notes: briefNotes
        }
    }

    private var usesTiles: Bool { isBrief && content.calmTiles }

    @ViewBuilder private var briefPlans: some View {
        if usesTiles, !offers.isEmpty, !dynamicTypeSize.isAccessibilitySize {
            HStack(alignment: .top, spacing: 11) {
                ForEach(offers) { offer in
                    PlanChoiceTile(offer: offer, selected: offer.id == selected?.id) {
                        Haptics.tick()
                        selectedID = offer.id
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        } else {
            plans(sideBySide: false)
        }
    }

    /// Bedingungen des gewählten Abos. Mit Kacheln und Gratis-Test: der Weg mit Datum und Betrag, dann Verlängerung und
    /// Kündigen; sonst der bisherige Absatz.
    @ViewBuilder private var briefTerms: some View {
        if usesTiles, let selected, selected.trialDays > 0, !selected.isOneTime {
            VStack(spacing: Self.briefGap) {
                TrialPath(steps: trialSteps(for: selected))
                Text((showsSamplePrices ? L("paywall.fine.sample") + " " : "") + L("paywall.renews"))
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
        } else {
            finePrintText
        }
    }

    private func trialSteps(for offer: PlanOffer) -> [TrialPath.Step] {
        TrialPath.steps(price: offer.price, freePrice: offer.freePrice, trialDays: offer.trialDays,
                        promise: reminderPromise, today: CoreClock.now)
    }

    /// Kurzfassung: die ersten drei Vorteile mit einem schlichten Haken, ohne Karte und ohne Trennlinien.
    @ViewBuilder private var briefBenefits: some View {
        if usesTiles, let subheadline = content.subheadline {
            Text(subheadline)
                .font(theme.font(.subheadline))
                .foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            benefitLines
        }
    }

    private var benefitLines: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(content.benefits.prefix(3))) { benefit in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "checkmark")
                        .font(theme.text(.footnote, weight: .bold))
                        .foregroundStyle(theme.accent)
                        .accessibilityHidden(true)
                    Text(benefit.text)
                        .font(theme.font(.subheadline))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    /// Kurzfassung: nur, was nicht schon unter den Preisen steht: die Erinnerung vor Testende und was gratis bleibt.
    private var briefNotes: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Mit Kacheln steht die Erinnerung im Weg des Gratis-Tests und `freeNote` unter dem Kaufknopf.
            if let reminderText, !usesTiles { briefNote(reminderText) }
            if let freeNote = content.freeNote {
                if !usesTiles || scrollsPurchaseArea { briefNote(freeNote) }
            } else if core.gate.freeScans > 0 {
                briefNote(L("paywall.calm.free", core.gate.freeScans))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func briefNote(_ text: String) -> some View {
        Text(text)
            .font(theme.font(.footnote))
            .foregroundStyle(Color.readableSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Die zwei Sätze, die Vertrauen schaffen: wann zum ersten Mal abgebucht wird und was gratis bleibt.
    private var calmFacts: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let selected, selected.trialDays > 0, !selected.isOneTime {
                calmFact("calendar", L("paywall.calm.charge", selected.trialDays, CoreText.longDate(chargeDay(for: selected))))
                if let reminderText { calmFact("bell", reminderText) }
            }
            if let freeNote = content.freeNote {
                calmFact("gift", freeNote)
            } else if core.gate.freeScans > 0 {
                calmFact("gift", L("paywall.calm.free", core.gate.freeScans))
            }
            calmFact("xmark.circle", L("paywall.calm.cancel"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func calmFact(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol)
                .font(theme.text(.footnote, weight: .semibold))
                .foregroundStyle(Color.readableSecondary)
                .frame(width: 20)
            Text(text)
                .font(theme.font(.footnote))
                .foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
        }
    }

    private func chargeDay(for offer: PlanOffer) -> Date {
        let today = CoreClock.now
        return Calendar.current.date(byAdding: .day, value: offer.trialDays, to: today) ?? today
    }

    @ViewBuilder
    private var spotlightTop: some View {
        switch theme.buttonShape {
        case .capsule: spotlightHeader
        case .rounded: spotlightMedallion
        case .block: spotlightBand
        }
    }

    /// Rundes Zeichen mit zwei zarten Ringen.
    private var spotlightMedallion: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle().fill(theme.accent.opacity(0.10)).frame(width: 152, height: 152)
                Circle().fill(theme.accent.opacity(0.18)).frame(width: 114, height: 114)
                Image(systemName: content.symbol)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 80, height: 80)
                    .background(theme.actionFill, in: Circle())
            }
            .padding(.top, 44)
            headlineTexts
        }
    }

    /// Sachlicher Kopf: kleines Zeichen, Linie, Überschrift linksbündig.
    private var spotlightBand: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: content.symbol)
                    .font(theme.text(.title2, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 52, height: 52)
                    .background(theme.actionFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                Rectangle().fill(theme.accent).frame(height: 4)
            }
            Text(content.headline)
                .font(theme.heading(.title))
                .fixedSize(horizontal: false, vertical: true)
            if let subheadline = content.subheadline {
                Text(subheadline)
                    .font(theme.font(.body))
                    .foregroundStyle(Color.readableSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 64)
    }

    private var spotlightHeader: some View {
        VStack(spacing: 18) {
            ZStack {
                theme.gradient
                Image(systemName: content.symbol)
                    .font(.system(size: 150, weight: .bold))
                    .foregroundStyle(theme.onAccent.opacity(0.14))
                    .rotationEffect(.degrees(-14))
                    .offset(x: 90, y: 30)
                Image(systemName: content.symbol)
                    .font(.system(size: 52, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .padding(.top, 36)
            }
            .frame(height: 190)
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .padding(.horizontal, -8)
            .padding(.top, 4)
            headlineTexts
        }
    }

    // MARK: Vorteile

    private var benefitList: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(content.benefits) { benefit in
                HStack(spacing: 14) {
                    Image(systemName: benefit.systemImage)
                        .font(theme.text(.headline))
                        .foregroundStyle(theme.accent)
                        .frame(width: 34, height: 34)
                        .background(theme.accent.opacity(0.12), in: Circle())
                    Text(benefit.text).font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var benefitTiles: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(content.benefits) { benefit in
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: benefit.systemImage)
                        .font(theme.text(.title3, weight: .semibold))
                        .foregroundStyle(theme.accent)
                    Text(benefit.text)
                        .font(theme.font(.subheadline, weight: .medium))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
                .cardSurface()
            }
        }
    }

    private var comparisonTable: some View {
        Card(padding: 0) {
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Text(L("paywall.col.free"))
                        .font(theme.font(.caption, weight: .semibold))
                        .foregroundStyle(Color.readableSecondary)
                        .frame(width: 62)
                    Text(L("paywall.col.premium"))
                        .font(theme.font(.caption, weight: .bold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 70)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                ForEach(content.benefits) { benefit in
                    Divider().padding(.leading, 16)
                    HStack(spacing: 10) {
                        Image(systemName: benefit.systemImage)
                            .font(theme.text(.subheadline, weight: .semibold))
                            .foregroundStyle(theme.accent)
                            .frame(width: 24)
                        Text(benefit.text)
                            .font(theme.font(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 4)
                        Group {
                            if let freeValue = benefit.freeValue {
                                Text(freeValue).font(theme.font(.subheadline, weight: .semibold))
                            } else {
                                Image(systemName: "minus").font(theme.text(.subheadline))
                            }
                        }
                        .foregroundStyle(Color.readableSecondary)
                        .frame(width: 62)
                        Group {
                            if let premiumValue = benefit.premiumValue {
                                Text(premiumValue).font(theme.font(.headline, weight: .bold))
                            } else {
                                Image(systemName: "checkmark.circle.fill").font(theme.text(.title3))
                            }
                        }
                        .foregroundStyle(theme.accent)
                        .frame(width: 70)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    @ViewBuilder private var trialNote: some View {
        if let reminderText {
            Label(reminderText, systemImage: "bell.badge")
                .font(theme.font(.footnote))
                .foregroundStyle(Color.readableSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Abos

    @ViewBuilder
    private func plans(sideBySide: Bool) -> some View {
        if offers.isEmpty {
            VStack(spacing: 12) {
                if purchases.isLoading {
                    ProgressView().padding()
                } else {
                    Text(L("paywall.unavailable"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(Color.readableSecondary)
                        .multilineTextAlignment(.center)
                    Button(L("common.retry")) { Task { await purchases.reloadProducts() } }
                        .buttonStyle(.secondary)
                    if purchases.canUseDeveloperUnlock {
                        Button(L("paywall.devUnlock")) {
                            purchases.setDeveloperUnlock(true)
                        }
                        .font(theme.text(.footnote))
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } else if sideBySide && !dynamicTypeSize.isAccessibilitySize {
            HStack(alignment: .top, spacing: 10) {
                ForEach(offers) { offer in
                    PlanTile(offer: offer, selected: offer.id == selected?.id) {
                        Haptics.tick()
                        selectedID = offer.id
                    }
                }
            }
        } else {
            VStack(spacing: 10) {
                ForEach(offers) { offer in
                    PlanRow(offer: offer, selected: offer.id == selected?.id, showsTrial: !content.calmBrief) {
                        Haptics.tick()
                        selectedID = offer.id
                    }
                }
            }
        }
    }

    /// Kaufbereich bei üblicher Schrift: Knopf, Kleingedrucktes und Verweise fest am unteren Rand.
    private var bottomBar: some View {
        VStack(spacing: 10) {
            buyButton
            if !isBrief { finePrintText }
            if usesTiles, let freeNote = content.freeNote {
                briefNote(freeNote).multilineTextAlignment(.center)
            }
            linksRow
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .readableWidth()
        // Undurchsichtig: Schrift auf der Leiste liegt nie über durchscheinendem Inhalt (Kontrast immer gleich).
        .background(theme.page ?? Self.barBackground)
        // Kurzfassung: Linie nur, solange darunter Inhalt durchrollt.
        .overlay(alignment: .top) { if !isBriefPage || !currentBriefFit.showsAll { Divider() } }
    }

    /// Kaufbereich bei großer Schrift: Nur der Knopf bleibt fest und sichtbar, in begrenzter Größe, damit er die Tarife
    /// nicht verdeckt. Kleingedrucktes und Verweise stehen dann am Ende des Scrollbereichs (Kurzfassung: die Bedingungen
    /// schon unter den Preisen).
    private var compactBuyBar: some View {
        buyButton
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 22)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .readableWidth()
            .background(theme.page ?? Self.barBackground)
            .overlay(alignment: .top) { Divider() }
    }

    /// Fläche der festen Kaufleiste unten: undurchsichtig (Bedienhilfen-Audit: Text auf `.bar` über Inhalt zu schwach).
    static var barBackground: Color { Color(uiColor: .systemBackground) }

    private var buyButton: some View {
        Button {
            Task { await buy() }
        } label: {
            if isPurchasing {
                ProgressView().tint(theme.onAccent)
            } else {
                // Der Preis steht direkt auf dem Kauf-Knopf.
                VStack(alignment: theme.buttonArrow ? .leading : .center, spacing: 2) {
                    Text(ctaTitle)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                    if let selected {
                        Text(selected.isOneTime
                             ? L("paywall.cta.once", selected.price)
                             : L(selectedTrialDays > 0 ? "paywall.cta.then" : "paywall.cta.price", selected.price, selected.period))
                            .font(theme.font(.caption, weight: .medium))
                            .opacity(0.9)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                    }
                }
                .multilineTextAlignment(theme.buttonArrow ? .leading : .center)
                .padding(.vertical, 6)
            }
        }
        .buttonStyle(.primary)
        .disabled(selected == nil || isPurchasing)
    }

    /// Bedingungen des gewählten Abos: Testdauer, erste Abbuchung, Preis, Verlängerung.
    @ViewBuilder private var finePrintText: some View {
        if let selected {
            Text(showsSamplePrices ? L("paywall.fine.sample") + " " + finePrint(for: selected) : finePrint(for: selected))
                .font(theme.text(isBrief ? .subheadline : .caption))
                .foregroundStyle(Color.readableSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var linksRow: some View {
        // Passen die drei Verweise nicht in eine Zeile, stehen sie untereinander (kein Umbruch mitten im Wort).
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { footerLinks }
            VStack(spacing: 10) { footerLinks }
        }
        .font(theme.text(.caption, weight: .medium))
        .foregroundStyle(Color.readableSecondary)
    }

    @ViewBuilder private var footerLinks: some View {
        // Jeder Verweis mindestens 44 Punkt hoch und breit (Tippfläche), der Text bleibt klein.
        Button { Task { await restore() } } label: { footerLabel(L("paywall.restore")) }
            .disabled(isRestoring)
        Button { openURL(core.config.legal.terms) } label: { footerLabel(L("paywall.terms")) }
        Button { openURL(core.config.legal.privacy) } label: { footerLabel(L("paywall.privacy")) }
    }

    private func footerLabel(_ title: String) -> some View {
        Text(title)
            .lineLimit(1)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .accessibilityLabel(title)
    }

    private var ctaTitle: String {
        if selected?.isOneTime == true { return L("paywall.cta.buy") }
        return selectedTrialDays > 0 ? L("paywall.cta.trial", selectedTrialDays) : L("paywall.cta.start")
    }

    private func finePrint(for offer: PlanOffer) -> String {
        if let oneTime = offer.oneTime {
            switch oneTime {
            case .lifetime: return L("paywall.fine.lifetime", offer.price)
            case .pass(let days): return L("paywall.fine.pass", offer.price, days)
            case .pack(let scans): return L("paywall.fine.pack", offer.price, scans)
            }
        }
        if offer.trialDays > 0 {
            let today = CoreClock.now
            let chargeDay = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: today) ?? today
            return L("paywall.fine.trialDate", offer.trialDays, CoreText.longDate(chargeDay),
                     offer.price, offer.period)
        }
        return L("paywall.fine.plain", offer.price, offer.period)
    }

    private func buy() async {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard let offer = selected, let product = offer.product else { return }
        let trial = offer.trialDays
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if trial > 0 {
                    await Reminders.scheduleTrialReminder(trialDays: trial, appName: core.config.displayName)
                }
                onClose()
            case .pending:
                alert = AlertInfo(title: L("paywall.pending.title"), message: L("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            alert = AlertInfo(title: L("paywall.error.title"), message: error.localizedDescription)
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        switch await purchases.restorePurchases() {
        case .restored: Haptics.success()
        case .cancelled: break
        case .unreachable: alert = AlertInfo(title: L("paywall.error.title"), message: L("paywall.restore.unreachable"))
        case .notFound: alert = AlertInfo(title: L("paywall.restore.none.title"), message: L("paywall.restore.none.message"))
        }
    }
}

/// Ein Abo, so wie es auf der Bezahlseite steht. Kommt von Apple (`product`) oder ist, nur für
/// automatische Bildschirmfotos, ein Beispiel ohne Kaufmöglichkeit.
struct PlanOffer: Identifiable {
    /// Kleines Schild am Angebot. Nur gesetzt, wenn die Aussage nachgerechnet stimmt.
    var badge: String?
    let id: String
    let title: String
    /// Betrag, den Apple abbucht, fertig formatiert.
    let price: String
    /// "Jahr", "Monat", "Woche".
    let period: String
    /// Nur beim Jahresabo: Preis auf eine Woche umgerechnet, zum Vergleichen.
    let weeklyEquivalent: String?
    let trialDays: Int
    let isYearly: Bool
    let product: Product?
    /// Gesetzt bei Käufen ohne Verlängerung.
    let oneTime: OneTime?

    /// Kauf ohne Verlängerung.
    enum OneTime: Equatable {
        /// Einmal kaufen, für immer nutzen.
        case lifetime
        /// Zugang für eine feste Zahl Tage, endet von selbst.
        case pass(days: Int)
        /// Feste Zahl Auswertungen.
        case pack(scans: Int)
    }

    var isOneTime: Bool { oneTime != nil }
    /// „0 €“ in der Währung des Angebots (Apple), beim Beispiel in Euro.
    var freePrice: String {
        if let product { return Decimal(0).formatted(product.priceFormatStyle.precision(.fractionLength(0))) }
        return Decimal(0).formatted(.currency(code: "EUR").precision(.fractionLength(0)))
    }
    /// Zeile unter dem Preis: "pro Jahr" oder "einmalig".
    var priceNote: String { isOneTime ? L("plan.once") : L("plan.per", period) }
    /// Kurze Erklärung unter dem Titel bei Käufen ohne Verlängerung.
    var detail: String? {
        switch oneTime {
        case .some(.lifetime): return L("plan.lifetime.detail")
        case .some(.pass): return L("plan.pass.detail")
        case .some(.pack): return L("plan.pack.detail")
        case .none: return nil
        }
    }

    init(oneTime: OneTime, id: String, price: String, product: Product?) {
        self.id = id
        switch oneTime {
        case .lifetime: title = L("plan.lifetime")
        case .pass(let days): title = L("plan.pass", days)
        case .pack(let scans): title = L("plan.pack", scans)
        }
        self.price = price
        period = ""
        weeklyEquivalent = nil
        trialDays = 0
        isYearly = false
        self.product = product
        self.oneTime = oneTime
    }

    init(product: Product, isYearly: Bool, trialDays: Int) {
        oneTime = nil
        id = product.id
        title = Self.title(product)
        price = product.textPrice
        period = Self.periodName(product)
        weeklyEquivalent = isYearly ? Self.weeklyEquivalent(product) : nil
        self.trialDays = trialDays
        self.isYearly = isYearly
        self.product = product
    }

    init(id: String, title: String, price: String, period: String, weeklyEquivalent: String?, trialDays: Int, isYearly: Bool) {
        self.id = id
        self.title = title
        self.price = price
        self.period = period
        self.weeklyEquivalent = weeklyEquivalent
        self.trialDays = trialDays
        self.isYearly = isYearly
        self.product = nil
        self.oneTime = nil
    }

    static func periodName(_ product: Product) -> String {
        guard let period = product.subscription?.subscriptionPeriod else { return "" }
        switch period.unit {
        case .year: return L("period.year")
        case .month: return L("period.month")
        case .week: return L("period.week")
        case .day: return L("period.day")
        @unknown default: return ""
        }
    }

    static func title(_ product: Product) -> String {
        guard let unit = product.subscription?.subscriptionPeriod.unit else { return product.displayName }
        switch unit {
        case .year: return L("plan.yearly")
        case .month: return L("plan.monthly")
        case .week: return L("plan.weekly")
        default: return product.displayName
        }
    }

    /// Jahrespreis auf eine Woche umgerechnet, zum Vergleichen.
    static func weeklyEquivalent(_ product: Product) -> String {
        Money.store(product.price / 52, style: product.priceFormatStyle)
    }

    static func yearlyIsCheaperPerMonth(yearly: Decimal, monthly: Decimal) -> Bool {
        yearly > 0 && monthly > 0 && yearly / 12 < monthly
    }

    /// Text des Schilds am Jahresabo: Monatspreis in Zahlen, wenn die App einen Satz dafür mitgibt.
    static func yearlyBadge(perMonth: String, format: String?) -> String {
        guard let format, format.contains("%@") else { return L("plan.cheaperPerMonth") }
        return format.replacingOccurrences(of: "%@", with: perMonth)
    }

    /// Beispielpreise für Bildschirmfotos: dieselben Abo-Arten, die die App anbietet.
    static func samples(for config: SubscriptionConfig, monthlyPriceFormat: String? = nil) -> [PlanOffer] {
        func money(_ amount: Double) -> String {
            amount.formatted(.currency(code: "EUR").locale(TextLanguage.numbers))
        }
        var result: [PlanOffer] = []
        if !config.yearlyID.isEmpty {
            result.append(PlanOffer(
                id: config.yearlyID, title: L("plan.yearly"), price: money(config.sampleYearlyPrice), period: L("period.year"),
                weeklyEquivalent: money(config.sampleYearlyPrice / 52), trialDays: max(config.trialDays, 0), isYearly: true
            ))
        }
        if let monthly = config.monthlyID {
            result.append(PlanOffer(id: monthly, title: L("plan.monthly"), price: money(config.sampleMonthlyPrice), period: L("period.month"),
                                    weeklyEquivalent: nil, trialDays: 0, isYearly: false))
            if let index = result.firstIndex(where: { $0.isYearly }),
               yearlyIsCheaperPerMonth(yearly: Decimal(config.sampleYearlyPrice), monthly: Decimal(config.sampleMonthlyPrice)) {
                result[index].badge = yearlyBadge(perMonth: money(config.sampleYearlyPrice / 12), format: monthlyPriceFormat)
            }
        }
        var oneTime: [PlanOffer] = []
        if let id = config.oneTime.passID {
            oneTime.append(PlanOffer(oneTime: .pass(days: config.oneTime.passDays), id: id, price: money(6.99), product: nil))
        }
        if let id = config.oneTime.packID {
            oneTime.append(PlanOffer(oneTime: .pack(scans: config.oneTime.packScans), id: id, price: money(4.99), product: nil))
        }
        if let id = config.oneTime.lifetimeID {
            oneTime.append(PlanOffer(oneTime: .lifetime, id: id, price: money(19.99), product: nil))
        }
        return config.oneTime.listedFirst ? oneTime + result : result + oneTime
    }
}

struct PlanRow: View {
    @Environment(\.theme) private var theme
    let offer: PlanOffer
    let selected: Bool
    /// `false`: der Gratis-Test steht schon auf dem Knopf und wird hier nicht wiederholt.
    var showsTrial: Bool = true
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private var isYearly: Bool { offer.isYearly }
    private var trialDays: Int { offer.trialDays }
    /// Bei sehr großer Schrift steht der Preis unter dem Namen statt daneben, sonst bricht er Zeichen für Zeichen um.
    private var stacksPrice: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        Button(action: action) {
            HStack(alignment: stacksPrice ? .top : .center, spacing: 14) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(theme.text(.title2))
                    .foregroundStyle(selected ? theme.accent : Color.readableSecondary)
                VStack(alignment: .leading, spacing: 3) {
                    if stacksPrice {
                        Text(offer.title).font(theme.font(.headline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        badge.padding(.vertical, 3)
                        // Preis und Zeitraum dürfen umbrechen, aber nie abgeschnitten werden („29,99 € pro Jahr").
                        (Text(offer.price).font(theme.font(.headline, weight: .bold)).monospacedDigit()
                            + Text(" ")
                            + Text(offer.priceNote).font(theme.text(.subheadline)).foregroundColor(Color.readableSecondary))
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        // Passt das Abzeichen nicht ungekürzt neben den Titel (größere Schrift), rutscht es darunter.
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 8) {
                                Text(offer.title).font(theme.font(.headline, weight: .semibold))
                                    .lineLimit(1)
                                badge.fixedSize()
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(offer.title).font(theme.font(.headline, weight: .semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                badge
                            }
                        }
                    }
                    if trialDays > 0, showsTrial {
                        Text(L("plan.trialNote", trialDays)).font(theme.text(.subheadline)).foregroundStyle(theme.accentInk ?? theme.accent)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if showsTrial, let perWeek = offer.weeklyEquivalent {
                        Text(L("plan.perWeek", perWeek)).font(theme.text(.subheadline)).foregroundStyle(Color.readableSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if let detail = offer.detail {
                        Text(detail).font(theme.text(.subheadline)).foregroundStyle(Color.readableSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                if !stacksPrice {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(offer.price).font(theme.font(.headline, weight: .bold)).monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text(offer.priceNote).font(theme.text(.caption)).foregroundStyle(Color.readableSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .fixedSize(horizontal: true, vertical: false)
                    .layoutPriority(1)
                }
            }
            .foregroundStyle(.primary)
            .padding(16)
            .cardSurface(selected: selected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder private var badge: some View {
        if let badge = offer.badge {
            Text(badge)
                .lineLimit(stacksPrice ? 2 : 1)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .font(theme.text(.caption2, weight: .bold))
                .foregroundStyle(theme.onAccent)
                .padding(.horizontal, stacksPrice ? 12 : 8)
                .padding(.vertical, 3)
                .background(theme.actionFill, in: RoundedRectangle(cornerRadius: stacksPrice ? 12 : 100, style: .continuous))
        }
    }
}

/// Abo als hohe Kachel (für die Variante mit Abos nebeneinander).
struct PlanTile: View {
    @Environment(\.theme) private var theme
    let offer: PlanOffer
    let selected: Bool
    let action: () -> Void

    private var isYearly: Bool { offer.isYearly }
    private var trialDays: Int { offer.trialDays }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(offer.badge ?? " ")
                    .font(theme.text(.caption2, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(offer.badge != nil ? theme.actionFill : AnyShapeStyle(Color.clear), in: Capsule())
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(offer.title)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(offer.price)
                    .font(theme.font(.title3, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(offer.priceNote)
                    .font(theme.text(.caption))
                    .foregroundStyle(Color.readableSecondary)
                Text(trialDays > 0 ? L("plan.trialShort", trialDays) : " ")
                    .font(theme.text(.caption2, weight: .semibold))
                    .foregroundStyle(theme.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 6)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .cardSurface(selected: selected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Abo als Kachel mit Wahlkreis: Name, Preis mit Zeitraum, eine Zeile dazu. Zwei stehen gleich hoch nebeneinander.
struct PlanChoiceTile: View {
    @Environment(\.theme) private var theme
    let offer: PlanOffer
    let selected: Bool
    let action: () -> Void

    /// Dritte Zeile: beim Jahr der umgerechnete Monatspreis, beim Monat die kurze Bindung.
    static func note(for offer: PlanOffer) -> String? {
        if let badge = offer.badge { return badge }
        if let detail = offer.detail { return detail }
        return offer.period == L("period.month") ? L("plan.monthly.note") : nil
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(offer.title)
                        .font(theme.font(.headline, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(theme.text(.title3))
                        .foregroundStyle(selected ? theme.accent : Color.readableSecondary)
                        .accessibilityHidden(true)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 5) { priceTexts }
                    VStack(alignment: .leading, spacing: 0) { priceTexts }
                }
                if let note = Self.note(for: offer) {
                    Text(note)
                        .font(theme.font(.footnote))
                        .foregroundStyle(Color.readableSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .foregroundStyle(.primary)
            .multilineTextAlignment(.leading)
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 92, maxHeight: .infinity, alignment: .topLeading)
            .cardSurface(selected: selected)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder private var priceTexts: some View {
        Text(offer.price)
            .font(theme.font(.title3, weight: .medium))
            .monospacedDigit()
            .lineLimit(1)
        Text(offer.priceNote)
            .font(theme.font(.footnote))
            .foregroundStyle(Color.readableSecondary)
            .lineLimit(1)
    }
}

/// Der Gratis-Test als Weg mit Datum: heute, Erinnerung (nur wenn sie kommen kann), erste Abbuchung mit Betrag.
struct TrialPath: View {
    struct Step: Equatable {
        let title: String
        let detail: String
    }

    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let steps: [Step]

    static func steps(price: String, freePrice: String, trialDays: Int, promise: Reminders.Promise, today: Date,
                      calendar: Calendar = .current) -> [Step] {
        func date(_ days: Int) -> String {
            let day = calendar.date(byAdding: .day, value: days, to: today) ?? today
            return CoreText.dayAndMonth(day)
        }
        var steps: [Step] = [Step(title: L("trial.path.today"), detail: freePrice)]
        if trialDays > 1, promise != .none {
            steps.append(Step(title: date(Reminders.trialReminderDay(trialDays: trialDays)),
                              detail: L(promise == .sure ? "trial.path.reminder" : "trial.path.reminder.ask")))
        }
        steps.append(Step(title: date(trialDays), detail: L("trial.path.charge", price)))
        return steps
    }

    var body: some View {
        if dynamicTypeSize >= .xxLarge {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        dot(filled: index == 0)
                        texts(step)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    VStack(alignment: .leading, spacing: 7) {
                        ZStack(alignment: .leading) {
                            if index < steps.count - 1 {
                                Rectangle().fill(Color.readableSecondary.opacity(0.35)).frame(height: 2)
                            }
                            dot(filled: index == 0)
                        }
                        texts(step).padding(.trailing, 8)
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func dot(filled: Bool) -> some View {
        Circle()
            .fill(filled ? Color.primary : (theme.page ?? PaywallView.barBackground))
            .overlay(Circle().strokeBorder(Color.primary, lineWidth: 2))
            .frame(width: 14, height: 14)
            .accessibilityHidden(true)
    }

    private func texts(_ step: Step) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(step.title).font(theme.font(.subheadline, weight: .semibold))
            Text(step.detail).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// "Heute: alles frei – Tag X: Erinnerung – Tag Y: Abo startet"
struct TrialTimeline: View {
    @Environment(\.theme) private var theme
    let days: Int
    /// Die Zeile zur Erinnerung steht nur da, wenn die Erinnerung auch kommen kann.
    var promise: Reminders.Promise = .sure

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 0) {
                row(icon: "lock.open.fill", title: L("trial.today.title"), detail: L("trial.today.detail"), isFirst: true)
                if days > 1, promise != .none {
                    row(icon: "bell.fill", title: L("trial.reminder.title", Reminders.trialReminderDay(trialDays: days)),
                        detail: L(promise == .sure ? "trial.reminder.detail" : "trial.reminder.detail.ask"))
                }
                row(icon: "star.fill", title: L("trial.start.title", days), detail: L("trial.start.detail"), isLast: true)
            }
        }
    }

    private func row(icon: String, title: String, detail: String, isFirst: Bool = false, isLast: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Image(systemName: icon)
                    .font(theme.text(.footnote, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 32, height: 32)
                    .background(theme.actionFill, in: Circle())
                if !isLast {
                    Rectangle().fill(theme.accent.opacity(0.3)).frame(width: 3).frame(minHeight: 22)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.subheadline, weight: .bold))
                Text(detail).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : 12)
            Spacer(minLength: 0)
        }
    }
}

private extension View {
    /// Meldet die Höhe dieser Ansicht, anfangs und bei jeder Änderung.
    func onHeight(_ report: @escaping (CGFloat) -> Void) -> some View {
        background {
            GeometryReader { area in
                Color.clear.onChange(of: area.size.height, initial: true) { _, new in report(new) }
            }
        }
    }
}
