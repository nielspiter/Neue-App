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

/// Ehrliche Bezahlseite (Entwurf bezahl-2 „Gratis und Plus nebeneinander“) mit Testwochen-Leiste (Idee aus bezahl-4):
/// was gratis bleibt und was Plus dazu bringt nebeneinander, zwei Preise, ein Knopf, „verlängert sich automatisch“,
/// „Jana braucht kein Abo“, Wiederherstellen, Bedingungen, Datenschutz.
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
                columns
                if let schedule {
                    TrialBar(schedule: schedule, showsReminder: reminderOn)
                    reminderToggle(schedule)
                }
                prices
                if !pinsBuyArea { buyArea }
                otherParent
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
                .font(Style.text(.subheadline))
                .foregroundStyle(Style.mute)
            Spacer()
            Button { dismiss() } label: {
                HStack(spacing: 6) {
                    Text(T("plus.notnow"))
                    Image(systemName: "xmark").font(.system(size: 13, weight: .bold))
                }
                .font(Style.text(.body, weight: .bold))
                .foregroundStyle(Style.ink)
                .frame(minWidth: Style.tap, minHeight: Style.tap)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var headline: some View {
        let word = T("plus.word")
        return Text(Highlight.text(T("plus.headline", word), highlight: word, color: Style.homeA))
            .font(Style.head(.title))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Gratis und Plus

    private var columns: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 0) {
                freeColumn
                plusColumn
            }
            .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 0) {
                freeColumn
                plusColumn
            }
        }
        .overlay(Rectangle().stroke(Style.line, lineWidth: Style.lineWidth))
    }

    private var freeColumn: some View {
        column(label: T("plus.free.label"), value: Money2.format(0), fill: Style.card, items: [
            (T("plus.free.plan"), T("plus.free.plan.sub")),
            (T("plus.free.today"), T("plus.free.today.sub")),
            (T("plus.free.children"), T("plus.free.children.sub"))
        ])
    }

    private var plusColumn: some View {
        let holidays = store.data.state.map { T("plus.item.holidays.state", $0.officialName) } ?? T("plus.item.holidays")
        return column(label: T("plus.with.label"), value: T("plus.with.value"), fill: Style.homeATint, items: [
            (T("plus.item.expenses"), T("plus.item.expenses.sub")),
            (T("plus.item.photo"), T("plus.item.photo.sub")),
            (holidays, T("plus.item.holidays.sub")),
            (T("plus.item.report"), T("plus.item.report.sub"))
        ])
    }

    private func column(label: String, value: String, fill: Color, items: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label.uppercased())
                .font(Style.number(.footnote, weight: .bold))
                .tracking(1.4)
                .foregroundStyle(Style.ink)
            Text(value)
                .font(Style.number(.title2))
                .foregroundStyle(Style.ink)
                .padding(.bottom, 6)
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.0).font(Style.text(.callout)).foregroundStyle(Style.ink)
                    Text(item.1).font(Style.text(.footnote)).foregroundStyle(Style.ink.opacity(0.8))
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { DashedRule(color: Style.mute) }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(fill)
        .overlay(Rectangle().stroke(Style.line, lineWidth: Style.lineWidth / 2))
        .accessibilityElement(children: .combine)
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
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 10) { priceBoxes }
                VStack(spacing: 10) { priceBoxes }
            }
        }
    }

    @ViewBuilder private var priceBoxes: some View {
        ForEach(options, id: \.yearly) { option in
            let on = option.yearly == (selected?.yearly ?? true)
            Button {
                Haptics.tick()
                yearlySelected = option.yearly
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(option.price)
                            .font(Style.number(.title2))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Spacer(minLength: 6)
                        Image(systemName: on ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundStyle(on ? Style.action : Style.mute)
                            .accessibilityHidden(true)
                    }
                    Text(option.note)
                        .font(Style.text(.footnote))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Style.ink)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 72, alignment: .topLeading)
                .background(on ? Style.homeBTint : Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
                .overlay(RoundedRectangle(cornerRadius: Style.radius)
                    .stroke(on ? Style.action : Style.line, lineWidth: on ? 2.5 : Style.lineWidth))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(on ? .isSelected : [])
            .accessibilityLabel("\(option.price), \(option.note)")
        }
    }

    private var buyArea: some View {
        VStack(spacing: 8) {
            Button {
                Task { await buy() }
            } label: {
                if isPurchasing {
                    ProgressView().tint(Style.onInk)
                } else if let schedule {
                    Text(T("plus.cta.trial", "\(schedule.days)"))
                } else {
                    Text(T("plus.cta.start"))
                }
            }
            .buttonStyle(BlockButtonStyle.ink)
            .disabled(selected?.product == nil || isPurchasing)
            if let selected {
                Text(finePrint(selected))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .multilineTextAlignment(.center)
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

    private var otherParent: some View {
        HStack(spacing: 0) {
            Rectangle().fill(Style.homeB).frame(width: 4)
            (Text(T("plus.other.free", store.name(.other))).font(Style.text(.body, weight: .bold))
             + Text(" " + T("plus.other.free.rest")).font(Style.text(.body)))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Style.card)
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
        Button { openURL(core.config.legal.terms) } label: { linkLabel(T("plus.terms")) }
        Spacer(minLength: 8)
        Button { openURL(core.config.legal.privacy) } label: { linkLabel(T("plus.privacy")) }
    }

    private func linkLabel(_ title: String) -> some View {
        Text(title)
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
