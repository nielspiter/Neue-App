import SwiftUI
import PhotoCore

/// Startseite „Raumblatt“ (Grundriss, Startseite P1): der Raum in Arbeit als Plan mit Foto, Maßketten für Schritte
/// und Budget, darunter der nächste Schritt; die Werkzeuge als Nummern-Verzeichnis.
struct IdeasView: View {
    let rooms: [SavedRoom]
    let onTool: (Tool) -> Void
    let onOpen: (SavedRoom) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let room = rooms.first(where: { !$0.isFinished }), let proposal = room.proposal {
                        roomSheet(room, proposal)
                    } else {
                        start
                    }
                    directory
                        .padding(.horizontal, Grundriss.gutter)
                        .padding(.top, PremiumMetrics.section)
                }
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .navigationTitle(T("tab.ideas"))
            .toolbar(.hidden, for: .navigationBar)
            .grundrissScreen()
        }
    }

    // MARK: Ohne Raum in Arbeit

    private var start: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            GrundrissTitle(title: T("tab.ideas"), label: T("ideas.sub"))
            Text(Tool.room.detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            Button(T("ideas.new")) { onTool(.room) }
                .buttonStyle(.grundriss)
                .accessibilityIdentifier("tool.room")
        }
        .padding(.horizontal, Grundriss.gutter)
    }

    // MARK: Raumblatt

    private func roomSheet(_ room: SavedRoom, _ proposal: InteriorProposal) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GrundrissTitle(title: room.name, label: T("ideas.sheet.label", room.style?.title ?? proposal.styleTitle))
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, PremiumMetrics.row)

            Button { onOpen(room) } label: {
                Color.clear
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .overlay { RoomThumb(room: room) }
                    .clipped()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(room.name)

            VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                Masskette(progress: room.progress,
                          leading: T("ideas.steps", room.doneCount, room.stepCount),
                          trailing: "\(Int((room.progress * 100).rounded())) %")
                BudgetMasskette(room: room, proposal: proposal)
                nextStep(room, proposal)
                    .padding(.top, PremiumMetrics.tight)
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, PremiumMetrics.row)
        }
    }

    /// Kasten „Nächster Schritt“ mit großer Nummer; tippen öffnet den Raum.
    @ViewBuilder
    private func nextStep(_ room: SavedRoom, _ proposal: InteriorProposal) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(T("ideas.next.label"))
            Button { onOpen(room) } label: {
                HStack(alignment: .center, spacing: 12) {
                    if let next = room.nextIndex, proposal.changes.indices.contains(next) {
                        let change = proposal.changes[next]
                        Text(Grundriss.number(next + 1))
                            .font(Grundriss.bigFigure)
                            .foregroundStyle(Grundriss.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(change.title).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text((change.diy ? T("result.diy") : T("result.pro")) + " · " + change.priceText)
                                .font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        }
                    } else {
                        Text(Grundriss.number(room.stepCount))
                            .font(Grundriss.bigFigure)
                            .foregroundStyle(Grundriss.accent)
                        Text(room.afterPhoto == nil ? T("plan.after.next") : T("plan.finished"))
                            .font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    Text("→").font(Grundriss.figure).foregroundStyle(Grundriss.ink).accessibilityHidden(true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .grundrissBox()
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: Verzeichnis der Werkzeuge

    private var directory: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(T("ideas.index"))
            VStack(spacing: 0) {
                ForEach(Array(Tool.allCases.enumerated()), id: \.offset) { index, tool in
                    Button { onTool(tool) } label: {
                        IndexRow(number: index + 1, title: tool.title, detail: tool.detail, showsArrow: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("tool.list.\(tool.rawValue)")
                }
            }
        }
    }
}

/// Gezeichneter Beispielraum (kein Foto, keine fremden Bilder), flach in den Farben des Stils.
struct RoomArt: View {
    var style: Style = .japandi
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let colors = style.materialColors
            ZStack(alignment: .topLeading) {
                colors[0]
                Rectangle().fill(colors[1].opacity(0.7)).frame(height: h * 0.28).offset(y: h * 0.72)
                Rectangle().fill(Color.white.opacity(0.85)).frame(width: w * 0.2, height: h * 0.42).offset(x: w * 0.1, y: h * 0.14)
                Rectangle().fill(colors[2].opacity(0.9)).frame(width: w * 0.32, height: h * 0.22).offset(x: w * 0.36, y: h * 0.5)
                Rectangle().fill(colors[1]).frame(width: 3, height: h * 0.4).offset(x: w * 0.74, y: h * 0.32)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Vorschaubild eines Raums: eigenes Foto, sonst gezeichneter Raum im Stil.
struct RoomThumb: View {
    let room: SavedRoom
    var body: some View {
        if let data = room.afterPhoto ?? room.photo, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            RoomArt(style: room.style ?? .japandi)
        }
    }
}
