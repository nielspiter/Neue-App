import SwiftUI
import PhotoCore

/// Startseite „Ideen“: großes Werkzeug „Zimmer umgestalten“, vier weitere Werkzeuge, zuletzt bearbeiteter Raum.
struct IdeasView: View {
    let rooms: [SavedRoom]
    let onTool: (Tool) -> Void
    let onOpen: (SavedRoom) -> Void
    @Environment(\.theme) private var theme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    // Entwurf Start-B2 (Empfehlung): wer schon einen Raum begonnen hat, sieht zuerst „Weitermachen“.
                    if let room = rooms.first(where: { !$0.isFinished }) {
                        Button { onOpen(room) } label: { continueCard(room) }.buttonStyle(.plain)
                    } else {
                        Button { onTool(.room) } label: { heroTile }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("tool.room")
                    }
                    SectionHeader(T("ideas.sub"))
                    Card(padding: 0) {
                        VStack(spacing: 0) {
                            ForEach(Tool.allCases) { tool in
                                Button { onTool(tool) } label: { toolRow(tool) }
                                    .buttonStyle(.plain)
                                    .accessibilityIdentifier("tool.list.\(tool.rawValue)")
                                if tool != Tool.allCases.last { Divider().padding(.leading, 56) }
                            }
                        }
                    }
                }
                .padding(PremiumMetrics.outer)
                .padding(.bottom, 90)
            }
            .navigationTitle(T("tab.ideas"))
            .screenBackground()
        }
    }

    private var heroTile: some View {
        Card(padding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                RoomArt(style: .japandi).frame(height: 150).clipped()
                VStack(alignment: .leading, spacing: 4) {
                    Text(Tool.room.title).font(theme.heading(.title3))
                    Text(Tool.room.detail).textRole(.note).foregroundStyle(.secondary)
                }
                .padding(14)
            }
        }
    }

    private func toolRow(_ tool: Tool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: tool.symbol).font(.title3).foregroundStyle(theme.accent).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(tool.title).textRole(.bodyStrong).foregroundStyle(.primary)
                Text(tool.detail).textRole(.note).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .contentShape(Rectangle())
    }

    /// Weitermachen: Ring mit Fortschritt, nächster Schritt, Knopf zum Fahrplan.
    private func continueCard(_ room: SavedRoom) -> some View {
        Card {
            HStack(spacing: 14) {
                ZStack {
                    ProgressRing(progress: room.progress, lineWidth: 7, color: theme.accent)
                    Text("\(room.doneCount)/\(room.stepCount)").textRole(.note).monospacedDigit()
                }
                .frame(width: 62, height: 62)
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("ideas.continue.title")).textRole(.note).foregroundStyle(.secondary)
                    Text(room.name).font(theme.heading(.title3)).foregroundStyle(.primary)
                    if let next = room.nextIndex, let change = room.proposal?.changes[next] {
                        Text(T("ideas.next", change.title)).textRole(.note).foregroundStyle(.secondary).lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
        }
    }
}

/// Gezeichneter Beispielraum (kein Foto, keine fremden Bilder).
struct RoomArt: View {
    var style: Style = .japandi
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack(alignment: .topLeading) {
                style.swatch.0
                Rectangle().fill(style.swatch.1.opacity(0.55)).frame(height: h * 0.28).offset(y: h * 0.72)
                RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.85)).frame(width: w * 0.2, height: h * 0.42).offset(x: w * 0.1, y: h * 0.14)
                RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0x23484F).opacity(0.85)).frame(width: w * 0.32, height: h * 0.22).offset(x: w * 0.36, y: h * 0.5)
                Circle().fill(Color(hex: 0xB5583A).opacity(0.8)).frame(width: h * 0.14).offset(x: w * 0.6, y: h * 0.24)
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
