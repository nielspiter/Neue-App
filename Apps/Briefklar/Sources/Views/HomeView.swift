import SwiftUI
import SwiftData
import PhotoCore

/// Start wie ein Posteingang: der nächste Brief groß, darunter die anderen nach Frist.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    @State private var opened: [LetterCase] = []
    let onScan: () -> Void
    let onImport: () -> Void
    let onShowAll: () -> Void

    var body: some View {
        let open = Letters.sortedOpen(cases)
        NavigationStack(path: $opened) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if cases.isEmpty {
                        firstLetter
                    } else if let next = open.first {
                        NextLetter(item: next) { opened = [next] }
                        if open.count > 1 { others(Array(open.dropFirst().prefix(5))) }
                    } else {
                        allDone
                    }
                    if !core.purchases.hasAccess {
                        Text(T("home.free", core.gate.freeScansLeft)).font(.subheadline).foregroundStyle(Palette.soft)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Palette.surface)
            .navigationTitle(Text(verbatim: "Briefklar"))
            .navigationDestination(for: LetterCase.self) { LetterDetailView(item: $0) }
            .onAppear {
                if ScreenshotSupport.opensLetter, opened.isEmpty, let tax = open.first(where: { $0.senderKind == "tax_office" }) { opened = [tax] }
            }
        }
    }

    private func others(_ items: [LetterCase]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("home.open")).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button(T("home.all"), action: onShowAll).buttonStyle(.textLink)
            }
            Hairline()
            ForEach(items) { item in
                Button { opened = [item] } label: { LetterRow(item: item) }.buttonStyle(.plain)
                Hairline()
            }
        }
    }

    private var firstLetter: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("home.empty.title")).font(.title.weight(.semibold)).foregroundStyle(Palette.ink)
                Text(T("home.empty.body")).font(.body).foregroundStyle(Palette.soft)
            }
            .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 4) {
                Button(T("scan.button"), action: onScan).buttonStyle(.ink)
                Button(T("pdf.open"), action: onImport).buttonStyle(.textLink)
            }
            Text(T("home.privacy")).font(.subheadline).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
        }
    }

    private var allDone: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("home.done.title")).font(.title.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(T("home.done.body")).font(.body).foregroundStyle(Palette.soft)
            Button(T("home.all.done"), action: onShowAll).buttonStyle(.textLink)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Der nächste Brief: Tage groß, Betreff, Absender, ein Knopf. Ohne Kasten.
struct NextLetter: View {
    @ScaledMetric(relativeTo: .largeTitle) private var daySize: CGFloat = 40
    @ScaledMetric(relativeTo: .title2) private var titleSize: CGFloat = 22
    let item: LetterCase
    let onOpen: () -> Void

    private var due: DueDate? { item.nextDue() }
    private var days: Int? { due.map { Letters.daysLeft(until: $0.date) } }

    private var headline: String {
        if let days { return Letters.countdownText(days).sentenceStart }
        return item.isUnclear ? T("hero.unclear") : T("deadline.none.title")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(headline)
                .font(.system(size: min(daySize, 60), weight: .bold))
                .foregroundStyle(Letters.tint(days: days))
                .minimumScaleFactor(0.7)
            Text(item.title)
                .font(.system(size: min(titleSize, 40), weight: .semibold))
                .foregroundStyle(Palette.ink)
            if item.title != item.sender {
                Text(item.sender).font(.subheadline).foregroundStyle(Palette.soft)
            }
            if let text = Letters.deadlineText(item) {
                Text(due?.kind == "appear" ? T("hero.on", text) : T("hero.by", text)).font(.subheadline).foregroundStyle(Palette.soft)
            }
            Button(T("home.openLetter"), action: onOpen)
                .buttonStyle(.ink)
                .padding(.top, 12)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
    }
}
