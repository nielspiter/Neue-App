import SwiftUI
import PhotoCore

/// Vorschlagen auf einer Seite, alles vorausgewählt (Platz 1 „2B“): oben Ortsbild und Satz, wie andere sie sehen, darunter Was · Wann ·
/// Dauer · Stadtteil. Im besten Fall ein Tipp auf „Plan aushängen“. Eigener Text gilt sofort, ohne extra „OK“.
struct ProposeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var suggestion = ProposeView.suggestionKeys[0]
    @State private var custom = ""
    @State private var ownOpen = false
    @State private var start = ProposeView.quickSlots()[0]
    @State private var otherTime = false
    @State private var minutes = 120
    @State private var district = ""
    @State private var showPaywall = false
    @State private var showEdit = false
    @State private var error: String?
    @AppStorage(Prefs.rulesKey) private var rulesAccepted = false
    @FocusState private var focused: Bool

    static let suggestionKeys = ["propose.s1", "propose.s2", "propose.s3", "propose.s4", "propose.s5", "propose.s6"]

    private var plus: Bool { core.purchases.hasAccess }
    private var city: City { Cities.city(dating.me.cityID) }
    private var left: Int { dating.plansLeft(plus: plus, now: nav.now) }
    private var chosenDistrict: String { district.isEmpty ? (city.districts.first ?? "") : district }

    private var what: String { Self.title(suggestion: T(suggestion), custom: custom, usesOwn: ownOpen) }

    /// Was ausgehängt wird: der eigene Text, sobald das Feld offen ist, sonst der gewählte Vorschlag.
    static func title(suggestion: String, custom: String, usesOwn: Bool) -> String {
        usesOwn ? custom.trimmingCharacters(in: .whitespacesAndNewlines) : suggestion
    }

    static func next(weekday: Int, hour: Int, minute: Int, now: Date = .now, calendar: Calendar = .current) -> Date {
        let base = calendar.startOfDay(for: now)
        for offset in 1...7 {
            if let day = calendar.date(byAdding: .day, value: offset, to: base), calendar.component(.weekday, from: day) == weekday,
               let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) { return date }
        }
        return base.addingTimeInterval(36 * 3_600)
    }

    /// Drei schnelle Zeiten (Fr 18:00, Sa 11:30, Sa 15:00), zeitlich sortiert.
    static func quickSlots(now: Date = .now, calendar: Calendar = .current) -> [Date] {
        [next(weekday: 6, hour: 18, minute: 0, now: now, calendar: calendar),
         next(weekday: 7, hour: 11, minute: 30, now: now, calendar: calendar),
         next(weekday: 7, hour: 15, minute: 0, now: now, calendar: calendar)].sorted()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
            if dating.paused {
                ScrollView { PausedBanner().padding(20) }
            } else if !rulesAccepted {
                ScrollView { HouseRulesCard().padding(20) }
            } else if left == 0 {
                quotaFull
            } else {
                form
                bottom
            }
        }
        .paperBackground()
        .paywallCover($showPaywall)
        .sheet(isPresented: $showEdit) {
            ProfileEditView(profile: dating.me, hint: T("edit.needed")) { dating.saveBasics($0) }
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Ort und Himmel folgen der Auswahl: Man sieht den Plan, bevor man ihn aushängt.
                PlanPicture(what: what, start: start, state: .free, colors: DuoColors(host: Palette.you), ratio: 2)
                sentence.padding(.top, 16)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 26) {
                    whatSection
                    whenSection
                    VStack(spacing: 0) {
                        menuRow(T("propose.district.kicker", city.name), value: chosenDistrict) {
                            Picker(T("propose.step.district"), selection: Binding(get: { chosenDistrict }, set: { district = $0 })) {
                                ForEach(city.districts, id: \.self) { Text($0).tag($0) }
                            }
                        }
                        Hair()
                        menuRow(T("fact.duration"), value: Durations.text(minutes)) {
                            Picker(T("fact.duration"), selection: $minutes) {
                                ForEach(Durations.choices, id: \.self) { Text(Durations.text($0)).tag($0) }
                            }
                        }
                        Hair()
                    }
                }
                .padding(.top, 24)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var topBar: some View {
        HStack {
            Button(T("common.cancel")) { dismiss() }
                .buttonStyle(.plain)
                .font(Typo.text(16, .medium, .body))
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
            Spacer(minLength: 12)
            Text(T("propose.left", left, Quota.maxPlans(plus: plus))).font(Typo.small).foregroundStyle(Palette.sub)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private var whatSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(T("propose.what.kicker"))
            FlowLayout(spacing: 8) {
                ForEach(Self.suggestionKeys, id: \.self) { key in
                    WordChip(title: T(key), selected: !ownOpen && suggestion == key) {
                        suggestion = key
                        ownOpen = false
                        focused = false
                        error = nil
                        Haptics.tick()
                    }
                }
                WordChip(title: T("propose.what.ownToggle"), selected: ownOpen) {
                    ownOpen = true
                    focused = true
                    Haptics.tick()
                }
            }
            if ownOpen {
                TextField(T("propose.what.placeholder"), text: $custom)
                    .font(Typo.text(17, .regular, .body))
                    .foregroundStyle(Palette.ink)
                    .padding(14)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
                        .stroke(focused ? Palette.accent : Palette.hair, lineWidth: 1))
                    .focused($focused)
                    .submitLabel(.done)
                    .onChange(of: custom) { _, new in
                        if new.count > 90 { custom = String(new.prefix(90)) }
                        error = nil
                    }
            }
        }
    }

    private var whenSection: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return VStack(alignment: .leading, spacing: 12) {
            sectionTitle(T("propose.when.kicker"))
            layout {
                ForEach(Self.quickSlots(), id: \.self) { slot in
                    SegmentCell(title: "\(slot.weekdayShort) \(slot.timeText)", selected: !otherTime && start == slot) {
                        start = slot
                        otherTime = false
                        Haptics.tick()
                    }
                }
            }
            SegmentCell(title: otherTime ? start.shortDayTime : T("propose.when.other"), selected: otherTime) {
                withAnimation(.easeInOut(duration: 0.2)) { otherTime = true }
            }
            if otherTime {
                DatePicker(T("propose.when.other"), selection: $start, in: Self.range(), displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
            }
        }
    }

    /// Eigene Pläne gelten für die kommende Woche (wie das Wochenblatt), frühestens in einer Stunde.
    static func range(now: Date = .now) -> ClosedRange<Date> {
        now.addingTimeInterval(3_600)...now.addingTimeInterval(8 * 86_400)
    }

    private func menuRow<Items: View>(_ title: String, value: String, @ViewBuilder items: () -> Items) -> some View {
        Menu { items() } label: {
            HStack(spacing: 10) {
                Text(title).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text(value).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.accent)
                    .multilineTextAlignment(.trailing)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.sub)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Der Satz, den andere lesen: feste Vorlage je Sprache, die gewählten Teile in Grün.
    private var sentence: some View {
        let shown = what.isEmpty ? T("propose.gap.what") : what
        let segments = ProposalSentence.segments(template: T("propose.sentence"), what: shown, day: start.longDay,
                                                 time: start.timeText, district: chosenDistrict)
        return segments.reduce(Text("")) { acc, seg in
            acc + Text(seg.text).foregroundColor(seg.part == nil ? Palette.ink : Palette.accent)
        }
        .font(Typo.head(22, .title3))
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bottom: some View {
        VStack(spacing: 8) {
            if let error {
                Text(error).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(T("propose.post")) { post() }.buttonStyle(.block)
                .disabled(what.isEmpty)
            NoteLine(text: T("propose.privacy"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Palette.paper)
        .overlay(alignment: .top) { Hair() }
    }

    private var quotaFull: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("propose.full.title")).font(Typo.head(28)).foregroundStyle(Palette.ink)
                Text(T("propose.full.body", Quota.maxPlans(plus: plus))).font(Typo.body).foregroundStyle(Palette.sub)
                Button(T("propose.full.mine")) { nav.tab = .mine; dismiss() }.buttonStyle(.block)
                if !plus {
                    Button(T("propose.full.plus", Quota.plusPlans)) { showPaywall = true }.buttonStyle(.blockOutline)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(20)
        }
    }

    private func post() {
        focused = false
        do {
            try dating.propose(what: what, start: start, district: chosenDistrict, durationMinutes: minutes, plus: plus, now: .now)
            Haptics.success()
            nav.tab = .mine
            dismiss()
        } catch DatingError.quotaReached {
            showPaywall = true
        } catch DatingError.planInPast {
            self.error = T("propose.error.past")
        } catch DatingError.profileIncomplete, DatingError.notAdult {
            showEdit = true
        } catch DatingError.textBlocked(let problem) {
            self.error = T(problem.messageKey)
        } catch {
            self.error = T("propose.error")
        }
    }
}
