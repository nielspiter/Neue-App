import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Start (Prüfen) nach dem Projektstandard Design, Aufbau aus dem Entwurf „Wandliste ehrlich + Raumwahl beim ersten Start“:
/// Zustand der Wohnung als große Zahl, fälliges Kontrollfoto als ein Knopf, darunter die Wandliste (Trend in Worten,
/// keine Zentimeter) und die Kontroll-Leiste der nächsten 14 Tage. Beim allerersten Start: erst den Raum wählen.
struct HomeView: View {
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @State private var pickerItem: PhotosPickerItem?

    let onScan: () -> Void
    /// Erster Start: Prüfung mit gewähltem Raum (der Raum geht als Angabe mit zur Einschätzung, wie bei Kontrollfotos).
    let onScanRoom: (Room) -> Void
    let onRecheck: (Spot) -> Void
    let onOpen: (Spot) -> Void
    /// Foto aus der Mediathek: startet die Prüfung direkt mit diesem Bild.
    let onPhoto: (UIImage) -> Void

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var due: [Spot] { open.filter(\.isCheckDue) }
    private var growing: Int { open.filter { $0.trend == .growing }.count }
    private var improving: Int { open.filter { $0.trend == .shrinking || $0.trend == .gone }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if spots.isEmpty { firstStart } else { wallList }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                        onPhoto(image)
                    }
                    pickerItem = nil
                }
            }
        }
    }

    // MARK: Wiederkehrende Nutzung: Wandliste

    @ViewBuilder private var wallList: some View {
        SmallHeading(text: T("home.lab", countText(open.count), Date.now.formatted(.dateTime.day().month(.abbreviated).locale(AppLanguage.locale))))
        headline.padding(.top, 10).padding(.bottom, 4)
        if let next = due.first {
            Text(T("home.due.line", next.title))
                .font(Style.text(16)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 10)
            Button { onRecheck(next) } label: { Text(T("home.due.button", next.room.title)) }
                .buttonStyle(.chalkPrimary)
                .accessibilityLabel(T("a11y.recheck", next.title))
                .padding(.bottom, 12)
        } else {
            Text(open.isEmpty ? T("home.allDone") : T("home.due.none"))
                .font(Style.text(16)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 12)
        }
        if !open.isEmpty {
            VStack(spacing: 0) {
                ForEach(open) { spot in
                    Button { onOpen(spot) } label: { SpotRow(spot: spot) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .softCard(padding: 0)
            checkBand.softCard().padding(.top, 14)
        }
        if spots.contains(where: \.isResolved) {
            Text(T("home.status", "\(open.count)", "\(improving)", "\(spots.filter(\.isResolved).count)"))
                .font(Style.label(11.5, relativeTo: .caption)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Label(T("home.library.link"), systemImage: "photo.on.rectangle")
                .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.accentText)
                .frame(minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
        privacy
    }

    /// Große Zahl mit zwei Zeilen daneben: „2 Stellen wirken größer.“ Ohne wachsende Stellen: „3 Stellen unter Beobachtung.“
    private var headline: some View {
        let number: Int
        let words: String
        if growing > 0 {
            number = growing
            words = growing == 1 ? T("home.head.growing.one") : T("home.head.growing")
        } else if !open.isEmpty {
            number = open.count
            words = open.count == 1 ? T("home.head.watching.one") : T("home.head.watching")
        } else {
            number = 0
            words = T("home.head.none")
        }
        return HStack(alignment: .lastTextBaseline, spacing: 12) {
            BigNumber(value: number, tint: Style.accent)
            Text(words)
                .font(Style.display(30, relativeTo: .title2))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func countText(_ count: Int) -> String {
        count == 1 ? T("home.count.one") : T("home.count", "\(count)")
    }

    /// Kontrollfotos der nächsten 14 Tage als Leiste: violett = an diesem Tag ist ein Kontrollfoto dran (überfällige zählen zu heute).
    private var checkBand: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let dueDays: Set<Int> = Set(open.compactMap { spot in
            guard let date = spot.nextCheckAt else { return nil }
            let day = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: date)).day ?? 0
            return day < 14 ? max(0, day) : nil
        })
        let horizon = calendar.date(byAdding: .day, value: 14, to: today) ?? today
        let upcoming = open.filter { ($0.nextCheckAt ?? .distantFuture) < horizon }.count
        func label(_ offset: Int) -> String {
            let date = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            return date.formatted(.dateTime.day().month(.defaultDigits).locale(AppLanguage.locale))
        }
        return VStack(alignment: .leading, spacing: 6) {
            SmallHeading(text: T("home.band"))
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(0..<14, id: \.self) { day in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(dueDays.contains(day) ? Style.accent : Style.accentTint)
                        .frame(maxWidth: .infinity)
                        .frame(height: day == 0 ? 26 : 12)
                }
            }
            HStack {
                Text(T("home.band.today"))
                Spacer()
                Text(label(7))
                Spacer()
                Text(label(13))
            }
            .font(Style.label(12, relativeTo: .caption)).foregroundStyle(Style.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("home.band.a11y", "\(upcoming)"))
    }

    // MARK: Erster Start: Raum wählen

    @ViewBuilder private var firstStart: some View {
        SmallHeading(text: T("home.first.lab")).padding(.top, 14)
        Text(T("home.first.question"))
            .font(Style.display(34, relativeTo: .largeTitle))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 8).padding(.bottom, 22)
        VStack(spacing: 8) {
            ForEach(Room.allCases) { room in
                Button { onScanRoom(room) } label: {
                    Text(room.title).frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.chalkOutline)
            }
        }
        Text(T("home.first.hint"))
            .font(Style.text(14, relativeTo: .subheadline)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
        HStack(spacing: 10) {
            Button(T("home.first.noRoom"), action: onScan).buttonStyle(.chalkOutline)
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text(T("home.first.pick"))
            }
            .buttonStyle(.chalkOutline)
        }
        .padding(.top, 16)
        privacy
    }

    private var privacy: some View {
        Text(T("home.privacy"))
            .font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 18)
    }
}
