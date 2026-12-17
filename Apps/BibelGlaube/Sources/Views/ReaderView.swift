import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Bibel lesen (Entwurf „Leiste im Text“, Empfehlung): Die Menüleiste blendet sich aus; oben Zurück, Stelle und
/// Werkzeuge, unten nur Kapitel vor/zurück. Vers antippen → die Werkzeuge (fünf Farben, Notiz · Lesezeichen ·
/// Kopieren · Teilen) öffnen sich direkt unter dem Vers im Text und verdecken nichts.
struct ReaderView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(Prefs.fontSizeKey) private var fontSize = 18.0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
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
                    LazyVStack(alignment: .leading, spacing: 4) {
                        translationMenu.id("top")
                        let marksNow = chapterMarks
                        let lines = verses
                        let toolsAfter = selected.max()
                        ForEach(lines.indices, id: \.self) { i in
                            verseRow(lines[i].0, lines[i].1, mark: marksNow[lines[i].0]).id(lines[i].0)
                            if lines[i].0 == toolsAfter {
                                inlineTools.transition(.opacity)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                .onChange(of: nav.reader, initial: true) { _, newRef in
                    selected = []
                    Prefs.setLastChapter(newRef)
                    RecentChapters.add(newRef)
                    withAnimation { proxy.scrollTo(nav.focusVerse ?? -1, anchor: .center) }
                    if nav.focusVerse == nil { proxy.scrollTo("top", anchor: .top) }
                }
            }
            chapterBar
        }
        .animation(.easeOut(duration: 0.2), value: selected)
        .sheet(isPresented: $showPicker) { BookPickerView(current: ref) { nav.open($0) } }
        .onAppear { if ShotArgs.once("showPicker") { showPicker = true } }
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
        HStack(spacing: 4) {
            Button { nav.leaveReader() } label: {
                HStack(spacing: 2) {
                    Image(systemName: "chevron.left").font(.subheadline.weight(.semibold))
                    Text(T("tab.\(nav.returnTab)")).lineLimit(1)
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer(minLength: 4)
            Button { showPicker = true } label: {
                HStack(spacing: 4) {
                    Text(ref.label)
                        .font(AppFont.head(18, relativeTo: .headline).weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("reader.choose", ref.label))
            Spacer(minLength: 4)
            Menu {
                Button { fontSize = min(28, fontSize + 2) } label: { Label(T("reader.font.bigger"), systemImage: "plus") }
                Button { fontSize = max(15, fontSize - 2) } label: { Label(T("reader.font.smaller"), systemImage: "minus") }
            } label: {
                Text("Aa").font(.body.weight(.bold)).frame(width: 40, height: 44)
            }
            .accessibilityLabel(T("settings.font"))
            Button { showSearch = true } label: {
                Image(systemName: "magnifyingglass").font(.body.weight(.semibold)).frame(width: 40, height: 44)
            }
            .accessibilityLabel(T("search.title"))
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
        .hairlineBelow()
    }

    /// Übersetzung als leise Zeile über dem Text (antippen zum Wechseln).
    private var translationMenu: some View {
        Menu {
            Picker(T("settings.translation"), selection: $translationRaw) {
                ForEach(Translation.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(translation.title)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
            }
            .font(.footnote)
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 36)
        }
        .accessibilityLabel(T("settings.translation"))
        .accessibilityValue(translation.title)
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
                    Text(T("reader.planStep", ctx.day + 1, index + 1, chapters.count)).font(.footnote).foregroundStyle(Palette.muted)
                }
                Spacer()
                if isLast {
                    Button(T("reader.done")) { completeDay(ctx) }.buttonStyle(.ink)
                } else {
                    Button(T("reader.next", chapters[index + 1].label)) {
                        markPart(ctx)
                        nav.open(chapters[index + 1], plan: ctx)
                    }
                    .buttonStyle(.ink)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Palette.tint)
            .hairlineBelow()
        )
    }

    private func activeEnrollment(_ ctx: AppNav.PlanContext) -> PlanEnrollment? {
        enrollments.first { $0.planID == ctx.planID && $0.finishedAt == nil }
    }

    /// Kapitel im Plan abhaken, bevor es zum nächsten geht (das Kalenderblatt auf „Heute“ zeigt es dann als gelesen).
    private func markPart(_ ctx: AppNav.PlanContext) {
        guard let enrollment = activeEnrollment(ctx) else { return }
        if enrollment.markPart(day: ctx.day, ref) {
            completeDay(ctx)
        } else {
            try? context.save()
        }
    }

    private func completeDay(_ ctx: AppNav.PlanContext) {
        activeEnrollment(ctx)?.complete(day: ctx.day)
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
        let numberText = Text("\(number) ").font(.system(size: 12 * scale, weight: .bold)).baselineOffset(6 * scale).foregroundColor(Palette.accent)
        var line = numberText + Text(text).font(AppFont.scripture(fontSize)).foregroundColor(Palette.ink)
        if mark?.hasNote == true {
            line = line + Text("  ") + Text(Image(systemName: "note.text")).foregroundColor(Palette.accent)
        }
        if mark?.bookmarked == true {
            line = line + Text("  ") + Text(Image(systemName: "bookmark.fill")).foregroundColor(Palette.accent)
        }
        return line
            .lineSpacing(fontSize * 0.4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 3)
            .padding(.leading, isSelected ? 12 : 4)
            .padding(.trailing, 4)
            .background(isSelected ? Palette.selection : (color ?? Color.clear))
            .overlay(alignment: .leading) {
                if isSelected { Rectangle().fill(Palette.accent).frame(width: 4) }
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

    // MARK: Kapitel vor/zurück

    private var chapterBar: some View {
        HStack {
            if let prev = neighbour(-1) {
                Button { nav.open(prev) } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text(shortLabel(prev)).lineLimit(1)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(prev.label)
            }
            Spacer(minLength: 8)
            Text("\(ref.chapter) / \(Bible.book(ref.book)?.chapters ?? ref.chapter)")
                .monospacedDigit()
            Spacer(minLength: 8)
            if let next = neighbour(1) {
                Button { nav.open(next) } label: {
                    HStack(spacing: 4) {
                        Text(shortLabel(next)).lineLimit(1)
                        Image(systemName: "chevron.right")
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(next.label)
            }
        }
        .font(.subheadline.weight(.bold))
        .foregroundStyle(Palette.muted)
        .padding(.horizontal, 18)
        .padding(.vertical, 4)
        .background(Palette.paper)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    /// „Kapitel 4“ im selben Buch, sonst „Markus 1“.
    private func shortLabel(_ other: ChapterRef) -> String {
        other.book == ref.book ? T("reader.chapter", other.chapter) : other.label
    }

    private func neighbour(_ step: Int) -> ChapterRef? {
        let all = Bible.allChapters
        guard let i = all.firstIndex(of: ref) else { return nil }
        let j = i + step
        return all.indices.contains(j) ? all[j] : nil
    }

    // MARK: Werkzeuge unter dem Vers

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

    private var inlineTools: some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(MarkColor.all.indices, id: \.self) { i in
                    Button { setColor(i) } label: {
                        Circle().fill(MarkColor.all[i]).frame(width: 30, height: 30)
                            .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T(MarkColor.nameKeys[i]))
                }
                Button { setColor(-1) } label: {
                    Image(systemName: "xmark").font(.footnote.weight(.bold)).foregroundStyle(Palette.muted)
                        .frame(width: 30, height: 30)
                        .overlay(Circle().stroke(Palette.muted, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("color.none"))
                Spacer(minLength: 4)
                Text(selected.count == 1 ? T("reader.verse", selected.first ?? 0) : T("reader.verses", selected.count))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .lineLimit(1)
                    .fixedSize()
            }
            // Bei sehr großer Schrift untereinander statt nebeneinander (Bedingung der Design-Abstimmung).
            let actions = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                : AnyLayout(HStackLayout(spacing: 0))
            actions {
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
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    private func barAction(_ symbol: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { actionLabel(symbol, title) }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
    }

    private func actionLabel(_ symbol: String, _ title: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol).font(.system(size: 20))
            Text(title).font(.footnote).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundStyle(Palette.ink)
        .frame(minWidth: 60, minHeight: 48)
        .contentShape(Rectangle())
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
                    .font(AppFont.text(17))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                TextEditor(text: $draft)
                    .focused($focused)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(minHeight: 180)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.line))
                    .accessibilityLabel(T("note.field"))
                Text(T("note.private")).font(.footnote).foregroundStyle(Palette.muted)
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
