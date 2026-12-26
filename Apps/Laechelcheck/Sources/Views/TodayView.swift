import SwiftUI
import SwiftData
import PhotoCore

/// Heute: das erste und das neueste vergleichbare Foto untereinander, darüber der Unterschied in Worten. Mit nur einem Foto
/// nennt der Titel die nächste Aufgabe.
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
    /// Neueste zuerst.
    let checks: [SmileCheck]
    let onScan: () -> Void
    let onDentist: () -> Void

    private var comparable: [SmileCheck] { TrendSet.comparable(checks) }
    /// Ein Foto, das nicht zählt, verschiebt den nächsten Termin nicht.
    private var nextPhoto: Date? { PhotoRhythm.nextPhoto(after: comparable.first?.date) }
    private var isPhotoDue: Bool { nextPhoto.map { $0 <= .now } ?? true }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Größte Schrift: Das letzte Wort steht in einer eigenen Zeile, damit „heller“ nie getrennt wird.
    private var title: String {
        guard isLarge, comparable.count > 1, let space = story.title.lastIndex(of: " ") else { return story.title }
        return story.title.replacingCharacters(in: space...space, with: "\n")
    }

    private var story: SmileStory {
        guard let overall = SmileStory.overall(comparable) else {
            return SmileStory(title: T("today.nonePoor.title"), detail: T("today.nonePoor.body"))
        }
        return isTaskInTitle ? SmileStory(title: taskTitle, detail: overall.detail) : overall
    }

    /// Mit nur einem Foto gibt es noch keinen Unterschied: Der Titel nennt die nächste Aufgabe, die Zeile am Knopf entfällt.
    private var isTaskInTitle: Bool { comparable.count == 1 }

    private var taskTitle: String {
        guard !isPhotoDue, let nextPhoto else { return T("today.photo.dueTitle") }
        return T("today.photo.nextTitle", isLarge ? Day.short(nextPhoto) : Day.full(nextPhoto))
    }

    /// Erstes und neuestes vergleichbares Foto; zählt noch keines, das neueste überhaupt.
    private var shown: [SmileCheck] {
        guard let newest = comparable.first, let first = comparable.last else { return Array(checks.prefix(1)) }
        return first.id == newest.id ? [first] : [first, newest]
    }

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TitleBlock(title: title, detail: isLarge && shown.count == 2 ? nil : story.detail)
                        .padding(.horizontal, Smile.margin)
                        .padding(.top, 14)
                    VStack(spacing: isLarge ? 10 : 0) {
                        ForEach(shown) { check in
                            CheckStrip(check: check, height: isLarge ? 104 : 182, note: check.countsInTrend ? nil : T("history.notCounted"))
                        }
                        if let waiting { waiting }
                    }
                    .padding(.top, 16)
                    // Größte Schrift: Titel, beide Fotos (mit Datum) und der Knopf stehen im ersten Bild.
                    if isLarge { photoButton.padding(.horizontal, Smile.margin).padding(.top, 16) }
                    VStack(alignment: .leading, spacing: 14) {
                        if let newest = checks.first, !newest.countsInTrend {
                            Text(T("today.newestPoor", Day.long(newest.date), SmileStory.poorReason(newest.analysis?.conditions)))
                                .font(.subheadline).foregroundStyle(Smile.lamp)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        BrushRow(checks: checks)
                        if let due = DentistPlan.upcoming, due <= .now { dentistLine }
                    }
                    .padding(.horizontal, Smile.margin)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                }
            }
            StatusCover()
        }
        .background(Smile.page.ignoresSafeArea())
        .bottomActions(isShown: !isLarge) { photoButton }
    }

    /// Solange erst ein Foto zählt, wartet darunter der Platz für das zweite.
    private var waiting: SheetStrip<SheetText>? {
        guard comparable.count == 1 else { return nil }
        let day = nextPhoto.flatMap { $0 > .now ? Day.short($0) : nil } ?? T("tab.today")
        return SheetStrip(label: day, height: 150, title: T("sheet.second.title"), detail: T("sheet.second.detail"))
    }

    private var photoButton: some View {
        VStack(spacing: 10) {
            if !isLarge, !isTaskInTitle { due }
            Button {
                Haptics.tap()
                onScan()
            } label: {
                CameraLabel(buttonText)
            }
            .buttonStyle(PillStyle(isPhotoDue ? .main : .soft))
            // Größte Schrift: „Heute“ steht schon im Knopf; nur ein späterer Termin braucht noch eine Zeile.
            if isLarge, !isPhotoDue, !isTaskInTitle { due }
        }
        .frame(maxWidth: .infinity)
    }

    private var buttonText: String {
        guard isLarge else { return T("today.take") }
        return T(isPhotoDue && !isTaskInTitle ? "today.take.now" : "history.take")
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

    private var dentistLine: some View {
        Button(action: onDentist) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("today.dentist.overdue")).font(.body.weight(.semibold)).foregroundStyle(Smile.ink)
                    Text(T("today.dentist.edit")).font(.subheadline).foregroundStyle(Smile.mute)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Smile.quiet).accessibilityHidden(true)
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
        PhotoTopPage(hasLightClock: true) {
            SmileStrip(picture: picture, height: 250, label: T("sample.label"), anchorY: 0.58, labelY: 0.58)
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
            CameraLabel(T("today.first.action"))
        }
        .buttonStyle(PillStyle())
    }
}
