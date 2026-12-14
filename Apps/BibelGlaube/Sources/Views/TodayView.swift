import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Entwurf Start-B1): Tagesvers frei zwischen feinen Linien, heutiger Plan mit „Lesen“,
/// darunter Weiterlesen, Serie und Gebetsanliegen als ruhige Zeilen.
struct TodayView: View {
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @Query(filter: #Predicate<Prayer> { $0.answeredAt == nil }, sort: \Prayer.created, order: .reverse) private var openPrayers: [Prayer]

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var activePlan: PlanEnrollment? { enrollments.first { $0.finishedAt == nil && $0.plan != nil } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                dailyVerse
                planCard
                VStack(spacing: 0) {
                    Button { nav.open(Prefs.lastChapter) } label: {
                        LineRow(symbol: "book", title: T("today.continue"), detail: Prefs.lastChapter.label)
                    }
                    Divider().overlay(Palette.line)
                    LineRow(symbol: "flame", title: T("streak.days", ReadingStats.streak(readingDays)),
                            detail: T("today.streak.detail"), chevron: false)
                    Divider().overlay(Palette.line)
                    Button { nav.tab = "discover" } label: {
                        LineRow(symbol: "heart", title: openPrayers.first?.text ?? T("today.prayer.empty"),
                                detail: T("today.prayer.label"))
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale)).uppercased())
                .font(.caption.weight(.bold)).tracking(1.4).foregroundStyle(Palette.gold)
            Text(T("tab.today")).textRole(.title).foregroundStyle(Palette.ink)
        }
        .padding(.top, 8)
    }

    private var dailyVerse: some View {
        let ref = DailyVerse.ref()
        let text = Bible.text(translation)?.text(ref) ?? ""
        return VStack(spacing: 12) {
            HStack(spacing: 10) {
                Rectangle().fill(Palette.line).frame(height: 1)
                Text(T("today.verse").uppercased()).font(.caption.weight(.bold)).tracking(1.4).foregroundStyle(Palette.gold)
                    .fixedSize()
                Rectangle().fill(Palette.line).frame(height: 1)
            }
            Text("„\(text)“")
                .font(.system(.title3, design: .serif).italic())
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(ref.label) · \(translation.title)").font(.footnote).foregroundStyle(Palette.muted)
            ShareLink(item: "„\(text)“ — \(ref.label) (\(translation.title))") {
                Label(T("action.share"), systemImage: "square.and.arrow.up").font(.footnote.weight(.semibold))
            }
            .tint(Palette.accent)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var planCard: some View {
        if let enrollment = activePlan, let plan = enrollment.plan, let day = enrollment.progress.currentDay {
            let progress = enrollment.progress
            HStack(spacing: 0) {
                Rectangle().fill(Palette.accent).frame(width: 3)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        SectionLabel(T("today.plan"))
                        Text(T("plan.dayOf", day + 1, plan.length)).font(.footnote).foregroundStyle(Palette.muted).fixedSize()
                    }
                    Text(plan.title).font(.system(.title2, design: .serif)).foregroundStyle(Palette.ink)
                    Text(plan.days[day].label).textRole(.note).foregroundStyle(Palette.muted)
                    HStack(spacing: 16) {
                        ThinProgress(value: progress.fraction)
                        Button(T("action.read")) {
                            if let first = plan.days[day].chapters.first {
                                nav.open(first, plan: .init(planID: plan.id, day: day))
                            }
                        }
                        .buttonStyle(.ink)
                    }
                }
                .padding(16)
            }
            .background(Palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Palette.line, lineWidth: 1))
        } else {
            VStack(alignment: .leading, spacing: 10) {
                SectionLabel(T("today.plan"))
                Text(T("today.noPlan")).textRole(.body).foregroundStyle(Palette.ink)
                Button(T("today.choosePlan")) { nav.tab = "plans" }.buttonStyle(.ink)
            }
            .paperCard()
        }
    }
}
