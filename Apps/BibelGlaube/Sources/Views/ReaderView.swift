import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Bibel lesen (Entwürfe Lesen-B1 und Leiste-B1): Kopf mit Stellenwahl, Übersetzung, Schrift und Suche;
/// Vers antippen → flache Leiste mit fünf Farben und Notiz · Lesezeichen · Kopieren · Teilen.
struct ReaderView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(Prefs.fontSizeKey) private var fontSize = 19.0
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    @Query private var marks: [VerseMark]
    @Query private var enrollments: [PlanEnrollment]

    @State private var selected: Set<Int> = []
    @State private var showPicker = false
    @State private var showSearch = false
    @State private var noteTarget: VerseRef?
    @State private var finished: FinishedDay?
    @State private var copied = false

    struct FinishedDay: Identifiable {
        let planID: String
        let day: Int
        var id: String { "\(planID)-\(day)" }
    }

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var ref: ChapterRef { nav.reader }
    private var verses: [(Int, String)] { Bible.text(translation)?.verses(ref.book, ref.chapter) ?? [] }
    private var chapterMarks: [Int: VerseMark] {
        Dictionary(marks.filter { $0.book == ref.book && $0.chapter == ref.chapter }.map { ($0.verse, $0) }, uniquingKeysWith: { a, _ in a })
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let plan = planBanner { plan }
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 6) {
                        Text(ref.label)
                            .font(.system(size: 26 * scale, weight: .medium, design: .serif))
                            .foregroundStyle(Palette.ink)
                            .padding(.bottom, 6)
                            .id("top")
                        let marksNow = chapterMarks
                        let lines = verses
                        ForEach(lines.indices, id: \.self) { i in
                            verseRow(lines[i].0, lines[i].1, mark: marksNow[lines[i].0]).id(lines[i].0)
                        }
                        chapterNavigation.padding(.top, 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
                .onChange(of: nav.reader, initial: true) { _, newRef in
                    selected = []
                    Prefs.setLastChapter(newRef)
                    RecentChapters.add(newRef)
                    withAnimation { proxy.scrollTo(nav.focusVerse ?? -1, anchor: .center) }
                    if nav.focusVerse == nil { proxy.scrollTo("top", anchor: .top) }
                }
            }
            if !selected.isEmpty { actionBar.transition(.move(edge: .bottom).combined(with: .opacity)) }
        }
        .animation(.easeOut(duration: 0.2), value: selected.isEmpty)
        .sheet(isPresented: $showPicker) { BookPickerView(current: ref) { nav.open($0) } }
        .sheet(isPresented: $showSearch) { SearchSheet() }
        .sheet(item: $noteTarget) { target in
            NoteEditor(ref: target, translation: translation)
        }
        .fullScreenCover(item: $finished) { done in
            DayDoneView(planID: done.planID, day: done.day) { finished = nil }
        }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(spacing: 8) {
            Button { showPicker = true } label: {
                HStack(spacing: 6) {
                    Text(ref.label).font(.system(.title3, design: .serif))
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Palette.accent)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Palette.accent, lineWidth: 1))
            }
            .accessibilityLabel(T("reader.choose", ref.label))
            Menu {
                Picker(T("settings.translation"), selection: $translationRaw) {
                    ForEach(Translation.allCases) { Text($0.title).tag($0.rawValue) }
                }
            } label: {
                Text(translation.short).font(.footnote.weight(.semibold)).foregroundStyle(Palette.ink)
                    .padding(.horizontal, 8).frame(minHeight: 44)
            }
            .accessibilityLabel(T("settings.translation"))
            Spacer()
            Menu {
                Button { fontSize = min(28, fontSize + 2) } label: { Label(T("reader.font.bigger"), systemImage: "plus") }
                Button { fontSize = max(15, fontSize - 2) } label: { Label(T("reader.font.smaller"), systemImage: "minus") }
            } label: {
                Image(systemName: "textformat.size").frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("settings.font"))
            Button { showSearch = true } label: {
                Image(systemName: "magnifyingglass").frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("search.title"))
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    // MARK: Plan-Tag

    private var planBanner: AnyView? {
        guard let ctx = nav.planContext, let plan = PlanCatalog.plan(ctx.planID), ctx.day < plan.length else { return nil }
        let chapters = plan.days[ctx.day].chapters
        guard let index = chapters.firstIndex(of: ref) else { return nil }
        let isLast = index == chapters.count - 1
        return AnyView(
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                    Text(T("reader.planStep", ctx.day + 1, index + 1, chapters.count)).font(.caption).foregroundStyle(Palette.muted)
                }
                Spacer()
                if isLast {
                    Button(T("reader.done")) { completeDay(ctx) }.buttonStyle(.ink)
                } else {
                    Button(T("reader.next", chapters[index + 1].label)) {
                        nav.open(chapters[index + 1], plan: ctx)
                    }
                    .buttonStyle(.ink)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Palette.selection)
        )
    }

    private func completeDay(_ ctx: AppNav.PlanContext) {
        if let enrollment = enrollments.first(where: { $0.planID == ctx.planID && $0.finishedAt == nil }) {
            enrollment.complete(day: ctx.day)
        }
        ReadingDay.markToday(in: context)
        try? context.save()
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges)
        nav.planContext = nil
        finished = FinishedDay(planID: ctx.planID, day: ctx.day)
    }

    // MARK: Verse

    private func verseRow(_ number: Int, _ text: String, mark: VerseMark?) -> some View {
        let isSelected = selected.contains(number)
        let color = mark.flatMap { $0.isHighlighted ? MarkColor.all[min($0.colorIndex, MarkColor.all.count - 1)] : nil }
        let numberText = Text("\(number) ").font(.system(size: 12 * scale, weight: .bold)).baselineOffset(6 * scale).foregroundColor(Palette.gold)
        var line = numberText + Text(text).font(.system(size: fontSize * scale, design: .serif)).foregroundColor(Palette.ink)
        if mark?.hasNote == true {
            line = line + Text("  ") + Text(Image(systemName: "note.text")).foregroundColor(Palette.accent)
        }
        if mark?.bookmarked == true {
            line = line + Text("  ") + Text(Image(systemName: "bookmark.fill")).foregroundColor(Palette.gold)
        }
        return line
            .lineSpacing(fontSize * 0.35)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 3)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(color ?? (isSelected ? Palette.selection : Color.clear))
            )
            .overlay(alignment: .bottom) {
                if isSelected {
                    Rectangle().fill(Palette.accent).frame(height: 1.5).padding(.horizontal, 4)
                }
            }
            .background(nav.focusVerse == number ? Palette.selection.opacity(0.6) : Color.clear)
            .contentShape(Rectangle())
            .onTapGesture {
                Haptics.tick()
                if isSelected { selected.remove(number) } else { selected.insert(number) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityHint(T("reader.verse.hint"))
    }

    private var chapterNavigation: some View {
        HStack {
            if let prev = neighbour(-1) {
                Button { nav.open(prev) } label: { Label(prev.label, systemImage: "chevron.left") }
            }
            Spacer()
            if let next = neighbour(1) {
                Button { nav.open(next) } label: { Label(next.label, systemImage: "chevron.right").labelStyle(TrailingIcon()) }
            }
        }
        .font(.subheadline.weight(.semibold))
        .tint(Palette.accent)
    }

    private func neighbour(_ step: Int) -> ChapterRef? {
        let all = Bible.allChapters
        guard let i = all.firstIndex(of: ref) else { return nil }
        let j = i + step
        return all.indices.contains(j) ? all[j] : nil
    }

    // MARK: Leiste für ausgewählte Verse

    private var selectedRefs: [VerseRef] {
        selected.sorted().map { VerseRef(book: ref.book, chapter: ref.chapter, verse: $0) }
    }

    private var selectedText: String {
        let lines = selected.sorted().compactMap { n in verses.first { $0.0 == n }.map { "\(n) \($0.1)" } }
        let first = selected.min() ?? 1
        let last = selected.max() ?? first
        let label = first == last
            ? VerseRef(book: ref.book, chapter: ref.chapter, verse: first).label
            : VerseRef(book: ref.book, chapter: ref.chapter, verse: first).label + "–\(last)"
        return lines.joined(separator: " ") + "\n— \(label) (\(translation.title))"
    }

    private var actionBar: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Text(selected.count == 1 ? T("reader.verse", selected.first ?? 0) : T("reader.verses", selected.count))
                    .font(.caption.weight(.bold)).tracking(1.2).foregroundStyle(Palette.gold)
                Spacer()
                ForEach(MarkColor.all.indices, id: \.self) { i in
                    Button { setColor(i) } label: {
                        Circle().fill(MarkColor.all[i]).frame(width: 34, height: 34)
                            .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                    }
                    .frame(width: 44, height: 44)
                    .accessibilityLabel(T(MarkColor.nameKeys[i]))
                }
                Button { setColor(-1) } label: {
                    Image(systemName: "xmark").font(.footnote.weight(.bold)).foregroundStyle(Palette.muted)
                        .frame(width: 34, height: 34)
                        .overlay(Circle().stroke(Palette.muted, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
                }
                .frame(width: 44, height: 44)
                .accessibilityLabel(T("color.none"))
            }
            HStack {
                barAction("note.text", T("action.note")) { openNote() }
                barAction("bookmark", T("action.bookmark")) { toggleBookmark() }
                barAction(copied ? "checkmark" : "doc.on.doc", T("action.copy")) {
                    UIPasteboard.general.string = selectedText
                    copied = true
                    Haptics.success()
                    Task { try? await Task.sleep(nanoseconds: 1_200_000_000); copied = false }
                }
                ShareLink(item: selectedText) {
                    actionLabel("square.and.arrow.up", T("action.share"))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Palette.card)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func barAction(_ symbol: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { actionLabel(symbol, title) }
            .frame(maxWidth: .infinity)
    }

    private func actionLabel(_ symbol: String, _ title: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol).font(.system(size: 20))
            Text(title).font(.caption.weight(.semibold))
        }
        .foregroundStyle(Palette.accent)
        .frame(minWidth: 64, minHeight: 48)
    }

    private func mark(for ref: VerseRef) -> VerseMark {
        if let existing = marks.first(where: { $0.book == ref.book && $0.chapter == ref.chapter && $0.verse == ref.verse }) {
            return existing
        }
        let new = VerseMark(ref: ref)
        context.insert(new)
        return new
    }

    private func cleanUp(_ mark: VerseMark) {
        mark.updated = .now
        if mark.isEmpty { context.delete(mark) }
    }

    private func setColor(_ index: Int) {
        for r in selectedRefs {
            let m = mark(for: r)
            m.colorIndex = index
            cleanUp(m)
        }
        try? context.save()
        ReadingDay.markToday(in: context)
        selected = []
    }

    private func toggleBookmark() {
        let all = selectedRefs.map { mark(for: $0) }
        let newValue = !all.allSatisfy(\.bookmarked)
        for m in all {
            m.bookmarked = newValue
            cleanUp(m)
        }
        try? context.save()
        selected = []
    }

    private func openNote() {
        guard let first = selectedRefs.first else { return }
        let noteCount = marks.filter(\.hasNote).count
        let hasNote = marks.first { $0.ref == first }?.hasNote ?? false
        if !core.purchases.hasAccess && !hasNote && noteCount >= FreeLimits.notes {
            core.isPaywallPresented = true
            return
        }
        noteTarget = first
        selected = []
    }
}

