import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: das eigene Foto groß, jeder Schritt an seiner Stelle, darunter der Vorschlag mit ehrlicher Summe als Spanne.
/// Was von der KI kommt, ist so beschriftet; im Foto selbst ändert die KI nichts.
struct ProposalView: View {
    let photo: UIImage
    let proposal: InteriorProposal
    let isDemo: Bool
    let request: ScanRequest
    let onRetake: () -> Void
    /// Dieselben Fotos mit einer Korrektur neu auswerten; `nil`, wenn das nicht mehr geht.
    var onCorrect: (([String: String]) -> Void)?
    let onSave: (SavedRoom) -> Void
    @Environment(\.modelContext) private var context
    @State private var paint: PaintDraft?
    @State private var preview: UIImage?
    @State private var paints = false
    @State private var corrects = false
    @State private var saved = false
    @State private var selected: Int?

    var body: some View {
        if proposal.isUsable {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                        VStack(alignment: .leading, spacing: 12) {
                            RaumFoto(image: preview ?? photo, changes: proposal.changes, selected: selected,
                                     tag: preview == nil ? nil : T("paint.tag")) { selected = selected == $0 ? nil : $0 }
                            EtappenBand(changes: proposal.changes, selected: selected).padding(.horizontal, Grundriss.gutter)
                            caption.padding(.horizontal, Grundriss.gutter)
                        }
                        ProposalContent(proposal: proposal, image: photo, isDemo: isDemo, isFresh: true, budget: request.budget)
                            .padding(.horizontal, Grundriss.gutter)
                        Button(preview == nil ? T("paint.open") : T("paint.change")) { paints = true }
                            .buttonStyle(.grundrissOutline)
                            .padding(.horizontal, Grundriss.gutter)
                            .accessibilityIdentifier("result.paint")
                    }
                    .padding(.bottom, PremiumMetrics.section)
                }
                .softBottom()
                .safeAreaInset(edge: .bottom) {
                    Button(T("result.save")) { save() }
                        .buttonStyle(.grundriss)
                        .disabled(saved)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .padding(.horizontal, Grundriss.gutter)
                        .padding(.vertical, 12)
                        .background(Grundriss.bg)
                        .accessibilityIdentifier("result.save")
                }
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button(T("result.retake"), action: onRetake) }
                    if onCorrect != nil {
                        ToolbarItem(placement: .topBarTrailing) { Button(T("result.correct")) { corrects = true } }
                    }
                }
                .grundrissScreen()
            }
            .fullScreenCover(isPresented: $paints) {
                PaintView(photo: photo, palette: proposal.palette, layout: nil, draft: paint) { draft, image in
                    paint = draft
                    preview = image
                }
            }
            .sheet(isPresented: $corrects) {
                CorrectionSheet(fields: [
                    CorrectionField(label: T("pick.kind"), value: RoomKind.title(proposal.room.kind)),
                    CorrectionField(label: T("result.keeps"), value: proposal.keeps.joined(separator: ", "))
                ]) { changes in
                    if !changes.isEmpty { onCorrect?(changes) }
                }
            }
        } else {
            unusable
        }
    }

    /// Der im Foto angetippte Schritt; ohne Auswahl der Hinweis, dass die Nummern antippbar sind.
    @ViewBuilder private var caption: some View {
        if let selected, proposal.changes.indices.contains(selected) {
            let change = proposal.changes[selected]
            AdaptiveRow {
                Text("\(selected + 1)  \(change.title)").font(Grundriss.strong)
                Spacer(minLength: 0)
                Text(change.priceText).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
        } else if proposal.changes.contains(where: { $0.spot?.isVisible ?? false }) {
            Text(T("result.tap")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Kein Raum erkannt: Grund in einem Satz, ein Knopf für ein neues Foto.
    private var unusable: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                GrundrissTitle(title: T("result.unusable"), font: Grundriss.title2)
                Text(proposal.room.summary.isEmpty ? T("result.unusable.d") : proposal.room.summary)
                    .font(Grundriss.body)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("result.retake"), action: onRetake)
                    .buttonStyle(.grundriss)
                    .padding(.top, PremiumMetrics.tight)
            }
            .padding(Grundriss.gutter)
            .padding(.top, PremiumMetrics.section)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .statusBarShield()
        .grundrissScreen()
    }

    private func save() {
        guard !saved else { return }
        saved = true
        let room = SavedRoom(name: RoomKind.title(proposal.room.kind), tool: request.tool, style: request.style, budget: request.budget,
                             photo: PhotoData.jpeg(photo), proposal: proposal)
        room.isExample = isDemo
        if let paint { room.applyPaint(paint, preview: preview.flatMap { PhotoData.jpeg($0) }) }
        room.layoutData = request.layoutData
        context.insert(room)
        try? context.save()
        onSave(room)
    }
}

