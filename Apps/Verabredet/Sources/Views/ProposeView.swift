import SwiftUI
import PhotoCore

/// Vorschlagen auf einer Seite, alles vorausgewählt (Platz 1 „2B“, Abstimmung v2, Claude blind 23:20): oben der Satz, den
/// andere lesen, darunter Was · Wann (drei Vorschläge, zeitlich sortiert, „Andere Zeit“ klappt Tag und Uhrzeit auf) · Stadtteil.
/// Im besten Fall: ein Tipp auf „Plan aushängen“. Frühere Fassung (4 Schritte, 2A) ist als Bild in entwuerfe/v2/astra/screens.
struct ProposeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss

    @State private var what = T(ProposeView.suggestionKeys[0])
    @State private var custom = ""
    @State private var ownOpen = false
    @State private var day: Date = ProposeView.defaultDay()
    @State private var time = ProposeView.times[2]
    @State private var otherTime = false
    @State private var district = ""
    @State private var showPaywall = false
    @State private var error: String?
    @AppStorage(Prefs.rulesKey) private var rulesAccepted = false

    static let times = ["10:00", "11:30", "15:00", "18:00", "19:30"]
    static let suggestionKeys = ["propose.s1", "propose.s2", "propose.s3", "propose.s4", "propose.s5", "propose.s6"]

    private var plus: Bool { core.purchases.hasAccess }
    private var city: City { Cities.city(dating.me.cityID) }
    private var left: Int { dating.plansLeft(plus: plus, now: .now) }
    private var chosenDistrict: String { district.isEmpty ? (city.districts.first ?? "") : district }

    /// Nächster Samstag (oder heute + 1, wenn schon Samstag ist).
    static func defaultDay(now: Date = .now, calendar: Calendar = .current) -> Date {
        next(weekday: 7, now: now, calendar: calendar)
    }

    static func next(weekday: Int, now: Date = .now, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: now)
        for offset in 1...7 {
            if let d = calendar.date(byAdding: .day, value: offset, to: start), calendar.component(.weekday, from: d) == weekday { return d }
        }
        return calendar.date(byAdding: .day, value: 1, to: start) ?? start
    }

    /// Drei schnelle Zeiten (Fr 18:00, Sa 11:30, Sa 15:00), zeitlich sortiert.
    private var quickSlots: [(Date, String)] {
        let sat = Self.defaultDay(), fri = Self.next(weekday: 6)
        let slots: [(Date, String)] = [(sat, "15:00"), (fri, "18:00"), (sat, "11:30")]
        return slots.sorted { (Self.combine($0.0, $0.1) ?? .distantFuture) < (Self.combine($1.0, $1.1) ?? .distantFuture) }
    }

    private var days: [Date] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: .now)
        return (1...7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    static func combine(_ day: Date, _ time: String) -> Date? {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return Calendar.current.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: day)
    }

    private var startDate: Date? { Self.combine(day, time) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
            if !rulesAccepted {
                ScrollView { HouseRulesCard().padding(16) }
            } else if left == 0 {
                quotaFull
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("propose.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.horizontal, 16).padding(.bottom, 12)
                        sentence
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Palette.tint)
                        VStack(alignment: .leading, spacing: 22) {
                            whatSection
                            whenSection
                            districtSection
                            if let error { Text(error).font(Typo.small).foregroundStyle(Palette.warn) }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        .padding(.bottom, 24)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                bottom
            }
        }
        .paperBackground()
        .paywallCover($showPaywall)
    }

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Label(T("common.cancel"), systemImage: "xmark").labelStyle(.titleAndIcon)
            }
            .font(Typo.text(15, .medium, .body))
            .foregroundStyle(Palette.ink)
            Spacer()
            Text(T("propose.left", left, Quota.maxPlans(plus: plus))).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func sectionHead(_ title: String, action: String, _ run: @escaping () -> Void) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            Spacer(minLength: 8)
            Button(action, action: run).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.accent)
        }
    }

    private var whatSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHead(T("propose.what.kicker"), action: T("propose.what.ownToggle")) {
                withAnimation(.easeInOut(duration: 0.2)) { ownOpen.toggle() }
            }
            FlowLayout(spacing: 8) {
                ForEach(Self.suggestionKeys, id: \.self) { key in
                    WordChip(title: T(key), selected: what == T(key)) {
                        what = T(key)
                        Haptics.tick()
                    }
                }
            }
            if ownOpen {
                HStack(spacing: 8) {
                    TextField(T("propose.what.placeholder"), text: $custom)
                        .font(Typo.text(16, .regular, .body))
                        .padding(10)
                        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                        .submitLabel(.done)
                        .onSubmit(takeCustom)
                        .onChange(of: custom) { _, new in if new.count > 90 { custom = String(new.prefix(90)) } }
                    Button(T("common.ok"), action: takeCustom)
                        .font(Typo.text(15, .bold, .body))
                        .foregroundStyle(Palette.onAccent)
                        .padding(.horizontal, 14).frame(minHeight: 44)
                        .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                        .disabled(custom.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private var whenSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHead(T("propose.when.kicker"), action: T("propose.when.other")) {
                withAnimation(.easeInOut(duration: 0.2)) { otherTime.toggle() }
            }
            HStack(spacing: 0) {
                ForEach(Array(quickSlots.enumerated()), id: \.offset) { _, slot in
                    SegmentCell(title: "\(slot.0.weekdayShort) \(slot.1)",
                                selected: Calendar.current.isDate(slot.0, inSameDayAs: day) && time == slot.1, mono: true) {
                        day = slot.0; time = slot.1
                    }
                }
            }
            if otherTime {
                Kicker(text: T("propose.day"))
                HStack(spacing: 0) {
                    ForEach(days.prefix(4), id: \.self) { d in
                        SegmentCell(title: d.weekdayShort, sub: d.dayNumber, selected: Calendar.current.isDate(d, inSameDayAs: day)) { day = d }
                    }
                }
                HStack(spacing: 0) {
                    ForEach(days.dropFirst(4), id: \.self) { d in
                        SegmentCell(title: d.weekdayShort, sub: d.dayNumber, selected: Calendar.current.isDate(d, inSameDayAs: day)) { day = d }
                    }
                }
                Kicker(text: T("propose.time"))
                HStack(spacing: 0) {
                    ForEach(Self.times, id: \.self) { t in
                        SegmentCell(title: t, selected: time == t, mono: true) { time = t }
                    }
                }
            }
        }
    }

    private var districtSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("propose.district.kicker", city.name)).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            FlowLayout(spacing: 8) {
                ForEach(city.districts, id: \.self) { d in
                    WordChip(title: d, selected: chosenDistrict == d) {
                        district = d
                        Haptics.tick()
                    }
                }
            }
        }
    }

    /// Der Lückensatz: feste Vorlage je Sprache, Teile hervorgehoben (Was grün unterstrichen, Wann im Leuchtmarker).
    private var sentence: some View {
        let dayText = day.weekdayLong
        let segments = ProposalSentence.segments(
            template: T("propose.sentence"),
            what: what.isEmpty ? T("propose.gap.what") : what,
            day: dayText, time: time,
            district: chosenDistrict
        )
        let text = segments.reduce(Text("")) { acc, seg in acc + styled(seg) }
        return text
            .font(Typo.head(22, .title2))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(ProposalSentence.plain(template: T("propose.sentence"), what: what.isEmpty ? T("propose.gap.what") : what,
                                                        day: dayText, time: time,
                                                        district: chosenDistrict))
    }

    private func styled(_ seg: ProposalSentence.Segment) -> Text {
        switch seg.part {
        case .none:
            return Text(seg.text)
        case .what:
            return Text(seg.text).foregroundColor(what.isEmpty ? Palette.sub : Palette.accent).underline(true, color: what.isEmpty ? Palette.sub : Palette.accent)
        case .day, .time:
            return Text(seg.text).foregroundColor(Palette.onMarker).underline(true, color: Palette.marker)
        case .district:
            return Text(seg.text).foregroundColor(Palette.accent).underline(true, color: Palette.accent)
        }
    }

    private var bottom: some View {
        VStack(spacing: 8) {
            Button(T("propose.post")) { post() }.buttonStyle(.block)
                .disabled(what.isEmpty || chosenDistrict.isEmpty)
            Text(T("propose.privacy")).font(Typo.small).foregroundStyle(Palette.sub).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Palette.paper)
    }

    private var quotaFull: some View {
        VStack(alignment: .leading, spacing: 14) {
            DoubleRule()
            Text(T("propose.full.title")).font(Typo.head(28)).foregroundStyle(Palette.ink)
            Text(T("propose.full.body", Quota.maxPlans(plus: plus))).font(Typo.body).foregroundStyle(Palette.sub)
            Button(T("propose.full.mine")) { nav.tab = .mine; dismiss() }.buttonStyle(.blockOutline)
            if !plus {
                Button(T("propose.full.plus")) { showPaywall = true }.buttonStyle(.block)
            }
            Spacer()
        }
        .padding(16)
    }

    private func takeCustom() {
        let clean = custom.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        what = clean
        withAnimation(.easeInOut(duration: 0.2)) { ownOpen = false }
    }

    private func post() {
        guard let start = startDate else { return }
        do {
            try dating.propose(what: what, start: start, district: chosenDistrict, plus: plus, now: .now)
            Haptics.success()
            nav.tab = .mine
            dismiss()
        } catch DatingError.quotaReached {
            showPaywall = true
        } catch DatingError.planInPast {
            self.error = T("propose.error.past")
        } catch {
            self.error = T("propose.error")
        }
    }
}