extension VerseRef: Identifiable {
    var id: String { "\(book).\(chapter).\(verse)" }
}

/// Beschriftung mit Symbol rechts (für „Weiter“).
struct TrailingIcon: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) { configuration.title; configuration.icon }
    }
}

/// Zuletzt gelesene Kapitel (für die Stellenwahl).
enum RecentChapters {
    static let key = "bibel.recent"

    static func load() -> [ChapterRef] {
        (UserDefaults.standard.stringArray(forKey: key) ?? []).compactMap { s in
            let p = s.split(separator: ":")
            guard p.count == 2, let c = Int(p[1]), Bible.book(String(p[0])) != nil else { return nil }
            return ChapterRef(book: String(p[0]), chapter: c)
        }
    }

    static func add(_ ref: ChapterRef) {
        var list = load().filter { $0 != ref }
        list.insert(ref, at: 0)
        UserDefaults.standard.set(list.prefix(6).map { "\($0.book):\($0.chapter)" }, forKey: key)
    }
}

/// Notiz zu einem Vers.
struct NoteEditor: View {
    let ref: VerseRef
    let translation: Translation
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query private var marks: [VerseMark]
    @State private var draft = ""
    @FocusState private var focused: Bool

    private var existing: VerseMark? { marks.first { $0.ref == ref } }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text(Bible.text(translation)?.text(ref) ?? "")
                    .font(.system(.body, design: .serif).italic())
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                TextEditor(text: $draft)
                    .focused($focused)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(minHeight: 180)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Palette.line))
                    .accessibilityLabel(T("note.field"))
                Text(T("note.private")).textRole(.note).foregroundStyle(Palette.muted)
                Spacer()
            }
            .padding(20)
            .paperBackground()
            .navigationTitle(ref.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() }.fontWeight(.semibold) }
            }
            .onAppear {
                draft = existing?.note ?? ""
                focused = true
            }
        }
        .tint(Palette.accent)
    }

    private func save() {
        let mark = existing ?? {
            let m = VerseMark(ref: ref)
            context.insert(m)
            return m
        }()
        mark.note = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        mark.updated = .now
        if mark.isEmpty { context.delete(mark) }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        dismiss()
    }
}