/// Inhalt des Vorschlags ohne Bild, auch in der Raum-Ansicht benutzt (dort mit Abhaken und Bearbeiten je Schritt).
struct ProposalContent: View {
    let proposal: InteriorProposal
    /// Raumfoto für die Ausschnitte neben den Schritten.
    var image: UIImage?
    var isDemo = false
    /// Gerade entstanden: Herkunft und Summe gehören dazu. Im gesicherten Raum stehen dafür die Ausgaben.
    var isFresh = false
    /// Gewähltes Budget in Euro (0 = frei); zeigt bei der Summe den Vergleich.
    var budget: Int = 0
    var done: Set<Int> = []
    var onToggle: ((Int) -> Void)?
    var onEdit: ((Int) -> Void)?
    var onAdd: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.section) {
            header
            if isFresh, proposal.totalMax > 0 { sum }
            steps
            if !proposal.palette.isEmpty { FarbStreifen(palette: proposal.palette, shareText: proposal.paletteText) }
            if !proposal.keeps.isEmpty { keeps }
            if !proposal.renterNote.isEmpty || !proposal.avoid.isEmpty || proposal.totalMax > 0 { notes }
        }
    }

    @ViewBuilder private var header: some View {
        if isDemo || !proposal.styleTitle.isEmpty || !proposal.idea.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                if isDemo { ExampleTag() } else { SectionLabel(T("result.ai")) }
                if !proposal.styleTitle.isEmpty {
                    GrundrissTitle(title: proposal.styleTitle, font: Grundriss.title2)
                }
                if !proposal.idea.isEmpty {
                    Text(proposal.idea).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var keeps: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(T("result.keeps"))
            Text(proposal.keeps.joined(separator: " · "))
                .font(Grundriss.body)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(T("result.steps")).padding(.bottom, 4)
            if proposal.changes.isEmpty {
                Text(T("step.none"))
                    .font(Grundriss.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            ForEach(Array(proposal.changes.enumerated()), id: \.offset) { index, change in
                StepRow(change: change, number: index + 1, image: image, isDone: done.contains(index),
                        onToggle: onToggle.map { toggle in { toggle(index) } },
                        onEdit: onEdit.map { edit in { edit(index) } })
                Hairline()
            }
            if let onAdd {
                Button(action: onAdd) {
                    Label(T("step.add"), systemImage: "plus")
                        .font(Grundriss.strong)
                        .foregroundStyle(Grundriss.accent)
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("step.add")
            }
        }
    }

    private var sum: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("result.sum")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            Text(proposal.totalText).font(Grundriss.title2)
            if let budgetLine {
                Text(budgetLine)
                    .font(Grundriss.note)
                    .foregroundStyle(proposal.totalMin > budget ? Grundriss.warn : Grundriss.ink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// „Ihr Budget 500 € · passt“ bzw. „· bis zu 80 € darüber“ bzw. „· mindestens 120 € darüber“.
    private var budgetLine: String? {
        guard budget > 0, proposal.totalMax > 0 else { return nil }
        if proposal.totalMax <= budget { return T("result.budget.fits", budget.euro) }
        if proposal.totalMin <= budget { return T("result.budget.over", budget.euro, (proposal.totalMax - budget).euro) }
        return T("result.budget.above", budget.euro, (proposal.totalMin - budget).euro)
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !proposal.avoid.isEmpty { Text(proposal.avoid) }
            if !proposal.renterNote.isEmpty { Text(proposal.renterNote) }
            if proposal.totalMax > 0 { Text(T("result.disclaimer")) }
        }
        .font(Grundriss.note)
        .foregroundStyle(Grundriss.mute)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Beispiel statt echter Auswertung: überall gleich beschriftet.
struct ExampleTag: View {
    var body: some View {
        Text(T("result.demo"))
            .font(Grundriss.noteStrong)
            .foregroundStyle(Grundriss.accent)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(Grundriss.tint))
    }
}

/// Ein Schritt: Kreis zum Abhaken, Text, rechts der Ausschnitt aus dem eigenen Foto; tippen auf den Text öffnet das Bearbeiten.
struct StepRow: View {
    let change: InteriorProposal.Change
    let number: Int
    var image: UIImage?
    var isDone = false
    var showsDetail = true
    var toggleLabel: String?
    var onToggle: (() -> Void)?
    var onEdit: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var circle: CGFloat = 26

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if let onToggle {
                Button(action: onToggle) {
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: min(circle, 44)))
                        .foregroundStyle(isDone ? Grundriss.accent : Grundriss.mute)
                        .frame(width: max(min(circle, 44) + 8, 36), alignment: .leading)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel((toggleLabel ?? (isDone ? T("plan.undo") : T("plan.done"))) + ": " + change.title)
                .accessibilityAddTraits(isDone ? .isSelected : [])
            }
            if let onEdit {
                Button(action: onEdit) { content(showsArrow: true).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("step.edit"))
            } else {
                content(showsArrow: false).accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, 6)
    }

    /// Bei sehr großer Schrift steht der Ausschnitt unter dem Text, sonst rechts daneben.
    @ViewBuilder private func content(showsArrow: Bool) -> some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                texts
                StellenBild(image: image, spot: change.spot, number: number, isDone: isDone, side: 96)
            }
        } else {
            HStack(alignment: .center, spacing: 10) {
                texts
                StellenBild(image: image, spot: change.spot, number: number, isDone: isDone)
                if showsArrow {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Grundriss.mute)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(change.title)
                .font(Grundriss.rowTitle)
                .strikethrough(isDone)
                .foregroundStyle(isDone ? Grundriss.mute : Grundriss.ink)
            if showsDetail, !change.detail.isEmpty {
                Text(change.detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            Text(facts).font(Grundriss.note).foregroundStyle(Grundriss.ink)
            if let note = change.note, !note.isEmpty {
                Text(note).font(Grundriss.note).foregroundStyle(Grundriss.accent)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var facts: String {
        var parts: [String] = []
        if let paid = change.paid { parts.append(T("step.paid.v", paid.euro)) } else { parts.append(change.priceText) }
        if showsDetail {
            parts.append(change.diy ? T("result.diy") : T("result.pro"))
            if change.minutes > 0 { parts.append(T("result.minutes", change.minutes)) }
        }
        return parts.joined(separator: " · ")
    }
}

/// Farben als durchgehender Streifen, 72 pt hoch: gleich breite Felder, Name darunter; tippen zeigt, wofür die Farbe gedacht ist.
struct FarbStreifen: View {
    let palette: [InteriorProposal.Swatch]
    let shareText: String
    @State private var selected: Int?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Große Schrift braucht ganze Zeilen, sonst brechen Farbnamen mitten im Wort um.
    private var stacks: Bool { typeSize >= .xxLarge }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                SectionLabel(T("result.palette"))
                Spacer(minLength: 8)
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(Grundriss.accent)
                        .frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget)
                }
                .accessibilityLabel(T("result.palette.share"))
            }
            if stacks { list } else { strip }
            if !stacks, let selected, palette.indices.contains(selected) {
                let swatch = palette[selected]
                Text([swatch.name, swatch.code, swatch.use].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }

    private var strip: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                ForEach(Array(palette.enumerated()), id: \.offset) { index, swatch in
                    swatch.color
                        .frame(height: 72)
                        .overlay(alignment: .bottom) {
                            if selected == index {
                                Capsule().fill(swatch.isDark ? Color.white : Color.black).frame(width: 20, height: 3).padding(.bottom, 8)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { selected = selected == index ? nil : index }
                        .accessibilityElement()
                        .accessibilityLabel("\(swatch.name), \(swatch.use)")
                        .accessibilityAddTraits(.isButton)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
            HStack(alignment: .top, spacing: 4) {
                ForEach(Array(palette.enumerated()), id: \.offset) { _, swatch in
                    // Ein langes Wort wird kleiner statt getrennt.
                    VStack(spacing: 0) {
                        ForEach(Array(swatch.name.split(separator: " ").prefix(3).enumerated()), id: \.offset) { _, word in
                            Text(String(word)).lineLimit(1).minimumScaleFactor(0.6)
                        }
                    }
                    .font(.custom(Grundriss.regularFont, size: 13, relativeTo: .footnote))
                    .foregroundStyle(Grundriss.ink)
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(palette.enumerated()), id: \.offset) { _, swatch in
                VStack(alignment: .leading, spacing: 6) {
                    swatch.color.frame(height: 56).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Text(swatch.name).font(Grundriss.strong)
                    Text(swatch.use).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 14)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
