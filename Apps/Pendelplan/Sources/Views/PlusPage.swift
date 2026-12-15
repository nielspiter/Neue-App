import SwiftUI
import StoreKit
import PhotoCore

/// Testwoche ohne Überraschung: heute frei, Erinnerung am 5. Tag, erste Zahlung nach Ablauf.
struct TrialSchedule: Equatable {
    let start: CivilDay
    let days: Int

    /// Tag der ersten Zahlung (wenn nicht gekündigt).
    var chargeDay: CivilDay { start.adding(days: days) }

    /// Tag der Erinnerung: der 5. Tag der Testwoche; bei kürzeren Tests der Tag vor der ersten Zahlung.
    var reminderDay: CivilDay? {
        guard days >= 2 else { return nil }
        return start.adding(days: days >= 6 ? 4 : days - 1)
    }

    /// Zeitpunkt der Erinnerung: 18 Uhr am Erinnerungstag.
    func reminderDate(calendar: Calendar = .current) -> Date? {
        reminderDay?.date(minutes: 18 * 60, calendar: calendar)
    }
}

/// Lokale Erinnerung vor dem Ende der Testwoche. Nur mit Erlaubnis für Mitteilungen, nichts verlässt das iPhone.
enum PlusReminder {
    static let id = "pendelplan.trial.reminder"

    static func schedule(_ schedule: TrialSchedule, price: String) async {
        guard let date = schedule.reminderDate(), await Reminders.isAuthorized() else { return }
        await Reminders.scheduleOnce(id: id, at: date, title: Brand.plusName,
                                     body: T("plus.reminder.body", Fmt.dayShort(schedule.chargeDay), price))
    }
}

