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
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var paint: PaintDraft?
    @State private var preview: UIImage?
    @State private var paints = false
    @State private var triedColour = false
    @State private var corrects = false
    @State private var saved = false
    @State private var selected: Int?

    var body: some View {
        if proposal.isUsable {
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                        VStack(alignment: .leading, spacing: 16) {
                            picture
                            intro.padding(.horizontal, Grundriss.gutter)
                            Budgetstrecke(changes: proposal.changes, budget: request.budget, selected: selected, onSelect: select)
                                .padding(.horizontal, Grundriss.gutter)
                        }
                        steps.padding(.horizontal, Grundriss.gutter)
                        VorschlagRest(proposal: proposal).padding(.horizontal, Grundriss.gutter)
                        Button(preview == nil ? T("paint.open") : T("paint.change")) { paints = true }
                            .buttonStyle(.grundrissQuiet)
                            .padding(.horizontal, Grundriss.gutter)
                            .accessibilityIdentifier("result.paint")
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("result.tap")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                                .fixedSize(horizontal: false, vertical: true)
                            VorschlagHinweise(proposal: proposal)
                        }
                        .padding(.horizontal, Grundriss.gutter)
                        Rollfuss { saveButton }
                    }
                    .rollEnde()
                    .padding(.bottom, PremiumMetrics.section)
                }
            }
            .festerFuss { saveButton }
            .grundrissScreen()
            .task { await showColour() }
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

    /// Mit Farbprobe: links das Zimmer heute, rechts dieselbe Wand in der vorgeschlagenen Farbe. Der gewählte Schritt steht als Marke darin.
    @ViewBuilder private var picture: some View {
        if let preview {
            Vorhang(before: photo, after: preview, height: typeSize.isAccessibilitySize ? 204 : 270, share: 0.3,
                    afterLabel: T("paint.wall.only"), mark: selectedMark)
        } else {
            RaumFoto(image: photo, changes: proposal.changes, selected: selected, minRatio: RaumFoto.flat, onSelect: select)
        }
    }

    private var selectedMark: (number: Int, spot: PhotoSpot)? {
        guard let selected, proposal.changes.indices.contains(selected), let spot = proposal.changes[selected].spot, spot.isVisible else { return nil }
        return (selected + 1, spot)
    }

    /// Die vorgeschlagene Wandfarbe gleich im eigenen Foto zeigen. Rechnet auf dem iPhone; geht es nicht sicher, bleibt das Foto, wie es ist.
    private func showColour() async {
        guard !triedColour, paint == nil else { return }
        triedColour = true
        let proposal = proposal
        let photo = photo
        let found = await Task.detached(priority: .userInitiated) { WallPaint.automatic(for: proposal, photo: photo) }.value
        guard let found, paint == nil, !saved, !paints else { return }
        paint = found.draft
        preview = found.image
    }

    private var header: some View {
        Kopfleiste(
            leading: .init(title: T("result.retake"), action: onRetake),
            trailing: onCorrect == nil ? nil : Kopfleiste.Knopf(title: T("result.correct"), action: { corrects = true })
        )
    }

    private var saveButton: some View {
        Button(T("result.save")) { save() }
            .buttonStyle(.grundriss)
            .disabled(saved)
            .accessibilityIdentifier("result.save")
    }

    private func select(_ index: Int) { selected = selected == index ? nil : index }

    /// Herkunft und Name des Vorschlags.
    private var intro: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(isDemo ? T("result.demo") : T("result.ai")).font(Grundriss.note).foregroundStyle(isDemo ? Grundriss.accent : Grundriss.mute)
            if !proposal.styleTitle.isEmpty {
                Text(proposal.styleTitle).font(Grundriss.name).tracking(-0.4).accessibilityAddTraits(.isHeader)
            }
        }
        .minimumScaleFactor(0.8)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Alle Schritte als Zeilen. Die Zahl steht darüber, damit klar ist, wie viele es sind, auch wenn der letzte erst beim Rollen kommt.
    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            Abschnitt(stepsText(proposal.changes.count)).padding(.bottom, 2)
            ForEach(proposal.changes.indices, id: \.self) { index in
                Button { select(index) } label: {
                    VorschlagZeile(change: proposal.changes[index], number: index + 1, isOpen: selected == index)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected == index ? .isSelected : [])
                Hairline()
            }
        }
    }

    /// Kein Raum erkannt: Grund in einem Satz, ein Knopf für ein neues Foto.
    private var unusable: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                GrundrissTitle(title: T("result.unusable"), font: Grundriss.page)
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

