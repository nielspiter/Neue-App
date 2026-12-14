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
                    Text(T("ideas.sub")).textRole(.body).foregroundStyle(.secondary)
                    Button { onTool(.room) } label: { heroTile }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("tool.room")
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(Tool.allCases.filter { $0 != .room }) { tool in
                            Button { onTool(tool) } label: { toolTile(tool) }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("tool.\(tool.rawValue)")
                        }
                    }
                    if let room = rooms.first(where: { !$0.isFinished }) {
                        Button { onOpen(room) } label: { continueRow(room) }.buttonStyle(.plain)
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

    private func toolTile(_ tool: Tool) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: tool.symbol).font(.title3).foregroundStyle(theme.accentSecondary)
                Text(tool.title).textRole(.bodyStrong).foregroundStyle(.primary)
                Text(tool.detail).textRole(.note).foregroundStyle(.secondary).lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
        }
    }

    private func continueRow(_ room: SavedRoom) -> some View {
        Card {
            HStack(spacing: 12) {
                RoomThumb(room: room).frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 2) {
                    Text(room.name).textRole(.bodyStrong).foregroundStyle(.primary)
                    Text(T("ideas.continue", room.doneCount, room.stepCount)).textRole(.note).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
        }
    }
}

/// Gezeichneter Beispielraum (kein Foto, keine fremden Bilder).
struct RoomArt: View {
    var style: Style = .japandi
    var body: some View {
        let (wall, accent) = style.swatch
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack(alignment: .topLeading) {
                wall
                Rectangle().fill(accent.opacity(0.55)).frame(height: h * 0.28).offset(y: h * 0.72)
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
