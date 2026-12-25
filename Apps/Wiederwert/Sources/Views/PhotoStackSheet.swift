import SwiftUI
import PhotosUI
import PhotoCore

/// WW-0111 (nur mit `NewSurface.isOn`): Stapel › „Mehr“ › „Fotos sortieren“. Fotos aus der Galerie wählen (das System
/// zeigt nur die gewählten), auf dem Gerät zu Artikeln sortieren, unsichere Gruppen prüfen, dann je Artikel auswerten.
/// Regeln in `PhotoStack`. Ohne eigene Animation; Änderungen über `WWMotion`.
struct PhotoStackSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var entries: [PhotoStack.Entry]
    /// WW-0165/0170: Artikel, dessen Fotos sich nicht lesen ließen. Der Hinweis nennt seine Nummer und verschwindet,
    /// sobald der Artikel nicht mehr in der Liste steht (z. B. nach „Entfernen“).
    var unreadable: UUID? = nil
    /// WW-0226: laufende Folge „Alle der Reihe nach auswerten“ (nur im neuen Ablauf).
    var sequence: PhotoSequence? = nil
    /// WW-0237: Ende der letzten Folge (Satz oben in der Liste) und wie viele Auswertungen heute noch gehen (nur mit Abo).
    var sequenceEnd: PhotoSequence.End? = nil
    var sequenceLeft: Int? = nil
    var onAnalyzeAll: (() -> Void)? = nil
    var onSequenceNext: () -> Void = {}
    var onSequenceStop: () -> Void = {}
    var onSequenceEndSeen: () -> Void = {}
    /// Auswertung eines Artikels starten (öffnet den normalen Ablauf mit diesen Fotos).
    let onAnalyze: (PhotoStack.Entry) -> Void
    @State private var confirmAll = false
    /// WW-0226: nächste Sache schon angestoßen (Tipp und Pause nicht doppelt).
    @State private var advancing = false

    @State private var picked: [PhotosPickerItem] = []
    @State private var sorting = false
    @State private var failed = 0
    /// WW-0139: Artikel, die wegen der Obergrenze nicht mehr in die Liste passten.
    @State private var dropped = 0
    /// WW-0140: zuletzt entfernter Artikel, solange „Rückgängig“ angeboten wird.
    @State private var removed: PhotoStack.Removed?

    var body: some View {
        NavigationStack {
            List {
                // WW-0237: Warum die letzte Folge endete (fertig, angehalten, Grenze); „Fertig“ blendet den Satz aus.
                if sequence == nil, let sequenceEnd {
                    Section {
                        Text(sequenceEnd.text).textRole(.bodyStrong).fixedSize(horizontal: false, vertical: true)
                        Button(T("common.done")) { onSequenceEndSeen() }
                    }
                }
                // WW-0226: Folge läuft: Stand und „Später weitermachen“; ohne VoiceOver geht es nach kurzer Pause weiter.
                if let sequence {
                    Section {
                        Text(T("photoStack.seq.progress", sequence.next, sequence.total)).textRole(.bodyStrong)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("photoStack.seq.next")) { advance() }
                        Button(T("photoStack.seq.later")) { onSequenceStop() }
                    }
                    .task(id: sequence) {
                        advancing = false
                        // Beim Starten schließt das Blatt gleich wieder: dann nichts ansagen (erst ab der zweiten Sache).
                        if sequence.done > 0 {
                            Announce.sayAfterTransition(T("photoStack.seq.progress", sequence.next, sequence.total))
                        }
                        guard PhotoSequence.autoContinues(voiceOver: UIAccessibility.isVoiceOverRunning) else { return }
                        try? await Task.sleep(nanoseconds: UInt64(PhotoSequence.pause * 1_000_000_000))
                        // Nicht mitten in der Fotoauswahl oder beim Sortieren weiterspringen.
                        if !Task.isCancelled, !sorting, picked.isEmpty { advance() }
                    }
                } else if let onAnalyzeAll, entries.count > 1 {
                    Section {
                        Button(T("photoStack.all", entries.count)) { confirmAll = true }
                            .confirmationDialog(T("photoStack.all.confirm", entries.count, entries.count), isPresented: $confirmAll,
                                                titleVisibility: .visible) {
                                Button(T("photoStack.all.start")) { onAnalyzeAll() }
                                Button(T("common.cancel"), role: .cancel) {}
                            } message: {
                                Text([T("photoStack.all.note"), PhotoSequence.leftNote(left: sequenceLeft, count: entries.count)]
                                    .compactMap { $0 }.joined(separator: " "))
                            }
                    }
                }
                Section {
                    Text(T("photoStack.lead", PhotoStack.maxPhotos)).textRole(.body)
                        .fixedSize(horizontal: false, vertical: true)
                    PhotosPicker(selection: $picked, maxSelectionCount: PhotoStack.maxPhotos, matching: .images) {
                        Label(entries.isEmpty ? T("photoStack.pick") : T("photoStack.pickAgain"), systemImage: "photo.stack")
                            .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                    }
                    // WW-0150: volle Liste: nicht erst sortieren und dann verwerfen.
                    .disabled(sorting || PhotoStack.isFull(entries))
                    if sorting {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text(T("photoStack.sorting")).textRole(.note).foregroundStyle(Color.quietText)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    if failed > 0 {
                        Text(T("photoStack.failed", failed)).textRole(.note).foregroundStyle(Color.openText)
                    }
                    if let notice = PhotoStack.unreadableNotice(unreadable, in: entries) {
                        Text(notice).textRole(.note).foregroundStyle(Color.openText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if dropped > 0 {
                        Text(T("photoStack.full", dropped)).textRole(.note).foregroundStyle(Color.openText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if PhotoStack.isFull(entries), !sorting {
                        Text(T("photoStack.fullNow", PhotoStack.maxEntries, PhotoStack.maxTotalPhotos)).textRole(.note)
                            .foregroundStyle(Color.openText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } footer: {
                    Text(T("photoStack.privacy"))
                }
                // WW-0140: Entfernen lässt sich zurücknehmen.
                if let removed {
                    Section {
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 12) { removedLine(removed); Spacer(minLength: 0); undoButton(removed) }
                            VStack(alignment: .leading, spacing: 4) { removedLine(removed); undoButton(removed) }
                        }
                    }
                }
                if !entries.isEmpty {
                    Section {
                        ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                            row(entry, index: index)
                        }
                    } header: {
                        Text(T("photoStack.found", entries.count))
                    } footer: {
                        Text(T("photoStack.note", PhotoStack.maxScanPhotos))
                    }
                }
            }
            .navigationTitle(T("photoStack.title"))
            .toolbar {
                // WW-0226: Schließen beendet eine laufende Folge (sonst liefe sie beim nächsten Öffnen von selbst weiter).
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button {
                            if sequence != nil { onSequenceStop() }
                            dismiss()
                        } label: { BarCloseLabel(T("common.close")) }
                    }
                    .barInk()
                }
            }
            .interactiveDismissDisabled(sequence != nil)
            .onChange(of: picked) { _, new in
                guard !new.isEmpty else { return }
                sort(new)
            }
        }
    }

    private func advance() {
        guard !advancing else { return }
        advancing = true
        onSequenceNext()
    }

    private func row(_ entry: PhotoStack.Entry, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(T("photoStack.item", index + 1, entry.photos.count)).textRole(.bodyStrong)
                if entry.uncertain {
                    Text(T("photoStack.check")).textRole(.note).foregroundStyle(Color.openText)
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(entry.photos.enumerated()), id: \.offset) { _, data in
                        ItemThumb(data: data, size: 48)
                    }
                }
            }
            .accessibilityHidden(true)
            // WW-0124/0127: Prüfen, Zusammenlegen und Entfernen sichtbar, nicht nur über langes Drücken.
            let layout = LargeType.stacks(dynamicTypeSize)
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 16))
            layout {
                if entry.uncertain {
                    Button { change(PhotoStack.confirmed(entries, at: index)) } label: { Text(T("photoStack.ok")).tapTarget(alignment: .leading) }  // WW-0155
                        .buttonStyle(.borderless)
                    if entry.photos.count > 1 {
                        Button { change(PhotoStack.splitLast(entries, at: index)) } label: { Text(T("photoStack.split")).tapTarget(alignment: .leading) }  // WW-0155
                            .buttonStyle(.borderless)
                    }
                    if index + 1 < entries.count {
                        Button { change(PhotoStack.mergedWithNext(entries, at: index)) } label: { Text(T("photoStack.mergeShort")).tapTarget(alignment: .leading) }  // WW-0155
                            .buttonStyle(.borderless)
                    }
                }
                Button(role: .destructive) { remove(entry.id) } label: { Text(T("photoStack.removeShort")).tapTarget(alignment: .leading) }  // WW-0155
                    .buttonStyle(.borderless)
            }
            Button {
                Haptics.tap()
                onAnalyze(entry)
            } label: {
                Label(T("photoStack.analyze"), systemImage: "sparkles")
                    .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .contain)
        .contextMenu { actions(index) }
        .accessibilityActions { actions(index) }
    }

    @ViewBuilder
    private func actions(_ index: Int) -> some View {
        if index + 1 < entries.count {
            Button(T("photoStack.merge")) { change(PhotoStack.mergedWithNext(entries, at: index)) }
        }
        if entries.indices.contains(index), entries[index].photos.count > 1 {
            Button(T("photoStack.split")) { change(PhotoStack.splitLast(entries, at: index)) }
        }
        if entries.indices.contains(index), entries[index].uncertain {
            Button(T("photoStack.ok")) { change(PhotoStack.confirmed(entries, at: index)) }
        }
        // WW-0117: Ein Artikel bleibt bis zum brauchbaren Ergebnis in der Liste; wer ihn nicht will, entfernt ihn hier.
        if entries.indices.contains(index) {
            Button(T("photoStack.remove"), role: .destructive) { remove(entries[index].id) }
        }
    }

    private func change(_ list: [PhotoStack.Entry]) {
        Haptics.tick()
        WWMotion.change { entries = list }
        removed = nil
    }

    /// WW-0140: Entfernen mit Rückgängig.
    private func remove(_ id: UUID) {
        let result = PhotoStack.removingWithUndo(id, from: entries)
        guard let gone = result.removed else { return }
        change(result.entries)
        removed = gone
        Announce.say(T("photoStack.removed", gone.index + 1))
    }

    private func removedLine(_ gone: PhotoStack.Removed) -> some View {
        Text(T("photoStack.removed", gone.index + 1)).textRole(.note).foregroundStyle(Color.quietText)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func undoButton(_ gone: PhotoStack.Removed) -> some View {
        Button {
            let list = PhotoStack.restoring(gone, into: entries)
            change(list)
            Announce.say(T("photoStack.restored"))
        } label: {
            Text(T("photoStack.undo")).tapTarget(alignment: .leading)  // WW-0155: Tippfläche im Etikett
        }
        .buttonStyle(.borderless)
    }

    private func sort(_ items: [PhotosPickerItem]) {
        sorting = true
        failed = 0
        removed = nil
        Task { @MainActor in
            // WW-0121: jedes Original sofort im Hintergrund verkleinern; nur die kleinen Fotos bleiben.
            var photos: [Data] = []
            var dates: [Date?] = []
            for item in items {
                guard let original = try? await item.loadTransferable(type: Data.self) else { continue }
                if let ready = await Task.detached(priority: .userInitiated, operation: { PhotoStack.prepared(original) }).value {
                    photos.append(ready.photo)
                    dates.append(ready.date)
                }
            }
            let small = photos
            let times = dates
            let groups = await Task.detached(priority: .userInitiated) { PhotoStack.groups(photos: small, dates: times) }.value
            failed = PhotoStack.failedCount(requested: items.count, loaded: small.count)
            // WW-0127: Neue Fotos kommen hinten dazu; die gespeicherte Liste wird nie still ersetzt.
            // WW-0139: höchstens `PhotoStack.maxEntries` Artikel; was nicht passt, sagt ein Hinweis.
            let result = PhotoStack.appendedLimited(entries, PhotoStack.entries(photos: photos, groups: groups))
            let added = result.entries.count - entries.count
            WWMotion.change { entries = result.entries }
            dropped = result.dropped
            // WW-0124: Ergebnis auch für VoiceOver. WW-0150: übernommene Zahl und, wenn etwas fehlt, der Hinweis.
            Announce.say(PhotoStack.announcement(added: added, failed: failed, dropped: result.dropped))
            picked = []
            sorting = false
        }
    }
}