/// Zeile im Vorschlag: Nummer, Name, Preis; aufgeklappt mit Beschreibung und Dauer.
private struct VorschlagZeile: View {
    let change: InteriorProposal.Change
    let number: Int
    let isOpen: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    private var facts: String {
        var parts = [change.diy ? T("result.diy") : T("result.pro")]
        if change.minutes > 0 { parts.append(T("result.minutes", change.minutes)) }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if typeSize.isAccessibilitySize {
                tile
                title
                price
            } else {
                HStack(alignment: .center, spacing: 12) {
                    tile
                    title.frame(maxWidth: .infinity, alignment: .leading)
                    price
                }
            }
            if isOpen {
                VStack(alignment: .leading, spacing: 2) {
                    if !change.detail.isEmpty { Text(change.detail) }
                    Text(facts)
                }
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, typeSize.isAccessibilitySize ? 0 : 38)
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var tile: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 44 : 26
        return Text("\(number)")
            .font(.custom(Grundriss.strongFont, fixedSize: side * 0.54))
            .foregroundStyle(isOpen ? Grundriss.onAccent : Grundriss.accent)
            .frame(width: side, height: side)
            .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(isOpen ? Grundriss.accentFill : Grundriss.tint))
    }

    private var title: some View {
        Text(change.title).font(isOpen ? Grundriss.strong : Grundriss.body).minimumScaleFactor(0.8).fixedSize(horizontal: false, vertical: true)
    }

    private var price: some View {
        Text(change.priceText).font(Grundriss.note).foregroundStyle(Grundriss.mute).lineLimit(1).fixedSize()
    }
}

/// Idee, Farben und was bleibt: im Vorschlag und im gesicherten Raum gleich.
struct VorschlagRest: View {
    let proposal: InteriorProposal

    var body: some View {
        if !proposal.idea.isEmpty { block(T("result.idea"), proposal.idea) }
        if !proposal.palette.isEmpty { FarbStreifen(palette: proposal.palette, shareText: proposal.paletteText) }
        if !proposal.keeps.isEmpty { block(T("result.keeps"), proposal.keeps.joined(separator: ", ")) }
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Abschnitt(title)
            Text(text).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Was zu vermeiden ist, Hinweis für Mieter und dass Preise geschätzt sind.
struct VorschlagHinweise: View {
    let proposal: InteriorProposal

    var body: some View {
        if !proposal.renterNote.isEmpty || !proposal.avoid.isEmpty || proposal.totalMax > 0 {
            VStack(alignment: .leading, spacing: 8) {
                if !proposal.avoid.isEmpty { Text(proposal.avoid) }
                if !proposal.renterNote.isEmpty { Text(proposal.renterNote) }
                if proposal.totalMax > 0 { Text(T("result.disclaimer")) }
            }
            .font(Grundriss.note)
            .foregroundStyle(Grundriss.mute)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Ein Schritt: Kreis zum Abhaken, Text, rechts der Ausschnitt aus dem eigenen Foto; tippen auf den Text öffnet das Bearbeiten.
struct StepRow: View {
    let change: InteriorProposal.Change
    let number: Int
    var image: UIImage?
    var isDone = false
    var showsDetail = false
    var showsMinutes = false
    let onToggle: () -> Void
    let onEdit: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if isLarge {
                // Kreis und Ausschnitt oben, der Text darunter in voller Breite: So bleibt jedes Wort ganz.
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        circle
                        Button(action: onEdit) { picture(64) }.buttonStyle(.plain).accessibilityHidden(true)
                    }
                    edit
                }
            } else {
                HStack(alignment: .center, spacing: 4) {
                    circle
                    edit
                    Button(action: onEdit) { picture(56) }.buttonStyle(.plain).accessibilityHidden(true)
                }
            }
        }
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, minHeight: 74, alignment: .leading)
    }