/// Ehrliche Bezahlseite (Astra X „Ein Plus, zwei Laufzeiten“, Reihenfolge aus Astras Runde 2b): Kopf mit „Gratis weiter“,
/// „Der Plan bleibt gratis.“, was gratis bleibt, was Plus dazubringt (vier Leistungen), „Jana braucht kein Abo“, zwei
/// Laufzeiten untereinander mit Auswahlkreisen, Probezeit und Folgepreis in einem Satz, ein Knopf, Erinnerung am 5. Tag,
/// „verlängert sich automatisch“, Wiederherstellen, Datenschutz, Bedingungen. Probezeit und Preise kommen aus dem
/// Store-Angebot; ohne Probezeit steht nur der Preis da. Keine Menüleiste.
struct PlusPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var yearlySelected = true
    @State private var reminderOn = false
    @State private var promise: Reminders.Promise = .ifAllowed
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var message: String?

    private var purchases: Purchases { core.purchases }

    /// Nur für Bildschirmfotos im Simulator: Lädt Apple keine Abos, stehen Beispielpreise da (nicht kaufbar).
    private var showsSamples: Bool {
        #if DEBUG
        return purchases.products.isEmpty && !purchases.isLoading
        #else
        return false
        #endif
    }

    private struct Option {
        let yearly: Bool
        let price: String
        let note: String
        let product: Product?
        let trialDays: Int
    }

    private var options: [Option] {
        if showsSamples {
            let config = core.config.subscriptions
            let style = Decimal.FormatStyle.Currency(code: "EUR").locale(LanguageSettings.locale)
            let yearly = Decimal(config.sampleYearlyPrice)
            return [
                Option(yearly: true, price: yearly.formatted(style),
                       note: T("plus.per.year.month", (yearly / 12).formatted(style)), product: nil, trialDays: config.trialDays),
                Option(yearly: false, price: Decimal(config.sampleMonthlyPrice).formatted(style),
                       note: T("plus.per.month"), product: nil, trialDays: config.trialDays)
            ]
        }
        var list: [Option] = []
        if let product = purchases.yearly {
            list.append(Option(yearly: true, price: product.displayPrice,
                               note: T("plus.per.year.month", (product.price / 12).formatted(product.priceFormatStyle)),
                               product: product, trialDays: purchases.trialDays(for: product)))
        }
        if let product = purchases.monthly {
            list.append(Option(yearly: false, price: product.displayPrice, note: T("plus.per.month"),
                               product: product, trialDays: purchases.trialDays(for: product)))
        }
        return list
    }

    private var selected: Option? {
        options.first { $0.yearly == yearlySelected } ?? options.first
    }

    private var schedule: TrialSchedule? {
        guard let selected, selected.trialDays > 0 else { return nil }
        return TrialSchedule(start: .today, days: selected.trialDays)
    }

    /// Kaufbereich scrollt bei großer Schrift mit, sonst steht er fest unten.
    private var pinsBuyArea: Bool { dynamicTypeSize < .xxLarge }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                topBar
                headline
                freeBlock
                plusList
                otherParent
                prices
                if let schedule {
                    reminderToggle(schedule)
                }
                if !pinsBuyArea { buyArea }
                links
            }
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 12)
        }
        .safeAreaInset(edge: .bottom) {
            if pinsBuyArea {
                buyArea
                    .padding(.horizontal, Style.gutter)
                    .padding(.vertical, 10)
                    .background(Style.background)
            }
        }
        .timecardBackground()
        .task {
            await purchases.loadProducts()
        }
        .task {
            promise = await Reminders.promise()
            reminderOn = promise == .sure
        }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { dismiss() }
        }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    // MARK: Kopf

    private var topBar: some View {
        HStack {
            Text(Brand.plusName)
                .font(Style.text(.body, weight: .bold))
                .foregroundStyle(Style.ink)
            Spacer()
            Button { dismiss() } label: {
                Text(T("plus.continue.free"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .frame(minWidth: Style.tap, minHeight: Style.tap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var headline: some View {
        Text(T("plus.headline.free"))
            .font(Style.head(.title))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Gratis und Plus

    /// „Bleibt gratis: Heute, Betreuungsplan und Kinder-Infos.“ mit Randlinie.
    private var freeBlock: some View {
        HStack(spacing: 0) {
            Rectangle().fill(Style.ink).frame(width: 3)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("plus.free.label")).font(Style.text(.body, weight: .bold))
                Text(T("plus.free.list")).font(Style.text(.body))
            }
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var plusList: some View {
        let holidays = store.data.state.map { T("plus.item.holidays.state", $0.officialName) } ?? T("plus.item.holidays.long")
        let items = [T("plus.item.expenses.long"), T("plus.item.photo.long"), holidays, T("plus.item.report.long")]
        return VStack(alignment: .leading, spacing: 10) {
            Rectangle().fill(Style.line).frame(height: 2).accessibilityHidden(true)
            Text(T("plus.with.title"))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Rectangle().fill(Style.homeA).frame(width: 14, height: 2)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 6 }
                        .accessibilityHidden(true)
                    Text(item)
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: Testwoche

    @ViewBuilder
    private func reminderToggle(_ schedule: TrialSchedule) -> some View {
        if let day = schedule.reminderDay {
            VStack(alignment: .leading, spacing: 4) {
                Toggle(isOn: Binding(
                    get: { reminderOn },
                    set: { on in
                        if on {
                            Task {
                                // Erst jetzt wird nach der Erlaubnis für Mitteilungen gefragt.
                                let allowed = await Reminders.requestPermission()
                                promise = await Reminders.promise()
                                reminderOn = allowed
                            }
                        } else {
                            reminderOn = false
                        }
                    }
                )) {
                    Text(T("plus.reminder.toggle", Fmt.dayShort(day)))
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                }
                .tint(Style.action)
                .disabled(promise == .none)
                Text(promise == .none ? T("plus.reminder.denied") : T("plus.reminder.note"))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Preise und Kauf

    @ViewBuilder
    private var prices: some View {
        if options.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if purchases.isLoading {
                    ProgressView()
                } else {
                    Text(T("plus.unavailable")).font(Style.text(.body)).foregroundStyle(Style.mute)
                    Button(T("plus.retry")) { Task { await purchases.reloadProducts() } }
                        .buttonStyle(LineButtonStyle())
                }
            }
        } else {
            VStack(spacing: 10) {
                ForEach(options, id: \.yearly) { option in
                    priceRow(option)
                }
            }
            if let selected, let schedule {
                (Text(T("plus.trial.days", "\(schedule.days)")).font(Style.text(.body, weight: .bold))
                 + Text(T("plus.trial.then", selected.price, selected.yearly ? T("plus.period.year") : T("plus.period.month")))
                    .font(Style.text(.body)))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Eine Laufzeit als Zeile: Auswahlkreis, „Jährlich“ mit Monatspreis, rechts der Preis.
    private func priceRow(_ option: Option) -> some View {
        let on = option.yearly == (selected?.yearly ?? true)
        return Button {
            Haptics.tick()
            yearlySelected = option.yearly
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: on ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(on ? Style.homeAText : Style.mute)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(option.yearly ? T("plus.yearly") : T("plus.monthly"))
                        .font(Style.text(.body, weight: on ? .semibold : .regular))
                    Text(option.note)
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(option.price)
                    .font(Style.number(.title3))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(Style.ink)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
            .overlay(RoundedRectangle(cornerRadius: Style.radius)
                .stroke(on ? Style.homeAAction : Style.line, lineWidth: on ? 2.5 : Style.lineWidth))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityLabel("\(option.yearly ? T("plus.yearly") : T("plus.monthly")), \(option.price), \(option.note)")
    }

    private var buyArea: some View {
        VStack(spacing: 8) {
            Button {
                Task { await buy() }
            } label: {
                if isPurchasing {
                    ProgressView().tint(Style.onHomeAAction)
                } else if let schedule {
                    Text(T("plus.cta.trial", "\(schedule.days)"))
                } else {
                    Text(T("plus.cta.start"))
                }
            }
            .buttonStyle(BlockButtonStyle.coral)
            .disabled(selected?.product == nil || isPurchasing)
            if let selected {
                Text(finePrint(selected))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func finePrint(_ option: Option) -> String {
        let period = option.yearly ? T("plus.period.year") : T("plus.period.month")
        var text: String
        if let schedule {
            text = T("plus.fine.trial", Fmt.dayFull(schedule.chargeDay), option.price, period)
        } else {
            text = T("plus.fine.plain", option.price, period)
        }
        if showsSamples { text = T("plus.fine.sample") + " " + text }
        return text
    }

    private func buy() async {
        guard let option = selected, let product = option.product else { return }
        let plan = schedule
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if let plan, reminderOn {
                    await PlusReminder.schedule(plan, price: product.displayPrice)
                }
                dismiss()
            case .pending:
                message = T("plus.pending")
            case .cancelled:
                break
            }
        } catch {
            message = error.localizedDescription
        }
    }

    // MARK: Fuß

    /// „Jana braucht kein Abo.“ früh und gut sichtbar.
    private var otherParent: some View {
        (Text(T("plus.other.free", store.name(.other))).font(Style.text(.body, weight: .bold))
         + Text(" " + T("plus.other.free.rest")).font(Style.text(.body)))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                linkButtons
            }
            VStack(alignment: .leading, spacing: 0) {
                linkButtons
            }
        }
        .font(Style.text(.footnote, weight: .semibold))
        .foregroundStyle(Style.ink)
    }

    @ViewBuilder private var linkButtons: some View {
        Button {
            Task {
                isRestoring = true
                let restored = await purchases.restore()
                isRestoring = false
                if restored { dismiss() } else { message = T("plus.restore.none") }
            }
        } label: { linkLabel(T("plus.restore")) }
            .disabled(isRestoring)
        Spacer(minLength: 8)
        Button { openURL(core.config.legal.privacy) } label: { linkLabel(T("plus.privacy")) }
        Spacer(minLength: 8)
        Button { openURL(core.config.legal.terms) } label: { linkLabel(T("plus.terms")) }
    }

    private func linkLabel(_ title: String) -> some View {
        Text(title)
            .underline()
            .lineLimit(1)
            .frame(minWidth: Style.tap, minHeight: Style.tap)
            .contentShape(Rectangle())
    }
}

/// Testwochen-Leiste: ein Feld je Tag, Kerben bei heute, Erinnerung und erster Zahlung.
struct TrialBar: View {
    let schedule: TrialSchedule
    let showsReminder: Bool
    @ScaledMetric(relativeTo: .footnote) private var cellHeight: CGFloat = 34

    var body: some View {
        let count = schedule.days + 1
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { index in
                    let day = schedule.start.adding(days: index)
                    let isCharge = index == schedule.days
                    Text(String(Fmt.weekdayShort(day).prefix(2)))
                        .font(Style.number(.footnote, weight: .regular))
                        .foregroundStyle(Style.onHome)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity, minHeight: cellHeight)
                        .background(isCharge ? Style.homeA : Style.homeB)
                        .overlay(alignment: .trailing) {
                            Rectangle().fill(Style.onHome.opacity(0.35)).frame(width: 1)
                        }
                }
            }
            .overlay {
                GeometryReader { proxy in
                    let column = proxy.size.width / CGFloat(count)
                    let marks = [0, showsReminder ? schedule.reminderDay.map { schedule.start.days(until: $0) } : nil, schedule.days]
                        .compactMap { $0 }
                    ForEach(marks, id: \.self) { index in
                        Rectangle()
                            .fill(Style.ink)
                            .frame(width: 3, height: proxy.size.height + 12)
                            .position(x: column * CGFloat(index), y: proxy.size.height / 2 + 6)
                    }
                }
            }
            .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top) { labels(alignments: true) }
                VStack(alignment: .leading, spacing: 6) { labels(alignments: false) }
            }
        }
        .padding(.top, 2)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func labels(alignments: Bool) -> some View {
        label(T("plus.trial.today", Fmt.dayNumeric(schedule.start)), T("plus.trial.today.sub"), alignment: .leading)
        if alignments { Spacer(minLength: 6) }
        if showsReminder, let reminder = schedule.reminderDay {
            label("\(Fmt.weekdayShort(reminder)) \(Fmt.dayNumeric(reminder))", T("plus.trial.reminder"),
                  alignment: alignments ? .center : .leading)
            if alignments { Spacer(minLength: 6) }
        }
        label("\(Fmt.weekdayShort(schedule.chargeDay)) \(Fmt.dayNumeric(schedule.chargeDay))", T("plus.trial.charge"),
              alignment: alignments ? .trailing : .leading)
    }

    private func label(_ title: String, _ detail: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            Text(title).font(Style.number(.footnote))
            Text(detail).font(Style.text(.footnote))
        }
        .foregroundStyle(Style.ink)
        .multilineTextAlignment(alignment == .trailing ? .trailing : (alignment == .center ? .center : .leading))
        .fixedSize(horizontal: false, vertical: true)
    }
}
