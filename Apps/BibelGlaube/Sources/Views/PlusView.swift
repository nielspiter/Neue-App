import SwiftUI
import SwiftData
import StoreKit
import UIKit
import PhotoCore

/// Ein Abo, wie es auf der Bezahlseite steht: von Apple (`product`) oder, nur für automatische Bildschirmfotos, ein Beispiel.
struct PlusOffer: Identifiable {
    let id: String
    let title: String
    /// Betrag, den Apple abbucht.
    let price: String
    /// „Jahr“, „Monat“.
    let period: String
    /// „pro Jahr“, „pro Monat“, unter dem Betrag.
    let per: String
    let trialDays: Int
    /// Jahrespreis geteilt durch zwölf („2,08 €“), nur wenn das wirklich unter dem Monatspreis liegt.
    var perMonth: String?
    let product: Product?
}

/// Rechenwege und Sätze der Bezahlseite, ohne Ansicht (getestet).
enum PlusText {
    static func chargeDay(trialDays: Int, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
    }

    /// „29. Dezember“ bzw. „29 décembre“, immer in der Sprache der App.
    static func day(_ date: Date, device: Calendar = .current) -> String {
        date.text(.dateTime.day().month(.wide), device: device)
    }

    static func charge(trialDays: Int, now: Date = CoreClock.now) -> String {
        T("plus.charge", trialDays, day(chargeDay(trialDays: trialDays, now: now)))
    }

    /// „Erste Abbuchung am 1. Januar: 24,99 €.“
    static func firstCharge(price: String, trialDays: Int, now: Date = CoreClock.now) -> String {
        T("plus.first", day(chargeDay(trialDays: trialDays, now: now)).unbroken, price.unbroken)
    }

    /// „danach 24,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage ohne „danach“.
    static func renewal(price: String, period: String, trialDays: Int) -> String {
        let cost: String = trialDays > 0 ? T("plus.then", price.unbroken, period)
            : String(format: CoreText.current("paywall.cta.price"), price.unbroken, period)
        return T("paywall.renewsLine", cost)
    }

    /// Ein Plan unter seinem Lesebändchen.
    struct PlanLine: Hashable {
        let plan: ReadingPlan
        /// Tag des Plans, 0-basiert.
        let day: Int
        var passage: String { plan.days[safe: day]?.label ?? "" }
    }

    /// Name eines Plans für eine schmale Spalte: die Dauer („in 7 Tagen“) steht ungetrennt in einer eigenen Zeile. Ohne Zahl („Die Bibel
    /// in einem Jahr“) bleiben nur die letzten zwei Wörter zusammen.
    static func columnName(_ title: String) -> String {
        let words = title.split(separator: " ").map(String.init)
        guard let number = words.firstIndex(where: { Int($0) != nil }), number >= 2 else { return AppRecipe.keepLastWordsTogether(title) }
        let name = words[..<(number - 1)].joined(separator: " ")
        let duration = words[(number - 1)...].joined(separator: "\u{00A0}")
        return name + "\n" + duration
    }

    /// Drei Pläne für das Bild der Bezahlseite: zuerst die eigenen laufenden, dann Beispiele.
    static func lines(own: [PlanLine]) -> (lines: [PlanLine], isExample: Bool) {
        let samples: [PlanLine] = [("psalmen30", 4), ("trost7", 2), ("johannes21", 4), ("markus16", 3)].compactMap { id, day in
            PlanCatalog.plan(id).map { PlanLine(plan: $0, day: day) }
        }
        let mine = Array(own.prefix(3))
        let used = Set(mine.map(\.plan.id))
        let filler = samples.filter { !used.contains($0.plan.id) }
        return (Array((mine + filler).prefix(3)), mine.count < 3)
    }

    /// Zusage nur, wenn die Mitteilung wirklich zwei Tage vor der Abbuchung kommen kann (Apple verlangt die Kündigung
    /// spätestens 24 Stunden vorher).
    static func canRemind(trialDays: Int) -> Bool { trialDays > 2 }

