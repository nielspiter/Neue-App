import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Start (Prüfen): ein Satz zum Stand der Wohnung, das fällige Kontrollfoto als ein Knopf, darunter die Stellen und die
/// Kontrollfotos der nächsten 14 Tage. Beim allerersten Start: erst den Raum wählen.
struct HomeView: View {
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Environment(ReminderCenter.self) private var reminders
    @State private var pickerItem: PhotosPickerItem?
    @State private var photoFailed = false
    /// Nur damit „heute“ und „fällig“ nach Mitternacht stimmen.
    @State private var day = Date.now

    /// Erster Start: Prüfung mit gewähltem Raum (der Raum geht als Angabe mit zur Einschätzung, wie bei Kontrollfotos).
    let onScanRoom: (Room) -> Void
    let onRecheck: (Spot) -> Void
    let onOpen: (Spot) -> Void
    /// Foto aus der Mediathek: startet die Prüfung direkt mit diesem Bild.
    let onPhoto: (UIImage) -> Void

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var due: [Spot] { open.filter(\.isCheckDue) }
    private var growing: Int { open.filter { $0.trend == .growing }.count }

    var body: some View {
        let _ = day
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if spots.isEmpty { firstStart } else { wallList }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .statusBarShield()
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
            .onNewDay { day = .now }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data) {
                        onPhoto(image)
                    } else {
                        photoFailed = true
                    }
                    pickerItem = nil
                }
            }
            .alert(T("home.photoFailed"), isPresented: $photoFailed) { Button(T("common.ok"), role: .cancel) {} }
        }
    }

    // MARK: Wiederkehrende Nutzung: Wandliste

    @ViewBuilder private var wallList: some View {
        PageTitle(text: headline).padding(.top, 14).padding(.bottom, 6)
        Text(dueText)
            .font(Style.text(17)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 18)
        if let next = due.first {
            Button(T("home.due.button")) { onRecheck(next) }
                .buttonStyle(.chalkPrimary)
                .accessibilityLabel(T("a11y.recheck", next.title))
                .padding(.bottom, 18)
        }
        if !open.isEmpty {
            VStack(spacing: 0) {
                ForEach(open) { spot in
                    Button { onOpen(spot) } label: { SpotRow(spot: spot, last: spot.id == open.last?.id) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .softCard(padding: 0)
            checkBand.softCard().padding(.top, 14)
            if reminders.isDenied, open.contains(where: \.remindsMe) { ReminderHint().padding(.top, 14) }
        }
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Text(T("home.library.link"))
                .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.accentText)
                .frame(minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
        privacy
    }

    /// Ein ganzer Satz: „Eine Stelle wirkt größer.“ Ohne wachsende Stellen: „3 Stellen unter Beobachtung.“
    private var headline: String {
        if growing > 0 { return growing == 1 ? T("home.head.growing.one") : T("home.head.growing", "\(growing)") }
        if !open.isEmpty { return open.count == 1 ? T("home.head.watching.one") : T("home.head.watching", "\(open.count)") }
        return T("home.head.none")
    }

    private var dueText: String {
        if let next = due.first { return T("home.due.line", next.title) }
        if open.isEmpty { return T("home.allDone") }
        if let date = open.compactMap(\.nextCheckAt).min() { return T("home.due.next", date.dayAndMonth) }
        return T("home.due.none")
    }

    /// Kontrollfotos der nächsten 14 Tage als Leiste: blau = an diesem Tag ist ein Kontrollfoto dran (überfällige zählen zu heute).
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
                        .fill(dueDays.contains(day) ? Style.kringel : Style.soft)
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
        PageTitle(text: T("home.first.question")).padding(.top, 14).padding(.bottom, 6)
        Text(T("home.first.hint"))
            .font(Style.text(17)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 18)
        VStack(spacing: 0) {
            ForEach(Room.allCases) { room in
                Button { onScanRoom(room) } label: { LinkRow(title: room.title, last: room == Room.allCases.last) }
                    .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .softCard(padding: 0)
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Text(T("home.library.link"))
                .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.accentText)
                .frame(minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
        privacy
    }

    private var privacy: some View {
        Text(T("home.privacy"))
            .font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 18)
    }
}
