import SwiftUI
import SwiftData
import PhotoCore

/// Woche vorplanen (Vorbild der Idee: Planer bei Whering): je Tag ein Anlass, Stilfaden verteilt Kombis aus dem Schrank
/// ohne dasselbe Oberteil an zwei Tagen hintereinander. Gespeichert nur auf dem iPhone.
struct WeekPlanView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Query private var garments: [Garment]
    @AppStorage("stilfaden.weather") private var weatherRaw = Weather.mild.rawValue
    @State private var occasions: [Occasion] = Array(repeating: .casual, count: 7)
    @State private var tick = 0

    private var days: [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Calendar.current.startOfDay(for: .now)) }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                        row(index, day)
                    }
                } footer: {
                    Text(T("week.footer"))
                }
                Section {
                    Button { fill() } label: { Label(T("week.fill"), systemImage: "wand.and.stars") }
                        .disabled(garments.count < 3)
                    Button(T("week.clear"), role: .destructive) { clear() }
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("week.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.close")) { dismiss() } } }
            .onAppear(perform: loadOccasions)
        }
    }

    private func row(_ index: Int, _ day: Date) -> some View {
        let _ = tick
        let pieces = PlanStore.ids(for: day).compactMap { id in garments.first { $0.uid == id } }
        let names = pieces.map(\.name)
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(day.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)))
                    .font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                Picker(T("week.occasion"), selection: Binding(
                    get: { occasions[index] },
                    set: { occasions[index] = $0; saveOccasions() }
                )) {
                    ForEach(Occasion.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }
            if !pieces.isEmpty { OutfitPhotoStrip(pieces: pieces, height: 72, corner: 10) }
            Text(names.isEmpty ? T("week.open") : names.joined(separator: " · "))
                .font(theme.font(.footnote)).foregroundStyle(names.isEmpty ? .tertiary : .secondary)
        }
    }

    private func fill() {
        let plan = TripPlanner.plan(from: garments.map(\.piece), days: 7, occasions: occasions,
                                    weather: Weather(rawValue: weatherRaw) ?? .mild)
        for (index, day) in days.enumerated() where index < plan.days.count {
            PlanStore.set(plan.days[index].pieces.map(\.id), for: day)
        }
        Haptics.success()
        tick += 1
    }

    private func clear() {
        for day in days { PlanStore.set([], for: day) }
        tick += 1
    }

    private func loadOccasions() {
        if let saved = WeekOccasions.load() { occasions = saved }
    }

    private func saveOccasions() { WeekOccasions.save(occasions) }
}

/// Anlass je Wochentag, nur auf dem iPhone gespeichert.
enum WeekOccasions {
    static let key = "stilfaden.week.occasions"

    static func load(defaults: UserDefaults = .standard) -> [Occasion]? {
        let saved = (defaults.string(forKey: key) ?? "").split(separator: ",").compactMap { Occasion(rawValue: String($0)) }
        return saved.count == 7 ? saved : nil
    }

    static func save(_ occasions: [Occasion], defaults: UserDefaults = .standard) {
        defaults.set(occasions.map(\.rawValue).joined(separator: ","), forKey: key)
    }
}
