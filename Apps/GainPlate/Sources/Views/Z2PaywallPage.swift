import StoreKit
import SwiftUI
import PhotoCore

/// GP-0387: Öffnet die Bezahlseite der App. Der Kern zeigt seine eigene Seite über `core.isPaywallPresented`; ihre Farben und
/// Maße sind dort fest. Mit „Kreide und Kobalt“ geht stattdessen `Z2PaywallPage` auf, in jedem anderen Aussehen bleibt der Kern.
@MainActor
@Observable
final class Z2PaywallDoor {
    static let shared = Z2PaywallDoor()
    var isOpen = false

    static var usesOwnPage: Bool { Recipe.chalkCobaltActive() }

    func open(_ core: CoreServices) {
        if Self.usesOwnPage { isOpen = true } else { core.isPaywallPresented = true }
    }

    /// `-showPaywall YES` (Bildschirmfotos) merkt sich der Kern schon beim Anlegen: auf die eigene Seite umlegen.
    func takeOver(_ core: CoreServices) {
        guard Self.usesOwnPage, core.isPaywallPresented else { return }
        core.isPaywallPresented = false
        isOpen = true
    }
}

extension View {
    /// Einmal an der Wurzel der App.
    @MainActor func z2PaywallCover(_ core: CoreServices) -> some View { modifier(Z2PaywallCover(core: core)) }
}

@MainActor private struct Z2PaywallCover: ViewModifier {
    let core: CoreServices
    @Bindable private var door = Z2PaywallDoor.shared

    init(core: CoreServices) { self.core = core }

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $door.isOpen) {
            Z2PaywallPage { door.isOpen = false }
                .environment(core)
        }
        // GP-0388: Verlangt der Kern doch einmal seine eigene Seite, geht die der App auf. Kurz warten, bis die andere zu ist.
        .onChange(of: core.isPaywallPresented) { _, wants in
            guard wants, Z2PaywallDoor.usesOwnPage else { return }
            core.isPaywallPresented = false
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 600_000_000)
                Z2PaywallDoor.shared.isOpen = true
            }
        }
    }
}

/// Dieselbe Seite in einem Blatt, das schon offen ist (Erklärung zu Premium, Texteingabe).
struct Z2PaywallSheet: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core

    var body: some View {
        if Z2PaywallDoor.usesOwnPage {
            Z2PaywallPage(onClose: onClose)
        } else {
            PaywallView(content: core.paywall, onClose: onClose)
        }
    }
}

/// Ein Abo, wie es die Seite zeigt. Preise kommen immer von Apple.
struct Z2PaywallOffer: Identifiable, Equatable {
    let id: String
    let isYearly: Bool
    /// Betrag, den Apple abbucht.
    let price: String
    /// „0 €“ in derselben Währung.
    let freePrice: String
    /// Nur beim Jahresabo, und nur wenn es umgerechnet günstiger ist als der Monat.
    let perMonth: String?
    let trialDays: Int

