import SwiftUI
import SwiftData
import PhotoCore

/// Abschrift nach Abschrift-Empfehlung (Variante 2): Umschalter Abschrift · Zusammenfassung · Markiert, Sprecher als
/// farbige Marke direkt am Absatz („Sprecher wählen ›“ ohne Namen), markierte Absätze mit Korallen-Rand und Lesezeichen,
/// schwebende Abspielkarte mit Markierungs-Strichen. Tipp auf die Zeit springt an die Stelle.
struct TranscriptView: View {
    @Bindable var conversation: Conversation
    var startAt: Double?
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @State private var player = Player()
    @State private var tab = Tab.text
    @State private var speakerFor: Segment?
    @State private var editing: Segment?
    @State private var renaming = false
    @State private var newTitle = ""
    @State private var confirmDelete = false
    @State private var shareItem: ShareFile?
    @State private var summarizing = false

    enum Tab: Hashable { case text, summary, marked }
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        titleBlock
                        Picker("", selection: $tab) {
                            Text(T("transcript.tab.text")).tag(Tab.text)
                            Text(T("transcript.tab.summary")).tag(Tab.summary)
                            Text(markedTitle).tag(Tab.marked)
                        }
                        .pickerStyle(.segmented)
                        switch tab {
                        case .text: paragraphs(conversation.segments.indices.map { $0 }, proxy: proxy)
                        case .marked: markedList(proxy: proxy)
                        case .summary: summaryBlock
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    PlayerBar(player: player, marks: conversation.segments.filter(\.marked).map(\.start))
                }
                .onAppear {
                    player.load(conversation.audioURL, fallbackDuration: conversation.duration)
                    if let startAt, let index = conversation.segments.lastIndex(where: { $0.start <= startAt + 0.01 }) {
                        player.seek(to: startAt)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { proxy.scrollTo(conversation.segments[index].id, anchor: .center) }
                    }
                }
            }
        }
        .background(P.paper.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarItems }
        .onDisappear { player.stop() }
        .sheet(item: $speakerFor) { segment in
            SpeakerPicker(current: segment.speaker, known: knownSpeakers) { name, everywhere in
                setSpeaker(name, for: segment, everywhere: everywhere)
            }
            .presentationDetents([.medium])
        }
        .sheet(item: $editing) { segment in
            EditSegmentView(text: segment.text) { text in update(segment) { $0.text = text } }
        }
        .sheet(item: $shareItem) { item in ShareSheet(url: item.url) }
        .alert(T("transcript.rename"), isPresented: $renaming) {
            TextField(T("transcript.rename.placeholder"), text: $newTitle)
            Button(T("common.save")) {
                let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { conversation.title = trimmed; try? context.save() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("transcript.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("transcript.delete.confirm"), role: .destructive) { deleteConversation() }
        }
    }

    // MARK: Teile

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(conversation.title).font(.system(.title2, design: .default, weight: .semibold)).foregroundStyle(P.ink)
                .onTapGesture { newTitle = conversation.title; renaming = true }
            HStack(spacing: 6) {
                Text(conversation.createdAt.formatted(date: .abbreviated, time: .shortened))
                Text("·")
                Text(TimeText.clock(conversation.duration)).monospacedDigit()
                if let folder = conversation.folder {
                    Text("·")
                    Circle().fill(FolderPalette.color(folder)).frame(width: 7, height: 7)
                    Text(folder.name)
                }
            }
            .font(.footnote).foregroundStyle(P.muted)
        }
        .padding(.top, 8)
    }

    private var markedTitle: String {
        let count = conversation.markedCount
        return count > 0 ? T("transcript.tab.marked.n", count) : T("transcript.tab.marked")
    }

    @ViewBuilder
    private func paragraphs(_ indices: [Int], proxy: ScrollViewProxy) -> some View {
        let segments = conversation.segments
        if segments.isEmpty {
            Text(T("transcript.empty")).foregroundStyle(P.muted).padding(.top, 12)
        }
        ForEach(indices, id: \.self) { index in
            let segment = segments[index]
            let isCurrent = player.isPlaying && player.currentTime >= segment.start && player.currentTime < segment.end + 0.3
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    SpeakerChip(name: segment.speaker, colorIndex: speakerIndex(segment.speaker)) { speakerFor = segment }
                    Button { player.seek(to: segment.start); if !player.isPlaying { player.toggle() } } label: {
                        Text(TimeText.clock(segment.start)).font(.footnote).monospacedDigit().foregroundStyle(P.muted)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("transcript.playFrom", TimeText.clock(segment.start)))
                    Spacer(minLength: 0)
                    if segment.marked {
                        Image(systemName: "bookmark.fill").font(.footnote).foregroundStyle(P.brick)
                            .accessibilityLabel(T("transcript.marked"))
                    }
                }
                Text(segment.text)
                    .textRole(.body)
                    .foregroundStyle(P.ink)
                    .padding(.horizontal, isCurrent ? 4 : 0)
                    .background(isCurrent ? P.marker : Color.clear, in: RoundedRectangle(cornerRadius: 6))
                    .textSelection(.enabled)
            }
            .padding(.leading, segment.marked ? 10 : 0)
            .overlay(alignment: .leading) {
                if segment.marked {
                    RoundedRectangle(cornerRadius: 1.5).fill(P.brick).frame(width: 3)
                }
            }
            .id(segment.id)
            .contextMenu {
                Button(segment.marked ? T("transcript.unmark") : T("transcript.mark"), systemImage: "bookmark") {
                    update(segment) { $0.marked.toggle() }
                }
                Button(T("transcript.speaker"), systemImage: "person.crop.circle") { speakerFor = segment }
                Button(T("transcript.edit"), systemImage: "pencil") { editing = segment }
            }
        }
    }

    @ViewBuilder
    private func markedList(proxy: ScrollViewProxy) -> some View {
        let indices = conversation.segments.indices.filter { conversation.segments[$0].marked }
        if indices.isEmpty {
            Text(T("transcript.marked.empty")).foregroundStyle(P.muted).padding(.top, 12)
        } else {
            paragraphs(indices, proxy: proxy)
        }
    }

    @ViewBuilder
    private var summaryBlock: some View {
        if let summary = conversation.summary, !summary.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("summary.onDevice"), systemImage: "lock").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                Text(summary).textRole(.body).foregroundStyle(P.ink).textSelection(.enabled)
            }
            .paperCard()
        } else if OnDeviceSummary.isAvailable {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("summary.available")).foregroundStyle(P.muted)
                Button {
                    makeSummary()
                } label: {
                    HStack {
                        if summarizing { ProgressView().tint(.white) }
                        Text(summarizing ? T("summary.working") : T("summary.make"))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
                .disabled(summarizing || conversation.segments.isEmpty)
            }
            .paperCard()
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("summary.unavailable.title")).font(.headline).foregroundStyle(P.ink)
                Text(T("summary.unavailable.body")).font(.subheadline).foregroundStyle(P.muted)
                Button(T("summary.showMarked")) { tab = .marked }.font(.subheadline.weight(.semibold))
            }
            .paperCard()
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Section(T("export.title")) {
                    ForEach(ExportFormat.allCases) { format in
                        Button(format.title, systemImage: format.symbol) { share(format) }
                            .disabled(format == .audio && conversation.audioURL == nil)
                    }
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .accessibilityLabel(T("export.title"))
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button(T("transcript.rename"), systemImage: "pencil") { newTitle = conversation.title; renaming = true }
                Menu(T("transcript.moveTo")) {
                    Button(T("folders.none")) { conversation.folder = nil; try? context.save() }
                    ForEach(folders) { folder in
                        Button(folder.name) { conversation.folder = folder; try? context.save() }
                    }
                }
                Button(T("transcript.delete"), systemImage: "trash", role: .destructive) { confirmDelete = true }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .accessibilityLabel(T("common.more"))
        }
    }

    // MARK: Handlungen

    private var knownSpeakers: [String] {
        var seen = Set<String>()
        var names = [T("speaker.me")]
        seen.insert(names[0])
        for segment in conversation.segments {
            if let name = segment.speaker, !name.isEmpty, seen.insert(name).inserted { names.append(name) }
        }
        return names
    }

    private func speakerIndex(_ name: String?) -> Int {
        guard let name else { return -1 }
        return knownSpeakers.firstIndex(of: name) ?? 0
    }

    private func update(_ segment: Segment, change: (inout Segment) -> Void) {
        var segments = conversation.segments
        guard let index = segments.firstIndex(where: { $0.id == segment.id }) else { return }
        change(&segments[index])
        conversation.segments = segments
        try? context.save()
    }

    /// Name setzen; auf Wunsch für alle Absätze, die bisher denselben Namen (oder keinen) hatten und direkt folgen.
    private func setSpeaker(_ name: String?, for segment: Segment, everywhere: Bool) {
        var segments = conversation.segments
        guard let index = segments.firstIndex(where: { $0.id == segment.id }) else { return }
        let old = segments[index].speaker
        if everywhere, let old {
            for i in segments.indices where segments[i].speaker == old { segments[i].speaker = name }
        } else {
            segments[index].speaker = name
        }
        conversation.segments = segments
        try? context.save()
    }

    private func share(_ format: ExportFormat) {
        // Text und Ton immer gratis; PDF und Untertitel gehören zum Abo.
        if (format == .pdf || format == .srt) && !core.purchases.hasAccess {
            core.isPaywallPresented = true
            return
        }
        if let url = Exporter.file(format, conversation: conversation, options: .saved) { shareItem = ShareFile(url: url) }
    }

    private func makeSummary() {
        guard core.purchases.hasAccess else { core.isPaywallPresented = true; return }
        summarizing = true
        let text = conversation.segments.map { ($0.speaker.map { "\($0): " } ?? "") + $0.text }.joined(separator: "\n")
        let language = conversation.languageCode
        Task {
            let summary = await OnDeviceSummary.summarize(text, languageCode: language)
            summarizing = false
            if let summary { conversation.summary = summary; try? context.save() }
        }
    }

    /// Erst die Ansicht schließen, dann löschen: SwiftData stürzt ab, wenn eine sichtbare Ansicht ein gelöschtes Objekt liest.
    private func deleteConversation() {
        player.stop()
        let audio = conversation.audioURL
        let target = conversation
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            if let audio { try? FileManager.default.removeItem(at: audio) }
            context.delete(target)
            try? context.save()
        }
    }
}

