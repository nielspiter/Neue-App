import re
def sub(p,pairs):
    s=open(p,encoding='utf-8').read()
    for a,b in pairs:
        assert s.count(a)==1,(p,s.count(a),a[:70]); s=s.replace(a,b)
    open(p,'w',encoding='utf-8').write(s)
S='Sources/'
sub(S+'Strasse.swift',[('''        let isRunning: Bool = parts.last?.kind == .running
        let ahead: CGFloat = isRunning ? 0.9 : 0.08
''','''        let isRunning: Bool = parts.last?.kind == .running
        // Vor der ersten Fahrt steht das Auto auf dem Anfang der Straße; ein Stück davon ist hinter ihm zu sehen.
        let isFresh: Bool = parts.allSatisfy { $0.kind == nil || $0.kind == .ahead }
        let ahead: CGFloat = isRunning ? 0.9 : (isFresh ? 1.1 : 0.08)
''')])
sub(S+'Logbook.swift',[('''    /// Steht statt einer Adresse nur ein Koordinatenpaar da''','''    /// Pflichtangaben, die schon im Buch stehen, in der Reihenfolge der Startseite. Start und Ziel nennt dort die Strecke, beide
    /// Tachostände stehen in einer Zeile.
    static func present(_ trip: Trip) -> [MissingField] {
        let lacks: [MissingField] = missing(trip)
        let isBusiness: Bool = trip.purpose == .business
        let asked: [MissingField] = isBusiness ? [.reason, .partner, .odoStart, .odoEnd] : [.odoStart, .odoEnd]
        return asked.filter { !lacks.contains($0) }
    }

    /// Steht statt einer Adresse nur ein Koordinatenpaar da''')])
