import SwiftUI
import SwiftData
import PhotoCore

/// Start: Wann ist das nächste Vergleichsfoto dran, heute geputzt?, Färbe-Last der Woche, Zahnarzt-Termin.
struct TodayView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @Query(sort: \StainEntry.date, order: .reverse) private var diary: [StainEntry]

    let onScan: () -> Void
    let onDiary: () -> Void
    let onProfile: () -> Void

    @State private var brushTick = 0

    private var latest: SmileCheck? { TrendSet.comparable(checks).first }
    private var newestIsPoor: Bool { checks.first.map { !$0.countsInTrend } ?? false }
    private var nextPhoto: Date? { PhotoRhythm.nextPhoto(after: checks.first?.date) }
    private var photoDue: Bool { nextPhoto.map { $0 <= .now } ?? true }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(greeting).font(theme.heading(.title)).frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    if newestIsPoor {
                        Label(T("today.newestPoor"), systemImage: "exclamationmark.circle")
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let latest { latestCard(latest) } else { firstPhotoCard }
                    brushCard
                    stainCard
                    dentistCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.today"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        return hour < 11 ? T("today.hello.morning") : (hour < 18 ? T("today.hello.day") : T("today.hello.evening"))
    }

    private var firstPhotoCard: some View {
        Card {
            VStack(spacing: 12) {
                Image(systemName: "mouth.fill").font(.system(size: 44)).foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
                Text(T("today.first.title")).font(theme.heading(.title3)).multilineTextAlignment(.center)
                Text(T("today.first.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                Label(T("today.button.hint"), systemImage: "arrow.down.right")
                    .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(theme.accent)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func latestCard(_ check: SmileCheck) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    CheckPhoto(data: check.photo, height: 76).frame(width: 76)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("today.latest")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        Text(T("group.\(ShadeScale.group(of: check.stage))")).font(theme.heading(.title2))
                        Text(T("result.range", check.lowStage, check.highStage)).font(theme.font(.caption))
                        Text(check.date.formatted(date: .abbreviated, time: .omitted))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                ShadeLadder(stage: check.stage, range: check.lowStage...check.highStage, compact: true)
                Divider()
                if photoDue {
                    Label(T("today.photo.due"), systemImage: "camera.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                    // Kein zweiter Hauptknopf: Der Kamera-Knopf unten rechts ist der eine Weg zum Foto.
                    Label(T("today.button.hint"), systemImage: "arrow.down.right")
                        .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(theme.accent)
                } else if let nextPhoto {
                    Label(T("today.photo.next", nextPhoto.formatted(.dateTime.weekday(.wide).day().month(.wide))),
                          systemImage: "calendar")
                        .font(theme.font(.subheadline))
                }
            }
        }
    }

    private var brushCard: some View {
        let streak = BrushLog.streak
        return SmileCard(title: T("today.brush"), systemImage: "sparkles") {
            HStack(spacing: 10) {
                ForEach(BrushLog.Slot.allCases) { slot in
                    let done = BrushLog.isDone(slot)
                    Button {
                        BrushLog.toggle(slot)
                        brushTick += 1
                        Achievements.evaluate(checks: checks, diary: diary, badges: badges)
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: done ? "checkmark.circle.fill" : slot.symbol).font(.title2)
                            Text(slot.title).font(theme.font(.footnote, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 74)
                        .foregroundStyle(done ? theme.onAccent : theme.accent)
                        .background(
                            RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                                .fill(done ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.1)))
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(slot.title)
                    .accessibilityValue(done ? T("a11y.done") : T("a11y.open"))
                }
            }
            .id(brushTick)
            Text(streak.current > 0 ? T("today.streak", streak.current) : T("today.streak.none"))
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
        }
    }

    private var stainCard: some View {
        let points = StainLoad.points(diary)
        let level = StainLoad.level(points: points)
        return SmileCard(title: T("today.stains"), systemImage: "cup.and.saucer.fill") {
            HStack(alignment: .firstTextBaseline) {
                Text(T("load.\(level.rawValue)")).font(theme.heading(.title3))
                Spacer()
                Button(T("today.stains.add"), action: onDiary).font(theme.font(.subheadline, weight: .semibold))
            }
            ProgressView(value: min(Double(points), 35), total: 35)
                .tint(level == .high ? Color.orange : theme.accentSecondary)
                .accessibilityLabel(T("today.stains"))
                .accessibilityValue(T("load.\(level.rawValue)"))
            if let top = StainLoad.topKinds(diary, limit: 1).first {
                Label(top.tip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("today.stains.empty")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            SourceNote(.calculated, source: T("source.load"))
        }
    }

    private var dentistCard: some View {
        SmileCard(title: T("today.dentist"), systemImage: "cross.case.fill") {
            if let due = DentistPlan.upcoming {
                let overdue = due <= .now
                Text(overdue ? T("today.dentist.overdue") : T("today.dentist.next", due.formatted(.dateTime.month(.wide).year())))
                    .font(theme.font(.subheadline, weight: .semibold))
                Text(T("today.dentist.body")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("today.dentist.unknown")).font(theme.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("today.dentist.edit"), action: onProfile).font(theme.font(.subheadline, weight: .semibold))
        }
    }
}
