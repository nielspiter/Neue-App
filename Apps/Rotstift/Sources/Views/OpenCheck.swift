import SwiftUI
import PhotoCore

/// Leseprüfung ganz oben im Ergebnis: Solange eine Stelle unsicher gelesen ist, entscheidet zuerst ein Mensch.
/// Zeigt das ganze Blatt (Rotstift erfindet keine Position auf dem Foto), wie die KI gelesen hat und drei Wege:
/// richtig, falsch oder unlesbar. Erst danach gibt es Haken, Kreuz, Punkte und eine Note.
struct OpenCheckCard: View {
    @Environment(\.theme) private var theme
    @Binding var task: TaskResult
    /// Alle Seiten; die Vorschau zeigt die erste, der Vergleich alle.
    let images: [UIImage]
    let remaining: Int
    var onChange: () -> Void
    @State private var showSource = false

    /// Was unsicher ist, groß und genau einmal („124 oder 144?“); ohne Hinweis die gelesene Antwort.
    private var readingLine: String {
        task.readingNote.isEmpty ? T("open.read", task.studentAnswer.isEmpty ? "–" : task.studentAnswer) : task.readingNote
    }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 8) {
                    Circle().fill(Color.verdictOpen).frame(width: 8, height: 8)
                    Text(remaining > 1 ? T("open.title.many", remaining) : T("open.title"))
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                HStack(alignment: .center, spacing: 12) {
                    // Rotstift kennt keine Position der Aufgabe auf dem Foto: kleines Blatt, Tippen öffnet alle Seiten groß.
                    Button { showSource = true } label: {
                        Color.clear
                            .frame(width: 54, height: 72)
                            .overlay(alignment: .top) {
                                if let first = images.first {
                                    Image(uiImage: first).resizable().scaledToFill()
                                }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color.secondary.opacity(0.25)))
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "magnifyingglass").font(.caption.weight(.bold))
                                    .padding(4).background(.thinMaterial, in: Circle()).padding(3)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("source.open"))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("task.number", task.number) + " · " + task.question)
                            .font(.system(.footnote, weight: .semibold)).foregroundStyle(Color.subtleText)
                            .lineLimit(2)
                        Text(readingLine)
                            .font(.system(size: 22, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if task.unreadable {
                    Text(T("task.unreadable.body"))
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Drei Wege, gleich groß: richtig, falsch, unlesbar (bzw. ohne Wertung, wenn schon unlesbar).
                HStack(spacing: 8) {
                    Button {
                        Haptics.tick(); withAnimation { task.decide(correct: true) }; onChange()
                    } label: { Label(T("task.decide.correct"), systemImage: "checkmark").frame(maxWidth: .infinity) }
                        .tint(Color.verdictRight)
                    Button {
                        Haptics.tick(); withAnimation { task.decide(correct: false) }; onChange()
                    } label: { Label(T("task.decide.wrong"), systemImage: "xmark").frame(maxWidth: .infinity) }
                        .tint(Color.verdictWrong)
                    if task.unreadable {
                        Button {
                            Haptics.tick(); withAnimation { task.exclude() }; onChange()
                        } label: { Label(T("task.decide.exclude.short"), systemImage: "minus.circle").frame(maxWidth: .infinity) }
                            .tint(.primary)
                    } else {
                        Button {
                            Haptics.tick(); withAnimation { task.markUnreadable() }; onChange()
                        } label: { Label(T("task.decide.unreadable"), systemImage: "eye.slash").frame(maxWidth: .infinity) }
                            .tint(.primary)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .labelStyle(.titleOnly)
                .font(.system(.subheadline, weight: .semibold))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            }
        }
        .sheet(isPresented: $showSource) { SourceCompareSheet(images: images, lines: [(task.number, task.question, task.studentAnswer)]) }
    }
}

/// Blatt über die volle Breite (Rotstift-D1): alle Seiten zum Wischen, Tippen öffnet den Vergleich.
struct SheetPhotoStrip: View {
    let images: [UIImage]
    var height: CGFloat = 300
    let onTap: () -> Void

    var body: some View {
        Group {
            if images.count > 1 {
                TabView {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        page(image)
                            .overlay(alignment: .topLeading) {
                                Text(T("source.page", index + 1, images.count))
                                    .font(.system(.caption, weight: .semibold))
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(.thinMaterial, in: Capsule())
                                    .padding(8)
                            }
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            } else if let first = images.first {
                page(first)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.secondary.opacity(0.2)))
        .overlay(alignment: .bottomTrailing) {
            Image(systemName: "arrow.up.left.and.arrow.down.right")
                .font(.footnote.weight(.bold))
                .padding(8).background(.thinMaterial, in: Circle()).padding(10)
                .allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("source.open"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onTap() }
    }

    /// Eine Seite, oben bündig zugeschnitten; das Bild bestimmt nie die Breite der Ansicht.
    private func page(_ image: UIImage) -> some View {
        Color.white
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .top) {
                Image(uiImage: image).resizable().scaledToFill()
            }
            .clipped()
    }
}

/// „Foto | Abschrift“: das ganze geschwärzte Blatt zum Vergrößern und darunter, was Rotstift gelesen hat.
/// Rotstift kennt keine verlässliche Position einer Aufgabe auf dem Foto und zeigt deshalb immer die ganze Seite.
struct SourceCompareSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// Alle Seiten in der Reihenfolge des Blatts (Rotstift-P1: nicht nur Seite 1).
    let images: [UIImage]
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
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        if images.count > 1 {
                            Text(T("source.page", index + 1, images.count))
                                .font(.system(.subheadline, weight: .semibold))
                        }
                        ScrollView([.horizontal, .vertical]) {
                            Image(uiImage: image).resizable().scaledToFit()
                                .frame(width: 340 * zoom)
                        }
                        .frame(height: 420)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        .gesture(MagnificationGesture().onChanged { zoom = min(max($0, 1), 4) })
                    }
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
