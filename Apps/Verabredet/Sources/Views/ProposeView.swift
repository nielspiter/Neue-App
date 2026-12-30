import SwiftUI
import PhotoCore

/// Vorschlagen auf einer Seite, alles vorausgewählt: oben der Satz, wie andere ihn lesen, darunter Was · Wann · Wo und wie lange.
/// Im besten Fall ein Tipp auf „Plan veröffentlichen“. Eigener Text gilt sofort, ohne extra „OK“. Bei sehr großer Schrift stehen
/// die Fragen zuerst, dann der Satz, dann der Knopf.
struct ProposeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var suggestion = ProposeView.firstKeys[0]
    @State private var allIdeas = false
    @State private var custom = ""
    @State private var ownOpen = false
    /// Gewählte Zeit; bis dahin gilt die erste schnelle Zeit bei Tageslicht.
    @State private var picked: Date?
    @State private var otherTime = false
    @State private var wheelOpen = false
    @State private var minutes = 90
    @State private var district = ""
    @State private var showPaywall = false
    @State private var showEdit = false
    @State private var error: String?
    @AppStorage(Prefs.rulesKey) private var rulesAccepted = false
    @FocusState private var focused: Bool

    static let suggestionKeys = ["propose.s1", "propose.s2", "propose.s3", "propose.s4", "propose.s5", "propose.s6"]
    /// Sofort zu sehen; die anderen Ideen kommen mit „Mehr“ dazu.
    private static let firstKeys = ["propose.s3", "propose.s6", "propose.s2"]

    private var plus: Bool { core.purchases.hasAccess }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var city: City { Cities.city(dating.me.cityID) }
    private var left: Int { dating.plansLeft(plus: plus, now: nav.now) }
    private var chosenDistrict: String { district.isEmpty ? (city.districts.first ?? "") : district }
    private var what: String { Self.title(suggestion: T(suggestion), custom: custom, usesOwn: ownOpen) }
    /// Alle Zeiten auf dieser Seite gelten in der Stadt des Plans, auch auf Reisen.
    private var calendar: Calendar { city.calendar }
    private var slots: [Date] { Self.quickSlots(now: nav.now, calendar: calendar) }
    private var start: Date { picked ?? Self.firstChoice(slots, calendar: calendar) }

    /// Was veröffentlicht wird: der eigene Text, sobald das Feld offen ist, sonst der gewählte Vorschlag.
    static func title(suggestion: String, custom: String, usesOwn: Bool) -> String {
        usesOwn ? custom.trimmingCharacters(in: .whitespacesAndNewlines) : suggestion
    }

    static func next(weekday: Int, hour: Int, minute: Int, now: Date = .now, calendar: Calendar) -> Date {
        let base = calendar.startOfDay(for: now)
        for offset in 1...7 {
            if let day = calendar.date(byAdding: .day, value: offset, to: base), calendar.component(.weekday, from: day) == weekday,
               let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) { return date }
        }
        return base.addingTimeInterval(36 * 3_600)
    }

    /// Drei schnelle Zeiten (Fr 18:00, Sa 11:30, Sa 15:00), zeitlich sortiert.
    static func quickSlots(now: Date = .now, calendar: Calendar) -> [Date] {
        [next(weekday: 6, hour: 18, minute: 0, now: now, calendar: calendar),
         next(weekday: 7, hour: 11, minute: 30, now: now, calendar: calendar),
         next(weekday: 7, hour: 15, minute: 0, now: now, calendar: calendar)].sorted()
    }

    /// Vorausgewählt ist eine Zeit bei Tageslicht: Zum ersten Treffen mit Unbekannten schlägt die App nie von sich aus den Abend vor.
    static func firstChoice(_ slots: [Date], calendar: Calendar) -> Date {
        slots.first { DayLight.of($0, calendar: calendar) == .day } ?? slots.first ?? .now
    }

    /// Eigene Pläne gelten für die kommende Woche, frühestens in einer Stunde.
    static func range(now: Date = .now) -> ClosedRange<Date> {
        now.addingTimeInterval(3_600)...now.addingTimeInterval(8 * 86_400)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Mit Plus sind mehrere Pläne möglich: Dann steht oben, wie viele noch frei sind.
            SheetTop(title: plus ? T("propose.left", left, Quota.maxPlans(plus: true)) : T("propose.title")) { dismiss() }
            if dating.paused {
                ScrollView { PausedBanner().padding(.horizontal, Palette.margin) }
            } else if !rulesAccepted {
                ScrollView { HouseRulesCard().padding(.horizontal, Palette.margin).padding(.bottom, 24) }.scrollForScreenshots()
            } else if left == 0 {
                quotaFull
            } else {
                form
            }
        }
        .paperBackground()
        .onAppear(perform: restoreDraft)
        .onChange(of: ownOpen ? custom : "") { _, new in nav.proposeDraft = new }
        .paywallCover($showPaywall)
        .sheet(isPresented: $showEdit) {
            ProfileEditView(profile: dating.me, hint: T("edit.needed"), needsIntent: true) { dating.saveBasics($0) }
        }
        #if DEBUG
        .onAppear(perform: prepareScreenshot)
        #endif
    }

    /// Der eigene, noch nicht veröffentlichte Text steht nach dem Schließen wieder da.
    private func restoreDraft() {
        guard custom.isEmpty, !nav.proposeDraft.isEmpty else { return }
        custom = nav.proposeDraft
        ownOpen = true
    }

    #if DEBUG
    /// `-shotSunday YES`: der Plan aus dem Entwurf (Sonntag 14:00, Leopoldstadt).
    private func prepareScreenshot() {
        guard UserDefaults.standard.bool(forKey: "shotSunday") else { return }
        picked = Self.next(weekday: 1, hour: 14, minute: 0, now: nav.now, calendar: calendar)
        otherTime = true
        district = city.districts.contains("Leopoldstadt") ? "Leopoldstadt" : ""
    }
    #endif

    private var form: some View {
        FootPage {
            if big {
                Txt(T("propose.title"), .title).accessibilityAddTraits(.isHeader)
            } else {
                sentence.padding(.top, 12)
            }
            whatSection.padding(.top, big ? 22 : 34)
            whenSection.padding(.top, big ? 36 : 32)
            whereSection.padding(.top, big ? 36 : 32)
            if big { sentence.padding(.top, 44) }
        } foot: {
            if let error {
                Txt(error, .note, Palette.warn, weight: .medium).frame(maxWidth: .infinity, alignment: .leading)
            }
            Pill(T("propose.post")) { post() }
                .disabled(what.isEmpty)
                .accessibilityIdentifier("publishPlan")
            FootLine(text: T("propose.privacy"), centered: !big)
        }
    }

    /// Der Satz, den andere lesen: feste Vorlage je Sprache, Zeit und Ort in Jade.
    private var sentence: some View {
        let shown = what.isEmpty ? T("propose.gap.what") : what
        let day = PlanText.isThisWeek(start, now: nav.now, calendar: calendar) ? start.at(calendar).weekdayLong : start.at(calendar).longDay
        let segments = ProposalSentence.segments(template: T("propose.sentence"), what: shown, day: day, time: start.at(calendar).timeText,
                                                 district: chosenDistrict, duration: Durations.long(minutes))
        let plain = segments.map(\.text).joined()
        let points = Typo.fitting(plain, size: TextRole.title.points(typeSize), width: Typo.screenWidth - 40)
        let text = segments.reduce(Text(verbatim: "")) { acc, segment in
            acc + Text(verbatim: segment.text).foregroundColor(segment.accent ? Palette.accent : Palette.ink)
        }
        return text
            .font(Typo.inter(points, .semibold))
            .tracking(points * TextRole.title.tracking)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var ideas: [String] {
        guard allIdeas else { return Self.firstKeys }
        return Self.firstKeys + Self.suggestionKeys.filter { !Self.firstKeys.contains($0) }
    }

    private var whatSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading(T(big ? "propose.what.short" : "propose.what.kicker"))
            ChipRow {
                ForEach(ideas, id: \.self) { key in
                    Chip(title: T(key), selected: !ownOpen && suggestion == key) { choose(key) }
                }
                Chip(title: T("propose.what.ownToggle"), selected: ownOpen) {
                    ownOpen = true
                    focused = true
                    Haptics.tick()
                }
                if !allIdeas {
                    // Kein weiterer Vorschlag, deshalb ohne Kapsel.
                    LinkButton(T("propose.what.more")) { withAnimation(.easeInOut(duration: 0.2)) { allIdeas = true } }
                        .padding(.horizontal, 6)
                }
            }
            if ownOpen {
                TextField(T("propose.what.placeholder"), text: $custom, prompt: fieldPrompt(T("propose.what.placeholder")), axis: .vertical)
                    .lineLimit(1...4)
                    .modifier(FieldBox())
                    .focused($focused)
                    .submitLabel(.done)
                    .onChange(of: custom) { _, new in
                        // „Fertig“ auf der Tastatur schließt sie, statt eine leere Zeile zu setzen.
                        if new.contains("\n") { focused = false }
                        let clean = String(new.replacingOccurrences(of: "\n", with: "").prefix(90))
                        if clean != new { custom = clean }
                        error = nil
                    }
            }
        }
    }

    private func choose(_ key: String) {
        suggestion = key
        ownOpen = false
        focused = false
        error = nil
        Haptics.tick()
    }

    private var whenSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading(T("propose.when.kicker"))
            ChipRow {
                ForEach(slots, id: \.self) { slot in
                    Chip(title: slot.at(calendar).weekdayShort + " " + slot.at(calendar).timeText, selected: !otherTime && start == slot) {
                        picked = slot
                        otherTime = false
                        wheelOpen = false
                        error = nil
                        Haptics.tick()
                    }
                }
                Chip(title: otherTime ? start.at(calendar).weekdayShort + " " + start.at(calendar).timeText : T("propose.when.other"), selected: otherTime,
                     symbol: "chevron.up.chevron.down") {
                    focused = false
                    withAnimation(.easeInOut(duration: 0.2)) {
                        wheelOpen = otherTime ? !wheelOpen : true
                        otherTime = true
                    }
                }
                .accessibilityHint(T("propose.when.other"))
            }
            if otherTime, wheelOpen {
                DatePicker(T("propose.when.other"), selection: Binding(get: { start }, set: { picked = $0; error = nil }),
                           in: Self.range(now: nav.now), displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .environment(\.locale, AppLang.locale)
                    .environment(\.calendar, calendar)
                    .environment(\.timeZone, calendar.timeZone)
                    .frame(maxWidth: .infinity)
            }
            if let note = city.timeNote(at: start) { Txt(note, .note, Palette.sub) }
        }
    }

    @ViewBuilder
    private var whereSection: some View {
        if big {
            VStack(alignment: .leading, spacing: 12) {
                Heading(T("propose.where"))
                districtMenu
                Heading(T("propose.length")).padding(.top, 24)
                durationMenu
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Heading(T("propose.whereAndLength"))
                HStack(spacing: 8) {
                    districtMenu
                    durationMenu
                }
            }
        }
    }

    private var districtMenu: some View {
        Menu {
            Picker(T("propose.district.kicker", city.name), selection: Binding(get: { chosenDistrict }, set: { district = $0 })) {
                ForEach(city.districts, id: \.self) { Text($0).tag($0) }
            }
        } label: {
            ChipLabel(title: chosenDistrict, symbol: "chevron.up.chevron.down", wide: true)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("propose.district.kicker", city.name) + ": " + chosenDistrict)
    }

    private var durationMenu: some View {
        Menu {
            Picker(T("propose.length"), selection: $minutes) {
                ForEach(Durations.choices, id: \.self) { Text(Durations.long($0)).tag($0) }
            }
        } label: {
            ChipLabel(title: Durations.long(minutes), symbol: "chevron.up.chevron.down", wide: true)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("propose.length") + " " + Durations.long(minutes))
    }

    private var quotaFull: some View {
        FootPage {
            DuoCircles(left: .me, right: .nobody, state: .free, size: 120, spoken: false).padding(.top, 20)
            Txt(T("propose.full.title"), .title).padding(.top, 26).accessibilityAddTraits(.isHeader)
            Txt(P("propose.full.body", Quota.maxPlans(plus: plus))).padding(.top, 8)
        } foot: {
            Pill(T("propose.full.mine")) {
                nav.tab = .mine
                dismiss()
            }
            if !plus, AppRecipe.sellsPlus {
                Pill(T("propose.full.plus", Quota.plusPlans), .second) { showPaywall = true }
            }
        }
    }

    private func post() {
        focused = false
        error = nil
        do {
            try dating.propose(what: what, start: start, district: chosenDistrict, durationMinutes: minutes, plus: plus, now: nav.now)
            Haptics.success()
            custom = ""
            ownOpen = false
            nav.proposeDraft = ""
            nav.tab = .mine
            dismiss()
        } catch DatingError.quotaReached {
            // Die Seite zeigt dann von selbst, dass gerade kein Plan mehr frei ist.
            error = T("propose.full.title")
        } catch DatingError.planInPast {
            error = T("propose.error.past")
        } catch DatingError.profileIncomplete, DatingError.notAdult {
            showEdit = true
        } catch DatingError.textBlocked(let problem) {
            error = T(problem.messageKey)
        } catch {
            self.error = T("propose.error")
        }
    }
}