    /// Eine Station der Zeitleiste.
    struct Step: Hashable {
        /// Obere Zeile: „Heute“ oder das Datum.
        let day: String
        /// Darunter, was dann geschieht.
        let what: String
        let spoken: String
    }

    /// Heute gratis, Erinnerung (nur, wenn sie zugesagt werden kann), Abbuchung. Leer ohne Gratis-Tage.
    static func steps(trialDays: Int, reminds: Bool, now: Date = CoreClock.now) -> [Step] {
        guard trialDays > 0 else { return [] }
        func step(_ date: Date, _ key: String) -> Step {
            let short = date.text(.dateTime.day().month(.abbreviated)).unbroken
            return Step(day: short, what: T(key), spoken: "\(day(date)), \(T(key))")
        }
        var list = [Step(day: T("tab.today"), what: T("plus.step.free"), spoken: T("plus.step.today"))]
        if reminds && canRemind(trialDays: trialDays) { list.append(step(reminderDate(trialDays: trialDays, now: now), "plus.step.remind")) }
        list.append(step(chargeDay(trialDays: trialDays, now: now), "plus.step.charge"))
        return list
    }

    /// Zeitpunkt der Mitteilung: derselbe Tag, den auch der Kern rechnet.
    static func reminderDate(trialDays: Int, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: Reminders.trialReminderDay(trialDays: trialDays), to: now) ?? now
    }

    /// Meldung nach „Käufe wiederherstellen“. `nil` = nichts sagen (gefunden oder vom Nutzer abgebrochen).
    static func restoreNotice(_ outcome: Purchases.RestoreOutcome) -> (title: String, message: String)? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return (title: CoreText.current("paywall.restore.none.title"), message: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            return (title: T("restore.unreachable"), message: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

/// Bezahlseite „Lucevia Plus“: Eine Bibel mit drei Lesebändchen zeigt, was Plus bringt, nämlich mehrere Pläne nebeneinander (die eigenen,
/// sonst als Beispiel benannt). Darunter zwei Sätze, beide Preise und ein Knopf. Eigene Seite der App statt der des Kerns, weil dort Datum
/// und Anrede der iPhone-Sprache folgen (Wünsche an den Kern in APP.md). Gekauft wird über `Purchases` des Kerns, mit denselben Regeln:
/// Der große Preis ist der abgebuchte Betrag, Jahr ist vorausgewählt, Schließen geht immer, kein zweites Angebot.
struct PlusPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var enrollments: [PlanEnrollment]
    @ScaledMetric(relativeTo: .title2) private var headlineSize: CGFloat = 32
    @State private var selectedID: String?
    @State private var isBusy = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .ifAllowed

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    private var purchases: Purchases { core.purchases }
    private var selected: PlusOffer? { offers.first { $0.id == selectedID } ?? offers.first }
    /// Bei großer Schrift bleibt unten nur der Knopf fest, der Rest scrollt mit.
    private var isLargeType: Bool { typeSize >= .xxLarge }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLargeType { largeContent } else { content }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .bottomBar { buyArea }
        .statusBarCover()
        .overlay(alignment: .topTrailing) { closeButton }
        .paperBackground()
        .tint(Palette.accent)
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, has in if has { onClose() } }
        .alert(item: $notice) { n in
            Alert(title: Text(n.title), message: Text(n.message), dismissButton: .cancel(Text(CoreText.current("common.ok"))))
        }
    }

    /// Standardschrift: Bild, Nutzen und Preise ohne Rollen; der Rest folgt darunter.
    @ViewBuilder
    private var content: some View {
        let isLow = Self.isLow(screen: UIScreen.main.bounds.height)
        let isRoomy = Self.isRoomy(screen: UIScreen.main.bounds.height)
        // Mit der Zeitleiste ist der Kaufbereich höher: Auf mittleren Bildschirmen rückt der Rest dafür zusammen.
        let isTight = isRoomy && UIScreen.main.bounds.height < 890
        headline.padding(.top, 3)
        if isLow { lowBook.padding(.top, 10) } else { planBook.padding(.horizontal, -24).padding(.top, isTight ? 8 : (isRoomy ? 18 : 16)) }
        // Der Nutzen führt, was gratis bleibt, steht leiser darunter.
        VStack(alignment: .leading, spacing: 2) {
            Text(T("plus.unlimited"))
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(T("plus.sub"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, isTight ? 12 : (isLow ? 14 : 18))
        // Das kleinere Buch lässt Platz: Er liegt über den Preisen und um den Knopf.
        offerRows.padding(.top, isLow || isTight ? 18 : (isRoomy ? 32 : 28))
        // Beginnt ganz unter dem festen Kaufbereich: Eine halb verdeckte Zeile sähe wie ein Fehler aus.
        facts.padding(.top, isLow ? 78 : (isTight ? 62 : (isRoomy ? 66 : 72)))
    }

    /// Große Schrift: Titel, ein Satz Nutzen, beide Preise und der feste Knopf im ersten Bild; danach Bedingungen, zuletzt das Bild.
    /// Dafür sind Nutzen und Preise in der Größe begrenzt.
    @ViewBuilder
    private var largeContent: some View {
        headline.padding(.top, 12)
        sentence(T("plus.unlimited")).fontWeight(.semibold).dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 10)
        offerRows.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 18)
        // Auch hier begrenzt: Sonst wären Nebensätze größer als der Titel.
        Group {
            sentence(T("plus.sub")).padding(.top, 20)
            finePrint.padding(.top, 16)
            planList.padding(.top, 24)
            facts.padding(.top, 20)
            links
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("plus.headline"))
                .font(.system(size: headlineFit, weight: .bold))
                .tracking(-0.9)
                .foregroundStyle(Palette.ink)
                .lineLimit(isLargeType ? nil : 2)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
                // Neben dem Titel steht das Kreuz.
                .padding(.trailing, isLargeType ? 44 : 60)
            // Auch ohne Beispiele bleibt die Zeile frei, damit das Buch nicht springt.
            if !isLargeType { Text(planLines.isExample ? T("plus.exampleThese") : " ").font(.body).foregroundStyle(Palette.muted) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var headlineFit: CGFloat {
        WordFit.size(T("plus.headline"), wanted: min(headlineSize, 46), weight: .bold, room: UIScreen.main.bounds.width - (isLargeType ? 92 : 108))
    }

    private func sentence(_ text: String) -> some View {
        Text(text)
            .font(.body)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close")) {
            Haptics.tap()
            onClose()
        }
        .padding(.trailing, 16)
        .padding(.top, 6)
    }

    // MARK: Bild

    /// Der nächste offene Tag jedes laufenden Plans, dazu Beispiele.
    private var planLines: (lines: [PlusText.PlanLine], isExample: Bool) {
        PlusText.lines(own: enrollments.filter { $0.finishedAt == nil }.compactMap { e in
            guard let plan = e.plan, let day = e.progress.currentDay else { return nil }
            return PlusText.PlanLine(plan: plan, day: day)
        })
    }

    /// Enden der drei Bändchen im Bild (von 393 x 204 pt). Sie liegen fest und ungleich weit auseinander, darum führt von jedem ein
    /// feiner Strich zur Spalte seines Plans.
    nonisolated private static let ribbonEnds: [CGPoint] = [CGPoint(x: 67, y: 173), CGPoint(x: 176, y: 180), CGPoint(x: 268, y: 185)]
    nonisolated private static let bookHeight: CGFloat = 204
    /// Drei gleiche Spalten zwischen den Seitenrändern, der Name mittig darin.
    nonisolated static let columnWidth: CGFloat = 115
    nonisolated static let nameWidth: CGFloat = 107
    /// Abstand vom Bild bis zu den Namen; bis kurz davor reichen die Striche.
    nonisolated private static let nameGap: CGFloat = 18
    /// So weit steht das Buch rechts der Mitte: Dann sind die Striche zur ersten und zur letzten Spalte etwa gleich lang.
    nonisolated static let bookShift: CGFloat = 12

    /// Mitte der Spalte `place`, in den Maßen von 393 pt Breite.
    nonisolated static func columnMiddle(_ place: Int) -> CGFloat { 24 + columnWidth * (CGFloat(place) + 0.5) }

    /// Hoher Bildschirm: Die Zeitleiste steht fest über dem Knopf.
    nonisolated static func isRoomy(screen height: CGFloat) -> Bool { height >= 830 }
    /// Das Buch selbst ist überall 130 bis 135 Punkt hoch, damit Nutzen, Preise und Knopf Luft haben.
    nonisolated static func bookZoom(screen height: CGFloat) -> CGFloat { height >= 890 ? 0.68 : (height >= 830 ? 0.71 : 0.76) }

    /// Mitte des Bändchens `place` auf dem Bildschirm, in den Maßen von 393 pt Breite; das Bild wächst und schrumpft um seine Mitte.
    nonisolated static func ribbonMiddle(_ place: Int, zoom: CGFloat) -> CGFloat { ribbonEnds[place].x * zoom - (zoom - 1) * 196.5 + bookShift }

    /// So groß, dass auch das längste Wort („Pocieszenie“) und die Dauer („in 30 Tagen“) ungetrennt in die Spalte passen.
    private var nameSize: CGFloat {
        let room = (Self.nameWidth - 2) * UIScreen.main.bounds.width / 393
        return planLines.lines.map { WordFit.size(PlusText.columnName($0.plan.title), wanted: 16, weight: .semibold, room: room) }.min() ?? 16
    }

    /// Vom Ende des Bändchens in weichem Bogen senkrecht hinunter zum Namen; Maße in Punkt des Bildschirms, von der Oberkante des Buchs.
    nonisolated static func thread(_ place: Int, zoom: CGFloat, scale: CGFloat) -> Path {
        let start = CGPoint(x: ribbonMiddle(place, zoom: zoom) * scale, y: (ribbonEnds[place].y * zoom + 2) * scale)
        let end = CGPoint(x: columnMiddle(place) * scale, y: bookHeight * zoom * scale + nameGap - 2)
        let middle = (start.y + end.y) / 2
        var path = Path()
        path.move(to: start)
        path.addCurve(to: end, control1: CGPoint(x: start.x, y: middle), control2: CGPoint(x: end.x, y: middle))
        return path
    }

    /// Bild über die volle Breite, darunter in drei gleichen Spalten die Namen der Pläne, jeder mit seinem Bändchen verbunden.
    private var planBook: some View {
        let width = UIScreen.main.bounds.width
        let scale = width / 393
        let zoom = Self.bookZoom(screen: UIScreen.main.bounds.height)
        return VStack(spacing: Self.nameGap) {
            BookScene(name: "buch-plus")
                .frame(width: width * zoom)
                .frame(width: width)
                .offset(x: Self.bookShift * scale)
            ZStack(alignment: .topLeading) {
                ForEach(Array(planLines.lines.prefix(Self.ribbonEnds.count).enumerated()), id: \.offset) { place, line in
                    Text(PlusText.columnName(line.plan.title))
                        .font(.system(size: nameSize, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(4)
                        .frame(width: Self.nameWidth * scale)
                        .accessibilityLabel(line.plan.title)
                        .padding(.leading, (Self.columnMiddle(place) - Self.nameWidth / 2) * scale)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .dynamicTypeSize(...DynamicTypeSize.large)
            .fixedSize(horizontal: false, vertical: true)
        }
        .overlay(alignment: .topLeading) {
            ForEach(0..<min(planLines.lines.count, Self.ribbonEnds.count), id: \.self) { place in
                Self.thread(place, zoom: zoom, scale: scale)
                    .stroke(Self.ribbons[place], style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Niedriger Bildschirm (iPhone SE, vergrößerte Anzeige): Das große Buch schöbe die Preise unter den Kaufbereich.
    nonisolated static func isLow(screen height: CGFloat) -> Bool { height < 750 }

    /// Farben der drei Bändchen im Bild, von links nach rechts. Das helle dritte ist als Strich dunkler: 3:1 auf Weiß.
    private static let ribbons = [Palette.dynamic(0x353C90, 0x4D5ACC), Palette.dynamic(0x6372EA, 0x7C8BF6), Palette.dynamic(0x788CDE, 0xC6D1FF)]

    /// Niedriger Bildschirm: das Buch kleiner, daneben die Namen, jeder an einem Strich in der Farbe seines Bändchens.
    private var lowBook: some View {
        let width = UIScreen.main.bounds.width - 48
        return HStack(spacing: 10) {
            BookScene(name: "buch-plus").frame(width: min(176, width * 0.54))
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(planLines.lines.enumerated()), id: \.offset) { place, line in
                    Text(PlusText.columnName(line.plan.title))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, 13)
                        .overlay(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 1.5, style: .continuous).fill(Self.ribbons[min(place, 2)]).frame(width: 5)
                        }
                        .accessibilityLabel(line.plan.title)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // Der helle Rand des Bildes ragt in den Seitenrand: Das Buch steht bündig zum Text.
        .padding(.leading, -14)
    }

    /// Große Schrift: das Bild und darunter dieselben Pläne als Liste.
    private var planList: some View {
        let shown = planLines
        return VStack(alignment: .leading, spacing: 14) {
            BookScene(name: "buch-plus").padding(.horizontal, -24)
            if shown.isExample { Text(T("plus.exampleThese")).font(.body).foregroundStyle(Palette.muted) }
            ForEach(shown.lines, id: \.self) { line in
                Text(line.plan.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Preise

    /// Nur für Bildschirmfotos (`-showPlus YES`): Liefert Apple im Simulator keine Abos in der Landeswährung, stehen hier
    /// die geplanten Preise. In der App aus dem App Store nie.
    private var showsSamples: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPlus") || UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        return purchases.products.isEmpty || purchases.products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private var offers: [PlusOffer] {
        let year = CoreText.current("plan.yearly"), month = CoreText.current("plan.monthly")
        if showsSamples {
            let config = purchases.config
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
            var list = [PlusOffer(id: config.yearlyID, title: year, price: money(config.sampleYearlyPrice),
                                  period: CoreText.current("period.year"), per: T("plus.perYear"), trialDays: config.trialDays,
                                  perMonth: config.sampleYearlyPrice / 12 < config.sampleMonthlyPrice ? money(config.sampleYearlyPrice / 12) : nil,
                                  product: nil)]
            if let id = config.monthlyID {
                list.append(PlusOffer(id: id, title: month, price: money(config.sampleMonthlyPrice),
                                      period: CoreText.current("period.month"), per: T("plus.perMonthShort"), trialDays: 0,
                                      product: nil))
            }
            return list
        }
        var list: [PlusOffer] = []
        if let p = purchases.yearly {
            let cheaper = purchases.monthly.map { p.price > 0 && p.price / 12 < $0.price } ?? false
            let share: Decimal = p.price / 12
            let perMonth: String? = cheaper ? Money.store(share, style: p.priceFormatStyle) : nil
            list.append(PlusOffer(id: p.id, title: year, price: p.textPrice, period: CoreText.current("period.year"), per: T("plus.perYear"),
                                  trialDays: purchases.trialDays(for: p), perMonth: perMonth, product: p))
        }
        if let p = purchases.monthly {
            list.append(PlusOffer(id: p.id, title: month, price: p.textPrice, period: CoreText.current("period.month"), per: T("plus.perMonthShort"),
                                  trialDays: purchases.trialDays(for: p), product: p))
        }
        return list
    }

    @ViewBuilder
    private var offerRows: some View {
        if offers.isEmpty {
            VStack(spacing: 12) {
                if purchases.isLoading {
                    ProgressView().padding()
                } else {
                    Text(CoreText.current("paywall.unavailable"))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                    Button(CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(.outline)
                    if purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }.font(.footnote)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    // Unter der letzten Zeile keine Linie: Dort zieht schon der Kaufbereich seine.
                    offerRow(offer)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Palette.line).frame(height: 1).opacity(offer.id == offers.last?.id ? 0 : 1)
                        }
                }
            }
                .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }

    /// Eine Zeile je Abo, das gewählte trägt den blauen Punkt.
    private func offerRow(_ offer: PlusOffer) -> some View {
        let on = offer.id == selected?.id
        let mark: CGFloat = typeSize.isAccessibilitySize ? 30 : 24
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                Circle()
                    .strokeBorder(on ? Palette.accent : Palette.ring, lineWidth: on ? mark * 0.29 : 1.2)
                    .frame(width: mark, height: mark)
                    .accessibilityHidden(true)
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(offer.title).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.65)
                            // Sonst wird der Name bei großer Schrift kleiner als nötig, wenn darunter noch eine Zeile steht.
                            .fixedSize(horizontal: false, vertical: true)
                        if let perMonth = offer.perMonth {
                            Text(T("plus.perMonth", perMonth.unbroken))
                                .font(.footnote)
                                .foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(offer.price.unbroken).font(.title3.weight(.semibold)).monospacedDigit().lineLimit(1).fixedSize()
                        Text(offer.per).font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
            }
            .font(.body)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, isLargeType ? 12 : 5)
            .frame(maxWidth: .infinity, minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    private func factRow(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Was gratis bleibt, und die Zusage der Erinnerung vor der ersten Abbuchung.
    private var facts: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !isLargeType, !Self.isRoomy(screen: UIScreen.main.bounds.height) { timeline }
            if let days = selected?.trialDays, PlusText.canRemind(trialDays: days), promise != .none {
                factRow(T(promise == .sure ? "plus.remind" : "plus.remindAsk"))
            }
            factRow(T("plus.text"))
            factRow(T("paywall.free"))
        }
    }

    // MARK: Kaufbereich

    private var buyArea: some View {
        let isTight = UIScreen.main.bounds.height < 890
        return VStack(spacing: 0) {
            // Große Schrift: Die Bedingungen rollen mit; Betrag, Zeitraum und Verlängerung stehen deshalb fest über dem Knopf.
            if isLargeType, let selected {
                Text(PlusText.renewal(price: selected.price, period: selected.period, trialDays: selected.trialDays))
                    .font(.subheadline)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.bottom, 8)
                    .accessibilityIdentifier("paywall.renewal")
            }
            if !isLargeType, Self.isRoomy(screen: UIScreen.main.bounds.height) { timeline.padding(.bottom, isTight ? 16 : 20) }
            buyButton
            if !isLargeType {
                finePrint.padding(.top, isTight ? 8 : 12)
                links
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, isLargeType ? 12 : 0)
    }

    /// Heute gratis, Erinnerung, Abbuchung als Leiste mit drei Punkten, darunter je zweizeilig Tag und Ereignis. Der Betrag steht direkt unter dem Knopf.
    @ViewBuilder
    private var timeline: some View {
        let steps = PlusText.steps(trialDays: selected?.trialDays ?? 0, reminds: promise != .none)
        if !steps.isEmpty {
            VStack(spacing: 6) {
                HStack(spacing: 4) {
                    ForEach(steps.indices, id: \.self) { place in
                        if place > 0 { Capsule().fill(Palette.track).frame(height: 4) }
                        Circle().fill(place == steps.count - 1 ? Palette.ink : Palette.accent).frame(width: 9, height: 9)
                    }
                }
                HStack(alignment: .top, spacing: 12) {
                    ForEach(steps.indices, id: \.self) { place in
                        let side: HorizontalAlignment = place == 0 ? .leading : (place == steps.count - 1 ? .trailing : .center)
                        VStack(alignment: side, spacing: 1) {
                            Text(steps[place].day).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                            // 15 Punkt, auch eng gesetzt nie unter 13.
                            Text(steps[place].what).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.87)
                        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: side, vertical: .top))
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(steps.map(\.spoken).joined(separator: ". "))
        }
    }

    private var buyButton: some View {
        let trial = selected?.trialDays ?? 0
        return Button { Task { await buy() } } label: {
            VStack(spacing: 1) {
                if isBusy {
                    ProgressView().tint(Palette.onAccent)
                } else {
                    Text(trial > 0 ? CoreText.current("paywall.cta.trial").replacingOccurrences(of: "%d", with: "\(trial)")
                         : CoreText.current("paywall.cta.start"))
                    // Mit Gratis-Tagen stehen Betrag und Tag direkt unter dem Knopf, bei großer Schrift immer darüber.
                    if let selected, trial == 0, !isLargeType {
                        Text(String(format: CoreText.current("paywall.cta.price"), selected.price, selected.period))
                            .font(.footnote.weight(.medium))
                    }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.ink)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .disabled(selected == nil)
        .allowsHitTesting(!isBusy)
    }

    private var finePrint: some View {
        VStack(spacing: 3) {
            Text(terms)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
            if showsSamples {
                Text(CoreText.current("paywall.fine.sample")).font(.caption2).foregroundStyle(Palette.hint)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    /// Tag und Betrag der ersten Abbuchung, Verlängerung und Kündigung: genau einmal auf der Seite.
    private var terms: String {
        // Große Schrift: Der Halbsatz ist breiter als eine Zeile und muss umbrechen dürfen.
        let fine = isLargeType ? T("plus.fine") : AppRecipe.keepLastClauseTogether(T("plus.fine"))
        guard let selected, selected.trialDays > 0 else { return fine }
        // Die Abbuchung in einer eigenen Zeile.
        return PlusText.firstCharge(price: selected.price, trialDays: selected.trialDays) + "\n" + fine
    }

    /// Eine Zeile über die ganze Breite; bei sehr großer Schrift untereinander. Tippfläche je 44 pt hoch.
    private var links: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            link(CoreText.current("paywall.restore")) { Task { await restore() } }
            if !stacked { Spacer(minLength: 0) }
            link(T("plus.terms")) { openURL(core.config.legal.terms) }
            if !stacked { Spacer(minLength: 0) }
            link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
        }
        .frame(maxWidth: .infinity)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
    }

    // MARK: Kaufen

    private func buy() async {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !isBusy, let offer = selected, let product = offer.product else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                await remindBeforeCharge(offer.trialDays)
                onClose()
            case .pending:
                notice = Notice(title: CoreText.current("paywall.pending.title"), message: CoreText.current("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: CoreText.current("paywall.error.title"), message: error.localizedDescription)
        }
    }

    /// Zwei Tage vor der ersten Abbuchung eine Mitteilung auf diesem iPhone, wenn Mitteilungen erlaubt werden.
    private func remindBeforeCharge(_ trialDays: Int) async {
        guard PlusText.canRemind(trialDays: trialDays), await Reminders.requestPermission() else { return }
        let date = PlusText.reminderDate(trialDays: trialDays)
        await Reminders.scheduleOnce(id: "core.trial", at: date, title: T("paywall.headline"), body: T("plus.reminderBody"))
    }

    private func restore() async {
        isBusy = true
        defer { isBusy = false }
        let outcome = await purchases.restorePurchases()
        if outcome == .restored { Haptics.success() }
        if let text = PlusText.restoreNotice(outcome) { notice = Notice(title: text.title, message: text.message) }
    }
}

extension View {
    /// Öffnet die Bezahlseite über dieser Ansicht. Jede Stelle bringt ihre eigene mit, damit sie auch über einer schon
    /// geöffneten Vollbildseite („Tag geschafft“) erscheint.
    func plusPage(_ isPresented: Binding<Bool>) -> some View {
        fullScreenCover(isPresented: isPresented) { PlusPage { isPresented.wrappedValue = false }.fullTypeSize() }
    }
}
