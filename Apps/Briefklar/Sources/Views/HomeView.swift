import SwiftUI
import SwiftData
import PhotoCore

/// Start: der nächste Brief als Blatt mit Abriss, darunter die anderen nach Frist.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.today) private var today
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    @State private var opened: [LetterCase] = []
    let onScan: () -> Void
    let onImport: () -> Void
    let onShowAll: () -> Void

    var body: some View {
        let open = Letters.sortedOpen(cases, now: today)
        NavigationStack(path: $opened) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    // Eigene Wortmarke statt der großen Titelleiste: Der Brief ist die Überschrift.
                    Text(verbatim: "Briefklar")
                        .font(.post(.title3, strong: true))
                        .foregroundStyle(Palette.ink)
                        .padding(.bottom, -12)
                    if cases.isEmpty {
                        firstLetter
                    } else if let next = open.first {
                        NextLetter(item: next) { opened = [next] }
                        if open.count > 1 { others(Array(open.dropFirst().prefix(5))) }
                    } else {
                        allDone
                    }
                    if !core.purchases.hasAccess {
                        Text(T("home.free", core.gate.freeScansLeft)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(Palette.surface)
            .coversStatusBar()
            .navigationTitle(Text(verbatim: "Briefklar"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: LetterCase.self) { LetterDetailView(item: $0) }
            .onAppear {
                if ScreenshotSupport.opensLetter, opened.isEmpty, let tax = open.first(where: { $0.senderKind == "tax_office" }) { opened = [tax] }
            }
        }
    }

    private func others(_ items: [LetterCase]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("home.open")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button(T("home.all"), action: onShowAll).buttonStyle(.textLink)
            }
            ForEach(items) { item in
                Perforation()
                Button { opened = [item] } label: { LetterRow(item: item) }.buttonStyle(.plain)
            }
        }
    }

    private var firstLetter: some View {
        VStack(alignment: .leading, spacing: 20) {
            SketchSheet {
                Text(T("home.empty.title")).font(.post(.title, strong: true)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                Text(T("home.empty.body")).font(.post(.body)).foregroundStyle(Palette.soft)
                Button(T("scan.button"), action: onScan).buttonStyle(.ink).padding(.top, 14)
                Button(T("pdf.open"), action: onImport).buttonStyle(.textLink).frame(maxWidth: .infinity)
            }
            Text(T("home.privacy")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var allDone: some View {
        Stub(isTorn: true) {
            Text(T("home.done.title")).font(.post(.title, strong: true)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            Text(T("home.done.body")).font(.post(.body)).foregroundStyle(Palette.soft)
            Button(T("home.all.done"), action: onShowAll).buttonStyle(.textLink).padding(.top, 6)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Der nächste Brief: oben der angestrichene Satz, auf dem Abriss die verbleibende Zeit.
struct NextLetter: View {
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var daySize: CGFloat = 52
    @ScaledMetric(relativeTo: .title2) private var titleSize: CGFloat = 22
    let item: LetterCase
    let onOpen: () -> Void

    private var due: DueDate? { item.nextDue(now: today) }
    private var days: Int? { due.map { Letters.daysLeft(until: $0.date, now: today) } }

    /// Der Satz, aus dem die gezeigte Frist kommt.
    private var quote: String {
        (due?.quote ?? item.analysis?.deadline.quote ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var headline: String {
        if let days { return Letters.countdownText(days, isAppointment: due?.isAppointment == true).sentenceStart }
        return item.isUnclear ? T("hero.unclear") : T("deadline.none.title")
    }

    private var dateLine: String? {
        guard let due else { return nil }
        let day = due.isAppointment ? T("hero.on", due.date.dayMonth) : T("hero.by", due.date.dayMonth)
        if let time = due.time { return "\(day), \(time.text)" }
        return due.isOpen ? T("deadline.estimated.short", day) : day
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            if !quote.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text(item.sender).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                    MarkedText(text: quote).lineLimit(typeSize.isAccessibilitySize ? 8 : 4)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 26)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.sheet, in: TornPaper(bottom: true))
            }
            Stub(isTorn: !quote.isEmpty) {
                if quote.isEmpty {
                    Text(item.sender).font(.post(.subheadline)).foregroundStyle(Palette.soft).padding(.bottom, 4)
                }
                Text(headline)
                    .font(.post(fixed: min(daySize, 68)))
                    .kerning(-1)
                    .foregroundStyle(Letters.tint(days: days))
                    .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                    .minimumScaleFactor(0.5)
                if item.title != item.sender {
                    Text(item.title).font(.post(fixed: min(titleSize, 38))).foregroundStyle(Palette.ink)
                }
                if let dateLine {
                    Text(dateLine).font(.post(.body)).foregroundStyle(Palette.soft)
                }
                Button(T("home.openLetter"), action: onOpen)
                    .buttonStyle(.ink)
                    .padding(.top, 14)
            }
            .overlay(alignment: .topLeading) {
                if !quote.isEmpty { StubPointer() }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
    }
}
