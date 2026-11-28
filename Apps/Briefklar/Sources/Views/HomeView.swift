import SwiftUI
import SwiftData
import PhotoCore

/// Start wie ein Posteingang: was als Nächstes dran ist, welche Fristen laufen.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    let onScan: () -> Void
    let onShowAll: () -> Void

    private var open: [LetterCase] { Letters.sortedOpen(cases) }
    private var summary: Letters.Summary { Letters.summary(of: cases) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if cases.isEmpty {
                        firstLetter
                    } else {
                        if let next = open.first {
                            NavigationLink { LetterDetailView(item: next) } label: { NextUpCard(item: next) }
                                .buttonStyle(.plain)
                        } else {
                            allDone
                        }
                        HStack(spacing: 10) {
                            StatTile(value: "\(summary.open)", label: T("home.stat.open"), systemImage: "tray.full.fill")
                            StatTile(value: "\(summary.dueThisWeek + summary.overdue)", label: T("home.stat.week"), systemImage: "calendar")
                            StatTile(value: "\(summary.closed)", label: T("home.stat.closed"), systemImage: "checkmark.circle.fill")
                        }
                        if open.count > 1 {
                            HStack(alignment: .firstTextBaseline) {
                                SectionHeader(T("home.open"))
                                Button(T("home.all"), action: onShowAll)
                                    .font(theme.font(.subheadline, weight: .semibold))
                                    .tint(theme.accent)
                            }
                            ForEach(open.dropFirst().prefix(5)) { item in
                                NavigationLink { LetterDetailView(item: item) } label: { LetterRow(item: item) }
                                    .buttonStyle(.plain)
                            }
                        }
                        privacyLine
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("Briefklar")
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "envelope", tint: theme.accent)
                    }
                }
            }
        }
    }

    private var firstLetter: some View {
        VStack(alignment: .leading, spacing: 16) {
            Card(padding: 22) {
                VStack(alignment: .leading, spacing: 14) {
                    Image(systemName: "envelope.open.fill")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundStyle(theme.accent)
                    Text(T("home.empty.title")).font(theme.heading(.title2))
                    Text(T("home.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: onScan) { Label(T("scan.button"), systemImage: theme.scanSymbol) }
                        .buttonStyle(.primary)
                }
            }
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(T("home.how"))
                howRow(1, T("home.how.1"), "camera.fill")
                howRow(2, T("home.how.2"), "text.bubble.fill")
                howRow(3, T("home.how.3"), "checklist")
            }
            privacyLine
        }
    }

    private func howRow(_ number: Int, _ text: String, _ symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.accent)
                .frame(width: 34, height: 34)
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(theme.accent.opacity(0.35)))
            Text(text).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var allDone: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("home.done.title"), systemImage: "checkmark.seal.fill")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(.green)
                Text(T("home.done.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Button(action: onScan) { Label(T("scan.button"), systemImage: theme.scanSymbol) }
                    .buttonStyle(.secondary)
            }
        }
    }

    private var privacyLine: some View {
        Label(T("home.privacy"), systemImage: "lock.iphone")
            .font(theme.font(.footnote))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Der dringendste Brief mit Frist und aktuellem Schritt.
struct NextUpCard: View {
    @Environment(\.theme) private var theme
    let item: LetterCase

    private var days: Int? { item.deadline.map { Letters.daysLeft(until: $0) } }
    private var tint: Color { Letters.tint(days: days, urgency: item.urgency) }
    private var currentStep: LetterAnalysis.Step? {
        item.completedSteps < item.steps.count ? item.steps[item.completedSteps] : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(T("home.next")).font(theme.font(.caption, weight: .bold)).textCase(.uppercase).foregroundStyle(theme.accent)
                Spacer()
                if let days {
                    Text(Letters.countdownText(days))
                        .font(theme.font(.caption, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(tint, in: Capsule())
                }
            }
            HStack(spacing: 12) {
                SenderIcon(kind: item.senderKind, size: 46)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title).font(theme.heading(.title3)).multilineTextAlignment(.leading).lineLimit(2)
                    Text(item.sender).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            if let deadline = item.deadline {
                Label(T("home.next.due", deadline.formatted(date: .complete, time: .omitted)), systemImage: "calendar.badge.clock")
                    .font(theme.font(.subheadline, weight: .semibold))
            }
            if let currentStep {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("home.next.step", item.completedSteps + 1, item.steps.count))
                        .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    HStack {
                        Text(currentStep.title).font(theme.font(.headline, weight: .semibold))
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill").font(.title2).foregroundStyle(theme.accent)
                    }
                    ProgressView(value: Double(item.completedSteps), total: Double(max(item.steps.count, 1)))
                        .tint(theme.accent)
                }
                .padding(12)
                .background(theme.accent.opacity(0.07), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(selected: true)
        .accessibilityElement(children: .combine)
    }
}
