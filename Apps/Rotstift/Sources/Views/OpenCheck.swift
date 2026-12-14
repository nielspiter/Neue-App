import SwiftUI
import PhotoCore

/// Leseprüfung ganz oben im Ergebnis: Solange eine Stelle unsicher gelesen ist, entscheidet zuerst ein Mensch.
/// Zeigt das ganze Blatt (Rotstift erfindet keine Position auf dem Foto), wie die KI gelesen hat und drei Wege:
/// richtig, falsch oder unlesbar. Erst danach gibt es Haken, Kreuz, Punkte und eine Note.
struct OpenCheckCard: View {
    @Environment(\.theme) private var theme
    @Binding var task: TaskResult
    let image: UIImage
    let remaining: Int
    var onChange: () -> Void
    @State private var showSource = false

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label(remaining > 1 ? T("open.title.many", remaining) : T("open.title"), systemImage: "questionmark.circle.fill")
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(Color(hex: 0xB86E00))
                HStack(alignment: .top, spacing: 12) {
                    Button { showSource = true } label: {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 64, height: 86)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "magnifyingglass").font(.caption.weight(.bold))
                                    .padding(4).background(.thinMaterial, in: Circle()).padding(3)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("source.open"))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("task.number", task.number) + " · " + task.question)
                            .font(.system(.subheadline, weight: .semibold))
                        Text(T("open.read", task.studentAnswer.isEmpty ? "–" : task.studentAnswer))
                            .font(.system(.body, design: .monospaced))
                        if !task.readingNote.isEmpty {
                            Text(task.readingNote).font(.system(.subheadline)).foregroundStyle(Color(hex: 0x8A5200))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                Text(task.unreadable ? T("task.unreadable.body") : T("open.body"))
                    .font(.system(.subheadline)).foregroundStyle(Color.primary.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Button {
                        Haptics.tick(); withAnimation { task.decide(correct: true) }; onChange()
                    } label: { Label(T("task.decide.correct"), systemImage: "checkmark").frame(maxWidth: .infinity) }
                        .buttonStyle(.bordered).tint(Color(hex: 0x2E8B57))
                    Button {
                        Haptics.tick(); withAnimation { task.decide(correct: false) }; onChange()
                    } label: { Label(T("task.decide.wrong"), systemImage: "xmark").frame(maxWidth: .infinity) }
                        .buttonStyle(.bordered).tint(Color(hex: 0xC62F3A))
                }
                .controlSize(.large)
                if task.unreadable {
                    // Dritter Weg: die Stelle bleibt unlesbar, die Note kommt aus den übrigen Aufgaben.
                    Button {
                        Haptics.tick(); withAnimation { task.exclude() }; onChange()
                    } label: { Label(T("task.decide.exclude"), systemImage: "minus.circle").frame(maxWidth: .infinity) }
                        .buttonStyle(.bordered).controlSize(.large)
                }
                HStack {
                    if !task.unreadable {
                        Button(T("task.decide.unreadable")) { Haptics.tick(); task.markUnreadable(); onChange() }
                            .font(.system(.subheadline))
                    }
                    Spacer()
                    Button(T("source.open")) { showSource = true }.font(.system(.subheadline))
                }
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                .strokeBorder(Color(hex: 0xB86E00).opacity(0.7), lineWidth: 1.5)
        }
        .sheet(isPresented: $showSource) { SourceCompareSheet(image: image, lines: [(task.number, task.question, task.studentAnswer)]) }
    }
}

/// „Foto | Abschrift“: das ganze geschwärzte Blatt zum Vergrößern und darunter, was Rotstift gelesen hat.
/// Rotstift kennt keine verlässliche Position einer Aufgabe auf dem Foto und zeigt deshalb immer die ganze Seite.
struct SourceCompareSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    /// Nummer, Aufgabe, gelesene Antwort.
    let lines: [(String, String, String)]
    var text: String = ""
    @State private var zoom: CGFloat = 1

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("source.hint")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    ScrollView([.horizontal, .vertical]) {
                        Image(uiImage: image).resizable().scaledToFit()
                            .frame(width: 340 * zoom)
                    }
                    .frame(height: 420)
                    .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                    .gesture(MagnificationGesture().onChanged { zoom = min(max($0, 1), 4) })
                    Text(T("source.transcript")).font(.system(.headline))
                    if !text.isEmpty {
                        Text(text).font(.system(.body, design: .default)).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("task.number", line.0) + " · " + line.1).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
                            Text(line.2.isEmpty ? "–" : line.2).font(.system(.body, design: .monospaced))
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle(T("source.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("source.done")) { dismiss() } }
            }
        }
    }
}