    var title: String { CoreText.current(isYearly ? "plan.yearly" : "plan.monthly") }
    var period: String { CoreText.current(isYearly ? "period.year" : "period.month") }
    var perPeriod: String { String(format: CoreText.current("plan.per"), period) }
    /// Dritte Zeile der Karte: beim Jahr der Monatspreis, beim Monat die kurze Bindung.
    var note: String? {
        if let perMonth { return T("gp372.pay.perMonth", perMonth) }
        return isYearly ? nil : CoreText.current("plan.monthly.note")
    }
    /// Zweite Zeile des Kaufknopfs: der volle Preis.
    var buttonPrice: String {
        String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, period)
    }
    /// Kurz und fest im Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String { T("paywall.renewsLine", buttonPrice) }
    var buttonTitle: String {
        guard trialDays > 0 else { return CoreText.current("paywall.cta.start") }
        return String(format: CoreText.current("paywall.cta.trial"), trialDays)
    }

    /// Ein Halt auf dem Weg durch den Gratis-Test.
    struct Step: Equatable {
        let title: String
        let detail: String
    }

    /// Heute, Erinnerung (nur wenn sie kommen kann), erste Abbuchung mit Betrag. Leer ohne Gratis-Test.
    func steps(promise: Reminders.Promise, today: Date, calendar: Calendar = .app) -> [Step] {
        guard trialDays > 0 else { return [] }
        func day(_ days: Int) -> String {
            let date: Date = calendar.date(byAdding: .day, value: days, to: today) ?? today
            return date.shown(.dateTime.day().month(.wide).locale(AppLanguage.locale))
        }
        var out: [Step] = [Step(title: CoreText.current("trial.path.today"), detail: freePrice)]
        let reminder: String? = switch promise {
        case .sure: "trial.path.reminder"
        case .ifAllowed: "trial.path.reminder.ask"
        case .none: nil
        }
        if trialDays > 1, let reminder {
            out.append(Step(title: day(Reminders.trialReminderDay(trialDays: trialDays)), detail: CoreText.current(reminder)))
        }
        out.append(Step(title: day(trialDays), detail: String(format: CoreText.current("trial.path.charge"), price)))
        return out
    }
}

