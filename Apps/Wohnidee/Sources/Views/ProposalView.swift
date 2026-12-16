import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis (Grundriss, Ergebnis P1 „Kostenaufstellung mit Farbkarte“): Etikett und Stil als Titel, das Foto,
/// die Farbkarte als benannte Streifen, die Schritte als Tabelle mit Preisen und eine ehrliche Summe als Spanne.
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
                ScrollView {
                    ProposalContent(photo: photo, proposal: proposal, isDemo: isDemo, budget: request.budget.rawValue, done: [])
                        .padding(.vertical, PremiumMetrics.tight)
                        .padding(.bottom, 110)
                }
                .safeAreaInset(edge: .bottom) {
                    Button(T("result.save")) { save() }
                        .buttonStyle(.grundriss)
                        .padding(Grundriss.gutter)
                        .background(Grundriss.bg)
                        .overlay(alignment: .top) { Hairline() }
                        .accessibilityIdentifier("result.save")
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button(T("result.retake"), action: onRetake) }
                }
                .grundrissScreen()
            }
        } else {
            unusable
        }
    }

    /// Kein Raum erkannt: sachlich wie ein Prüfvermerk, ein Knopf für ein neues Foto.
    private var unusable: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            GrundrissTitle(title: T("result.unusable"), font: Grundriss.title2)
            Text(proposal.room.summary.isEmpty ? T("result.unusable.d") : proposal.room.summary)
                .font(.body)
                .foregroundStyle(Grundriss.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("result.retake"), action: onRetake)
                .buttonStyle(.grundriss)
                .padding(.top, PremiumMetrics.tight)
            Spacer(minLength: 0)
        }
        .padding(Grundriss.gutter)
        .padding(.top, PremiumMetrics.section)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .grundrissScreen()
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

