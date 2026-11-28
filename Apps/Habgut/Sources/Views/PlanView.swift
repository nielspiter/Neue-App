import SwiftUI
import SwiftData
import PhotoCore

/// Seite nach dem Fragebogen: Räume als Fahrplan, erster Blick auf die Versicherungssumme, was gratis ist.
struct PlanView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var rooms: [RoomKind] { Household.chosenRooms(answers) }
    private var area: Double { answers.double("area") ?? 0 }
    private var insured: Double { answers.double("insured") ?? 0 }
    private var flatRate: Double { area * InsuranceCheck.flatRatePerSqm }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Image(systemName: "house.lodge.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(theme.accent)
                        .accessibilityHidden(true)
                    Text(T("plan.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
                    Text(T("plan.sub", "\(rooms.count)")).font(theme.font(.body)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 24)

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("plan.check.title"), systemImage: "shield.lefthalf.filled")
                            .font(theme.font(.headline, weight: .semibold))
                        if area > 0 {
                            KeyValueRow(T("plan.check.flat", area.whole), value: Euro.euro(flatRate))
                        }
                        KeyValueRow(T("plan.check.insured"), value: insured > 0 ? Euro.euro(insured) : T("plan.check.unknown"))
                        Text(planHint).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("source.warentest")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(T("plan.rooms"))
                    RoadmapView(steps: steps)
                }

                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(T("plan.free.title"), systemImage: "gift.fill").font(theme.font(.headline, weight: .semibold))
                        Text(T("plan.free.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Label {
                    Text(T("privacy.photo")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "lock.iphone").foregroundStyle(theme.accent)
                }
                .padding(.horizontal, 4)
            }
            .padding(20)
            .padding(.bottom, 90)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.start", rooms.first?.title ?? "")) { start() }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
                .background(Color(uiColor: .systemBackground).opacity(0.94))
        }
        .screenBackground()
    }

    private var planHint: String {
        if insured <= 0 { return T("plan.check.hint.unknown") }
        if area > 0, insured < flatRate { return T("plan.check.hint.below") }
        return T("plan.check.hint.ok")
    }

    private var steps: [RoadmapStep] {
        var list: [RoadmapStep] = []
        for (index, room) in rooms.enumerated() {
            let first = index == 0
            list.append(RoadmapStep(
                id: room.rawValue, title: room.title,
                detail: first ? T("plan.step.first") : T("plan.step.later"),
                state: first ? .current : .upcoming
            ))
        }
        list.append(RoadmapStep(id: "receipts", title: T("plan.step.receipts"), detail: T("plan.step.receipts.d"), state: .upcoming))
        list.append(RoadmapStep(id: "export", title: T("plan.step.export"), detail: T("plan.step.export.d"), state: .upcoming))
        return list
    }

    private func start() {
        RoomSetup.ensureRooms(context: context, kinds: rooms)
        onContinue()
    }
}

/// Legt die gewählten Räume an, falls es noch keine gibt.
enum RoomSetup {
    @MainActor
    static func ensureRooms(context: ModelContext, kinds: [RoomKind]) {
        let count = (try? context.fetchCount(FetchDescriptor<Room>())) ?? 0
        guard count == 0 else { return }
        let now = Date.now
        for (index, kind) in kinds.enumerated() {
            let room = Room(kind: kind)
            // Reihenfolge wie gewählt.
            room.createdAt = now.addingTimeInterval(Double(index))
            context.insert(room)
        }
        try? context.save()
    }
}
