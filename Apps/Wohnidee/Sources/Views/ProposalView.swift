import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: wichtigste Aussage groß (Stil), dann was bleibt, Farben, Umsetzungsliste mit Preis, ein klarer nächster Schritt.
struct ProposalView: View {
    let photo: UIImage
    let proposal: InteriorProposal
    let isDemo: Bool
    let request: ScanRequest
    let onRetake: () -> Void
    let onSave: (SavedRoom) -> Void
    @Environment(\.modelContext) private var context

    var body: some View {
        if proposal.isUsable {
            NavigationStack {
                ScrollView { ProposalContent(photo: photo, proposal: proposal, isDemo: isDemo, done: []) .padding(.bottom, 90) }
                    .safeAreaInset(edge: .bottom) {
                        Button(T("result.save")) { save() }
                            .buttonStyle(.primary)
                            .padding(PremiumMetrics.outer)
                            .background(.bar)
                            .accessibilityIdentifier("result.save")
                    }
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) { Button(T("result.retake"), action: onRetake) }
                    }
                    .screenBackground()
            }
        } else {
            EmptyStateView(systemImage: "camera.metering.unknown", title: T("result.unusable"),
                           message: proposal.room.summary.isEmpty ? T("result.unusable.d") : proposal.room.summary,
                           actionTitle: T("result.retake"), action: onRetake)
        }
    }

    private func save() {
        let name = T("room.kind.\(proposal.room.kind)")
        let room = SavedRoom(name: name, tool: request.tool, style: request.style, budget: request.budget.rawValue,
                             photo: photo.jpegData(compressionQuality: 0.8), proposal: proposal)
        context.insert(room)
        try? context.save()
        onSave(room)
    }
}

/// Inhalt des Vorschlags, auch in der Raum-Ansicht benutzt.
struct ProposalContent: View {
    let photo: UIImage?
    let proposal: InteriorProposal
    var isDemo = false
    var done: Set<Int>
    var onToggle: ((Int) -> Void)?
    @Environment(\.theme) private var theme

    /// Entwurf Ergebnis-A2 (Empfehlung): Stil groß, Farben als Band, Foto klein neben „bleibt“, Schritte nummeriert.
    var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            if isDemo { InfoPill(T("result.demo"), systemImage: "info.circle") }
            Text(T("result.kicker", T("room.kind.\(proposal.room.kind)"))).textRole(.note).foregroundStyle(.secondary)
            Text(proposal.styleTitle).font(theme.heading(.largeTitle)).accessibilityAddTraits(.isHeader)
            Text(proposal.idea).textRole(.body)
            HStack(spacing: 0) {
                ForEach(proposal.palette, id: \.self) { swatch in
                    swatch.color.overlay(alignment: .bottomLeading) {
                        Text(swatch.name).font(.caption2).padding(5)
                            .foregroundStyle(swatch.isDark ? Color.white : Color.black.opacity(0.75))
                    }
                    .accessibilityElement().accessibilityLabel("\(swatch.name): \(swatch.use)")
                }
            }
            .frame(height: 70)
            .clipShape(RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius))
            HStack(alignment: .top, spacing: 8) {
                if let photo {
                    Image(uiImage: photo).resizable().scaledToFill()
                        .frame(maxWidth: .infinity).frame(height: 120).clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Card {
                    VStack(alignment: .leading, spacing: 4) {
                        Label(T("result.keeps"), systemImage: "lock.fill").textRole(.bodyStrong).foregroundStyle(theme.accentSecondary)
                        Text(proposal.keeps.joined(separator: "\n")).textRole(.note)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            SectionHeader(T("result.steps"), trailing: proposal.totalText)
            ForEach(Array(proposal.changes.enumerated()), id: \.offset) { index, change in
                Card { changeRow(index, change) }
            }
            if !proposal.palette.isEmpty {
                Text(proposal.palette.map { "\($0.name): \($0.use)" }.joined(separator: " · ")).textRole(.note).foregroundStyle(.secondary)
            }
            if !proposal.renterNote.isEmpty {
                Label(proposal.renterNote, systemImage: "key.fill").textRole(.note).foregroundStyle(.secondary)
            }
            if !proposal.avoid.isEmpty {
                Label(proposal.avoid, systemImage: "hand.raised.fill").textRole(.note).foregroundStyle(.secondary)
            }
            Text(T("result.disclaimer")).textRole(.note).foregroundStyle(.secondary)
        }
        .padding(PremiumMetrics.outer)
    }

    private func changeRow(_ index: Int, _ change: InteriorProposal.Change) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if let onToggle {
                Button { onToggle(index) } label: {
                    Image(systemName: done.contains(index) ? "checkmark.circle.fill" : "circle")
                        .font(.title2).foregroundStyle(theme.accent)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(done.contains(index) ? T("plan.undo") : T("plan.done"))
            } else {
                Text("\(index + 1)").textRole(.bodyStrong).foregroundStyle(.white)
                    .frame(width: 28, height: 28).background(Circle().fill(theme.accentSecondary))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(change.title).textRole(.bodyStrong).strikethrough(done.contains(index))
                Text(change.detail).textRole(.note).foregroundStyle(.secondary)
                Text((change.diy ? T("result.diy") : T("result.pro")) + " · " + T("result.minutes", change.minutes))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            Text(change.priceText).textRole(.bodyStrong).monospacedDigit()
        }
        .accessibilityElement(children: onToggle == nil ? .combine : .contain)
    }
}