/// Inhalt des Vorschlags, auch in der Raum-Ansicht benutzt (dort mit Abhak-Kästchen je Schritt).
/// Polstert sich selbst: Texte mit Seitenrand, das Foto über die ganze Breite.
struct ProposalContent: View {
    let photo: UIImage?
    let proposal: InteriorProposal
    var isDemo = false
    /// Gewähltes Budget in Euro (0 = frei); zeigt unter der Summe den Vergleich (Astra-Verbesserung, frage-design-wohnidee-alle-2).
    var budget: Int = 0
    var done: Set<Int>
    var onToggle: ((Int) -> Void)?
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            header.padding(.horizontal, Grundriss.gutter)
            if let photo {
                Color.clear
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                    .clipped()
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                if !proposal.palette.isEmpty { colourCard }
                if !proposal.keeps.isEmpty { keeps }
                steps
                notes
            }
            .padding(.horizontal, Grundriss.gutter)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            if isDemo {
                SectionLabel(T("result.demo"), color: Grundriss.accent)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Grundriss.tint))
            }
            GrundrissTitle(title: proposal.styleTitle,
                           label: T("result.kicker", T("room.kind.\(proposal.room.kind)")),
                           font: Grundriss.title2)
            Text(proposal.idea)
                .font(.body)
                .foregroundStyle(Grundriss.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Farbkarte: fünf (oder so viele wie geliefert) benannte Farbkreise.
    private var colourCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(T("result.palette"))
            HStack(alignment: .top, spacing: 8) {
                ForEach(proposal.palette, id: \.self) { swatch in
                    VStack(alignment: .center, spacing: 4) {
                        Circle().fill(swatch.color).frame(width: 44, height: 44)
                            .overlay(Circle().strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                        Text(swatch.name)
                            .font(Grundriss.label)
                            .foregroundStyle(Grundriss.ink)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.center)
                        Text(swatch.code)
                            .font(Grundriss.label)
                            .foregroundStyle(Grundriss.mute)
                            .textSelection(.enabled)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(swatch.name), \(swatch.code): \(swatch.use)")
                }
            }
            Text(proposal.palette.map { "\($0.name): \($0.use)" }.joined(separator: " · "))
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            HStack(spacing: 16) {
                ShareLink(item: proposal.paletteText) {
                    Label(T("result.palette.share"), systemImage: "square.and.arrow.up")
                }
                Button {
                    UIPasteboard.general.string = proposal.paletteText
                    copied = true
                } label: {
                    Label(copied ? T("result.palette.copied") : T("result.palette.copy"),
                          systemImage: copied ? "checkmark" : "doc.on.doc")
                }
                .accessibilityIdentifier("result.palette.copy")
            }
            .font(Grundriss.note.weight(.semibold))
            .foregroundStyle(Grundriss.accent)
            .padding(.top, 2)
        }
    }

    private var keeps: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(T("result.keeps"))
            ForEach(Array(proposal.keeps.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text("—").font(Grundriss.figure).foregroundStyle(Grundriss.mute).accessibilityHidden(true)
                    Text(item).font(Grundriss.note).foregroundStyle(Grundriss.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Schritte als Tabelle: Nummer in Akzent, Text, Preis rechts; darunter Doppellinie und Summe als Spanne.
    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(T("result.steps")).padding(.bottom, 4)
            Hairline()
            ForEach(Array(proposal.changes.enumerated()), id: \.offset) { index, change in
                changeRow(index, change)
                Hairline()
            }
            DoubleRule().padding(.top, 2)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("result.sum")).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                Spacer(minLength: 8)
                Text(proposal.totalMax <= 0 ? proposal.totalText : T("result.approx", proposal.totalText))
                    .font(.system(.callout, design: .rounded, weight: .semibold))
                    .foregroundStyle(Grundriss.ink)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.top, 10)
            .accessibilityElement(children: .combine)
            if let budgetLine {
                Text(budgetLine)
                    .font(Grundriss.rowTitle)
                    .foregroundStyle(proposal.totalMin > budget ? Grundriss.accent : Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            Text(T("result.ranges"))
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    /// „Ihr Budget 500 € · passt“ bzw. „· bis zu 80 € darüber“ bzw. „· mindestens 120 € darüber“.
    private var budgetLine: String? {
        guard budget > 0, proposal.totalMax > 0 else { return nil }
        if proposal.totalMax <= budget { return T("result.budget.fits", budget.euro) }
        if proposal.totalMin <= budget { return T("result.budget.over", budget.euro, (proposal.totalMax - budget).euro) }
        return T("result.budget.above", budget.euro, (proposal.totalMin - budget).euro)
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            if !proposal.renterNote.isEmpty {
                Label(proposal.renterNote, systemImage: "key")
                    .font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            if !proposal.avoid.isEmpty {
                Label(proposal.avoid, systemImage: "hand.raised")
                    .font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            Text(T("result.disclaimer"))
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func changeRow(_ index: Int, _ change: InteriorProposal.Change) -> some View {
        let isDone = done.contains(index)
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            if let onToggle {
                Button { onToggle(index) } label: {
                    ZStack {
                        Circle().fill(isDone ? Grundriss.accentFill : Color.clear)
                        Circle().strokeBorder(isDone ? Grundriss.accentFill : Grundriss.line, lineWidth: 1.5)
                        if isDone {
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Grundriss.onAccent)
                        }
                    }
                    .frame(width: 22, height: 22)
                    .frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 6 }
                .accessibilityLabel(isDone ? T("plan.undo") : T("plan.done"))
            }
            Text(Grundriss.number(index + 1))
                .font(Grundriss.figure)
                .foregroundStyle(Grundriss.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(change.title)
                    .font(Grundriss.rowTitle)
                    .strikethrough(isDone)
                    .foregroundStyle(isDone ? Grundriss.mute : Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(change.detail)
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Text((change.diy ? T("result.diy") : T("result.pro")) + " · " + T("result.minutes", change.minutes))
                    .font(Grundriss.label)
                    .foregroundStyle(Grundriss.mute)
            }
            Spacer(minLength: 8)
            Text(change.priceText)
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: onToggle == nil ? .combine : .contain)
    }
}
