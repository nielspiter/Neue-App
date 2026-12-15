import SwiftUI
import MapKit

/// Geburtsdaten eingeben (SOLL P2): Name, Datum, Zeit (mit „weiß ich nicht“), Ort über die Karten-Suche von Apple.
/// Alles bleibt auf dem Gerät; nur das Suchwort für den Ort geht an Apple (Datenblatt).
struct BirthSetupView: View {
    var existing: BirthData? = BirthStore.load()
    let onDone: () -> Void

    @State private var name = ""
    @State private var day = Calendar.current.date(from: DateComponents(year: 1995, month: 6, day: 15)) ?? .now
    @State private var time = Calendar.current.date(from: DateComponents(year: 1995, month: 6, day: 15, hour: 12)) ?? .now
    @State private var timeKnown = true
    @State private var place: PlaceChoice?
    @State private var query = ""
    @State private var results: [PlaceChoice] = []
    @State private var searching = false
    @State private var didLoad = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("birth.name"), text: $name)
                        .textContentType(.givenName)
                } footer: {
                    Text(T("birth.name.footer"))
                }
                Section {
                    DatePicker(T("birth.date"), selection: $day, in: ...Date.now, displayedComponents: .date)
                    Toggle(T("birth.time.known"), isOn: $timeKnown)
                    if timeKnown {
                        DatePicker(T("birth.time"), selection: $time, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    Text(timeKnown ? T("birth.time.footer") : T("birth.time.unknown"))
                }
                Section {
                    if let place {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(place.name)
                                Text(place.timeZoneID).font(.caption).foregroundStyle(Ink.mute)
                            }
                            Spacer()
                            Button(T("birth.place.change")) { self.place = nil }
                        }
                    } else {
                        TextField(T("birth.place.search"), text: $query)
                            .textInputAutocapitalization(.words)
                            .onSubmit { Task { await search() } }
                        if searching { ProgressView() }
                        ForEach(results) { choice in
                            Button {
                                place = choice
                                results = []
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(choice.name).foregroundStyle(Ink.ink)
                                    Text(choice.detail).font(.caption).foregroundStyle(Ink.mute)
                                }
                            }
                        }
                    }
                } header: {
                    Text(T("birth.place"))
                } footer: {
                    Text(T("birth.place.footer"))
                }
                Section {
                    Text(T("birth.note"))
                        .font(.footnote)
                        .foregroundStyle(Ink.mute)
                }
            }
            .navigationTitle(T("birth.title"))
            .safeAreaInset(edge: .bottom) {
                InkButton(title: T("birth.save")) { save() }
                    .disabled(place == nil)
                    .opacity(place == nil ? 0.4 : 1)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                    .background(Ink.sheet.opacity(0.95))
            }
            .onChange(of: query) { _, text in
                guard text.count >= 3 else { results = []; return }
                Task { await search() }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        guard let birth = existing else { return }
        name = birth.name
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: birth.timeZoneID) ?? .gmt
        let c = cal.dateComponents([.year, .month, .day, .hour, .minute], from: birth.instant)
        // Ortszeit des Geburtsorts als Wanduhr-Zeit in der Zeitzone des iPhones zeigen.
        day = Calendar.current.date(from: DateComponents(year: c.year, month: c.month, day: c.day)) ?? day
        time = Calendar.current.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: c.hour, minute: c.minute)) ?? time
        timeKnown = birth.timeKnown
        place = PlaceChoice(name: birth.placeName, detail: "", latitude: birth.latitude, longitude: birth.longitude, timeZoneID: birth.timeZoneID)
    }

    @MainActor private func search() async {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard text.count >= 2 else { return }
        searching = true
        defer { searching = false }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.resultTypes = .address
        guard let response = try? await MKLocalSearch(request: request).start(), text == query.trimmingCharacters(in: .whitespaces) else { return }
        results = response.mapItems.prefix(6).map { item in
            let mark = item.placemark
            let detail = [mark.administrativeArea, mark.country].compactMap { $0 }.joined(separator: ", ")
            return PlaceChoice(name: item.name ?? mark.locality ?? text, detail: detail,
                               latitude: mark.coordinate.latitude, longitude: mark.coordinate.longitude,
                               timeZoneID: item.timeZone?.identifier ?? TimeZone.current.identifier)
        }
    }

    private func save() {
        guard let place else { return }
        let instant = BirthStore.instant(day: day, time: timeKnown ? time : nil, timeZoneID: place.timeZoneID)
        let birth = BirthData(name: name.trimmingCharacters(in: .whitespaces), instant: instant, timeKnown: timeKnown,
                              latitude: place.latitude, longitude: place.longitude, placeName: place.name, timeZoneID: place.timeZoneID)
        BirthStore.save(birth)
        onDone()
    }
}

struct PlaceChoice: Identifiable, Equatable {
    var id: String { "\(name)|\(latitude)|\(longitude)" }
    let name: String
    let detail: String
    let latitude: Double
    let longitude: Double
    let timeZoneID: String
}