I=S+'Views/InboxView.swift'
sub(I,[
('            Text(state.title).wegTitle()\n','            Text(headline(state)).wegTitle()\n'),
('''        .padding(.bottom, showsRoad && state.kind != .incomplete && state.kind != .first ? 0 : 12)
    }
''','''        .padding(.bottom, showsRoad ? 0 : 12)
    }

    /// Neue Gestaltung: Fehlt nur einer Fahrt genau eine Angabe, steht sie gleich in der Überschrift („Es fehlt: Reisezweck“).
    private func headline(_ state: InboxState) -> String {
        guard showsRoad, state.kind == .incomplete else { return state.title }
        let list: [Trip] = store.incompleteTrips
        guard list.count == 1, let first = list.first, Rules.missing(first).count == 1 else { return state.title }
        return T("trip.missing", missingWords(first))
    }
'''),
('''                case .incomplete: incompletePart
''','''                case .incomplete: if showsRoad { incompleteRoadPart } else { incompletePart }
'''),
('''                case .first: firstPart
''','''                case .first: if showsRoad { firstRoadPart(state.stand) } else { firstPart }
'''),
('''    @ViewBuilder
    private var incompleteList: some View {''','''    /// Neue Gestaltung: die Fahrt als gelbes Stück der Straße; darunter zuerst, was fehlt, dann, was schon im Buch steht.
    @ViewBuilder
    private var incompleteRoadPart: some View {
        let list: [Trip] = store.incompleteTrips
        if let first = list.first {
            incompleteRoad(first)
            VStack(alignment: .leading, spacing: 0) {
                Text(TripText.route(first)).weg(.tripName).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                Text(TripText.when(first)).wegNote()
                VStack(spacing: 0) {
                    ForEach(Rules.missing(first), id: \\.self) { missingRow($0, of: first) }
                    presentRows(first)
                }
                .padding(.top, 8)
                Button(T("editor.title.complete")) { sheet = .complete(first) }
                    .buttonStyle(WegButtonStyle())
                    .padding(.top, 14)
            }
            .wegMargin()
            .padding(.top, 4)
            .padding(.bottom, 20)
            ForEach(list.dropFirst()) { incompleteRow($0) }
        }
    }

    @ViewBuilder
    private func incompleteRoad(_ trip: Trip) -> some View {
        let all: [RoadStep] = Rules.road(store.roadTrips, readings: store.readings, vehicleID: trip.vehicleID)
        let place: Int? = all.firstIndex { step in
            if case .trip(let other) = step { return other.id == trip.id }
            return false
        }
        if let place {
            let window: Range<Int> = Rules.roadWindow(count: all.count, anchor: place)
            let own: Int = place - window.lowerBound
            StrassenBild(steps: Array(all[window]), anchor: own, selected: own, startsBook: window.lowerBound == 0,
                         hasCar: window.upperBound == all.count, asks: true,
                         start: StrassenOrt(place: trip.from, stand: trip.odoStart), end: StrassenOrt(place: trip.to, stand: trip.odoEnd)) { step in
                if case .trip(let other) = step, other.purpose != nil, !Rules.missing(other).isEmpty {
                    sheet = .complete(other)
                } else {
                    opening(step)?()
                }
            }
        } else {
            RoadStrip(trip, in: store.roadTrips, readings: store.readings).padding(.vertical, 12)
        }
    }

    private func missingRow(_ field: MissingField, of trip: Trip) -> some View {
        Button { sheet = .complete(trip) } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous).fill(W.ac2)
                        .frame(width: 20, height: 20)
                        .accessibilityHidden(true)
                    Text(T(field.titleKey)).weg(.bodyStrong).foregroundStyle(W.fg)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    MissTag()
                }
                .frame(minHeight: 46)
                WegRule()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("trip.missing", T(field.titleKey)))
    }

    /// Was schon eingetragen ist, mit Haken. Sind beide Tachostände da, stehen sie in einer Zeile.
    @ViewBuilder
    private func presentRows(_ trip: Trip) -> some View {
        let fields: [MissingField] = Rules.present(trip)
        if fields.contains(.reason) { presentRow(T("field.reason"), trip.reason.trimmed) }
        if fields.contains(.partner) { presentRow(T("field.partner"), trip.partner.trimmed) }
        if let start = trip.odoStart, let end = trip.odoEnd {
            presentRow(T("incomplete.odo"), T("range", start.odo, end.odo))
        } else if let start = trip.odoStart {
            presentRow(T("field.odoStart"), start.odo)
        } else if let end = trip.odoEnd {
            presentRow(T("field.odoEnd"), end.odo)
        }
    }

    private func presentRow(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark")
                    .font(.system(.footnote, weight: .bold))
                    .foregroundStyle(W.acText)
                    .frame(width: 20)
                    .accessibilityHidden(true)
                Text(title).weg(.body).foregroundStyle(W.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(value).weg(.note).foregroundStyle(W.mute)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .frame(minHeight: 46)
            WegRule()
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var incompleteList: some View {'''),
('''    private func legend(_ kind: RoadKind?, _ text: String) -> some View {''','''    /// Neue Gestaltung vor der ersten Fahrt: das Auto auf der freien Straße, groß der Stand, mit dem das Buch beginnt, der Knopf und in
    /// drei Schritten, was danach kommt.
    private func firstRoadPart(_ known: Double?) -> some View {
        let height: CGFloat = max(StrassenBild.height - 24, 190)
        return VStack(alignment: .leading, spacing: 0) {
            StrassenBild(steps: [], anchor: 0, startsBook: true, height: height) { _ in }
                .accessibilityHidden(true)
                // Links unten ist hier keine Straße: Sie beginnt erst rechts, wo das Auto steht.
                .overlay(alignment: .bottomLeading) {
                    if let stand = known { firstStand(stand) }
                }
            VStack(alignment: .leading, spacing: 0) {
                Button(T("plus.record")) { sheet = .record }
                    .buttonStyle(WegButtonStyle())
                    .padding(.top, isTight ? 4 : 12)
                    .padding(.bottom, isTight ? 8 : 18)
                firstStep(1, T("first.step.start", T("plus.record")))
                firstStep(2, T("first.step.arrive"))
                firstStep(3, T("first.step.sort"))
                WegRule().padding(.top, isTight ? 6 : 12)
                WegRow(T("plus.manual")) { sheet = .newTrip }
            }
            .wegMargin()
        }
    }

    private func firstStand(_ stand: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("first.begins")).weg(.note).foregroundStyle(W.mute)
            Text(T("report.km", stand.odo)).weg(isTight ? .screenTitle : .price).foregroundStyle(W.fg)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .frame(maxWidth: UIScreen.main.bounds.width * 0.62, alignment: .leading)
        .accessibilityElement(children: .combine)
        .padding(.leading, W.margin)
        .padding(.bottom, isTight ? 4 : 12)
    }

    private func firstStep(_ number: Int, _ text: String) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: String(number)).weg(.noteStrong).foregroundStyle(W.acText)
                .frame(minWidth: 28, minHeight: 28)
                .background(W.soft, in: Circle())
            Text(text).weg(.body).foregroundStyle(W.fg)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: isTight ? 34 : 42, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func legend(_ kind: RoadKind?, _ text: String) -> some View {'''),
])
sub(S+'Views/RootView.swift',[('''        case "running": store.startRecording(''','''        case "lacking":
            // Eine eingeordnete Fahrt, der nur der Reisezweck fehlt (mit `-shotAllDone YES`), ohne Blatt darüber.
            store.add(DemoData.errand(store, purpose: .business))
        case "running": store.startRecording(''')])
