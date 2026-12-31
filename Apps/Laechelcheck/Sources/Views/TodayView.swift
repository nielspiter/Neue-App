import SwiftUI
import SwiftData
import PhotoCore

/// Heute: das letzte Foto groß, direkt darunter das leere Blatt für das nächste. Der Titel nennt die Aufgabe, der Unterschied
/// zum ersten Foto ist nur eine kleine Zeile. Ist heute kein Foto dran, zeigt die Seite stattdessen das Ergebnis: erstes und
/// neuestes Foto untereinander, der nächste Termin steht am Knopf.
struct TodayView: View {
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    let onScan: () -> Void
    let onDentist: () -> Void

    var body: some View {
        if checks.isEmpty {
            FirstDayView(onScan: onScan)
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
        ZStack(alignment: .top) {
            ScreenReader {
                ScrollView {
                    if isLarge { largePage } else if showsTiles { tilePage } else { page }
                }
            }
            StatusCover()
        }
        .background(Smile.page.ignoresSafeArea())
        .bottomActions(isShown: !isLarge) {
            if showsTiles { tileActions } else { photoButton }
        }
    }

    // MARK: Neue Gestaltung

    /// Ein großes Foto und die Reihe als Kacheln; bei den größten Schriften bleibt der bisherige Aufbau.
    private var showsTiles: Bool { LookVariant.shown(lookRaw) == .bold && !isLarge }

    /// Titel und Zeile: Zählt das neueste Foto nicht, geht das vor. Die Stufe steht unter den Kacheln, nicht noch einmal hier.
    private var tileStory: SmileStory {
        if let poor = SmileStory.newestPoor(checks.first) { return poor }
        guard let trend = SmileStory.comparison(comparable)?.trend, trend.isTooEarly else { return SmileStory(title: title, detail: detail) }
        return SmileStory(title: title, detail: trend.verdict)
    }

    private var tilePage: some View {
        TileToday(checks: checks, comparable: comparable, story: tileStory, nextDay: isPhotoDue ? nil : nextPhoto, onScan: onScan) {
            habitRows
        }
    }

    private var tileActions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("today.estimate")).font(.footnote).foregroundStyle(Smile.mute)
                .fixedSize(horizontal: false, vertical: true)
            if SmileStory.newestPoor(checks.first) == nil {
                photoButton
            } else {
                Button {
                    Haptics.tap()
                    onScan()
                } label: {
                    CameraLabel(T("scan.button"))
                }
                .buttonStyle(PillStyle())
            }
        }
    }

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

    /// Putzen und Zahnarzt, in beiden Gestaltungen gleich.
    private var habitRows: some View {
        VStack(alignment: .leading, spacing: 14) {
            BrushRow(checks: checks)
            if let due = DentistPlan.upcoming, due <= .now {
                dentistLine(T("today.dentist.overdue"), detail: T("today.dentist.edit"))
            } else if DentistPlan.isOffered(photos: checks.count) {
                dentistLine(T("today.dentist.edit"), detail: T("today.dentist.offer"))
            }
        }
        .padding(.horizontal, Smile.margin)
        .padding(.bottom, 20)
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

/// „Heute geputzt“ mit morgens und abends.
private struct BrushRow: View {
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
