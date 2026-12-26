import SwiftUI
import SwiftData
import PhotoCore

/// Essen: die letzten Prüfungen als Teller. Was passt, liegt im Bauch, alles andere daneben; Zeichen und Wort sagen es zusätzlich.
/// Darunter Nachschlagen, alle Prüfungen und die eine Frage.
struct FoodView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \FoodCheck.date, order: .reverse) private var checks: [FoodCheck]
    @State private var path = ScreenshotSupport.startPath(in: FoodView.tools)
    let onScan: () -> Void
    let onOpenCheck: (FoodCheck) -> Void

    /// Diese zwei Werkzeuge stehen hier und nicht noch einmal unter „Werkzeuge“.
    static let tools: [Tool] = [.lexicon, .checks]

    /// Neueste zuerst: bis zu vier im Bauch, bis zu zwei daneben. Mehr steht unter „Alle Prüfungen“.
    static func sorted(_ checks: [FoodCheck]) -> (inside: [FoodCheck], outside: [FoodCheck]) {
        (Array(checks.filter { $0.verdict == .ok }.prefix(4)), Array(checks.filter { $0.verdict != .ok }.prefix(2)))
    }

    private var recentCount: Int { checks.filter { $0.date > Date.now.addingTimeInterval(-7 * 86_400) }.count }

    var body: some View {
        GeometryReader { proxy in
            NavigationStack(path: $path) {
                ScrollView {
                    if typeSize.isAccessibilitySize {
                        largePage(top: proxy.safeAreaInsets.top)
                    } else {
                        page(size: proxy.size, top: proxy.safeAreaInsets.top)
                    }
                }
                .scrollIndicators(.hidden)
                .clearTop()
                .ignoresSafeArea(edges: .top)
                .background(Pass.background.ignoresSafeArea())
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.food"))
                .navigationDestination(for: Tool.self) { ToolDestination(tool: $0, onScan: onScan, onOpenCheck: onOpenCheck) }
            }
        }
    }

    // MARK: Übliche Schrift

    /// Suchfeld, Zeile und Knopf unter dem Bild.
    private static let below: CGFloat = 176

    private func page(size: CGSize, top: CGFloat) -> some View {
        // Senkrecht passt sich das Bild der Höhe an; Teller und Schrift bleiben gleich groß.
        let room: CGFloat = size.height - Self.below
        let scale: CGFloat = min(max(room / 545, 0.94), 1.2)
        return VStack(alignment: .leading, spacing: 0) {
            picture(width: size.width, top: top, scale: scale)
            VStack(alignment: .leading, spacing: 0) {
                lookUp
                allChecks
                scanButton.padding(.top, 8)
            }
            .padding(.horizontal, Pass.side)
            .padding(.bottom, 12)
        }
    }

    private struct Place {
        let x: CGFloat
        let y: CGFloat
    }

    /// Was passt, liegt ganz im Bauch; alles andere berührt ihn nicht.
    /// Mitte und Oberkante der Teller auf einer 393 breiten Seite, gezählt ab der Unterkante der Statusleiste.
    private static let insidePlaces = [Place(x: 66, y: 86), Place(x: 220, y: 220), Place(x: 66, y: 222), Place(x: 66, y: 358)]
    private static let outsidePlaces = [Place(x: 311, y: 22), Place(x: 311, y: 392)]
    private static let plate: CGFloat = 80

    private func picture(width: CGFloat, top: CGFloat, scale: CGFloat) -> some View {
        let wide: CGFloat = width / 393
        let shown = Self.sorted(checks)
        return ZStack(alignment: .topLeading) {
            BellyLine(girth: 1, apexY: top + 292 * scale, unit: 3.9 * scale, unitX: 4.48 * wide)
                .fill(Pass.belly)
                .frame(width: width, height: top + 515 * scale)
                .clipped()
                .accessibilityHidden(true)
            // Die Zahl der Prüfungen steht unten bei „Alle Prüfungen“.
            VStack(alignment: .leading, spacing: 2) {
                heading
                if !checks.isEmpty {
                    Text(T("food.belly")).font(Pass.capped(13, relativeTo: .footnote, upTo: .extraLarge)).foregroundStyle(Pass.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(width: 120 * wide, alignment: .leading)
            .padding(.leading, 146 * wide).padding(.top, top + 1)
            if checks.isEmpty {
                emptyText.frame(width: 200 * wide, alignment: .leading)
                    .padding(.leading, 28).padding(.top, top + 230 * scale)
            }
            ForEach(Array(shown.inside.enumerated()), id: \.element.id) { index, check in
                dish(check, at: Self.insidePlaces[index], wide: wide, top: top, scale: scale)
            }
            ForEach(Array(shown.outside.enumerated()), id: \.element.id) { index, check in
                dish(check, at: Self.outsidePlaces[index], wide: wide, top: top, scale: scale)
            }
        }
        .frame(width: width, height: top + 545 * scale, alignment: .topLeading)
    }

    private var heading: some View {
        Text(T("tab.food")).font(Pass.head(35, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    /// Größte Schriften: Titel mit der Zahl der Prüfungen.
    private var title: some View {
        VStack(alignment: .leading, spacing: 2) {
            heading
            if !checks.isEmpty {
                Text(HistoryView.weekText(recentCount)).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                    .frame(maxWidth: 122, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var emptyText: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("history.empty.title")).font(Pass.head(24, relativeTo: .title2)).accessibilityAddTraits(.isHeader)
            Text(T("history.empty.body")).font(Pass.body(16))
        }
        .foregroundStyle(Color.white)
        .minimumScaleFactor(0.8)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Jedes Gericht gleich: runder Ausschnitt, darunter Name, Zeichen und Wort.
    private func dish(_ check: FoodCheck, at place: Place, wide: CGFloat, top: CGFloat, scale: CGFloat) -> some View {
        let isInside = check.verdict == .ok
        // Der Text bleibt vom Seitenrand weg, links wie rechts.
        let half: CGFloat = min(63, place.x - 12, 393 - Pass.side - place.x)
        let width: CGFloat = 2 * half * wide
        let why: String? = AnsweredReason.text(check)
        return Button { onOpenCheck(check) } label: {
            VStack(spacing: 0) {
                PlatePhoto(image: check.photo.flatMap(UIImage.init(data:)), size: Self.plate)
                Text(name(check)).font(Pass.body(15, bold: true, relativeTo: .subheadline))
                    .foregroundStyle(isInside ? Color.white : Pass.ink)
                    .lineLimit(1).minimumScaleFactor(0.75)
                    .padding(.top, 9)
                VerdictLabel(verdict: check.verdict, onBelly: isInside)
                    .lineLimit(1).minimumScaleFactor(0.75)
                    .padding(.top, 2)
                if let why {
                    Text(why).font(Pass.caption).foregroundStyle(Pass.mute)
                        .lineLimit(1).minimumScaleFactor(0.75)
                        .padding(.top, 1)
                }
            }
            .frame(width: width)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([name(check), check.verdict.title, why ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityAddTraits(.isButton)
        .padding(.leading, max(place.x * wide - width / 2, 0))
        .padding(.top, top + place.y * scale)
    }

    private func name(_ check: FoodCheck) -> String { check.dishName.isEmpty ? T("history.unnamed") : check.dishName }

    // MARK: Größte Schriften: alles untereinander, der Knopf zuerst

    private func largePage(top: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            title
            scanButton.padding(.top, 14)
            NavigationLink(value: Tool.lexicon) { PassRow(title: T("home.lexicon.button")) }.buttonStyle(.plain).padding(.top, 8)
            PassRule()
            allChecks
            if checks.isEmpty {
                PassRule()
                Text(T("history.empty.body")).font(Pass.body(16)).foregroundStyle(Pass.mute).padding(.top, 14)
            }
            ForEach(checks.prefix(6)) { check in
                PassRule()
                Button { onOpenCheck(check) } label: { largeDish(check) }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Pass.side)
        .padding(.top, top + 8)
        .padding(.bottom, 32)
    }

    private func largeDish(_ check: FoodCheck) -> some View {
        HStack(alignment: .top, spacing: 14) {
            PlatePhoto(image: check.photo.flatMap(UIImage.init(data:)), size: 72)
            VStack(alignment: .leading, spacing: 4) {
                Text(name(check)).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                VerdictLabel(verdict: check.verdict)
                if let why = AnsweredReason.text(check) { Text(why).font(Pass.caption).foregroundStyle(Pass.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: Zeilen

    private var lookUp: some View {
        NavigationLink(value: Tool.lexicon) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").font(.system(size: 18, weight: .medium)).accessibilityHidden(true)
                Text(T("home.lexicon.button")).font(Pass.body(17)).lineLimit(1).minimumScaleFactor(0.75)
                Spacer(minLength: 0)
            }
            .foregroundStyle(Pass.mute)
            .padding(.horizontal, 16)
            .frame(minHeight: 48)
            .background(Pass.field, in: PassPill())
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var allChecks: some View {
        NavigationLink(value: Tool.checks) {
            PassRow(title: T("food.all"), value: checks.isEmpty ? "" : "\(checks.count)", minHeight: 46)
        }
        .buttonStyle(.plain)
    }

    private var scanButton: some View {
        Button(action: onScan) { Label(T("home.scan.title"), systemImage: "camera") }
            .buttonStyle(PassButtonStyle(height: 54))
    }
}
