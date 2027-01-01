import SwiftUI
import MapKit
import CoreLocation

/// Geburtsdaten eingeben (SOLL P2): Name, Datum, Zeit (mit „weiß ich nicht“), Ort über die Karten-Suche von Apple.
/// Alles bleibt auf dem Gerät; nur das Suchwort (und bei Bedarf der gewählte Ort für die Zeitzone) geht an Apple (Datenblatt).
struct BirthSetupView: View {
    let onDone: () -> Void
    /// Nur beim Ändern in der App: zurück, ohne etwas zu speichern.
    let onCancel: (() -> Void)?
    @State private var draft: BirthDraft
    private let initial: BirthDraft
    @Environment(\.dynamicTypeSize) private var typeSize

    init(existing: BirthData? = BirthStore.load(), onDone: @escaping () -> Void, onCancel: (() -> Void)? = nil) {
        self.onDone = onDone
        self.onCancel = onCancel
        // Neue Eingabe: Die Uhrzeit ist aus, bis jemand sie kennt. Sonst käme ein Aszendent für 12 Uhr heraus, den niemand eingegeben hat.
        let start = existing.map(BirthDraft.init(birth:)) ?? BirthDraft(timeKnown: false)
        initial = start
        _draft = State(initialValue: start)
    }

    private var isOldEnough: Bool { AgeRule.isOldEnough(day: draft.localDay) }

    /// Was der Knopf „Horoskop berechnen“ speichern würde; nil = gesperrt (Angaben fehlen oder unter 16).
    static func savable(_ draft: BirthDraft, now: Date = .now) -> BirthData? {
        AgeRule.isOldEnough(day: draft.localDay, now: now) ? draft.birthData(needsPlace: true) : nil
    }

    var body: some View {
        // Bei großer Schrift rollt der Knopf mit, statt das halbe Formular zu verdecken.
        let big = typeSize.isAccessibilitySize
        VStack(spacing: 0) {
            PageTitle(text: T("birth.title")) {
                if let onCancel { RoundButton(systemImage: "xmark", label: T("common.cancel"), action: onCancel) }
            }
            .padding(.horizontal, Ink.gutter)
            BirthForm(draft: $draft, ageMessage: isOldEnough ? nil : T("birth.age", AgeRule.minimum), note: T("birth.note"), needsPlace: true,
                      saveButton: big ? AnyView(saveButton) : nil)
        }
        .background(Ink.sheet.ignoresSafeArea())
        // Angefangene Angaben gehen nicht durch Wegwischen verloren; das Kreuz schließt.
        .interactiveDismissDisabled(draft != initial)
        .safeAreaInset(edge: .bottom) {
            if !big {
                saveButton
                    .padding(.horizontal, Ink.gutter)
                    .padding(.vertical, 10)
                    .background(Ink.sheet.ignoresSafeArea())
            }
        }
        .dynamicTypeSize(...InkFont.largest)
    }

    private var saveButton: some View {
        InkButton(title: T("birth.save"), action: save).disabled(Self.savable(draft) == nil)
    }

    private func save() {
        guard let birth = Self.savable(draft) else { return }
        BirthStore.save(birth)
        onDone()
    }
}

/// Platzhalter in Feldern: Das Grau von iOS ist auf der hellen Fläche zu blass.
enum FormTone {
    static func prompt(_ text: String) -> Text { Text(text).foregroundColor(Ink.mute) }
}

/// Formular für Geburtsdaten: eigene Daten und Personen zum Vergleich.
struct BirthForm: View {
    @Binding var draft: BirthDraft
    var ageMessage: String?
    let note: String
    let needsPlace: Bool
    /// Hauptknopf am Ende des Formulars (große Schrift); nil = er steht außerhalb.
    var saveButton: AnyView?

    var body: some View {
        Form {
            Section {
                TextField(T("birth.name"), text: $draft.name, prompt: FormTone.prompt(T("birth.name"))).textContentType(.givenName)
            } footer: {
                Text(T("birth.name.footer")).foregroundStyle(Ink.mute)
            }
            // Helle Fläche wie beim Satz im Tagebuch: Ohne sie wirkten Name und Ort wie blasser Text, nicht wie Felder.
            .listRowBackground(Ink.card)
            Section {
                DatePicker(T("birth.date"), selection: $draft.day, in: ...Date.now, displayedComponents: .date)
                Toggle(T(needsPlace ? "birth.time.known" : "birth.time.known.other"), isOn: $draft.timeKnown)
                if draft.timeKnown {
                    DatePicker(T("birth.time"), selection: $draft.time, displayedComponents: .hourAndMinute)
                }
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    if let ageMessage {
                        Label(ageMessage, systemImage: "exclamationmark.circle")
                            .font(InkFont.text(15, weight: .medium))
                            .foregroundStyle(Ink.ink)
                    }
                    Text(T(draft.timeKnown ? "birth.time.footer" : "birth.time.unknown")).foregroundStyle(Ink.mute)
                }
            }
            .listRowBackground(Ink.card)
            PlaceSection(place: $draft.place, zoneLines: BirthClock(draft)?.lines, footer: T(needsPlace || draft.timeKnown ? "birth.place.footer" : "birth.place.optional"))
            Section {
                Text(note).font(InkFont.small()).foregroundStyle(Ink.mute)
                if let saveButton { saveButton.listRowInsets(EdgeInsets()) }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
        .scrollContentBackground(.hidden)
        .contentMargins(.horizontal, Ink.gutter, for: .scrollContent)
        .contentMargins(.top, 16, for: .scrollContent)
        .dynamicTypeSize(...InkFont.largest)
        .environment(\.locale, AspektaLanguage.locale)
        // Datum und Uhrzeit sind Wanduhr-Angaben (siehe `BirthDraft`), unabhängig von Kalender und Zeitzone des iPhones.
        .environment(\.calendar, BirthDraft.wall)
        .environment(\.timeZone, BirthDraft.wall.timeZone)
    }
}

/// Ortssuche mit klaren Meldungen: kein Netz, nichts gefunden, keine Zeitzone.
@MainActor
@Observable
final class PlaceFinder {
    enum Status: Equatable { case idle, searching, offline, nothing, noZone }
    enum Failure: Error { case nothing }

