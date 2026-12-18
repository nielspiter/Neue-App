import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch-Eintrag sichern: nach dem Foto (mit dem, was die KI darin liest) oder ohne Foto (gratis, ohne Auswertung).
/// Stimmung und Satz bleiben auf dem Gerät; die Transite des Tages werden hier auf dem Gerät dazugerechnet.
struct DiaryEntrySheet: View {
    let image: UIImage?
    let reading: DiaryReading?
    let birth: BirthData?
    let onDone: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var companions: [Companion]
    @State private var mood = 3
    @State private var text = ""
    @State private var didSetMood = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: Ink.radius, style: .continuous))
                    }
                    if let reading, !reading.keywords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            InkLabel(text: T("diary.seen"))
                            FlowRow(items: reading.keywords)
                        }
                    }
                    if let reading, !reading.reflection.isEmpty {
                        Text(reading.reflection)
                            .font(InkFont.text(17))
                            .foregroundStyle(Ink.ink)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        InkLabel(text: T("diary.mood"))
                        MoodPicker(mood: $mood)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        InkLabel(text: T("diary.sentence"))
                        TextField(T("diary.sentence.placeholder"), text: $text, axis: .vertical)
                            .lineLimit(2...5)
                            .padding(14)
                            .background(Ink.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    if reading?.needsSupport == true || SupportCheck.needsHelp(text) {
                        Text(T("help.line"))
                            .font(InkFont.small())
                            .foregroundStyle(Ink.ink)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Ink.mist, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    Text(T("diary.private"))
                        .font(InkFont.small(12))
                        .foregroundStyle(Ink.mute)
                }
                .padding(20)
            }
            .background(Ink.sheet)
            .navigationTitle(T("diary.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel"), action: onDone)
                }
            }
            .safeAreaInset(edge: .bottom) {
                InkButton(title: T("diary.save"), action: save)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
            }
            .onAppear {
                guard !didSetMood else { return }
                didSetMood = true
                if let reading { mood = reading.suggestedMood }
            }
        }
    }

    private func save() {
        let natal = birth.map { NatalChart(birth: $0).positions } ?? [:]
        let keys = natal.isEmpty ? [] : Transits.today(natal: natal, at: .now, limit: 6).map(\.key)
        let photo = image.flatMap { $0.jpegData(compressionQuality: 0.6) }
        let entry = DiaryEntry(mood: mood, text: text.trimmingCharacters(in: .whitespacesAndNewlines), photo: photo,
                               keywords: reading?.keywords ?? [], reflection: reading?.reflection ?? "", transitKeys: keys)
        context.insert(entry)
        try? context.save()
        let count = (try? context.fetchCount(FetchDescriptor<DiaryEntry>())) ?? 0
        Achievements.evaluate(entries: count, companions: companions.count, badges: badges)
        onDone()
    }
}

/// Stimmung in 5 Stufen als feine Punkte-Reihe (kein Emoji, SOLL 9).
struct MoodPicker: View {
    @Binding var mood: Int

    var body: some View {
        HStack(spacing: 10) {
            ForEach(1...5, id: \.self) { level in
                Button {
                    mood = level
                } label: {
                    VStack(spacing: 6) {
                        Circle()
                            .fill(level <= mood ? Ink.midnight : Ink.line)
                            .frame(width: 14 + CGFloat(level) * 4, height: 14 + CGFloat(level) * 4)
                            .frame(height: 36)
                        Text(T("mood.\(level)"))
                            .font(InkFont.small(11))
                            .foregroundStyle(level == mood ? Ink.ink : Ink.mute)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("mood.\(level)"))
                .accessibilityAddTraits(level == mood ? .isSelected : [])
            }
        }
    }
}

/// Stichworte als feine Pillen, umbrechend.
struct FlowRow: View {
    let items: [String]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) { pills }
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) { ForEach(Array(items.prefix(3)), id: \.self) { pill($0) } }
                HStack(spacing: 6) { ForEach(Array(items.dropFirst(3)), id: \.self) { pill($0) } }
            }
        }
    }

    private var pills: some View { ForEach(items, id: \.self) { pill($0) } }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(InkFont.small())
            .foregroundStyle(Ink.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .overlay(Capsule().stroke(Ink.line, lineWidth: 1))
    }
}

