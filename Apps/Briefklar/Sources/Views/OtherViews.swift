import SwiftUI
import SwiftData
import PhotoCore

/// Alle Briefe auf einer Seite: oben die offenen nach Frist, darunter die erledigten.
struct LettersView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Environment(\.today) private var today
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    @State private var path: [Stop] = []
    @State private var isSearching = false
    @State private var search = ""
    @State private var doomed: LetterCase?
    @FocusState private var searchFocused: Bool

    private var query: String { search.trimmingCharacters(in: .whitespaces) }

    private func matches(_ item: LetterCase) -> Bool {
        query.isEmpty || item.title.localizedCaseInsensitiveContains(query) || item.subject.localizedCaseInsensitiveContains(query) || item.sender.localizedCaseInsensitiveContains(query)
            || item.notes.localizedCaseInsensitiveContains(query)
    }

    var body: some View {
        let open = Letters.sortedOpen(cases, now: today).filter(matches)
        let done = cases.filter { $0.isClosed && matches($0) }
        NavigationStack(path: $path) {
            VStack(alignment: .leading, spacing: 0) {
                header
                if cases.isEmpty {
                    EmptyText(title: T("letters.empty.title"), message: T("letters.empty.body"), showsSample: true)
                } else if open.isEmpty, done.isEmpty {
                    EmptyText(title: T("letters.search.empty"), message: T("letters.search.empty.body"))
                } else {
                    list(open, done)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Palette.surface.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Stop.self) { StopView(stop: $0, path: $path) }
            .confirmationDialog(T("detail.delete.confirm"), isPresented: Binding(get: { doomed != nil }, set: { if !$0 { doomed = nil } }),
                                titleVisibility: .visible, presenting: doomed) { item in
                Button(T("detail.delete"), role: .destructive) {
                    keep.delete(item, in: context)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                PageTitle(T("tab.letters"))
                Spacer(minLength: 0)
                if !cases.isEmpty {
                    RoundButton(symbol: isSearching ? "xmark" : "magnifyingglass", label: isSearching ? T("letters.search.close") : T("letters.search")) {
                        isSearching.toggle()
                        search = ""
                        searchFocused = isSearching
                    }
                }
            }
            if isSearching {
                TextField(T("letters.search"), text: $search)
                    .font(.post(.body))
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 16)
                    .frame(minHeight: 48)
                    .background(Palette.field, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(.horizontal, Post.margin)
        .padding(.top, 10)
        .padding(.bottom, 14)
    }

    private func list(_ open: [LetterCase], _ done: [LetterCase]) -> some View {
        let next = nextID
        return List {
            ForEach(open) { row($0, isNext: $0.id == next) }
            if open.isEmpty, query.isEmpty {
                Text(T("letters.open.empty.body")).font(.post(size: 17)).foregroundStyle(Palette.ink)
                    .padding(.vertical, 12)
                    .plainRow()
            }
            if !done.isEmpty {
                Text(T("letters.done")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 20)
                    .padding(.bottom, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .top) { Rule() }
                    .padding(.top, open.isEmpty ? 0 : 8)
                    .plainRow()
                ForEach(done) { row($0) }
            }
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    /// Der Brief mit der nächsten Frist, auch während der Suche derselbe.
    private var nextID: UUID? {
        guard let first = Letters.sortedOpen(cases, now: today).first else { return nil }
        return first.nextDue(now: today) == nil ? nil : first.id
    }

    private func row(_ item: LetterCase, isNext: Bool = false) -> some View {
        Button {
            searchFocused = false
            path = [.letter(item)]
        } label: {
            LetterRow(item: item, isNext: isNext)
        }
        .buttonStyle(.plain)
        .plainRow()
        .swipeActions {
            Button(T("common.delete")) { doomed = item }.tint(.red)
        }
    }
}

private extension View {
    /// Zeile ohne Linie und Fläche, bündig am Seitenrand.
    func plainRow() -> some View {
        listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 0, leading: Post.margin, bottom: 0, trailing: Post.margin))
    }
}

/// Seitenname der vier Bereiche.
struct PageTitle: View {
    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 32
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.post(fixed: min(size, 48))).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            .frame(minHeight: 44)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Leerer Zustand: ein Satz, was hier stehen wird. „Foto“ liegt in der Leiste darunter.
struct EmptyText: View {
    let title: String
    let message: String
    /// Darunter eine Beispielzeile: So liegt ein Brief hier mit seiner Frist.
    var showsSample = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(.post(size: 24, strong: true, like: .title2)).foregroundStyle(Palette.ink)
                Text(message).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                if showsSample { SampleRow().padding(.top, 18) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Post.margin)
            .padding(.vertical, 14)
        }
    }
}

/// Hilfe: eine Liste. Was tun, wenn …, darunter die Beratungsstellen im eigenen Land.
struct HelpView: View {
    /// `when`: bis wann man handeln sollte, wie es in der Antwort darunter steht. Steht links ohne Gelb, denn es ist keine echte Frist.
    private var situations: [(title: String, text: String, when: String?)] {
        [
            (T("help.s.missed"), T("help.s.missed.body"), T("help.when.now")),
            (T("help.s.cantpay"), T("help.s.cantpay.body"), T("help.when.before")),
            (T("help.s.disagree"), T("help.s.disagree.body"), T("help.when.until")),
            (T("help.s.unclear"), T("help.s.unclear.body"), nil),
            (T("help.s.scam"), T("help.s.scam.body"), nil)
        ]
    }

    @State private var pageHeight: CGFloat = 0
    /// Sobald eine Antwort offen ist, bleibt jede Zeile dort, wo sie ist.
    @State private var wasOpened = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private var fold: PostFold? { wasOpened || typeSize.isAccessibilitySize ? nil : PostFold.make(page: pageHeight, above: 10, under: 0) }

    private var countryName: String {
        switch Letters.country {
        case "AT": return T("country.AT")
        case "CH": return T("country.CH")
        default: return T("country.DE")
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                FoldStack(fold: fold) {
                    PageTitle(T("tab.help")).padding(.bottom, 14)
                    heading(T("help.situations"))
                    ForEach(Array(situations.enumerated()), id: \.offset) { _, item in
                        SituationRow(title: item.title, text: item.text, when: item.when) { wasOpened = true }
                    }
                    // Die Überschrift bleibt bei ihrer ersten Zeile.
                    VStack(alignment: .leading, spacing: 0) {
                        heading(T("help.centers", countryName))
                        ForEach(centers.prefix(1)) { AdviceRow(center: $0) }
                    }
                    .padding(.top, 28)
                    ForEach(centers.dropFirst()) { AdviceRow(center: $0) }
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("help.asof", AdviceCenters.asOf)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        LegalNote()
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, Post.margin)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .coversStatusBar()
            .background(Palette.surface)
            .toolbar(.hidden, for: .navigationBar)
            .readsHeight($pageHeight, onlyGrows: true)
        }
    }

    private var centers: [AdviceCenter] { AdviceCenters.all(country: Letters.country) }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(.post(.title3, strong: true))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 8)
            .accessibilityAddTraits(.isHeader)
    }
}

