import SwiftUI
import Observation

/// Serien: wie viele Tage am Stück etwas erledigt wurde.
public enum Streaks {
    /// Aktuelle Serie (zählt auch, wenn heute noch nichts erfasst wurde, aber gestern) und beste Serie.
    public static func compute(dates: [Date], now: Date = CoreClock.now, calendar: Calendar = .current) -> (current: Int, best: Int) {
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        guard !days.isEmpty else { return (0, 0) }
        let sorted = days.sorted()
        var best = 1
        var run = 1
        for index in sorted.indices.dropFirst() {
            let gap = calendar.dateComponents([.day], from: sorted[index - 1], to: sorted[index]).day ?? 0
            run = gap == 1 ? run + 1 : 1
            best = max(best, run)
        }
        let today = calendar.startOfDay(for: now)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return (0, best) }
        var cursor = days.contains(today) ? today : yesterday
        var current = 0
        while days.contains(cursor) {
            current += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return (current, best)
    }
}

public struct Badge: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let detail: String
    public let systemImage: String

    public init(id: String, title: String, detail: String, systemImage: String) {
        self.id = id
        self.title = title
        self.detail = detail
        self.systemImage = systemImage
    }
}

/// Merkt sich freigeschaltete Abzeichen (nur auf dem Gerät).
@MainActor
@Observable
public final class BadgeStore {
    public let all: [Badge]
    public private(set) var unlocked: [String: Date]
    /// Gerade neu freigeschaltet, für die Feier-Anzeige.
    public var justUnlocked: Badge?
    private let key: String

    public init(badges: [Badge], storageKey: String = "core.badges") {
        self.all = badges
        self.key = storageKey
        let stored = UserDefaults.standard.dictionary(forKey: storageKey) as? [String: Double] ?? [:]
        self.unlocked = stored.mapValues { Date(timeIntervalSince1970: $0) }
    }

    public func isUnlocked(_ id: String) -> Bool { unlocked[id] != nil }

    /// Schaltet frei, wenn die Bedingung erfüllt ist und das Abzeichen noch fehlt.
    public func evaluate(_ id: String, when condition: Bool) {
        guard condition, unlocked[id] == nil, let badge = all.first(where: { $0.id == id }) else { return }
        unlocked[id] = CoreClock.now
        UserDefaults.standard.set(unlocked.mapValues { $0.timeIntervalSince1970 }, forKey: key)
        justUnlocked = badge
        Haptics.success()
    }

    public func reset() {
        unlocked = [:]
        UserDefaults.standard.removeObject(forKey: key)
    }
}

/// Raster aller Abzeichen, gesperrte sind ausgegraut.
public struct BadgeGrid: View {
    @Environment(\.theme) private var theme
    let store: BadgeStore

    public init(store: BadgeStore) { self.store = store }

    public var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 12)], spacing: 12) {
            ForEach(store.all) { badge in
                let unlocked = store.isUnlocked(badge.id)
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(unlocked ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.15)))
                            .frame(width: 58, height: 58)
                        Image(systemName: unlocked ? badge.systemImage : "lock.fill")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(unlocked ? theme.onAccent : .secondary)
                    }
                    Text(badge.title)
                        .font(theme.font(.caption, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .foregroundStyle(unlocked ? .primary : .secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(badge.title), \(unlocked ? L("badge.unlocked") : L("badge.locked")). \(badge.detail)")
            }
        }
    }
}

/// Feier-Banner für ein neues Abzeichen. Über `.badgeCelebration(store:)` einbinden.
struct BadgeCelebration: ViewModifier {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var store: BadgeStore

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if let badge = store.justUnlocked {
                HStack(spacing: 14) {
                    Image(systemName: badge.systemImage)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 48, height: 48)
                        .background(theme.gradient, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L("badge.new")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.readableAccent)
                        Text(badge.title).font(theme.font(.headline, weight: .bold))
                        Text(badge.detail).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .padding(14)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: .black.opacity(0.15), radius: 16, y: 6)
                .padding(.horizontal, 16)
                .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                .onTapGesture { store.justUnlocked = nil }
                .task(id: badge.id) {
                    try? await Task.sleep(nanoseconds: 3_500_000_000)
                    withAnimation(reduceMotion ? Motion.selectAnimation : .spring) { store.justUnlocked = nil }
                }
            }
        }
        .animation(reduceMotion ? Motion.selectAnimation : .spring(response: 0.45, dampingFraction: 0.8), value: store.justUnlocked)
    }
}

public extension View {
    func badgeCelebration(store: BadgeStore) -> some View {
        modifier(BadgeCelebration(store: store))
    }
}