/// Einfache Prüfung auf belastende Worte im Tagebuch-Satz (SOLL P10). Zeigt nur einen ruhigen Hilfe-Hinweis, bewertet nichts.
enum SupportCheck {
    static let words = ["suizid", "suicide", "umbringen", "kill myself", "nicht mehr leben", "selbstmord", "self-harm", "ritzen",
                        "suicidio", "suicídio", "suicidaire", "zelfmoord", "samobój"]

    static func needsHelp(_ text: String) -> Bool {
        let lower = text.lowercased()
        return words.contains { lower.contains($0) }
    }
}

/// Tagebuch-Übersicht mit Muster-Bericht (SOLL V2): Punkt-Streifen statt Balken, ehrlicher Satz mit Anzahl.
struct DiarySection: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \DiaryEntry.createdAt, order: .reverse) private var entries: [DiaryEntry]

    /// Muster-Bericht gehört zu Plus (Bezahlseite: Gratis „–“). Bildschirmfotos der CI zeigen ihn mit Beispieldaten.
    private var showsReport: Bool { core.purchases.hasAccess || UserDefaults.standard.bool(forKey: "seedDemo") }

    var body: some View {
        let report = PatternReport(entries: entries.map { (mood: $0.mood, keys: $0.transitKeys) })
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("diary.header")).font(InkFont.title(20))
                Spacer()
                Text(T("diary.days", entries.count)).font(InkFont.mono()).foregroundStyle(Ink.mute)
            }
            MoodStrip(moods: entries.prefix(28).reversed().map(\.mood))
            if report.isReady && !showsReport {
                Button {
                    core.isPaywallPresented = true
                } label: {
                    HStack {
                        Text(T("pattern.locked", report.days)).font(InkFont.text(15)).foregroundStyle(Ink.ink)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: "lock").foregroundStyle(Ink.midnight)
                    }
                }
                .buttonStyle(.plain)
            } else if report.isReady {
                if report.findings.isEmpty {
                    Text(T("pattern.none", report.days)).font(InkFont.text()).foregroundStyle(Ink.ink)
                } else {
                    ForEach(report.findings, id: \.key) { finding in
                        Text(T("pattern.finding", finding.days, TransitText.label(key: finding.key),
                               finding.moodWith.oneDecimal, finding.moodWithout.oneDecimal))
                            .font(InkFont.text())
                            .foregroundStyle(Ink.ink)
                    }
                }
                Text(T("pattern.caveat")).font(InkFont.small(12)).foregroundStyle(Ink.mute)
            } else {
                Text(T("pattern.wait", max(PatternReport.minimumDays - report.days, 0)))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.mute)
            }
            ForEach(entries.prefix(5)) { entry in
                HStack(alignment: .top, spacing: 12) {
                    Circle().fill(Ink.midnight.opacity(0.2 + 0.16 * Double(entry.mood))).frame(width: 10, height: 10).padding(.top, 5)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.createdAt, format: .dateTime.weekday(.wide).day().month())
                            .font(InkFont.small()).foregroundStyle(Ink.mute)
                        if !entry.text.isEmpty { Text(entry.text).font(InkFont.text(15)).foregroundStyle(Ink.ink) }
                        if !entry.keywords.isEmpty {
                            Text(entry.keywords.joined(separator: " · ")).font(InkFont.small(12)).foregroundStyle(Ink.mute)
                        }
                    }
                }
            }
        }
    }
}

/// Stimmung der letzten 28 Tage als Punkt-Streifen (Höhe = Stimmung).
struct MoodStrip: View {
    let moods: [Int]

    var body: some View {
        GeometryReader { geo in
            let step = geo.size.width / 28
            ZStack(alignment: .topLeading) {
                ForEach(0..<3, id: \.self) { i in
                    Rectangle().fill(Ink.line).frame(height: 1).offset(y: geo.size.height * CGFloat(i) / 2)
                }
                ForEach(Array(moods.enumerated()), id: \.offset) { index, mood in
                    Circle()
                        .fill(Ink.midnight)
                        .frame(width: 7, height: 7)
                        .offset(x: step * CGFloat(index) + step / 2 - 3.5,
                                y: geo.size.height * (1 - CGFloat(mood - 1) / 4) - 3.5)
                }
            }
        }
        .frame(height: 64)
        .accessibilityElement()
        .accessibilityLabel(T("diary.strip.a11y"))
    }
}