struct SituationRow: View {
    let title: String
    let text: String
    /// „vor der Frist“, ohne Gelb: ein Rat, keine echte Frist.
    var when: String?
    var onToggle: () -> Void = {}
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var tagSize: CGFloat = 15
    @State private var isOpen = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isOpen.toggle()
                    onToggle()
                }
            } label: {
                HStack(spacing: 12) {
                    layout {
                        if when != nil || !isLarge { tag }
                        Text(title).font(.post(.body)).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 12)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Palette.soft)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? text : "")
            if isOpen {
                Text(text).font(.post(.body)).foregroundStyle(Palette.soft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 16)
            }
        }
        .overlay(alignment: .bottom) { Rule() }
    }

    /// Linke Spalte, so breit wie in der Liste „Briefe“. Ohne Frist bleibt sie leer, damit alle Fragen untereinander beginnen.
    private var tag: some View {
        ZStack(alignment: .leading) {
            if let when {
                Text(when).font(.post(fixed: min(tagSize, 34))).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)
            }
        }
        .frame(width: isLarge ? nil : 128, alignment: .leading)
    }
}

/// „Alle Daten löschen“: Briefe, Erinnerungen, Absender, Entwürfe, PDFs, Sprachwahl. Den Zwischenspeicher der Auswertung,
/// die Antworten vom Start und die Zustimmung löscht der Kern direkt danach.
@MainActor
enum AllData {
    /// Die Briefe ließen sich nicht löschen. Der Kern geht danach trotzdem zur Begrüßung; deshalb sagt es `AppRoot`.
    static let didFail = Notification.Name("briefklar.deleteFailed")

    /// `false`: Die Briefe ließen sich nicht löschen. Dann bleibt auch das Übrige.
    @discardableResult
    static func delete(in context: ModelContext, save: SaveAction.Save = { try $0.save() }) -> Bool {
        guard let all = try? context.fetch(FetchDescriptor<LetterCase>()) else { return false }
        let ids = all.map(\.id)
        guard SaveAction.remove(all, from: context, save: save) else { return false }
        ids.forEach { ReminderPlan.remove($0) }
        SenderProfile.delete()
        ReplyPDF.deleteAll()
        UserDefaults.standard.removeObject(forKey: WordsPage.detailedKey)
        UserDefaults.standard.removeObject(forKey: LookVariant.storageKey)
        AppLang.choose("")
        return true
    }
}

/// Abzeichen als Liste, erreichte mit Haken und Datum.
struct BadgeList: View {
    let store: BadgeStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(store.all) { badge in
                let day = store.unlocked[badge.id]
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: day == nil ? "circle" : "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(day == nil ? Palette.ring : Palette.ink)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("badge.\(badge.id)")).font(.post(size: 17, strong: true)).foregroundStyle(day == nil ? Palette.soft : Palette.ink)
                        Text(T("badge.\(badge.id).d")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        if let day {
                            Text(T("badge.since", day.dayMonthYear)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { Rule() }
                .accessibilityElement(children: .combine)
                .accessibilityHint(day == nil ? T("badge.open") : "")
            }
        }
    }
}

/// Neues Abzeichen: eine kleine Karte, die oben kurz hereinschaut. Antippen räumt sie weg.
struct BadgeSlip: View {
    let badge: Badge
    let onDone: () -> Void

    var body: some View {
        Button(action: onDone) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("badge.new")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                Text(T("badge.\(badge.id)")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.field, in: RoundedRectangle(cornerRadius: 16))
            .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(Palette.line, lineWidth: 1) }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Post.margin)
        .padding(.top, 8)
        .transition(.move(edge: .top).combined(with: .opacity))
        .task(id: badge.id) {
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled { onDone() }
        }
    }
}