    private(set) var status: Status = .idle
    private(set) var results: [PlaceChoice] = []
    private var latest = ""
    /// Zählt Antippen und neue Suchen: Eine späte Zeitzone zu einem früher angetippten Ort zählt nicht mehr.
    @ObservationIgnored private var turn = 0
    @ObservationIgnored private let lookup: (String) async throws -> [PlaceChoice]
    @ObservationIgnored private let zone: (PlaceChoice) async -> String?

    init(lookup: @escaping (String) async throws -> [PlaceChoice] = PlaceFinder.appleSearch,
         zone: @escaping (PlaceChoice) async -> String? = PlaceFinder.appleZone) {
        self.lookup = lookup
        self.zone = zone
    }

    func search(_ query: String) async {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        latest = text
        turn += 1
        guard text.count >= 2 else { results = []; status = .idle; return }
        status = .searching
        do {
            let found = try await lookup(text)
            guard text == latest else { return }
            results = found
            status = found.isEmpty ? .nothing : .idle
        } catch {
            guard text == latest, !Task.isCancelled else { return }
            results = []
            status = error is Failure ? .nothing : .offline
        }
    }

    /// Ort mit Zeitzone; fehlt sie, wird sie zum Ort nachgeschlagen. Nie stillschweigend die Zeitzone des iPhones.
    func resolve(_ choice: PlaceChoice) async -> PlaceChoice? {
        turn += 1
        let mine = turn
        if choice.timeZoneID != nil { status = .idle; return choice }
        status = .searching
        let found = await zone(choice)
        guard mine == turn else { return nil }
        guard let id = found else { status = .noZone; return nil }
        status = .idle
        var complete = choice
        complete.timeZoneID = id
        return complete
    }

    nonisolated static func appleSearch(_ text: String) async throws -> [PlaceChoice] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.resultTypes = .address
        let response: MKLocalSearch.Response
        do {
            response = try await MKLocalSearch(request: request).start()
        } catch let error as MKError where error.code == .placemarkNotFound {
            throw Failure.nothing
        }
        return response.mapItems.prefix(6).map { item in
            let mark = item.placemark
            let detail = [mark.administrativeArea, mark.country].compactMap { $0 }.joined(separator: ", ")
            return PlaceChoice(name: item.name ?? mark.locality ?? text, detail: detail, latitude: mark.coordinate.latitude,
                               longitude: mark.coordinate.longitude, timeZoneID: item.timeZone?.identifier)
        }
    }

    nonisolated static func appleZone(_ choice: PlaceChoice) async -> String? {
        let marks = try? await CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: choice.latitude, longitude: choice.longitude))
        return marks?.first?.timeZone?.identifier
    }
}

struct PlaceSection: View {
    @Binding var place: PlaceChoice?
    /// Zeitzone mit dem gerechneten Versatz (`BirthClock`); nil = nur die Zeitzone nennen.
    let zoneLines: [String]?
    let footer: String
    @State private var finder = PlaceFinder()
    @State private var query = ""

    var body: some View {
        Section {
            if let place {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(place.name).foregroundStyle(Ink.ink)
                        ForEach(zoneLines ?? [T("birth.zone", place.timeZoneID ?? "–")], id: \.self) { line in
                            Text(line).font(.caption).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer()
                    Button(T("birth.place.change")) { self.place = nil; query = "" }.foregroundStyle(Ink.midnight)
                }
            } else {
                TextField(T("birth.place.search"), text: $query, prompt: FormTone.prompt(T("birth.place.search")))
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit { Task { await finder.search(query) } }
                switch finder.status {
                case .searching: ProgressView()
                case .offline: message(T("birth.place.offline"), retry: true)
                case .nothing: message(T("birth.place.nothing"), retry: false)
                case .noZone: message(T("birth.place.nozone"), retry: false)
                case .idle: EmptyView()
                }
                ForEach(finder.results) { choice in
                    Button {
                        Task { if let ready = await finder.resolve(choice) { place = ready } }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(choice.name).foregroundStyle(Ink.ink)
                            if !choice.detail.isEmpty { Text(choice.detail).font(.caption).foregroundStyle(Ink.mute) }
                        }
                    }
                }
            }
        } header: {
            Text(T("birth.place")).foregroundStyle(Ink.mute)
        } footer: {
            Text(footer).foregroundStyle(Ink.mute)
        }
        .listRowBackground(Ink.card)
        // Kurz warten, bis das Tippen aufhört: weniger Anfragen, keine überholten Ergebnisse.
        .task(id: query) {
            guard place == nil, query.count >= 3 else { return }
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            await finder.search(query)
        }
    }

    private func message(_ text: String, retry: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(text, systemImage: "exclamationmark.circle").font(InkFont.text(15)).foregroundStyle(Ink.ink)
            if retry {
                Button(T("birth.place.retry")) { Task { await finder.search(query) } }
                    .foregroundStyle(Ink.midnight)
                    .frame(minHeight: 44)
            }
        }
    }
}
