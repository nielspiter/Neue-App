import SwiftUI
import PhotoCore

/// Vorschlagen als Lückensatz in vier Tipps (Platz 1, SOLL.md P2): 1 Was (Vorschlag antippen) · 2 Wann (Samstag 15:00 ist
/// vorgewählt, „Weiter“) · 3 Stadtteil (antippen) · 4 Senden. Der Satz oben zeigt sofort, was andere lesen werden.
struct ProposeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss

    enum Step: Int, CaseIterable { case what = 1, when, district, send }

    @State private var step: Step = .what
    @State private var what = ""
    @State private var custom = ""
    @State private var day: Date = ProposeView.defaultDay()
    @State private var time = ProposeView.times[2]
    @State private var district = ""
    @State private var showPaywall = false
    @State private var error: String?
    @AppStorage(Prefs.rulesKey) private var rulesAccepted = false

    static let times = ["10:00", "11:30", "15:00", "18:00", "19:30"]
    static let suggestionKeys = ["propose.s1", "propose.s2", "propose.s3", "propose.s4", "propose.s5", "propose.s6"]

    private var plus: Bool { core.purchases.hasAccess }
    private var city: City { Cities.city(dating.me.cityID) }
    private var left: Int { dating.plansLeft(plus: plus, now: .now) }

    /// Nächster Samstag (oder heute + 1, wenn schon Samstag ist).
    static func defaultDay(now: Date = .now, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: now)
        for offset in 1...7 {
            if let d = calendar.date(byAdding: .day, value: offset, to: start), calendar.component(.weekday, from: d) == 7 { return d }
        }
        return calendar.date(byAdding: .day, value: 1, to: start) ?? start
    }

    private var days: [Date] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: .now)
        return (1...7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    private var startDate: Date? {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return Calendar.current.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: day)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
            if !rulesAccepted {
                ScrollView { HouseRulesCard().padding(16) }
            } else if left == 0 {
                quotaFull
            } else {
                steps
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        sentence
                        stepContent
                        if let error { Text(error).font(Typo.small).foregroundStyle(Palette.warn) }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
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

    private var steps: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Palette.hair).frame(height: Palette.hairline)
            HStack(spacing: 6) {
                ForEach(Step.allCases, id: \.rawValue) { s in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(stepTitle(s))
                            .font(Typo.text(12, s == step ? .bold : .regular, .caption))
                            .foregroundStyle(s.rawValue <= step.rawValue ? Palette.ink : Palette.sub)
                            .lineLimit(1).minimumScaleFactor(0.6)
                        Rectangle().fill(s == step ? Palette.accent : Color.clear).frame(height: 3)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(s == step ? .isSelected : [])
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            Hair()
        }
    }

    private func stepTitle(_ s: Step) -> String {
        let key: String
        switch s {
        case .what: key = "propose.step.what"
        case .when: key = "propose.step.when"
        case .district: key = "propose.step.district"
        case .send: key = "propose.step.send"
        }
        let done = s.rawValue < step.rawValue ? " ✓" : ""
        return "\(s.rawValue) \(T(key))\(done)"
    }

    /// Der Lückensatz: feste Vorlage je Sprache, Teile hervorgehoben (Was grün unterstrichen, Wann im Leuchtmarker).
    private var sentence: some View {
        let dayText = day.weekdayLong
        let segments = ProposalSentence.segments(
            template: T("propose.sentence"),
            what: what.isEmpty ? T("propose.gap.what") : what,
            day: dayText, time: time,
            district: district.isEmpty ? T("propose.gap.district") : district
        )
        let text = segments.reduce(Text("")) { acc, seg in acc + styled(seg) }
        return text
            .font(Typo.head(30, .title))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(ProposalSentence.plain(template: T("propose.sentence"), what: what.isEmpty ? T("propose.gap.what") : what,
                                                        day: dayText, time: time,
                                                        district: district.isEmpty ? T("propose.gap.district") : district))
    }

    private func styled(_ seg: ProposalSentence.Segment) -> Text {
        switch seg.part {
        case .none:
            return Text(seg.text)
        case .what:
            return Text(seg.text).foregroundColor(what.isEmpty ? Palette.sub : Palette.accent).underline(true, color: what.isEmpty ? Palette.sub : Palette.accent)
        case .day, .time:
            return step.rawValue >= Step.when.rawValue
                ? Text(seg.text).foregroundColor(Palette.onMarker).underline(true, color: Palette.marker)
                : Text(seg.text).foregroundColor(Palette.sub)
        case .district:
            return Text(seg.text).foregroundColor(district.isEmpty ? Palette.sub : Palette.accent).underline(true, color: district.isEmpty ? Palette.sub : Palette.accent)
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case .what:
            Kicker(text: T("propose.what.kicker"))
            FlowLayout(spacing: 8) {
                ForEach(Self.suggestionKeys, id: \.self) { key in
                    WordChip(title: T(key), selected: what == T(key)) {
                        what = T(key)
                        Haptics.tick()
                        withAnimation(.easeInOut(duration: 0.2)) { step = .when }
                    }
                }
            }
            Kicker(text: T("propose.what.own"))
            HStack(spacing: 8) {
                TextField(T("propose.what.placeholder"), text: $custom)
                    .font(Typo.text(16, .regular, .body))
                    .padding(10)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                    .submitLabel(.next)
                    .onSubmit(takeCustom)
                    .onChange(of: custom) { _, new in if new.count > 90 { custom = String(new.prefix(90)) } }
                Button(T("common.ok"), action: takeCustom)
                    .font(Typo.text(15, .bold, .body))
                    .foregroundStyle(Palette.onAccent)
                    .padding(.horizontal, 14).frame(minHeight: 44)
                    .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                    .disabled(custom.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        case .when:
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
        case .district:
            Kicker(text: T("propose.district.kicker", city.name))
            FlowLayout(spacing: 8) {
                ForEach(city.districts, id: \.self) { d in
                    WordChip(title: d, selected: district == d) {
                        district = d
                        Haptics.tick()
                        withAnimation(.easeInOut(duration: 0.2)) { step = .send }
                    }
                }
            }
        case .send:
            VStack(alignment: .leading, spacing: 0) {
                FactRow(label: T("fact.what"), value: what)
                FactRow(label: T("fact.when"), value: startDate?.shortDayTime ?? "")
                FactRow(label: T("fact.district"), value: "\(district), \(city.name)")
                FactRow(label: T("fact.place"), value: T("fact.place.value"))
            }
            Button(T("propose.change")) { withAnimation { step = .what } }
                .font(Typo.text(14, .medium, .subheadline))
                .foregroundStyle(Palette.sub)
        }
    }

    private var bottom: some View {
        VStack(spacing: 8) {
            switch step {
            case .what:
                EmptyView()
            case .when:
                Button(T("propose.next.district")) { withAnimation { step = .district } }.buttonStyle(.block)
            case .district:
                Button(T("propose.back")) { withAnimation { step = .when } }.buttonStyle(.blockOutline)
            case .send:
                Button(T("propose.post")) { post() }.buttonStyle(.block)
            }
            Text(T("propose.privacy")).font(Typo.small).foregroundStyle(Palette.sub).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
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
        withAnimation(.easeInOut(duration: 0.2)) { step = .when }
    }

    private func post() {
        guard let start = startDate else { return }
        do {
            try dating.propose(what: what, start: start, district: district, plus: plus, now: .now)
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
