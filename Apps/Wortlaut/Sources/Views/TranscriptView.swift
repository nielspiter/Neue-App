import SwiftUI
import SwiftData
import PhotoCore

/// Abschrift nach Platz 1 (Abschrift v2 „Protokoll mit Randspalte“, Hellzeile v10): oben Ordner und „Teilen“,
/// großer Titel mit Tag, Uhrzeit, Dauer und Sprechern, darunter das Abspielband mit Markierungs-Strichen und die
/// Reiter als Wörter (Abschrift · Zusammenfassung · Markiert n). Band und Reiter bleiben beim Blättern oben stehen.
/// Die Absätze stehen an der Zeitspalte: links Uhrzeit (Tipp spielt ab), Sprecher oder „Wer?“ (Tipp ordnet zu)
/// und die Fahne bei markierten Stellen, rechts der Text an der Linie in Kopiertinte.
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
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    titleBlock
                        .padding(.horizontal, 20)
                        .padding(.bottom, 10)
                    Section {
                        VStack(alignment: .leading, spacing: 0) {
                            switch tab {
                            case .text: paragraphs(conversation.segments.indices.map { $0 })
                            case .marked: markedList
                            case .summary: summaryBlock
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 6)
                        .padding(.bottom, 24)
                    } header: {
                        stickyHeader
                    }
                }
            }
            .onAppear {
                player.load(conversation.audioURL, fallbackDuration: conversation.duration)
                if let startAt, let index = conversation.segments.lastIndex(where: { $0.start <= startAt + 0.01 }) {
                    player.seek(to: startAt)
                    let id = conversation.segments[index].id
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { proxy.scrollTo(id, anchor: .center) }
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

    /// Großer Titel (Tipp benennt um) und „Mo 14.12. · 09:10 · 19 Min. · 2 Sprecher + unbekannt“.
    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(conversation.title)
                .font(AppRecipe.Typo.gantari(26, .semibold, relativeTo: .title))
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .onTapGesture { newTitle = conversation.title; renaming = true }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(T("transcript.rename"))
            Text(metaLine)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    private var metaLine: String {
        let date = conversation.createdAt
        var parts = [
            date.formatted(.dateTime.weekday(.abbreviated).day().month(.twoDigits).locale(AppLanguageChoice.locale)),
            date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale)),
            T("folders.minutes", max(1, Int((conversation.duration / 60).rounded())))
        ]
        let segments = conversation.segments
        var names = Set<String>()
        for segment in segments { if let name = segment.speaker, !name.isEmpty { names.insert(name) } }
        let unknown = segments.contains { ($0.speaker ?? "").isEmpty }
        if !names.isEmpty {
            parts.append(unknown ? T("transcript.meta.speakersPlus", names.count) : T("transcript.meta.speakers", names.count))
        }
        return parts.joined(separator: " · ")
    }

    /// Bleibt oben stehen: Abspielband und Reiter auf dem Seitengrund.
    private var stickyHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            PlayerBand(player: player, marks: conversation.segments.filter(\.marked).map(\.start))
            tabBar
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .background(P.paper)
    }

    /// Reiter als Wörter, der gewählte fast schwarz und unterstrichen; darunter eine Haarlinie.
    private var tabBar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 20) {
                tabButton(T("transcript.tab.text"), .text)
                tabButton(T("transcript.tab.summary"), .summary)
                tabButton(markedTitle, .marked)
                Spacer(minLength: 0)
            }
            Rectangle().fill(P.line).frame(height: 1)
        }
    }

    private func tabButton(_ title: String, _ value: Tab) -> some View {
        let selected = tab == value
        return Button {
            tab = value
        } label: {
            Text(title)
                .font(AppRecipe.Typo.gantari(16, .semibold, relativeTo: .subheadline))
                .foregroundStyle(selected ? P.ink : P.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(selected ? P.ink : Color.clear).frame(height: 2)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? AccessibilityTraits.isSelected : AccessibilityTraits())
    }

    private var markedTitle: String {
        let count = conversation.markedCount
        return count > 0 ? T("transcript.tab.marked.n", count) : T("transcript.tab.marked")
    }

    @ViewBuilder
    private func paragraphs(_ indices: [Int]) -> some View {
        let segments = conversation.segments
        if segments.isEmpty {
            Text(T("transcript.empty")).foregroundStyle(P.muted).padding(.top, 12)
        }
        ForEach(indices, id: \.self) { index in
            paragraph(segments[index])
        }
    }

    /// Ein Absatz an der Zeitspalte.
    private func paragraph(_ segment: Segment) -> some View {
        let isCurrent = player.isPlaying && player.currentTime >= segment.start && player.currentTime < segment.end + 0.3
        let speakerName = segment.speaker ?? ""
        let named = !speakerName.isEmpty
        let speakerLabel: String = named ? T("transcript.speaker") + ": " + speakerName : T("speaker.choose")
        return HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .trailing, spacing: 3) {
                Button {
                    player.seek(to: segment.start)
                    if !player.isPlaying { player.toggle() }
                } label: {
                    Text(TranscriptView.columnTime(segment.start))
                        .font(AppRecipe.Typo.gantari(16, .semibold, relativeTo: .callout))
                        .monospacedDigit()
                        .foregroundStyle(P.ink)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("transcript.playFrom", TimeText.clock(segment.start)))
                Button { speakerFor = segment } label: {
                    Text(named ? speakerName : T("transcript.who"))
                        .font(.subheadline)
                        .foregroundStyle(P.muted)
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(speakerLabel)
                if segment.marked {
                    Image(systemName: "flag")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(P.ink)
                        .accessibilityLabel(T("transcript.marked"))
                }
            }
            .frame(width: 66, alignment: .trailing)
            .padding(.trailing, 12)
            .padding(.top, 10)
            Text(segment.text)
                .textRole(.body)
                .foregroundStyle(named ? P.ink : P.muted)
                .padding(.horizontal, isCurrent ? 4 : 0)
                .background(isCurrent ? P.marker : Color.clear, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 14)
                .padding(.vertical, 10)
                .overlay(alignment: .leading) { Rectangle().fill(P.brick).frame(width: 1.5) }
        }
        .id(segment.id)
        .contextMenu {
            Button(segment.marked ? T("transcript.unmark") : T("transcript.mark"), systemImage: "flag") {
                update(segment) { $0.marked.toggle() }
            }
            Button(T("transcript.speaker"), systemImage: "person.crop.circle") { speakerFor = segment }
            Button(T("transcript.edit"), systemImage: "pencil") { editing = segment }
        }
    }

    /// Zeit in der Randspalte mit zweistelligen Minuten („07:36“), ab einer Stunde „1:07:36“.
    static func columnTime(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    @ViewBuilder
    private var markedList: some View {
        let indices = conversation.segments.indices.filter { conversation.segments[$0].marked }
        if indices.isEmpty {
            Text(T("transcript.marked.empty")).foregroundStyle(P.muted).padding(.top, 12)
        } else {
            paragraphs(indices)
        }
    }

    @ViewBuilder
    private var summaryBlock: some View {
        if let summary = conversation.summary, !summary.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("summary.onDevice"), systemImage: "lock").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                Text(summary).textRole(.body).foregroundStyle(P.ink).textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
            .padding(.top, 8)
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
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
            .padding(.top, 8)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("summary.unavailable.title")).font(.headline).foregroundStyle(P.ink)
                Text(T("summary.unavailable.body")).font(.subheadline).foregroundStyle(P.muted)
                Button(T("summary.showMarked")) { tab = .marked }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(P.brick)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
            .padding(.top, 8)
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Text(conversation.folder?.name ?? "")
                .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                .foregroundStyle(P.ink)
                .lineLimit(1)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Section(T("export.title")) {
                    ForEach(ExportFormat.allCases) { format in
                        Button(format.title, systemImage: format.symbol) { share(format) }
                            .disabled(format == .audio && conversation.audioURL == nil)
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "square.and.arrow.up")
                    Text(T("export.title"))
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(P.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(P.card, in: Capsule())
                .overlay(Capsule().stroke(P.line, lineWidth: 1))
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
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(P.ink)
                    .frame(width: 32, height: 32)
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

    private func update(_ segment: Segment, change: (inout Segment) -> Void) {
        var segments = conversation.segments
        guard let index = segments.firstIndex(where: { $0.id == segment.id }) else { return }
        change(&segments[index])
        conversation.segments = segments
        try? context.save()
    }

    /// Name setzen; auf Wunsch für alle Absätze, die bisher denselben Namen hatten.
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


/// Abspielband nach Abschrift v2: schmales Band mit fast schwarzen Strichen an markierten Stellen und der Abspielstelle
/// in Kopiertinte; darunter Abspielen, 15 s zurück, 15 s vor, „07:36 / 18:42“ und das Tempo als kleines Schild.
struct PlayerBand: View {
    let player: Player
    let marks: [Double]

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let total = max(player.duration, 1)
                let width = geo.size.width
                let progress = CGFloat(max(0, min(player.currentTime / total, 1)))
                ZStack(alignment: .leading) {
                    Capsule().fill(P.line).frame(height: 8)
                    Capsule().fill(P.ink.opacity(0.85)).frame(width: max(0, width * progress), height: 8)
                    ForEach(marks, id: \.self) { mark in
                        RoundedRectangle(cornerRadius: 1, style: .continuous)
                            .fill(P.ink)
                            .frame(width: 2.5, height: 18)
                            .offset(x: max(0, min(width - 2.5, width * CGFloat(mark / total) - 1.25)))
                    }
                    RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                        .fill(P.brick)
                        .frame(width: 3, height: 22)
                        .offset(x: max(0, min(width - 3, width * progress - 1.5)))
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onEnded { value in
                    guard width > 0 else { return }
                    player.seek(to: Double(max(0, min(value.location.x / width, 1))) * total)
                })
            }
            .frame(height: 24)
            .accessibilityElement()
            .accessibilityLabel(T("player.position"))
            .accessibilityValue(TimeText.clock(player.currentTime))
            .accessibilityAdjustableAction { direction in
                player.skip(direction == .increment ? 15 : -15)
            }
            HStack(spacing: 12) {
                Button { player.toggle() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(P.ink)
                        .frame(width: 44, height: 44)
                        .background(P.card, in: Circle())
                        .overlay(Circle().stroke(P.line, lineWidth: 1))
                }
                .accessibilityLabel(player.isPlaying ? T("player.pause") : T("player.play"))
                Button { player.skip(-15) } label: {
                    Image(systemName: "gobackward.15").font(.title3).frame(width: 34, height: 44)
                }
                .accessibilityLabel(T("player.back"))
                Button { player.skip(15) } label: {
                    Image(systemName: "goforward.15").font(.title3).frame(width: 34, height: 44)
                }
                .accessibilityLabel(T("player.forward"))
                Spacer(minLength: 4)
                Text(TranscriptView.columnTime(player.currentTime) + " / " + TranscriptView.columnTime(player.duration))
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(P.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Button { player.cycleRate() } label: {
                    Text(Double(player.rate).formatted(.number.precision(.fractionLength(1...2))) + "×")
                        .font(.footnote.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(P.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .overlay(Capsule().stroke(P.ink, lineWidth: 1.5))
                }
                .accessibilityLabel(T("player.rate"))
            }
            .buttonStyle(.plain)
            .foregroundStyle(P.ink)
            .disabled(!player.hasAudio)
            if !player.hasAudio {
                Text(T("player.noAudio")).font(.caption).foregroundStyle(P.muted)
            }
        }
    }
}
