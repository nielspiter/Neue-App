import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Start (Prüfen): ein Satz, Foto aufnehmen oder wählen, fällige Kontrollfotos und die zuletzt geprüften Stellen.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @State private var pickerItem: PhotosPickerItem?
    @Environment(\.dynamicTypeSize) private var typeSize

    let onScan: () -> Void
    let onRecheck: (Spot) -> Void
    let onOpen: (Spot) -> Void
    /// Foto aus der Mediathek: startet die Prüfung direkt mit diesem Bild.
    let onPhoto: (UIImage) -> Void

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var due: [Spot] { open.filter(\.isCheckDue) }
    private var improving: Int { open.filter { $0.trend == .shrinking || $0.trend == .gone }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Gewählter Entwurf Start B1 (Annahme Platz 1): ein Satz, zwei große Knöpfe, darunter die zuletzt geprüften Stellen.
                VStack(alignment: .leading, spacing: 18) {
                    greeting
                    // Fällige Kontrollfotos zuerst: das ist heute zu tun.
                    ForEach(due) { spot in dueRow(spot) }
                    bigButton(title: T("home.camera"), sub: T("home.camera.sub"), systemImage: "camera.fill", primary: true, action: onScan)
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        bigLabel(title: T("home.library"), sub: T("home.library.sub"), systemImage: "photo.on.rectangle", primary: false)
                    }
                    .buttonStyle(.plain)
                    if !open.isEmpty {
                        ReportLabel(text: T("home.recent"))
                        ForEach(open.prefix(4)) { spot in
                            Button { onOpen(spot) } label: { SpotRow(spot: spot) }.buttonStyle(.plain)
                        }
                        statusLine
                    }
                    Text(T("home.privacy")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.home"))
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

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("home.title")).font(theme.heading(.largeTitle)).fixedSize(horizontal: false, vertical: true)
            Text(T("home.lead")).font(theme.font(.body)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    private func bigButton(title: String, sub: String, systemImage: String, primary: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { bigLabel(title: title, sub: sub, systemImage: systemImage, primary: primary) }
            .buttonStyle(.plain)
    }

    /// Großer, kantiger Knopf mit Unterzeile (Aufbau-Variante: Ecken „block“).
    private func bigLabel(title: String, sub: String, systemImage: String, primary: Bool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage).font(.system(size: 24, weight: .bold)).frame(width: 34)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.heading(.title3))
                Text(sub).font(theme.font(.subheadline)).opacity(0.8)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(primary ? theme.onAccent : theme.accent)
        .padding(.horizontal, 18).padding(.vertical, 18)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(primary ? theme.accent : theme.accent.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(theme.accent, lineWidth: primary ? 0 : 1.5)
        )
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    /// Drei Zahlen klein in einer Zeile: offen, wird kleiner, erledigt.
    private var statusLine: some View {
        Text(T("home.status", "\(open.count)", "\(improving)", "\(spots.filter(\.isResolved).count)"))
            .font(theme.font(.footnote)).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func dueRow(_ spot: Spot) -> some View {
        let sub = Text(T("home.due.sub", spot.latest?.date.formatted(date: .abbreviated, time: .omitted) ?? "–"))
            .font(theme.font(.caption)).foregroundStyle(.secondary)
        let button = Button { onRecheck(spot) } label: { Label(T("home.due.cta"), systemImage: "camera.fill").labelStyle(.iconOnly) }
            .buttonStyle(.plain)
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(theme.onAccent)
            .frame(width: 44, height: 44)
            .background(theme.accentSecondary, in: RoundedRectangle(cornerRadius: 6))
            .accessibilityLabel(T("a11y.recheck", spot.title))
        // Bei sehr großer Schrift untereinander: Bild und Knopf nehmen dem Namen sonst den Platz.
        return Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    SpotTitle(spot: spot)
                    sub
                    button
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 12) {
                    SpotThumb(photo: spot.latest?.photo, kind: spot.kind, size: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        SpotTitle(spot: spot)
                        sub
                    }
                    Spacer(minLength: 4)
                    button
                }
            }
        }
        .padding(12)
        .cardSurface()
    }

}
