import SwiftUI
import SwiftData
import PhotoCore

/// Heute: das letzte Foto groß, direkt darunter das leere Blatt für das nächste. Der Titel nennt die Aufgabe, der Unterschied
/// zum ersten Foto ist nur eine kleine Zeile. Ist heute kein Foto dran, zeigt die Seite stattdessen das Ergebnis: erstes und
/// neuestes Foto untereinander, der nächste Termin steht am Knopf.
struct TodayView: View {
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    let onScan: () -> Void
    let onDentist: () -> Void

    var body: some View {
        if checks.isEmpty {
            if LookVariant.shown(lookRaw) == .bold { FirstDayLead(onScan: onScan) } else { FirstDayView(onScan: onScan) }
        } else {
            ComparisonToday(checks: checks, onScan: onScan, onDentist: onDentist)
        }
    }
}

private struct ComparisonToday: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neueste zuerst.
    let checks: [SmileCheck]
    let onScan: () -> Void
    let onDentist: () -> Void

    private var comparable: [SmileCheck] { TrendSet.comparable(checks) }
    /// Ein Foto, das nicht zählt, verschiebt den nächsten Termin nicht.
    private var nextPhoto: Date? { PhotoRhythm.nextPhoto(after: comparable.first?.date) }
    private var isPhotoDue: Bool { nextPhoto.map { $0 <= .now } ?? true }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Heute ist nichts zu tun und es gibt einen Unterschied zu sehen.
    private var showsPair: Bool { comparable.count > 1 && !isPhotoDue }
    /// Mit einem Foto, das zählt, nennt der Titel die nächste Aufgabe; die Zeile am Knopf entfällt.
    private var isTaskInTitle: Bool { !comparable.isEmpty && !showsPair }

    private var title: String {
        if showsPair, let story = SmileStory.overall(comparable) { return story.title }
        guard isTaskInTitle else { return T("today.nonePoor.title") }
        guard !isPhotoDue, let nextPhoto else { return T("today.photo.dueTitle") }
        return T("today.photo.nextTitle", isLarge ? Day.short(nextPhoto) : Day.full(nextPhoto))
    }

    /// „3 Stufen heller als am 28. November, geschätzt“ in einem Satz, damit Zahl und Tag zusammenbleiben.
    private var detail: String {
        guard let story = SmileStory.overall(comparable) else { return T("today.nonePoor.body") }
        return comparable.count >= ShadeTrend.photosForMeans && !showsPair ? [story.title, story.detail].joined(separator: " ") : story.detail
    }

    /// Neuestes vergleichbares Foto; zählt noch keines, das neueste überhaupt.
    private var shown: SmileCheck? { comparable.first ?? checks.first }

    var body: some View {
        content
            .bottomActions(isShown: !isLarge) {
                if isBold {
                    TodayActions(isDue: TodayResult<EmptyView>.isDue(checks, nextDay: nextDay),
                                 number: TodayResult<EmptyView>.dueNumber(checks, comparable: comparable, nextDay: nextDay), onScan: onScan)
                } else {
                    photoButton
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if isBold {
            resultPage
        } else {
            ZStack(alignment: .top) {
                ScreenReader {
                    ScrollView {
                        if isLarge { largePage } else { page }
                    }
                }
                StatusCover()
            }
            .background(Smile.page.ignoresSafeArea())
        }
    }

    // MARK: Neue Gestaltung

    /// Ergebnis zuerst, siehe `TodayResult`. Putzen steht dort nicht, sondern oben im Tagebuch.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Tag des nächsten Fotos; `nil` = heute.
    private var nextDay: Date? { isPhotoDue ? nil : nextPhoto }

    private var resultPage: some View {
        TodayResult(checks: checks, comparable: comparable, nextDay: nextDay, hasRow: hasDentistRow, onScan: onScan) {
            dentistRow
        }
    }

    // MARK: Bisherige Gestaltung

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: title, detail: detail)
                .padding(.horizontal, Smile.margin)
                .padding(.top, 14)
            VStack(spacing: 0) {
                if showsPair {
                    pair(height: 182)
                } else {
                    photo(height: 224)
                    waiting
                }
            }
            .padding(.top, 16)
            rows.padding(.top, 16)
        }
    }

    /// Größte Schrift: Titel, Foto, Unterschied und Knopf stehen im ersten Bild, alles Weitere folgt direkt darunter.
    private var largePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                TitleText(title).padding(.horizontal, Smile.margin)
                if showsPair { pair(height: 72) } else { photo(height: 104) }
                Text(detail).font(.body).foregroundStyle(Smile.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, Smile.margin)
                photoButton
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, Smile.margin)
            }
            .padding(.vertical, 14)
            rows.padding(.top, 8)
            if !showsPair { waiting }
        }
    }

    @ViewBuilder
    private func photo(height: CGFloat) -> some View {
        if let shown {
            CheckStrip(check: shown, height: height, note: shown.countsInTrend ? nil : T("history.notCounted"))
        }
    }

    /// Das Foto, mit dem der Vergleich beginnt, und das neueste.
    private func pair(height: CGFloat) -> some View {
        VStack(spacing: isLarge ? 10 : 0) {
            if let first = SmileStory.start(comparable) { CheckStrip(check: first, height: height) }
            if let newest = comparable.first { CheckStrip(check: newest, height: height) }
        }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let newest = checks.first, !newest.countsInTrend {
                Text(T("today.newestPoor", Day.long(newest.date), SmileStory.poorReason(newest.analysis?.conditions, light: newest.light)))
                    .font(.subheadline).foregroundStyle(Smile.lamp)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Smile.margin)
            }
            habitRows
        }
    }

    /// Putzen und Zahnarzt.
    private var habitRows: some View {
        VStack(alignment: .leading, spacing: 14) {
            BrushRow(checks: checks)
            dentistRow
        }
        .padding(.horizontal, Smile.margin)
        .padding(.bottom, 20)
    }

    private var isDentistDue: Bool { DentistPlan.upcoming.map { DentistPlan.isDue($0) } ?? false }
    private var hasDentistRow: Bool { isDentistDue || DentistPlan.isOffered(photos: checks.count) }

    /// Fällige Kontrolle oder das Angebot, den letzten Termin einzutragen; in beiden Gestaltungen gleich.
    @ViewBuilder
    private var dentistRow: some View {
        if isDentistDue {
            dentistLine(T("today.dentist.overdue"), detail: T("today.dentist.edit"))
        } else if hasDentistRow {
            dentistLine(T("today.dentist.edit"), detail: T("today.dentist.offer"))
        }
    }

    /// Der leere Platz für das nächste Foto: weißes Blatt mit seinem Datum.
    @ViewBuilder
    private var waiting: some View {
        if !comparable.isEmpty {
            let isSecond = comparable.count == 1
            let day = isPhotoDue ? nil : nextPhoto.map { Day.short($0) }
            SheetStrip(label: day ?? T("tab.today"), height: 112,
                       title: isSecond ? T("sheet.second.title") : T("sheet.next.title"), detail: T("sheet.second.detail"))
        }
    }

    private var photoButton: some View {
        VStack(spacing: 10) {
            if !isLarge, !isTaskInTitle { due }
            Button {
                Haptics.tap()
                onScan()
            } label: {
                CameraLabel(T(isLarge && isPhotoDue && !isTaskInTitle ? "scan.button.today" : "scan.button"))
            }
            .buttonStyle(PillStyle(isPhotoDue ? .main : .soft))
            // Größte Schrift: „Heute“ steht schon im Knopf; nur ein späterer Termin braucht noch eine Zeile darunter.
            if isLarge, !isPhotoDue, !isTaskInTitle { due }
        }
        .frame(maxWidth: .infinity)
    }

    private var due: some View {
        Text(dueText)
            .font(isPhotoDue ? .body.weight(.semibold) : .subheadline)
            .foregroundStyle(isPhotoDue ? Smile.ink : Smile.mute)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var dueText: String {
        guard !isPhotoDue, let nextPhoto else { return T("today.photo.due") }
        return T("today.photo.next", Day.full(nextPhoto))
    }

    private func dentistLine(_ title: String, detail: String) -> some View {
        Button(action: onDentist) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.body.weight(.semibold)).foregroundStyle(Smile.ink)
                    Text(detail).font(.subheadline).foregroundStyle(Smile.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                RowSymbol()
            }
            .multilineTextAlignment(.leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// „Heute geputzt“ mit morgens und abends: bisher auf „Heute“, in der neuen Gestaltung oben im Tagebuch.
struct BrushRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query private var diary: [StainEntry]
    let checks: [SmileCheck]
    /// `BrushLog` liegt in den Einstellungen des iPhones; der Zähler zeichnet nach dem Tippen neu.
    @State private var taps = 0

    var body: some View {
        let _ = taps
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 8))
        layout {
            Text(T("today.brush")).font(.body.weight(.semibold)).foregroundStyle(Smile.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(BrushLog.Slot.allCases) { slot in pill(slot, isDone: BrushLog.isDone(slot)) }
        }
    }

    private func pill(_ slot: BrushLog.Slot, isDone: Bool) -> some View {
        Button {
            Haptics.tick()
            BrushLog.toggle(slot)
            taps += 1
            Achievements.evaluate(checks: checks, diary: diary, badges: badges)
        } label: {
            HStack(spacing: 6) {
                if isDone { Image(systemName: "checkmark").font(.footnote.weight(.bold)).accessibilityHidden(true) }
                Text(slot.title).font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(isDone ? Smile.accent : Smile.ink)
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(isDone ? Smile.tint : Smile.soft, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isDone ? T("a11y.done") : T("a11y.open"))
    }
}

/// Erster Tag: was man für ein vergleichbares Foto braucht.
struct FirstDayView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onScan: () -> Void
    @State private var picture: SmilePicture?

    var body: some View {
        PhotoTopPage {
            SmileStrip(picture: picture, height: 200, label: T("sample.label"))
                .onAppear { if picture == nil { picture = Sample.firstDay.picture } }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("first.photo.a11y"))
        } content: {
            VStack(alignment: .leading, spacing: 14) {
                TitleText(T("first.title"))
                if typeSize.isAccessibilitySize { button }
                Fact(title: T("first.1.title"), detail: T("first.1.detail"))
                Fact(title: T("first.2.title"), detail: T("first.2.detail"))
                Fact(title: T("first.3.title"), detail: T("first.3.detail"))
            }
            .padding(.horizontal, Smile.margin)
            .padding(.top, 22)
            .padding(.bottom, 20)
        }
        .bottomActions(isShown: !typeSize.isAccessibilitySize) { button }
    }

    private var button: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            CameraLabel(T("scan.button"))
        }
        .buttonStyle(PillStyle())
    }
}

