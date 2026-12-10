import SwiftUI
import SwiftData
import PhotoCore

/// WW-0092 (nur mit `NewSurface.isOn`): Stapel › „Mehr“ › „Alle prüfen“. Ein Teil nach dem anderen, je Teil nur die
/// offenen Angaben; sichere vorausgewählt, unsichere nur mit eigenem Tipp. „Bestätigen und weiter“ oder „Überspringen“.
/// Regeln in `AllCheck`. Ohne eigene Animation; Wechsel über `WWMotion`.
struct AllCheckSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.dismiss) private var dismiss
    /// Reihenfolge beim Öffnen fest, damit sich die Liste beim Bestätigen nicht unter dem Finger verschiebt.
    let queue: [ClosetItem]

    @State private var position = 0
    @State private var chosen: Set<String> = []
    /// WW-0276: Antwort auf „Funktion“ (drei Antworten statt Haken) und eigener Text zum Mangel.
    @State private var functionAnswer: FunctionAnswer?
    @State private var functionFlaw = ""
    @State private var checked = 0

    private var current: ClosetItem? { queue.indices.contains(position) ? queue[position] : nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let item = current {
                        Text(T("allcheck.progress", position + 1, queue.count)).textRole(.note).foregroundStyle(Color.quietText)
                        HStack(spacing: 12) {
                            ItemThumb(data: item.photo, size: 72)
                            Text(Selling.safeTitle(of: item)).textRole(.bodyStrong).fixedSize(horizontal: false, vertical: true)
                        }
                        ForEach(AllCheck.openFacts(of: item)) { fact in
                            if fact.id == Selling.functionFactID {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(fact.label).textRole(.note).foregroundStyle(Color.quietText)
                                        .accessibilityAddTraits(.isHeader)
                                    FunctionAnswerPicker(answer: $functionAnswer, flaw: $functionFlaw)
                                    // Was aus dem Vorschlag entfernt wurde, steht sichtbar bei der Angabe „Funktion“.
                                    if let analysis = item.analysis,
                                       let note = Selling.functionRemovalNote(analysis, confirmed: item.confirmedFacts) {
                                        Text(note).textRole(.note).foregroundStyle(Color.quietText)
                                            .multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            } else {
                                Toggle(isOn: Binding(get: { chosen.contains(fact.id) },
                                                     set: { on in if on { chosen.insert(fact.id) } else { chosen.remove(fact.id) } })) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(fact.label).textRole(.note).foregroundStyle(Color.quietText)
                                        Text(fact.value).textRole(.body).fixedSize(horizontal: false, vertical: true)
                                        if fact.isUnsure {
                                            Text(T("allcheck.unsure")).textRole(.note).foregroundStyle(Color.openText)
                                        }
                                    }
                                }
                                .frame(minHeight: PremiumMetrics.tapTarget)
                            }
                        }
                        Text(T("allcheck.note")).textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        // WW-0101: leerer Zustand, wenn beim Öffnen nichts offen war.
                        Text(queue.isEmpty ? T("allcheck.empty")
                             : (checked == 1 ? T("allcheck.done.one") : T("allcheck.done.many", checked))).textRole(.bodyStrong)
                    }
                }
                .padding(16)
            }
            .navigationTitle(T("allcheck.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                if let item = current {
                    // WW-0131: Knöpfe der neuen Oberfläche, bei größter Schrift untereinander; Leiste im Seitengrund.
                    LargeType.buttonRow(dynamicTypeSize) {
                        Button(T("allcheck.skip")) { next() }
                            .buttonStyle(SurfaceSecondaryButtonStyle())
                        Button(T("allcheck.confirm")) {
                            AllCheck.confirm(chosen, function: functionAnswer, flaw: functionFlaw, on: item)
                            try? context.save()
                            checked += 1
                            next()
                        }
                        .buttonStyle(SurfacePrimaryButtonStyle())
                        .disabled(chosen.isEmpty && functionAnswer == nil)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(ToneContrast.barBackground(surfaceOn: true))
                }
            }
            .onAppear { prepare() }
        }
    }

    private func prepare() {
        chosen = current.map { AllCheck.preselected(AllCheck.openFacts(of: $0)) } ?? []
        functionAnswer = nil
        functionFlaw = ""
    }

    private func next() {
        Haptics.tick()
        WWMotion.change { position += 1 }
        prepare()
        // WW-0132: Fortschritt und Ende auch für VoiceOver.
        Announce.say(AllCheck.announcement(position: position, count: queue.count, checked: checked,
                                           title: current.map { Selling.safeTitle(of: $0) }))
    }
}