struct ShareFile: Identifiable {
    let url: URL
    var id: String { url.path }
}

/// Teilen-Fenster des Systems.
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Farbige Sprecher-Marke; ohne Namen gestrichelt „Sprecher wählen“.
struct SpeakerChip: View {
    let name: String?
    let colorIndex: Int
    let action: () -> Void

    /// Sprecher-Farben der Welt „Graphit“: Schiefer („Ich“), Rot, Ocker, dann zwei ruhige Zusatzfarben.
    /// Alle dunkel genug für weiße Schrift, hell und dunkel.
    private static let colors: [Color] = [Color(hex: 0x3A4252), Color(hex: 0xE0402F), Color(hex: 0x9A6A00),
                                          Color(hex: 0x2F6FB0), Color(hex: 0x6B5B95)]

    var body: some View {
        Button(action: action) {
            if let name, !name.isEmpty {
                Text(name)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Self.colors[max(0, colorIndex) % Self.colors.count], in: Capsule())
            } else {
                Text(T("speaker.choose") + " ›")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppRecipe.Palette.muted)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .overlay(Capsule().strokeBorder(AppRecipe.Palette.muted, style: StrokeStyle(lineWidth: 1, dash: [3, 2])))
            }
        }
        .buttonStyle(.plain)
    }
}

