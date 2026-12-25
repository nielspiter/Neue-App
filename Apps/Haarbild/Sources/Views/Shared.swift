import SwiftUI
import PhotoCore

extension HairMath.Verdict {
    var title: String {
        switch self {
        case .first: return T("verdict.first")
        case .unchanged: return T("verdict.unchanged")
        case .denser: return T("verdict.denser")
        case .thinner: return T("verdict.thinner")
        case .notComparable: return T("verdict.notComparable")
        }
    }

    /// Kurzes Wort für Listen.
    var short: String {
        switch self {
        case .first: return T("verdict.first.short")
        case .unchanged: return T("trend.stable")
        case .denser: return T("trend.up")
        case .thinner: return T("trend.down")
        case .notComparable: return T("trend.notComparable")
        }
    }
}

/// Erklärt die Signalfarbe unter dem Haarfeld, nur wenn sie vorkommt.
struct ChangeKey: View {
    let story: HairMath.Story

    private var hasAdded: Bool { changed(>) }
    private var hasMissing: Bool { changed(<) }

    private func changed(_ compare: (DensityLevel, DensityLevel) -> Bool) -> Bool {
        HairZone.allCases.contains { zone in
            guard let level = story.levels[zone], let old = story.previous[zone] else { return false }
            return compare(level, old)
        }
    }

    var body: some View {
        if hasAdded || hasMissing {
            VStack(alignment: .leading, spacing: 4) {
                if hasAdded { entry(T("key.added"), dash: []) }
                if hasMissing { entry(T("key.missing"), dash: [1, 4]) }
            }
        }
    }

    private func entry(_ text: String, dash: [CGFloat]) -> some View {
        HStack(spacing: 10) {
            HairMark()
                .stroke(Ink.signal, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: dash))
                .frame(width: 18, height: 14)
            Text(text).font(.subheadline).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Hinweis auf die Hautarztpraxis (plötzlicher oder fleckiger Ausfall, Rötung).
struct DoctorNote: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Ink.text).frame(height: 2)
            Text(T("doctor.title")).sectionTitle().padding(.top, 14)
            Text(text).font(.body).foregroundStyle(Ink.text).padding(.top, 6)
            Text(T("doctor.foot")).font(.subheadline).foregroundStyle(Ink.muted).padding(.top, 6)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Entpackte Fotos im Arbeitsspeicher, damit der Überblend-Regler nicht bei jedem Schritt neu lädt.
enum PhotoCache {
    private static let cache: NSCache<NSData, UIImage> = {
        let cache = NSCache<NSData, UIImage>()
        cache.countLimit = 24
        return cache
    }()

    static func image(_ data: Data) -> UIImage? {
        let key = data as NSData
        if let hit = cache.object(forKey: key) { return hit }
        guard let image = ImagePrep.downsampled(data: data, maxSide: 1400) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }

    static func removeAll() { cache.removeAllObjects() }
}

/// Foto einer Zone, füllt den angebotenen Platz; ohne Foto eine ruhige Fläche mit dem Zeichen der App.
struct ZonePhoto: View {
    let data: Data?
    var cornerRadius: CGFloat = 4

    var body: some View {
        Color.clear
            .overlay {
                if let data, let image = PhotoCache.image(data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack {
                        Ink.soft
                        HairMark().stroke(Ink.muted, style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                            .frame(width: 22, height: 18)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Pflegeschritt: links abhaken, rechts antippen für den Grund.
struct CareRow: View {
    let item: CareItem
    let doneThisWeek: Int
    let doneToday: Bool
    let isOpen: Bool
    let onToggle: () -> Void
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            HStack(alignment: .top, spacing: 6) {
                Button(action: onToggle) {
                    ZStack {
                        Circle().strokeBorder(Ink.muted, lineWidth: 1.5).opacity(doneToday ? 0 : 1)
                        Circle().fill(Ink.button).opacity(doneToday ? 1 : 0)
                        Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Ink.onButton)
                            .opacity(doneToday ? 1 : 0)
                    }
                    .frame(width: 26, height: 26)
                    .frame(width: 44, height: 52, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(doneToday ? T("care.undo.a11y", item.shownTitle) : T("care.do.a11y", item.shownTitle))

                Button(action: onOpen) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.shownTitle).font(.body).foregroundStyle(Ink.text)
                        if !item.isDaily {
                            Text(T("care.week", min(doneThisWeek, item.timesPerWeek), item.timesPerWeek))
                                .font(.subheadline).foregroundStyle(Ink.muted)
                        }
                        if isOpen {
                            Text(item.shownDetail).font(.subheadline).foregroundStyle(Ink.muted)
                            if item.fromCheck {
                                Text(T("care.fromCheck")).font(.subheadline).foregroundStyle(Ink.muted)
                            }
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 15)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("care.open.hint"))
            }
        }
    }
}

/// Termine des laufenden Halbjahres als Punkte; beschriftet sind nur der erste und der letzte.
struct PlanDots: View {
    let dates: [Date]
    /// Punkte mit gemachtem Check.
    var done: Set<Int> = []
    /// Punkt in der Signalfarbe (heute fällig oder als Nächstes dran).
    var current: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 0) {
                ForEach(dates.indices, id: \.self) { index in
                    dot(index)
                    if index < dates.count - 1 { Rectangle().fill(Ink.line).frame(height: 1) }
                }
            }
            .frame(height: 16)
            HStack(alignment: .firstTextBaseline) {
                Text(dates.first?.shortDay ?? "")
                Spacer(minLength: 12)
                Text(dates.last?.shortDay ?? "")
            }
            .font(.body)
            .foregroundStyle(Ink.text)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func dot(_ index: Int) -> some View {
        if index == current {
            Circle().fill(Ink.signal).frame(width: 14, height: 14)
        } else if done.contains(index) {
            Circle().fill(Ink.text).frame(width: 9, height: 9)
        } else {
            Circle().strokeBorder(Ink.muted, lineWidth: 1.2).frame(width: 9, height: 9)
        }
    }
}

extension HairPlan {
    /// Welche Termine schon einen Check haben: ab einer Woche vorher bis eine Woche vor dem nächsten Termin.
    static func doneDates(_ dates: [Date], checks: [Date], calendar: Calendar = .current) -> Set<Int> {
        func weekBefore(_ date: Date) -> Date { calendar.date(byAdding: .day, value: -7, to: date) ?? date }
        return Set(dates.indices.filter { index in
            let start = weekBefore(dates[index])
            let end = index + 1 < dates.count ? weekBefore(dates[index + 1]) : Date.distantFuture
            return checks.contains { $0 >= start && $0 < end }
        })
    }
}
