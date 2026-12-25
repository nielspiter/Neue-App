import Foundation
import SwiftUI

/// GP-0101 (D271, Stufe 2): Plus-Blatt („Eintragen“) mit eigener Kachelform. Foto, Strichcode, Suchen und Gespeichert
/// stehen als Kacheln (zwei nebeneinander, bei Bedienungshilfen-Größen untereinander), seit GP-0131 auch Training und
/// Gewicht (Zeilen gibt es nur noch für künftige Wege ohne Kachel), und eine Zeile „Zuletzt“ zeigt die zuletzt eingetragenen Namen, nur wenn es welche gibt (dieselben
/// Daten wie „Zuletzt“ in der Suche, `NewSearchLogic.recentIndices`). Es gibt keine neuen Wege und keine neue
/// Eintragslogik: jede Kachel meldet dieselbe Wahl wie in Stufe 1 (`NewEntryChoice`). Reine Funktionen, ohne Bildschirm prüfbar.
enum Z2PlusSheet {
    /// Kleinste Tippfläche (pt).
    static let minTap: CGFloat = 44
    /// Mindesthöhe einer Kachel (pt).
    static let tileMinHeight: CGFloat = 96
    /// So viele Namen höchstens in der Zeile „Zuletzt“.
    static let recentLimit = 3

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2`, nie über den rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Die Kachel-Wege in fester Reihenfolge. GP-0131 (Inventar Nr. 49): auch Training und Gewicht als Kacheln wie im
    /// Vorbild (vorher Zeilen); was der Schutz nicht anbietet, fehlt weiter (`NewEntryChoice.visible`).
    /// GP-0180 (GainPlate · Masterplan Nr. 1, E13): Das Plus-Blatt ist nur für Mahlzeiten. Training und Gewicht stehen
    /// nicht mehr darin, sondern auf „Fortschritt“ (Gewicht: Karte Gewicht, Training: Karte Bewegung, `Z2TrainingEntry`).
    static let tileOrder: [NewEntryChoice] = [.photo, .barcode, .search, .saved]

    /// Wege, die das Plus-Blatt bewusst nicht mehr zeigt (haben einen anderen Ort).
    static let movedOut: [NewEntryChoice] = [.training, .weight]

    /// Kacheln aus den sichtbaren Wegen (Reihenfolge der Kacheln, nur sichtbare).
    static func tiles(from choices: [NewEntryChoice]) -> [NewEntryChoice] {
        tileOrder.filter { choices.contains($0) }
    }

    /// Alle übrigen sichtbaren Wege (Training, Gewicht) als Zeilen unter den Kacheln, in ihrer Reihenfolge.
    static func rows(from choices: [NewEntryChoice]) -> [NewEntryChoice] {
        choices.filter { !tileOrder.contains($0) && !movedOut.contains($0) }
    }

    /// Kacheln untereinander statt zwei nebeneinander: ab den Bedienungshilfen-Größen.
    static func stacked(for size: DynamicTypeSize) -> Bool { Z2XxlLayout.stacked(for: size) }

    /// Namen für „Zuletzt“: je Name der jüngste, neueste zuerst, höchstens `limit`; nichts erfunden (leer = keine Zeile).
    static func recentNames(names: [String], dates: [Date], skip: [Bool] = [], limit: Int = recentLimit) -> [String] {
        NewSearchLogic.recentIndices(names: names, dates: dates, skip: skip, limit: limit).map { names[$0] }
    }

    /// Die Zeile „Zuletzt“ nur mit Namen.
    static func showsRecent(_ names: [String]) -> Bool { !names.isEmpty }

    /// GP-0340 (Vorschau): Foto als Hauptknopf oben, wenn er angeboten wird; die übrigen Wege als Zeilen darunter.
    /// Nur wenn eine Foto-Schätzung jetzt startet (`PremiumGate.estimateStart == .allowed`): Gratis-Wege stehen nie
    /// hinter einem Kaufhinweis (Regel aus `Z2MiddleCamera`). Sonst ist Foto eine Zeile am Ende, Suchen zuerst.
    static func mainChoice(from tiles: [NewEntryChoice], photoAllowed: Bool = true) -> NewEntryChoice? {
        photoAllowed ? tiles.first { $0 == .photo } : nil
    }

    static func listRows(from tiles: [NewEntryChoice], photoAllowed: Bool = true) -> [NewEntryChoice] {
        if photoAllowed { return tiles.filter { $0 != .photo } }
        let free: [NewEntryChoice] = [.search, .barcode, .saved].filter { tiles.contains($0) }
        return free + tiles.filter { !free.contains($0) }
    }

    /// Namen in einer Zeile, getrennt durch „ · “.
    static func recentLine(_ names: [String]) -> String { names.joined(separator: " · ") }
}

/// Inhalt des Plus-Blatts in Stufe 2: Kacheln, Zeilen und „Zuletzt“. Das Blatt meldet die Wahl über `onPick`.
struct Z2PlusSheetContent: View {
    let choices: [NewEntryChoice]
    let recentNames: [String]
    let onPick: (NewEntryChoice) -> Void
    let onRecent: () -> Void
    /// GP-0370 (D4): frühere Mahlzeiten mit Plus (`Z2OftenNow`); das Plus trägt sofort ein.
    var quick: [Quick] = []
    var quickIsOften: Bool = true
    var onQuick: (UUID) -> Void = { _ in }
    /// Speisekarte, Packung, Text (eigenes Blatt); nil = nicht anbieten.
    var onMore: (() -> Void)? = nil

    /// Eine Zeile „Oft um diese Zeit“.
    struct Quick: Identifiable, Equatable {
        let id: UUID
        let name: String
        /// „520 kcal“; nil, wenn keine Zahlen gezeigt werden (Schutzfall, zahlenarm).
        let detail: String?
        /// Eigenes Foto dieser Mahlzeit; nil = gezeichneter Teller (GP-0371, D9).
        var photo: Data? = nil
        /// Für den Anteil am Teller, wenn es kein Foto gibt; nil im Schutzfall.
        var kcal: Double? = nil
    }

    /// GP-0340: Foto-Schätzung startet jetzt ohne Kauf- oder Tagesgrenzen-Hinweis.
    var photoAllowed: Bool = true
    /// „Premium“ an der Foto-Zeile: ohne Test und Abo, nie im Schutzfall (`PremiumGate.showsMark`).
    var showsPremiumMark: Bool = false

    /// GP-0340: Vorschau „Eintragen-Blatt mit Hauptknopf“.
    @AppStorage(Z2PreviewFlags.entrySheetKey) private var previewEntrySheet = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        if previewEntrySheet {
            listBody
        } else {
            searchFirstBody
        }
    }

    // MARK: GP-0370 (D4) Suche zuerst

    /// Suchfeld mit Strichcode, Foto als Hauptknopf, dann „Oft um diese Zeit“ und „Weitere Wege“. Dieselben Wege und dieselbe
    /// Wahl wie vorher die Kacheln. Startet eine Foto-Schätzung gerade nicht ohne Kaufhinweis, steht Foto unten bei den
    /// weiteren Wegen: Gratis-Wege stehen nie hinter einem Kaufhinweis (`Z2PlusSheet.mainChoice`).
    private var searchFirstBody: some View {
        let tiles: [NewEntryChoice] = Z2PlusSheet.tiles(from: choices)
        return VStack(alignment: .leading, spacing: style.spacing.m) {
            searchBar(tiles)
            if let main = Z2PlusSheet.mainChoice(from: tiles, photoAllowed: photoAllowed) {
                Button { onPick(main) } label: {
                    Label(T(Stage2Wording.key(main.titleKey)), systemImage: "camera.fill")
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .accessibilityHint(T(Stage2Wording.key(main.detailKey)))
            }
            if !quick.isEmpty {
                heading(T(quickIsOften ? "gp370.entry.often" : "s2.np45.recent.title"))
                VStack(spacing: 0) {
                    ForEach(quick) { item in
                        quickRow(item)
                            .surfaceListSegment(isFirst: item.id == quick.first?.id, isLast: item.id == quick.last?.id)
                    }
                }
            }
            heading(T("gp370.entry.more"))
            VStack(spacing: 0) {
                ForEach(moreChoices(tiles)) { choice in
                    if choice != moreChoices(tiles).first { Divider() }
                    wayRow(T(Stage2Wording.key(choice.titleKey)), symbol: choice.systemImage,
                           isPremium: choice == .photo && showsPremiumMark) { onPick(choice) }
                }
                if let onMore {
                    if !moreChoices(tiles).isEmpty { Divider() }
                    wayRow(T("gp370.entry.menu"), symbol: "text.viewfinder", isPremium: showsPremiumMark, action: onMore)
                }
            }
            .surfaceCard()
            Text(T("gp374.entry.free"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Alles, was nicht schon oben steht (Suche und Strichcode im Feld, Foto als Hauptknopf).
    private func moreChoices(_ tiles: [NewEntryChoice]) -> [NewEntryChoice] {
        let main: NewEntryChoice? = Z2PlusSheet.mainChoice(from: tiles, photoAllowed: photoAllowed)
        return (tiles + Z2PlusSheet.rows(from: choices)).filter { $0 != .search && $0 != .barcode && $0 != main }
    }

    private func searchBar(_ tiles: [NewEntryChoice]) -> some View {
        HStack(spacing: 0) {
            if tiles.contains(.search) {
                Button { onPick(.search) } label: {
                    HStack(spacing: style.spacing.s) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(style.secondaryText.color)
                            .accessibilityHidden(true)
                        Text(T("gp370.entry.search"))
                            .foregroundColor(style.secondaryText.color)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .font(.body)
                    .padding(.horizontal, style.spacing.m)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(Stage2Wording.key(NewEntryChoice.search.titleKey)))
                .accessibilityHint(T(Stage2Wording.key(NewEntryChoice.search.detailKey)))
            }
            if tiles.contains(.barcode) {
                Button { onPick(.barcode) } label: {
                    Image(systemName: "barcode.viewfinder")
                        .font(.title2)
                        .foregroundColor(style.accent(for: .protein).color)
                        .frame(minWidth: 56, minHeight: 52)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(Stage2Wording.key(NewEntryChoice.barcode.titleKey)))
                .accessibilityHint(T(Stage2Wording.key(NewEntryChoice.barcode.detailKey)))
            }
        }
        .background(style.card.color, in: RoundedRectangle(cornerRadius: style.buttonRadius, style: .continuous))
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(.title3.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .accessibilityAddTraits(.isHeader)
    }

    private func quickRow(_ item: Quick) -> some View {
        HStack(spacing: style.spacing.m) {
            Z2FoodImage(data: item.photo, kcal: item.kcal)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.body.weight(.medium))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail = item.detail {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundColor(style.secondaryText.color)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { onQuick(item.id) } label: {
                Image(systemName: "plus")
                    .font(.title3)
                    .foregroundColor(style.accent(for: .protein).color)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("gp294.logAgain.a11y", item.name))
        }
    }

    private func wayRow(_ title: String, symbol: String, isPremium: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: style.spacing.s) {
                Image(systemName: symbol)
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .frame(minWidth: 28)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.body)
                    .foregroundColor(style.primaryText.color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: style.spacing.s)
                if isPremium {
                    Text(T("pay5.mark"))
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(style.kcalAccent.color)
                        .padding(.horizontal, style.spacing.s)
                        .padding(.vertical, style.spacing.xs)
                        .background(Z2PlateTone.accentSoft.color, in: Capsule())
                        .fixedSize()
                }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// GP-0340 (Befund „zu nah am bekannten Vorbild“): Foto als großer Hauptknopf, darunter je Weg eine Zeile mit kurzer
    /// Erklärung, „Zuletzt“ als Liste der Namen. Dieselben Wege und dieselbe Wahl wie die Kacheln (`onPick`).
    private var listBody: some View {
        let tiles = Z2PlusSheet.tiles(from: choices)
        return VStack(alignment: .leading, spacing: style.spacing.m) {
            if let main = Z2PlusSheet.mainChoice(from: tiles, photoAllowed: photoAllowed) {
                Button { onPick(main) } label: {
                    Label(T(Stage2Wording.key(main.titleKey)), systemImage: main.systemImage)
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .accessibilityHint(T(Stage2Wording.key(main.detailKey)))
            }
            VStack(spacing: 0) {
                ForEach(Array((Z2PlusSheet.listRows(from: tiles, photoAllowed: photoAllowed)
                               + Z2PlusSheet.rows(from: choices)).enumerated()), id: \.element) { index, choice in
                    if index > 0 { Divider() }
                    Button { onPick(choice) } label: {
                        HStack(spacing: style.spacing.m) {
                            Image(systemName: choice.systemImage)
                                .font(.title3)
                                .foregroundColor(style.kcalAccent.color)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T(Stage2Wording.key(choice.titleKey)))
                                    .font(.headline)
                                    .foregroundColor(style.primaryText.color)
                                Text(T(Stage2Wording.key(choice.detailKey)))
                                    .font(.subheadline)
                                    .foregroundColor(style.secondaryText.color)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: style.spacing.s)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundColor(style.secondaryText.color)
                                .accessibilityHidden(true)
                        }
                        .frame(maxWidth: .infinity, minHeight: Z2PlusSheet.minTap, alignment: .leading)
                        .padding(.vertical, style.spacing.s)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T(Stage2Wording.key(choice.titleKey)))
                    .accessibilityHint(T(Stage2Wording.key(choice.detailKey)))
                    .accessibilityAddTraits(.isButton)
                }
            }
            .surfaceCard()
            if Z2PlusSheet.showsRecent(recentNames) {
                // Ein Knopf für die ganze Liste (öffnet die Suche mit „Zuletzt“), damit kein Name wie „direkt eintragen“ wirkt.
                Button(action: onRecent) {
                    VStack(alignment: .leading, spacing: style.spacing.s) {
                        Text(T("s2.np45.recent.title"))
                            .font(.headline)
                            .foregroundColor(style.primaryText.color)
                        ForEach(Array(recentNames.enumerated()), id: \.offset) { index, name in
                            if index > 0 { Divider() }
                            Text(name)
                                .font(.body)
                                .foregroundColor(style.primaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: Z2PlusSheet.minTap, alignment: .leading)
                    .surfaceCard()
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("s2.np45.recent.title") + ": " + Z2PlusSheet.recentLine(recentNames))
                .accessibilityHint(T("s2.np45.recent.hint"))
                .accessibilityAddTraits(.isButton)
            }
        }
    }
}