    private var circle: some View {
        HakenKreis(isDone: isDone, label: (isDone ? T("plan.undo") : T("plan.done")) + ": " + change.title, action: onToggle)
    }

    private func picture(_ side: CGFloat) -> some View {
        StellenBild(image: image, spot: change.spot, number: number, isDone: isDone, side: side)
    }

    private var edit: some View {
        Button(action: onEdit) {
            VStack(alignment: .leading, spacing: 1) {
                Text(change.title).font(Grundriss.strong).foregroundStyle(isDone ? Grundriss.mute : Grundriss.ink)
                if showsDetail, !change.detail.isEmpty {
                    Text(change.detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                Text(facts).font(Grundriss.note).foregroundStyle(change.paid == nil ? Grundriss.mute : Grundriss.accent)
                if let note = change.note, !note.isEmpty {
                    Text(note).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
            }
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("step.edit"))
    }

    private var facts: String {
        var parts = [change.paid.map { T("step.paid.v", $0.euro) } ?? change.priceText]
        if showsMinutes, change.minutes > 0 { parts.append(T("result.minutes", change.minutes)) }
        return parts.joined(separator: " · ")
    }
}

/// Kreis zum Abhaken, in Schritten und Einkauf gleich.
struct HakenKreis: View {
    let isDone: Bool
    let label: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 44 : 28
        Button(action: action) {
            ZStack {
                if isDone {
                    Circle().fill(Grundriss.accentFill)
                    Image(systemName: "checkmark").font(.system(size: side * 0.5, weight: .bold)).foregroundStyle(Grundriss.onAccent)
                } else {
                    Circle().strokeBorder(Grundriss.outline, lineWidth: 1.8)
                }
            }
            .frame(width: side, height: side)
            .frame(minWidth: 40, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isDone ? .isSelected : [])
    }
}

/// Eine Sache auf der Einkaufsliste: was, in welcher Größe oder Menge, für welchen Raum, rechts der Preis.
struct EinkaufZeile: View {
    let entry: ShoppingEntry
    let isBought: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var price: String { isBought ? (entry.change.paid.map(\.euro) ?? entry.change.priceText) : entry.change.priceText }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    circle
                    edit
                }
            } else {
                HStack(alignment: .top, spacing: 4) {
                    circle
                    edit.padding(.top, 10)
                }
            }
        }
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var circle: some View {
        HakenKreis(isDone: isBought, label: (isBought ? T("shop.unmark") : T("shop.mark")) + ": " + entry.change.title, action: onToggle)
    }

    private var edit: some View {
        Button(action: onEdit) {
            VStack(alignment: .leading, spacing: 1) {
                AdaptiveRow(alignment: .firstTextBaseline, spacing: 12) {
                    Text(entry.change.title).font(Grundriss.strong).foregroundStyle(isBought ? Grundriss.mute : Grundriss.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(price).font(Grundriss.noteStrong).foregroundStyle(isBought ? Grundriss.accent : Grundriss.ink)
                        .lineLimit(1).fixedSize()
                }
                if !entry.size.isEmpty { Text(entry.size).font(Grundriss.note).foregroundStyle(Grundriss.mute) }
                Text(entry.room.name).font(Grundriss.small).foregroundStyle(Grundriss.mute).padding(.top, 1)
            }
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("step.edit"))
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
                Abschnitt(T("result.palette"))
                Spacer(minLength: 8)
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(Grundriss.ink)
                        .frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget)
                        .background(Circle().fill(Grundriss.card))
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
                    .font(Grundriss.small)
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
