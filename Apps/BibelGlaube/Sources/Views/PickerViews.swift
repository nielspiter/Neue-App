import SwiftUI

/// Stellenwahl (Entwurf Leiste-B1): Altes/Neues Testament, Buch, Kapitelraster, zuletzt gelesen.
struct BookPickerView: View {
    let current: ChapterRef
    let onPick: (ChapterRef) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var newTestament: Bool
    @State private var openBook: String?

    init(current: ChapterRef, onPick: @escaping (ChapterRef) -> Void) {
        self.current = current
        self.onPick = onPick
        _newTestament = State(initialValue: Bible.book(current.book)?.isNewTestament ?? true)
        _openBook = State(initialValue: current.book)
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker("", selection: $newTestament) {
                            Text(T("picker.ot")).tag(false)
                            Text(T("picker.nt")).tag(true)
                        }
                        .pickerStyle(.segmented)

                        let recent = RecentChapters.load()
                        if !recent.isEmpty {
                            SectionLabel(T("picker.recent"))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(recent, id: \.self) { r in
                                        Button(r.label) { pick(r) }
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(Palette.ink)
                                            .padding(.horizontal, 12)
                                            .frame(minHeight: 40)
                                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Palette.line))
                                    }
                                }
                            }
                        }

                        VStack(spacing: 0) {
                            ForEach(newTestament ? Bible.newTestament : Bible.oldTestament) { book in
                                bookRow(book).id(book.code)
                                Divider().overlay(Palette.line)
                            }
                        }
                    }
                    .padding(20)
                }
                .onAppear { proxy.scrollTo(current.book, anchor: .top) }
            }
            .paperBackground()
            .navigationTitle(T("picker.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
        .tint(Palette.accent)
    }

    @ViewBuilder
    private func bookRow(_ book: BookInfo) -> some View {
        let isOpen = openBook == book.code
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { openBook = isOpen ? nil : book.code }
            } label: {
                HStack {
                    Text(book.name)
                        .font(.system(.title3, design: .serif).weight(isOpen ? .semibold : .regular))
                        .foregroundStyle(Palette.ink)
                    Spacer()
                    Text(T("picker.chapters", book.chapters)).font(.footnote).foregroundStyle(Palette.muted)
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.footnote).foregroundStyle(Palette.muted)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if isOpen {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(1...book.chapters, id: \.self) { c in
                        let on = current.book == book.code && current.chapter == c
                        Button { pick(ChapterRef(book: book.code, chapter: c)) } label: {
                            Text("\(c)")
                                .font(.system(.body, design: .serif))
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                                .background(on ? Palette.accent : Palette.card, in: RoundedRectangle(cornerRadius: 4))
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(on ? Color.clear : Palette.line))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(ChapterRef(book: book.code, chapter: c).label)
                    }
                }
                .padding(.bottom, 12)
            }
        }
    }

    private func pick(_ ref: ChapterRef) {
        onPick(ref)
        dismiss()
    }
}

/// Suche im Bibeltext.
struct SearchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppNav.self) private var nav
    var body: some View {
        NavigationStack {
            SearchContent { ref in
                nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
                dismiss()
            }
            .navigationTitle(T("search.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
        .tint(Palette.accent)
    }
}

/// Suchfeld und Treffer (auch im Reiter „Entdecken“ benutzt).
struct SearchContent: View {
    let onOpen: (VerseRef) -> Void
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @State private var query = ""
    @State private var hits: [(VerseRef, String)] = []
    @State private var searched = ""

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    var body: some View {
        List {
            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted)
                    TextField(T("search.placeholder"), text: $query)
                        .submitLabel(.search)
                        .onSubmit(run)
                        .autocorrectionDisabled()
                }
                .frame(minHeight: 44)
            }
            if !searched.isEmpty {
                Section(hits.isEmpty ? T("search.none") : T("search.count", hits.count)) {
                    ForEach(hits.indices, id: \.self) { i in
                        let hit = hits[i]
                        Button { onOpen(hit.0) } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(hit.0.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                                Text(hit.1).font(.system(.body, design: .serif)).foregroundStyle(Palette.ink).lineLimit(3)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .paperBackground()
        .onChange(of: query) { _, new in
            if new.trimmingCharacters(in: .whitespaces).count >= 3 { run() }
        }
    }

    private func run() {
        let q = query
        let t = translation
        Task.detached(priority: .userInitiated) {
            let result = Bible.text(t)?.search(q) ?? []
            await MainActor.run {
                if q == query {
                    hits = result
                    searched = q
                }
            }
        }
    }
}