/// GP-0387: Bezahlseite. Von oben: Bild, Überschrift, ein Satz zu Freiem und Grenzen, zwei große Preiskarten, der Test als Weg von oben nach
/// unten, ein Absatz Pflichtangaben.
/// Fest unten nur Kaufknopf und die drei Verweise.
struct Z2PaywallPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.paywallHero) private var hero
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .ifAllowed
    @State private var room: CGFloat = 0
    @State private var textHeight: CGFloat = 0
    /// „Gestaltung zum Testen“ (`LookVariant`), nur in Testfassungen. In Bedienungshilfen-Größen ohne Bild wie bisher; die
    /// Pflichtangaben stehen dort ganz am Ende.
    @AppStorage(LookVariant.defaultsKey) private var lookVariant = LookVariant.classic.rawValue
    @Environment(PlanStore.self) private var planStore: PlanStore?
    /// Neue Gestaltung: Uhrzeit und Kopfleiste zusammen.
    @State private var topInset: CGFloat = 0
    /// Nur die Uhrzeit; bis dorthin reicht der Verlauf über dem Foto.
    @State private var clockInset: CGFloat = 0
    /// Das Bild ist hinausgerollt: Die Kopfleiste bekommt einen deckenden Grund.
    @State private var heroIsGone = false
    private var isNewLook: Bool { LookVariant.isBold(lookVariant) }
    /// Mit dem großen Teller.
    private var isBold: Bool { isNewLook && !isLarge }
    /// Niedriger Bildschirm (iPhone SE): enger, damit Tarife und Ablauf ohne Rollen zu sehen sind.
    private var isShort: Bool { UIScreen.main.bounds.height < 700 }
    /// Der Satz zu Freiem und Grenzen steht hinter den Tarifen, sobald die Schrift groß ist.
    private var limitsLast: Bool { isLarge || (isBold && typeSize >= .xxLarge) }
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    struct Notice: Equatable {
        let title: String
        let message: String
    }

    static let heroHeights: ClosedRange<CGFloat> = 130...250
    /// GP-0388: Überschrift und Preiskarten wachsen nur so weit, dass beide Abos auch auf dem kleinsten iPhone (375 × 667) über dem
    /// Kaufknopf stehen. Alles darunter wächst bis zur größten Stufe.
    static let largestPlanType: DynamicTypeSize = .accessibility3

    /// Das Bild nimmt, was die Texte übrig lassen.
    static func heroHeight(room: CGFloat, texts: CGFloat) -> CGFloat {
        guard room > 0, texts > 0 else { return heroHeights.lowerBound }
        return min(max(room - texts, heroHeights.lowerBound), heroHeights.upperBound)
    }

    /// Neue Gestaltung: Das Bild reicht bis unter die Uhrzeit, `room` zählt ab der Oberkante des Bildschirms.
    static let boldHeroHeights: ClosedRange<CGFloat> = 150...424
    static func boldHeroHeight(room: CGFloat, texts: CGFloat) -> CGFloat {
        guard room > 0, texts > 0 else { return boldHeroHeights.lowerBound }
        return min(max(room - texts, boldHeroHeights.lowerBound), boldHeroHeights.upperBound)
    }

    private var heroSpace: CGFloat {
        if isBold { return Self.boldHeroHeight(room: room + topInset, texts: textHeight) }
        return isLarge ? 60 : Self.heroHeight(room: room, texts: textHeight)
    }
    private var scrolls: Bool { heroSpace + textHeight > room + (isBold ? topInset : 0) + 1 }

    var body: some View {
        if isBold {
            // Nur eine Kopfleiste macht Uhrzeit und Akku auf dem Foto weiß; dafür braucht sie einen „sichtbaren“, hier klaren Grund.
            NavigationStack {
                page
                    .z2ClearTop(!heroIsGone)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { barCloseButton } }
                    .toolbarBackground(heroIsGone ? style.background.color : Color.clear, for: .navigationBar)
                    .toolbarBackground(.visible, for: .navigationBar)
                    .toolbarColorScheme(heroIsGone ? nil : .dark, for: .navigationBar)
            }
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { clockInset = geo.safeAreaInsets.top }
                        .onChange(of: geo.safeAreaInsets.top) { _, new in clockInset = new }
                }
            }
        } else {
            page
        }
    }

    private var page: some View {
        ScrollView {
            VStack(spacing: 0) {
                if isBold { boldHero }
                VStack(spacing: 0) {
                    if !isBold { heroArea }
                    texts.z2OnHeight { textHeight = $0 }
                }
                .padding(.horizontal, style.pageMargin)
                .frame(maxWidth: 560)
            }
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(edges: isBold ? .top : [])
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { topInset = geo.safeAreaInsets.top }
                    .onChange(of: geo.safeAreaInsets.top) { _, new in topInset = new }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(shotAnchor)
        .z2OnHeight { room = $0 }
        // GP-0388: Was nicht mehr passt, läuft über dem Fuß weich aus, statt mitten in einer Zeile abzubrechen.
        .overlay(alignment: .bottom) { if scrolls { Z2FootFade(height: 28) } }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .overlay(alignment: .topLeading) { if !isBold { closeButton } }
        .background(style.background.color.ignoresSafeArea())
        .foregroundColor(style.primaryText.color)
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: showsNotice, presenting: notice) { _ in
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: { shown in
            Text(shown.message)
        }
    }

    private var showsNotice: Binding<Bool> {
        Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })
    }

    /// Nur Bildschirmfotos in größter Schrift (`-shotPaywallScroll middle|end`).
    private var shotAnchor: UnitPoint? {
        switch UserDefaults.standard.string(forKey: "shotPaywallScroll") {
        case "middle": return .center
        case "end": return .bottom
        default: return nil
        }
    }

    // MARK: Aufbau

    /// Größte Schrift: kein Bild, nur Platz für den Schließen-Knopf.
    @ViewBuilder private var heroArea: some View {
        if isLarge {
            Color.clear.frame(height: heroSpace)
        } else {
            Group {
                if let hero { hero } else { Color.clear }
            }
            .frame(height: heroSpace)
            .accessibilityHidden(true)
        }
    }

    // MARK: Neue Gestaltung

    /// Im Schutzfall ohne die Zahl, wie das bisherige Bild.
    private var heroShowsNumbers: Bool {
        guard let planStore else { return false }
        return !GateState.current(plan: planStore.plan).numberFree
    }

    /// Der Beispieltag als großer Teller, der oben und an den Seiten hinausragt; auf dem fotografierten Gericht ein weißes Schild
    /// mit seiner Schätzung. Sucherecken und Name zeigen den Weg dorthin: Foto, erkanntes Gericht, Zahl. Die Mitte bleibt frei.
    private var boldHero: some View {
        let height: CGFloat = heroSpace
        let place: Z2BoldPlateLayout.Hero = Z2BoldPlateLayout.hero(bottom: height - style.spacing.l)
        return GeometryReader { area in
            if let day = Z2PaywallHero.bold {
                Z2BoldPlate(plate: day.plate, radius: place.radius, photos: day.photos)
                    .position(x: area.size.width / 2, y: place.centerY)
                let numberY: CGFloat = Z2BoldPlateLayout.numberY(place, topInset: clockInset)
                let finder: Z2BoldPlateLayout.Finder? = Z2BoldPlateLayout.finder(place, numberY: numberY, topInset: clockInset)
                if let finder { heroFinder(finder, middle: area.size.width / 2) }
                if heroShowsNumbers { heroNumber.position(x: area.size.width / 2, y: numberY) }
            }
        }
        .frame(height: height)
        .overlay(alignment: .top) { statusShade }
        .background {
            GeometryReader { geo in
                let isGone: Bool = geo.frame(in: .global).maxY < topInset
                Color.clear.onChange(of: isGone) { _, gone in heroIsGone = gone }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func heroFinder(_ finder: Z2BoldPlateLayout.Finder, middle: CGFloat) -> some View {
        let line = StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round)
        return ZStack {
            if finder.showsCorners {
                Z2FinderCorners(arm: Z2BoldPlateLayout.finderArm)
                    .stroke(Z2BoldTone.photoButton.color, style: line)
                    .shadow(color: Z2BoldTone.foodShade.color.opacity(0.5), radius: 3, x: 0, y: 1)
                    .frame(width: finder.half * 2, height: finder.bottom - finder.top)
                    .position(x: middle, y: (finder.top + finder.bottom) / 2)
            }
            // Reicht die Breite nicht für das ganze Gericht, steht dort nur „Lachs“.
            ViewThatFits(in: .horizontal) {
                heroName(T("gp385.shot.salmon"))
                heroName(T("ing.salmon"))
            }
            .frame(width: finder.nameWidth, height: Z2BoldPlateLayout.heroNameHeight)
            .position(x: middle, y: finder.nameY)
        }
    }

    private func heroName(_ name: String) -> some View {
        HStack(spacing: style.spacing.xs) {
            Image(systemName: "camera.viewfinder")
            Text(verbatim: name).fixedSize()
        }
        .font(.footnote.weight(.semibold))
        .dynamicTypeSize(.large) // 13 pt, Teil des Bildes
        .foregroundColor(Z2BoldTone.ink.color)
        .padding(.horizontal, style.spacing.s)
        .frame(height: Z2BoldPlateLayout.heroNameHeight)
        .background(Z2BoldTone.photoButton.color, in: Capsule())
    }

    private var heroNumber: some View {
        Text(ApproxDisplay.kcalText(Z2PaywallHero.boldMeals[2].kcal))
            .font(.title.weight(.semibold))
            .dynamicTypeSize(.large) // 28 pt, Teil des Bildes
            .foregroundColor(Z2BoldTone.ink.color)
            .fixedSize()
            .padding(.horizontal, style.spacing.l)
            .frame(height: Z2BoldPlateLayout.heroNumberHeight)
            .background(Z2BoldTone.photoButton.color, in: Capsule())
            .shadow(color: Z2BoldTone.foodShade.color.opacity(0.35), radius: 10, x: 0, y: 5)
    }

    /// Weiße Uhrzeit auf dem Foto: ein weicher dunkler Verlauf, der ohne Kante ausläuft. In einem Blatt steht dort keine Uhrzeit.
    @ViewBuilder private var statusShade: some View {
        if clockInset > 0 {
            let dark: Color = Z2BoldTone.foodEdge.color
            let stops: [Gradient.Stop] = [.init(color: dark.opacity(0.6), location: 0), .init(color: dark.opacity(0.48), location: 0.45),
                                          .init(color: dark.opacity(0.18), location: 0.75), .init(color: dark.opacity(0), location: 1)]
            LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom).frame(height: clockInset * 1.7)
        }
    }

    /// Titel mit Haken am gewählten Tarif, Preis mit Zeitraum in einer Zeile, darunter der Monatspreis oder die
    /// Kündigungsfrist. Reicht die Breite nicht, wird erst die Schrift etwas kleiner, dann steht der Zeitraum darunter.
    private func boldTileText(_ offer: Z2PaywallOffer, isOn: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            tileTitle(offer, isOn: isOn)
            ViewThatFits(in: .horizontal) {
                boldPrice(offer, font: .title2, small: .subheadline)
                boldPrice(offer, font: .title3, small: .footnote)
                VStack(alignment: .leading, spacing: 0) {
                    Text(offer.price).font(.title3.weight(.semibold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                    Text(offer.perPeriod).font(.footnote).foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let note = offer.note {
                Text(note)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundColor(style.primaryText.color)
        .multilineTextAlignment(.leading)
    }

    private func boldPrice(_ offer: Z2PaywallOffer, font: Font, small: Font) -> some View {
        let price: Text = Text(offer.price).font(font.weight(.semibold)).monospacedDigit()
        let period: Text = Text(verbatim: " " + offer.perPeriod).font(small).foregroundColor(style.secondaryText.color)
        return (price + period).fixedSize()
    }

    // MARK: Texte

    private var texts: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline.dynamicTypeSize(...Self.largestPlanType)
            // Größte Schrift: Der Preis kommt zuerst, der Satz steht am Ende.
            if !limitsLast { limits.padding(.top, style.spacing.s) }
            plans.dynamicTypeSize(...Self.largestPlanType).padding(.top, isLarge ? style.spacing.m : partGap)
            terms.padding(.top, partGap)
            if limitsLast { limits.padding(.top, style.spacing.m) }
            if isLarge {
                // Neue Gestaltung: das Kleingedruckte nach allem anderen.
                if isNewLook { legal.padding(.top, style.spacing.m) }
                links.padding(.top, style.spacing.m)
            }
        }
        // Neue Gestaltung: Unter dem Teller ist schon Platz für seinen Schatten.
        .padding(.top, isBold ? 0 : style.spacing.m)
        .padding(.bottom, isBold ? style.spacing.s : style.spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Auf niedrigen Bildschirmen enger, damit vom Teller genug zu sehen bleibt.
    private var partGap: CGFloat { isBold && isShort ? style.spacing.m : style.spacing.l }

    private var headline: some View {
        ViewThatFits(in: .horizontal) {
            Text(T("pay5.headline")).font(.title.weight(.bold)).lineLimit(1).minimumScaleFactor(0.8)
            Text(T("pay5.headline")).font(.title2.weight(.bold)).lineLimit(1).minimumScaleFactor(0.8)
            Text(T("pay5.headline")).font(.title.weight(.bold)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundColor(style.primaryText.color)
        .accessibilityAddTraits(.isHeader)
    }

    /// Die wahren Grenzen im Test und im Abo: gut sichtbar vor den Preisen, nicht im Kleingedruckten.
    private var caps: String { T("gp376.pay.free", PremiumGate.trialDailyCap, PremiumGate.dailyCap) }

    /// Was ohne Abo gratis bleibt und die Grenzen, einmal auf der Seite.
    private var limits: some View {
        Text(T("gp376.pay.sub") + " " + caps)
            .font(isBold && !isShort ? .callout : .subheadline)
            .foregroundColor(style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        Button {
            Haptics.tap()
            onClose()
        } label: {
            Image(systemName: "xmark")
                .font(.body.weight(.semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundColor(style.primaryText.color)
                .frame(width: 44, height: 44)
                .background(style.card.color, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .padding(.leading, style.pageMargin)
        .padding(.top, style.spacing.s)
        .accessibilityLabel(CoreText.current("common.close"))
    }

    /// In der Kopfleiste: weiß auf dem Foto, sonst in Textfarbe. Vor iOS 26 mit eigenem dunklem Kreis; danach hat die Leiste ihren eigenen Grund.
    private var barCloseButton: some View {
        Button {
            Haptics.tap()
            onClose()
        } label: {
            let symbol = Image(systemName: "xmark")
                .font(.body.weight(.semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundColor(heroIsGone ? style.primaryText.color : Z2BoldTone.photoButton.color)
                .frame(width: 44, height: 44)
            if #available(iOS 26.0, *) {
                symbol.contentShape(Circle())
            } else {
                symbol
                    .background(Z2BoldTone.foodEdge.color.opacity(heroIsGone ? 0 : 0.5), in: Circle())
                    .contentShape(Circle())
            }
        }
        .accessibilityLabel(CoreText.current("common.close"))
    }

    // MARK: Abos

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            noOffers
        } else if isLarge {
            VStack(spacing: style.spacing.s) { ForEach(offers) { tile($0) } }
        } else {
            HStack(alignment: .top, spacing: style.spacing.m) { ForEach(offers) { tile($0) } }
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var noOffers: some View {
        if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 120)
        } else {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(CoreText.current("paywall.unavailable"))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                if core.purchases.canUseDeveloperUnlock {
                    Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                        .frame(minHeight: 44)
                }
            }
        }
    }

    private func tile(_ offer: Z2PaywallOffer) -> some View {
        let isOn: Bool = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            Group { if isBold { boldTileText(offer, isOn: isOn) } else { tileText(offer, isOn: isOn) } }
                .padding(.horizontal, style.spacing.m)
                .padding(.vertical, isLarge ? style.spacing.s : style.spacing.m)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(style.card.color, in: shape)
                .overlay(shape.strokeBorder(isOn ? style.accentTint.color : style.cardBorder.color, lineWidth: isOn ? (isBold ? 2.5 : 2) : 1))
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func tileTitle(_ offer: Z2PaywallOffer, isOn: Bool) -> some View {
        HStack(spacing: style.spacing.s) {
            Text(offer.title).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundColor(isOn ? style.accentTint.color : style.secondaryText.color)
                .accessibilityHidden(true)
        }
    }

    private func tileText(_ offer: Z2PaywallOffer, isOn: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            tileTitle(offer, isOn: isOn)
            // Größte Schrift: der Zeitraum klein in derselben Zeile, so bleibt die Karte niedrig.
            (Text(offer.price).font(.title.weight(.medium)).monospacedDigit()
                + Text(isLarge ? " " + offer.perPeriod : "").font(.footnote).foregroundColor(style.secondaryText.color))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.top, isLarge ? 0 : style.spacing.xs)
            // Größte Schrift: kein Monatspreis unter dem Jahrespreis (GP-0381).
            if !isLarge { Text(offer.perPeriod).font(.subheadline).foregroundColor(style.secondaryText.color) }
            if let note = offer.note, !isLarge {
                Text(note)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundColor(style.primaryText.color)
        .multilineTextAlignment(.leading)
    }

    // MARK: Bedingungen

    /// Weg durch den Test, dann Verlängerung und Kündigen; ohne Test Preis, Verlängerung und Kündigen in einem Satz.
    @ViewBuilder private var terms: some View {
        if let offer = selected {
            let steps: [Z2PaywallOffer.Step] = offer.steps(promise: promise, today: CoreClock.now)
            VStack(alignment: .leading, spacing: style.spacing.m) {
                if !steps.isEmpty { path(steps) }
                // Neue Gestaltung: unter dem Kaufknopf, in Bedienungshilfen-Größen am Ende der Seite.
                if !isNewLook { legal }
            }
        }
    }

    @ViewBuilder private var legal: some View {
        if let offer = selected {
            Text(sampleNote + legalText(offer))
                .font(isLarge ? .subheadline : .footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var sampleNote: String { isSample ? CoreText.current("paywall.fine.sample") + " " : "" }

    private func legalText(_ offer: Z2PaywallOffer) -> String {
        guard offer.trialDays == 0 else { return CoreText.current("paywall.renews") }
        return String(format: CoreText.current("paywall.fine.plain"), offer.price, offer.period)
    }

    private func path(_ steps: [Z2PaywallOffer.Step]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                stepRow(step, isFirst: index == 0, isLast: index == steps.count - 1)
            }
        }
    }

    private func stepRow(_ step: Z2PaywallOffer.Step, isFirst: Bool, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: style.spacing.m) {
            VStack(spacing: 0) {
                stepDot(isFirst: isFirst).padding(.top, style.spacing.xs)
                if !isLast { Rectangle().fill(Z2PlateTone.ring.color).frame(width: 2).frame(maxHeight: .infinity) }
            }
            .frame(width: 14)
            .accessibilityHidden(true)
            stepText(step).padding(.bottom, isLast ? 0 : (isBold && isShort ? 6 : 14))
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func stepDot(isFirst: Bool) -> some View {
        Circle()
            .fill(isFirst ? style.accentTint.color : style.background.color)
            .overlay(Circle().strokeBorder(style.accentTint.color, lineWidth: 2))
            .frame(width: 14, height: 14)
    }

    private func stepText(_ step: Z2PaywallOffer.Step) -> some View {
        Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
            Text(step.title).fontWeight(.semibold)
        } trailing: {
            Text(step.detail).foregroundColor(style.secondaryText.color)
        }
        .font(isBold && isShort ? .subheadline : .body)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Fuß

    private var footer: some View {
        VStack(spacing: style.spacing.xs) {
            buyButton
            if isBold, let offer = selected {
                Text(sampleNote + legalText(offer))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    // Abstand zur Taste: mit dem des Stapels 16 bis 18.
                    .padding(.top, style.spacing.s + style.spacing.xs)
                    // Wächst mit, ohne in sehr großer Schrift die Preise zu verdecken.
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
            }
            if !isLarge { links }
        }
        .padding(.horizontal, style.pageMargin)
        .padding(.top, style.spacing.m)
        .padding(.bottom, isLarge ? style.spacing.s : 0)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background(style.background.color.ignoresSafeArea(edges: .bottom))
    }

    @ViewBuilder private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(style.primaryButtonText.color)
                } else {
                    VStack(spacing: 2) {
                        Text(offer.buttonTitle)
                        // Steht die Verlängerung nicht gleich darunter fest, nennt sie der Knopf.
                        Text(isBold ? offer.buttonPrice : offer.renewalLine).font(.footnote.weight(.medium))
                    }
                    .multilineTextAlignment(.center)
                    .padding(.vertical, style.spacing.s)
                    .padding(.horizontal, style.spacing.m)
                }
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
            // Wächst mit, ohne in größter Schrift die Preise zu verdecken.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .disabled(isBuying)
        }
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                restoreLink
                Spacer(minLength: 12)
                termsLink
                Spacer(minLength: 12)
                privacyLink
            }
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.footnote)
        .foregroundColor(style.secondaryText.color)
        .disabled(isRestoring)
    }

    private var restoreLink: some View { link("paywall.restore") { restore() } }
    private var termsLink: some View { link("paywall.terms") { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link("paywall.privacy") { openURL(core.config.legal.privacy) } }

    private func link(_ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(CoreText.current(key))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Angebote

    private var selected: Z2PaywallOffer? { offers.first { $0.id == selectedID } ?? offers.first }

    /// Beispielpreise nur in der Testfassung mit `-showPaywall YES`, wenn Apple keine oder Preise in fremder Währung liefert.
    private var isSample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products: [Product] = core.purchases.products
        if products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return products.contains { $0.priceFormatStyle.currencyCode != local }
        #else
        return false
        #endif
    }

    private var offers: [Z2PaywallOffer] { isSample ? sampleOffers : storeOffers }

    private var sampleOffers: [Z2PaywallOffer] {
        let config: SubscriptionConfig = core.purchases.config
        let money = FloatingPointFormatStyle<Double>.Currency(code: "EUR").locale(TextLanguage.numbers)
        let free: String = Double(0).formatted(money.precision(.fractionLength(0)))
        let yearly = Z2PaywallOffer(id: config.yearlyID, isYearly: true, price: config.sampleYearlyPrice.formatted(money),
                                    freePrice: free, perMonth: (config.sampleYearlyPrice / 12).formatted(money),
                                    trialDays: config.trialDays)
        let monthly = Z2PaywallOffer(id: config.monthlyID ?? "monthly", isYearly: false,
                                     price: config.sampleMonthlyPrice.formatted(money), freePrice: free, perMonth: nil, trialDays: 0)
        return [yearly, monthly]
    }

    private var storeOffers: [Z2PaywallOffer] {
        let purchases: Purchases = core.purchases
        var out: [Z2PaywallOffer] = []
        if let yearly = purchases.yearly {
            let share: Decimal = yearly.price / 12
            let isCheaper: Bool = purchases.monthly.map { share > 0 && share < $0.price } ?? false
            out.append(offer(yearly, isYearly: true, perMonth: isCheaper ? Money.store(share, style: yearly.priceFormatStyle) : nil))
        }
        if let monthly = purchases.monthly { out.append(offer(monthly, isYearly: false, perMonth: nil)) }
        return out
    }

    private func offer(_ product: Product, isYearly: Bool, perMonth: String?) -> Z2PaywallOffer {
        let free: String = Money.store(0, style: product.priceFormatStyle.precision(.fractionLength(0)))
        return Z2PaywallOffer(id: product.id, isYearly: isYearly, price: product.textPrice, freePrice: free, perMonth: perMonth,
                              trialDays: core.purchases.trialDays(for: product))
    }

    // MARK: Kauf

    private func buy(_ offer: Z2PaywallOffer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !isSample, !isBuying, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBuying = true
        Task { @MainActor in
            defer { isBuying = false }
            do {
                let outcome: Purchases.PurchaseOutcome = try await core.purchases.purchase(product)
                switch outcome {
                case .active:
                    Haptics.success()
                    await scheduleReminder(trialDays: offer.trialDays)
                    onClose()
                case .pending:
                    notice = Self.notice("paywall.pending.title", "paywall.pending.message")
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: CoreText.current("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }

    /// Dieselbe Kennung und derselbe Tag wie im Kern, damit nie zwei Erinnerungen kommen.
    private func scheduleReminder(trialDays: Int) async {
        guard trialDays > 1, await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: trialDays), hour: 10,
                                     title: core.config.displayName, body: CoreText.current("trial.notification"))
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome: Purchases.RestoreOutcome = await core.purchases.restorePurchases()
            isRestoring = false
            switch outcome {
            case .restored: Haptics.success()
            case .cancelled: break
            case .notFound: notice = Self.notice("paywall.restore.none.title", "paywall.restore.none.message")
            case .unreachable: notice = Self.notice("paywall.error.title", "paywall.restore.unreachable")
            }
        }
    }

    private static func notice(_ title: String, _ message: String) -> Notice {
        Notice(title: CoreText.current(title), message: CoreText.current(message))
    }
}

/// Vier Sucherecken wie in der Kamera.
struct Z2FinderCorners: Shape {
    let arm: CGFloat
    var corner: CGFloat = 10

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for (x, right) in [(rect.minX, CGFloat(1)), (rect.maxX, -1)] {
            for (y, down) in [(rect.minY, CGFloat(1)), (rect.maxY, -1)] {
                path.move(to: CGPoint(x: x, y: y + down * arm))
                path.addLine(to: CGPoint(x: x, y: y + down * corner))
                path.addQuadCurve(to: CGPoint(x: x + right * corner, y: y), control: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + right * arm, y: y))
            }
        }
        return path
    }
}

private extension View {
    /// Das Foto reicht bis zur Oberkante: iOS 26 soll es dort nicht weichzeichnen.
    @ViewBuilder func z2ClearTop(_ isClear: Bool) -> some View {
        if #available(iOS 26.0, *) { scrollEdgeEffectHidden(isClear, for: .top) } else { self }
    }
}