sub('werkzeuge/texte.py',[('"draft.title": [','''"road.last": ["Letzte %ld Fahrten", @@],
"road.last.one": ["Letzte Fahrt", @@],
"first.begins": ["Ihr Buch beginnt bei", "Your logbook starts at", "Votre carnet commence à", "Tu libro empieza en", "Il tuo registro parte da", "O seu livro começa em", "Je logboek begint bij", "Ewidencja zaczyna się od"],
"first.step.start": ["Beim Losfahren auf „%@“ tippen", "Tap “%@” when you set off", "Au départ, touchez « %@ »", "Al salir, toca «%@»", "Alla partenza tocca “%@”", "Ao partir, toque em “%@”", "Tik bij vertrek op ‘%@’", "Ruszając, stuknij „%@”"],
"first.step.arrive": ["Beim Ankommen Tacho und Ziel eintragen", "On arrival, enter odometer and destination", "À l’arrivée, indiquez compteur et destination", "Al llegar, anota los km y el destino", "All’arrivo inserisci km e destinazione", "Ao chegar, registe os km e o destino", "Vul bij aankomst km-stand en bestemming in", "Po dojechaniu wpisz licznik i cel"],
"first.step.sort": ["Fahrt innerhalb von 7 Tagen einordnen", "Sort the trip within 7 days", "Classez le trajet sous 7 jours", "Clasifica el viaje en 7 días", "Ordina il viaggio entro 7 giorni", "Classifique a viagem em 7 dias", "Deel de rit binnen 7 dagen in", "Przypisz przejazd w ciągu 7 dni"],
"incomplete.odo": ["Tacho", "Odometer", "Compteur", "Cuentakilómetros", "Contachilometri", "Conta-quilómetros", "Kilometerstand", "Licznik"],
"draft.title": [''')])
p='werkzeuge/texte.py';s=open(p,encoding='utf-8').read()
for k in('road.last','road.last.one'):
    v=[re.search('^"'+re.escape(k)+'" = "(.*)";$',open(f'Resources/{l}.lproj/Localizable.strings',encoding='utf-8').read(),re.M).group(1) for l in 'en fr es it pt nl pl'.split()]
    s=s.replace('@@',', '.join('"%s"'%x for x in v),1)
open(p,'w',encoding='utf-8').write(s)