/// Auswahl des Sprechers: bekannte Namen, neuer Name, „für alle Absätze dieses Sprechers“.
struct SpeakerPicker: View {
    let current: String?
    let known: [String]
    let onPick: (String?, Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var newName = ""
    @State private var everywhere = true

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(known, id: \.self) { name in
                        Button {
                            onPick(name, everywhere && current != nil)
                            dismiss()
                        } label: {
                            HStack {
                                Text(name).foregroundStyle(AppRecipe.Palette.ink)
                                Spacer()
                                if name == current { Image(systemName: "checkmark") }
                            }
                        }
                    }
                }
                Section {
                    HStack {
                        TextField(T("speaker.new"), text: $newName)
                            .textInputAutocapitalization(.words)
                        Button(T("common.add")) {
                            let name = newName.trimmingCharacters(in: .whitespaces)
                            guard !name.isEmpty else { return }
                            onPick(name, everywhere && current != nil)
                            dismiss()
                        }
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                if current != nil {
                    Section {
                        Toggle(T("speaker.everywhere"), isOn: $everywhere)
                        Button(T("speaker.remove"), role: .destructive) { onPick(nil, false); dismiss() }
                    }
                }
            }
            .navigationTitle(T("transcript.speaker"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// Text eines Absatzes korrigieren.
struct EditSegmentView: View {
    @State var text: String
    let onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .padding()
                .navigationTitle(T("transcript.edit"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.save")) { onSave(text); dismiss() }
                    }
                }
        }
    }
}

/// Schwebende Abspielkarte nach Abschrift-Empfehlung: Spur mit Korallen-Strichen an markierten Stellen,
/// Zeit „04:12 / 18:42“, 15 s zurück · Abspielen · 15 s vor, Tempo als kleines Schild.
struct PlayerBar: View {
    let player: Player
    let marks: [Double]

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                let total = max(player.duration, 1)
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(P.line).frame(height: 4)
                    Capsule().fill(P.ink).frame(width: max(0, min(width, width * CGFloat(player.currentTime / total))), height: 4)
                    ForEach(marks, id: \.self) { mark in
                        RoundedRectangle(cornerRadius: 1).fill(P.brick).frame(width: 3, height: 12)
                            .offset(x: max(0, min(width - 3, width * CGFloat(mark / total) - 1.5)))
                    }
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onEnded { value in
                    guard width > 0 else { return }
                    player.seek(to: Double(max(0, min(value.location.x / width, 1))) * total)
                })
            }
            .frame(height: 16)
            .accessibilityElement()
            .accessibilityLabel(T("player.position"))
            .accessibilityValue(TimeText.clock(player.currentTime))
            .accessibilityAdjustableAction { direction in
                player.skip(direction == .increment ? 15 : -15)
            }
            HStack(spacing: 14) {
                Text(TimeText.clock(player.currentTime) + " / " + TimeText.clock(player.duration))
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(P.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { player.skip(-15) } label: {
                    Image(systemName: "gobackward.15").font(.title3).frame(width: 36, height: 44)
                }
                .accessibilityLabel(T("player.back"))
                Button { player.toggle() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(P.onFir)
                        .frame(width: 44, height: 44)
                        .background(P.fir, in: Circle())
                }
                .accessibilityLabel(player.isPlaying ? T("player.pause") : T("player.play"))
                Button { player.skip(15) } label: {
                    Image(systemName: "goforward.15").font(.title3).frame(width: 36, height: 44)
                }
                .accessibilityLabel(T("player.forward"))
                Button { player.cycleRate() } label: {
                    Text("\(player.rate.formatted())×")
                        .font(.footnote.weight(.semibold)).monospacedDigit()
                        .foregroundStyle(P.ink)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(P.paper, in: Capsule())
                        .overlay(Capsule().stroke(P.line))
                }
                .accessibilityLabel(T("player.rate"))
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .buttonStyle(.plain)
            .foregroundStyle(P.ink)
            .disabled(!player.hasAudio)
            if !player.hasAudio {
                Text(T("player.noAudio")).font(.caption).foregroundStyle(P.muted)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(P.card, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous).stroke(P.line))
        .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 6)
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
}
