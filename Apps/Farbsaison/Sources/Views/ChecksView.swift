import SwiftUI
import SwiftData
import PhotoCore

/// Anprobe: alle geprüften Teile mit Urteil, Bilanz (passend, Fehlkäufe vermieden) und Abzeichen.
struct ChecksView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \GarmentCheck.date, order: .reverse) private var checks: [GarmentCheck]
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var filter: CheckFilter = .all
    let onScan: () -> Void

    private var list: [GarmentCheck] { ColorInsights.filtered(checks, by: filter) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if checks.isEmpty {
                        EmptyStateView(
                            systemImage: "tshirt",
                            title: T("checks.empty.title"),
                            message: readings.isEmpty ? T("checks.empty.noType") : T("checks.empty.body"),
                            actionTitle: readings.isEmpty ? T("scan.button.face") : T("scan.button.garment"),
                            action: onScan
                        )
                        .padding(.top, 40)
                    } else {
                        stats
                        Picker(T("checks.filter"), selection: $filter) {
                            ForEach(CheckFilter.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        if list.isEmpty {
                            Text(T("checks.filter.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity).padding(.vertical, 24)
                        }
                        ForEach(list) { check in
                            NavigationLink { CheckDetailView(check: check) } label: { CheckRow(check: check) }
                                .buttonStyle(.plain)
                        }
                    }
                    SectionHeader(T("checks.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.checks"))
        }
    }

    private var stats: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(checks.count)", label: T("checks.count"), systemImage: "tshirt.fill")
            StatTile(value: ColorInsights.matchShare(checks).formatted(.percent.precision(.fractionLength(0))),
                     label: T("checks.share"), systemImage: "heart.fill")
            StatTile(value: "\(ColorInsights.avoidedMistakes(checks))", label: T("checks.avoided"), systemImage: "hand.raised.fill")
        }
    }
}

/// Zeile für ein geprüftes Teil.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: GarmentCheck

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                Group {
                    if let data = check.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else if let first = check.colors.first {
                        Color(hex: first)
                    } else {
                        theme.accent.opacity(0.12)
                    }
                }
                .frame(width: 52, height: 62)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    Text(check.displayName).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    HStack(spacing: 6) {
                        VerdictBadge(verdict: check.verdict)
                        if check.decision != .open {
                            Label(check.decision.title, systemImage: check.decision.symbol)
                                .font(theme.font(.caption))
                                .foregroundStyle(.secondary)
                        }
                    }
                    Text(check.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.tertiary)
                }
                Spacer(minLength: 0)
                HStack(spacing: -6) {
                    ForEach(Array(check.colors.prefix(3).enumerated()), id: \.offset) { _, color in
                        Circle().fill(Color(hex: color)).frame(width: 20, height: 20)
                            .overlay(Circle().stroke(Color.cardBackground, lineWidth: 2))
                    }
                }
                .accessibilityHidden(true)
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ein geprüftes Teil im Verlauf: gleiche Ansicht wie das Ergebnis, Entscheidung änderbar, löschbar.
struct CheckDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    let check: GarmentCheck
    @State private var confirmDelete = false

    var body: some View {
        Group {
            if let analysis = check.analysis {
                GarmentDetail(
                    image: check.photo.flatMap(UIImage.init(data:)),
                    garment: analysis.garment, tip: analysis.tip,
                    type: SeasonType(rawValue: check.typeRaw) ?? .softSummer,
                    decision: check.decision, isDemo: false,
                    onDecide: { decision in
                        check.decisionRaw = decision.rawValue
                        try? context.save()
                        Haptics.tick()
                        Achievements.evaluate(context: context, badges: badges)
                    }
                )
            } else {
                EmptyStateView(systemImage: "tshirt", title: check.displayName, message: T("check.noData"))
            }
        }
        .screenBackground()
        .navigationTitle(check.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive) { confirmDelete = true } label: { Label(T("common.delete"), systemImage: "trash") }
            }
        }
        .confirmationDialog(T("check.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive) {
                context.delete(check)
                try? context.save()
                dismiss()
            }
        }
    }
}
