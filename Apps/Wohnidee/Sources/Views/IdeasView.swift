import SwiftUI
import PhotoCore

/// Startseite „Raumverzeichnis mit aktivem Raum“ (Grundriss, Startseite M): oben der zuletzt bearbeitete, nicht fertige
/// Raum im Akzentrahmen mit kleinem Foto, Stand und nächstem Schritt; darunter alle übrigen Räume als nummeriertes
/// Verzeichnis, dann „Neuen Raum fotografieren“ und die Werkzeuge. Beim Erststart ein klar beschriftetes Beispiel.
struct IdeasView: View {
    let rooms: [SavedRoom]
    let onTool: (Tool) -> Void
    let onOpen: (SavedRoom) -> Void

    /// Zuletzt bearbeiteter Raum, der noch nicht fertig ist und einen Vorschlag hat.
    private var activeRoom: SavedRoom? {
        rooms.filter { !$0.isFinished && $0.proposal != nil }.max { $0.lastWorkedAt < $1.lastWorkedAt }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    if rooms.isEmpty {
                        firstStart
                    } else {
                        roomIndex
                    }
                    // Mit Räumen reicht der Kamera-Knopf der Leiste; der zweite große Knopf fiel im Blindtest als Doppelung auf.
                    if rooms.isEmpty {
                        Button(T("ideas.new")) { onTool(.room) }
                            .buttonStyle(.grundriss)
                            .accessibilityIdentifier("tool.room")
                    }
                    directory
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, 110)
            }
            .navigationTitle(T("tab.ideas"))
            .toolbar(.hidden, for: .navigationBar)
            .grundrissScreen()
        }
    }

    // MARK: Räume

    @ViewBuilder
    private var roomIndex: some View {
        let active = activeRoom
        let others = rooms.filter { $0.id != active?.id }
        let offset = active == nil ? 1 : 2
        VStack(alignment: .leading, spacing: 0) {
            GrundrissTitle(title: active == nil ? T("tab.rooms") : T("ideas.home.title"))
                .padding(.bottom, PremiumMetrics.row)
            if let active, let proposal = active.proposal {
                activeBox(active, proposal)
            }
            ForEach(Array(others.enumerated()), id: \.offset) { index, room in
                Button { onOpen(room) } label: { directoryRow(number: index + offset, room: room) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// Hervorgehobener Kasten des aktiven Raums; tippen öffnet den Raum.
    private func activeBox(_ room: SavedRoom, _ proposal: InteriorProposal) -> some View {
        Button { onOpen(room) } label: {
            VStack(alignment: .leading, spacing: 12) {
                // Großes Raumbild oben (Blindtest 16.12.: Hero-Bild statt kleinem Vorschaubild).
                Color.clear
                    .frame(maxWidth: .infinity).frame(height: 190)
                    .overlay { RoomThumb(room: room) }
                    .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius - 6, style: .continuous))
                    .accessibilityHidden(true)
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        SectionLabel(T("ideas.active.label", room.style?.title ?? proposal.styleTitle))
                        Text(room.name)
                            .font(Grundriss.heading)
                            .foregroundStyle(Grundriss.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(activeStatus(room, proposal))
                            .font(Grundriss.note)
                            .foregroundStyle(Grundriss.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                nextLine(room, proposal)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .grundrissBox(accented: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("ideas.active")
    }

    /// „3 / 7 erledigt“, mit Preisen im Vorschlag dazu „ca. … geschätzt von …“ (Schätzung aus dem Vorschlag, keine Ausgaben).
    private func activeStatus(_ room: SavedRoom, _ proposal: InteriorProposal) -> String {
        var parts = [T("ideas.done.of", room.doneCount, room.stepCount)]
        if proposal.totalMax > 0 {
            let cost = room.doneCost(in: proposal)
            let doneText = cost.max <= 0 ? Int.zero.euro : T("result.approx", InteriorProposal.rangeText(cost.min, cost.max))
            let ofText = room.budget > 0 ? room.budget.euro : T("result.approx", proposal.totalText)
            parts.append(T("ideas.cost.est", doneText, ofText))
        }
        return parts.joined(separator: " · ")
    }

    /// Zeile „Als Nächstes“: Etikett, darunter Nummer, Schritt, Preisspanne.
    private func nextLine(_ room: SavedRoom, _ proposal: InteriorProposal) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            SectionLabel(T("plan.next.title"))
            nextStep(room, proposal)
        }
    }

    @ViewBuilder
    private func nextStep(_ room: SavedRoom, _ proposal: InteriorProposal) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            if let next = room.nextIndex, proposal.changes.indices.contains(next) {
                let change = proposal.changes[next]
                Text(Grundriss.number(next + 1))
                    .font(Grundriss.bigFigure)
                    .foregroundStyle(Grundriss.accent)
                Text(change.title)
                    .font(Grundriss.strong)
                    .foregroundStyle(Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(change.priceText)
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.mute)
            } else {
                Text(Grundriss.number(room.stepCount))
                    .font(Grundriss.bigFigure)
                    .foregroundStyle(Grundriss.accent)
                Text(T("plan.after.next"))
                    .font(Grundriss.strong)
                    .foregroundStyle(Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// Verzeichniszeile eines Raums: Nummer in Akzent, Name groß, darunter Stil und Stand.
    private func directoryRow(number: Int, room: SavedRoom) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(Grundriss.number(number))
                    .font(Grundriss.figure)
                    .foregroundStyle(Grundriss.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(room.name)
                        .font(Grundriss.heading)
                        .foregroundStyle(Grundriss.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(roomState(room))
                        .font(Grundriss.note)
                        .foregroundStyle(Grundriss.mute)
                }
                Spacer(minLength: 8)
                Text("→").font(Grundriss.figure).foregroundStyle(Grundriss.ink).accessibilityHidden(true)
            }
            .padding(.vertical, 14)
            Hairline()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „Skandinavisch · fertig“, „Mediterran · 1 / 5 erledigt“ oder „noch kein Vorschlag“.
    private func roomState(_ room: SavedRoom) -> String {
        guard let proposal = room.proposal else { return T("ideas.state.none") }
        let style = room.style?.title ?? proposal.styleTitle
        let state = room.isFinished ? T("ideas.state.finished") : T("ideas.done.of", room.doneCount, room.stepCount)
        return [style, state].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    // MARK: Erststart

    /// Ohne Räume: Überschrift und ein kleines, klar als Beispiel beschriftetes Plan-Muster.
    private var firstStart: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            GrundrissTitle(title: T("tab.ideas"), label: T("ideas.sub"))
            Text(T("ideas.example.title"))
                .font(Grundriss.strong)
                .foregroundStyle(Grundriss.ink)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(T("ideas.example.label"))
                    .padding(.bottom, 4)
                Hairline()
                ForEach(Self.exampleSteps, id: \.number) { step in
                    IndexRow(number: step.number, title: step.title,
                             trailing: InteriorProposal.rangeText(step.low, step.high),
                             numberColor: Grundriss.accent)
                }
            }
            .padding(12)
            .grundrissBox()
            .accessibilityElement(children: .contain)
        }
    }

    /// Feste Beispielschritte (keine echten Daten, als „Beispiel“ beschriftet).
    private struct ExampleStep {
        let number: Int
        let title: String
        let low: Int
        let high: Int
    }

    private static var exampleSteps: [ExampleStep] {
        [
            ExampleStep(number: 1, title: T("ideas.example.1"), low: 40, high: 80),
            ExampleStep(number: 2, title: T("ideas.example.2"), low: 80, high: 160),
            ExampleStep(number: 3, title: T("ideas.example.3"), low: 120, high: 250)
        ]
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