/// Erster Tag in der neuen Gestaltung: dasselbe, aber randlos mit dem Beispielfoto bis unter die Uhr wie „Heute“ danach.
struct FirstDayLead: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onScan: () -> Void
    @State private var picture: SmilePicture?

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        PhotoLeadPage(kind: .paper) { slot in
            HeroPhoto(picture: picture, height: slot.height, style: .alone, clock: slot.screen.clock, label: T("sample.label"))
                .lightClock(slot.isUnderClock && picture != nil)
                .onAppear { if picture == nil { picture = Sample.firstDay.picture } }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("first.photo.a11y"))
        } main: { screen in
            LeadTitle(text: T("first.title"), isSmall: screen.isSmall)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Smile.margin)
                .padding(.top, screen.isSmall ? 10 : 18)
            if isLarge { actions.padding(.horizontal, Smile.margin).padding(.top, 14) }
        } row: { screen in
            VStack(alignment: .leading, spacing: screen.isSmall ? 8 : 18) {
                Fact(title: T("first.1.title"), detail: T("first.1.detail"))
                Fact(title: T("first.2.title"), detail: T("first.2.detail"))
                Fact(title: T("first.3.title"), detail: T("first.3.detail"))
            }
            .padding(.horizontal, Smile.margin)
            .padding(.top, screen.isSmall ? 10 : 20)
            .padding(.bottom, 16)
        } more: { _ in
            EmptyView()
        }
        .bottomActions(isShown: !isLarge) { actions }
    }

    private var actions: some View { TodayActions(isDue: true, number: nil, onScan: onScan) }
}
