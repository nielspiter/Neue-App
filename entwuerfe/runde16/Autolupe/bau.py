import re
def sub(p,pairs):
    s=open(p,encoding='utf-8').read()
    for a,b in pairs:
        assert s.count(a)==1,(p,s.count(a),a[:70]); s=s.replace(a,b)
    open(p,'w',encoding='utf-8').write(s)
V='Sources/Views/'
sub(V+'WalkBoard.swift',[
('''    var notice: CGFloat = 0
    let photo:''','''    var notice: CGFloat = 0
    /// Vor dem Rundgang: Die Zeichnungen sind kräftig, denn sie zeigen, was fotografiert wird.
    var isPreview = false
    let photo:'''),
('size: size, isFocus: station == focus)','size: size, isFocus: station == focus, isPreview: isPreview)'),
('    var isFocus = false\n','    var isFocus = false\n    var isPreview = false\n'),
('.opacity(tile.mark == .open ? 0.55 : 1)','.opacity(tile.mark == .open && !isPreview ? 0.55 : 1)')])
sub(V+'GarageView.swift',[
('''    @Environment(\\.dynamicTypeSize) private var typeSize
''','''    @Environment(CoreServices.self) private var core
    @Environment(\\.dynamicTypeSize) private var typeSize
'''),
('''            boldFile(car, inspection)
        } else {
''','''            boldFile(car, inspection)
        } else if isBold {
            boldStart(car)
        } else {
'''),
('''    /// Ein Fund steht im Bericht erklärt; jede andere''','''    /// Vor dem ersten Foto: die zwölf Stellen als Tafel, der Knopf, dann alles Weitere. Antippen beginnt den Rundgang an dieser Station.
    /// Ein unklares Foto aus einem angefangenen Rundgang bleibt auf seiner Kachel zu sehen.
    @ViewBuilder
    private func boldStart(_ car: Car) -> some View {
        let begun: Inspection? = store.latestInspection(for: car.id)
        WalkBoard(inspection: begun ?? Inspection(carID: car.id, started: .now), paint: car.paint, form: car.form, items: [], isPreview: true,
                  photo: { station in begun.flatMap { boardPhoto(station, $0) } }, onTap: { openWalk(car.id, $0.station) })
            .padding(.top, 12)
        mainButton(car, nil).padding(.top, 14)
        links(car, nil).padding(.top, 4)
    }

    /// Ein Fund steht im Bericht erklärt; jede andere'''),
('''            Text(T("garage.empty.text")).font(.body)''','''            Text(T(isBold && isFirstFree ? "garage.empty.free" : "garage.empty.text")).font(.body)'''),
('''            CarPicture(paint: nil, height: 330)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
            if !isLarge { startButton.padding(.top, 22) }
''','''            if isBold {
                // Die zwölf Stellen, die gleich fotografiert werden; jede Kachel beginnt wie der Knopf mit den Angaben zum Auto.
                WalkBoard(inspection: Inspection(carID: UUID(), started: .now), paint: nil, form: .compact, items: [], isPreview: true,
                          photo: { _ in nil }, onTap: { _ in sheet = .newInspection })
                    .padding(.top, 12)
                startButton.padding(.top, 14)
            } else {
                CarPicture(paint: nil, height: 330)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
                if !isLarge { startButton.padding(.top, 22) }
            }
'''),
('''    private var startButton: some View {''','''    /// „Die erste Besichtigung ist gratis“ steht nur da, solange es stimmt und noch kein Abo läuft.
    private var isFirstFree: Bool { !store.freeInspectionUsed && !core.purchases.hasAccess }

    private var startButton: some View {'''),
])
sub(V+'StationResultView.swift',[
('''    @Environment(\\.dynamicTypeSize) private var typeSize
    let scan''','''    @Environment(\\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let scan'''),
('''    private var output: StationAnalysis { scan.isDemo ? .sample(for: station) : scan.output }
''','''    private var output: StationAnalysis {
        #if DEBUG
        // Nur für Bildschirmfotos (`-shotUnclear YES`): Das Foto reicht nicht.
        if scan.isDemo, UserDefaults.standard.bool(forKey: "shotUnclear") { return StationAnalysis(retakeTip: T("demo.unclear")) }
        #endif
        return scan.isDemo ? .sample(for: station) : scan.output
    }
'''),
('''    private var isLarge: Bool { typeSize.isAccessibilitySize }
''','''    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung, wenn das Foto nicht reicht: neben dem eigenen Foto steht, wie es aussehen soll.
    private var showsGuide: Bool { LookVariant.shown(lookRaw) == .bold && output.isInconclusive }
    /// So breit ist die Karte „So soll das Foto aussehen“, und so weit hängt sie unter das Foto.
    private var guideWidth: CGFloat { min(196, UIScreen.main.bounds.width * 0.46) }
    private static let hang: CGFloat = 44
'''),
('''                photos
                SaveNotice()
''','''                photos
                    .overlay(alignment: .bottomTrailing) { if showsGuide, !isLarge { guideCard } }
                    .overlay(alignment: .bottomLeading) { if showsGuide, !isLarge, scan.images.count > 1 { pageDots } }
                    // Die Karte liegt über dem Text darunter.
                    .zIndex(1)
                if !showsGuide { SaveNotice() }
'''),
('''                    } else {
                        withoutFinding
                    }
''','''                    } else if showsGuide {
                        unclearWords
                    } else {
                        withoutFinding
                    }
'''),
('''                    if isLarge { buttons.padding(.top, 20) }
''','''                    if isLarge {
                        buttons.padding(.top, 20)
                        if showsGuide { largeGuide.padding(.top, 24) }
                    }
'''),
('''indexDisplayMode: scan.images.count > 1 ? .always''','''indexDisplayMode: scan.images.count > 1 && (isLarge || !showsGuide) ? .always'''),
('''    // MARK: Reifen, Kilometer, Warnleuchten
''','''    // MARK: Foto reicht nicht (neue Gestaltung)

    /// Die Zeichnung der Station in der Lackfarbe des Autos, wie vor dem Fotografieren.
    private var guideSketch: some View {
        let car: Car? = inspection.flatMap { store.car($0.carID) }
        return StationSketch(station: station, paint: car?.paint, form: car?.form ?? .compact)
            .background(Lupe.soft)
            .clipped()
    }

    private var guideCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            guideSketch.frame(height: guideWidth * 0.66)
            Text(T("walk.guide")).lupe(.noteStrong).foregroundStyle(Lupe.fg)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        .frame(width: guideWidth, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .background(Lupe.bg)
        .clipShape(RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous).strokeBorder(Lupe.btn, lineWidth: 3) }
        .shadow(color: .black.opacity(0.18), radius: 9, y: 5)
        .accessibilityElement(children: .combine)
        // Der untere Rand der Karte liegt tiefer als der des Fotos.
        .alignmentGuide(.bottom) { $0[.bottom] - Self.hang }
        .padding(.trailing, Lupe.margin)
        // Zum Blättern wischt man auch über die Karte.
        .allowsHitTesting(false)
    }

    /// Mehrere Fotos: Die Punkte stehen links, in der Mitte läge die Karte darauf.
    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(scan.images.indices, id: \\.self) { index in
                Circle().fill(Color.white.opacity(index == page ? 1 : 0.45)).frame(width: 7, height: 7)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.62), in: Capsule())
        .padding(.leading, Lupe.margin)
        .padding(.bottom, 12)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var largeGuide: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("walk.guide")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            guideSketch.frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
        }
        .accessibilityElement(children: .combine)
    }

    /// Was fehlt und was zu tun ist; danach, wie die Station bis dahin gilt.
    private var unclearWords: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("report.station", station.number) + " · " + station.title).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                // Rechts daneben hängt die Karte; die Überschrift beginnt erst darunter.
                .frame(maxWidth: .infinity, minHeight: isLarge ? nil : Self.hang - 8, alignment: .topLeading)
                .padding(.trailing, isLarge ? 0 : guideWidth + 12)
            TitleText(text: T("result.verdict.unclear"), size: 28).padding(.top, isLarge ? 2 : 6)
            Text(output.retakeTip).font(.body.weight(.semibold)).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Text(T(inspection?.record(station).done == true ? "result.kept" : "result.notChecked")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            SaveNotice().padding(.horizontal, -Lupe.margin)
        }
    }

    // MARK: Reifen, Kilometer, Warnleuchten
'''),
])
X={'result.notChecked':["Diese Station gilt noch nicht als geprüft.","This station does not count as checked yet.","Ce poste ne compte pas encore comme vérifié.","Este punto aún no cuenta como revisado.","Questo punto non risulta ancora controllato.","Este ponto ainda não conta como verificado.","Dit punt geldt nog niet als gecontroleerd.","Ten punkt nie jest jeszcze uznany za sprawdzony."],
'demo.unclear':["Geh zwei Schritte zurück, bis der ganze Kotflügel im Bild ist.","Take two steps back until the whole wing is in the picture.","Reculez de deux pas, jusqu'à voir toute l'aile sur la photo.","Da dos pasos atrás hasta que se vea toda la aleta.","Fai due passi indietro, finché si vede tutto il parafango.","Dê dois passos atrás, até se ver todo o guarda-lamas.","Zet twee stappen terug, tot het hele spatbord in beeld is.","Cofnij się o dwa kroki, aż będzie widać cały błotnik."],
'garage.empty.free':["12 Stationen, etwa 10 Minuten. Die erste Besichtigung ist gratis.","12 stations, about 10 minutes. The first inspection is free.","12 postes, environ 10 minutes. La première inspection est gratuite.","12 puntos, unos 10 minutos. La primera inspección es gratis.","12 punti, circa 10 minuti. La prima ispezione è gratis.","12 pontos, cerca de 10 minutos. A primeira inspeção é grátis.","12 punten, ongeveer 10 minuten. De eerste keuring is gratis.","12 punktów, około 10 minut. Pierwsze oględziny są za darmo."]}
after={'result.notChecked':'result.kept','demo.unclear':'demo.note','garage.empty.free':'garage.empty.text'}
for i,l in enumerate('de en fr es it pt nl pl'.split()):
    p=f'Resources/{l}.lproj/Localizable.strings';s=open(p,encoding='utf-8').read()
    for k,v in X.items():
        s,n=re.subn('^("'+re.escape(after[k])+'" = .*)$',lambda m:m[1]+f'\n"{k}" = "{v[i]}";',s,flags=re.M);assert n==1,(l,k)
    open(p,'w',encoding='utf-8').write(s)
sub('Tests/LookVariantTests.swift',[('''    func testDismissedFindingIsNotNamed() {''','''    /// Vor dem ersten Foto: Die Tafel beginnt vorn, alle anderen Stellen sind offen; sie hat keine große Kachel.
    func testBoardBeforeTheFirstPhoto() {
        let inspection = Inspection(carID: UUID(), started: fixedNow)
        XCTAssertEqual(mark(.front, inspection), .next)
        for station in StationID.allCases where station != .front {
            XCTAssertEqual(mark(station, inspection), .open, station.rawValue)
        }
        XCTAssertNil(StationTile.focus(in: inspection))
        XCTAssertFalse(inspection.isComplete)
        XCTAssertTrue(inspection.driveStops.isEmpty)
    }

    /// „Diese Station gilt noch nicht als geprüft“ stimmt: Ein unklares Foto hakt nichts ab und verbraucht die Gratis-Besichtigung nicht.
    func testUnclearPhotoLeavesTheStationOpen() throws {
        let store = store()
        let car = store.addCar(Car(name: "Golf"))
        let id = store.newInspection(for: car.id, now: fixedNow).id
        let unclear = StationAnalysis(retakeTip: "Näher heran.")
        XCTAssertTrue(unclear.isInconclusive)
        store.apply(unclear, station: .fenderFR, images: [], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        let inspection = try XCTUnwrap(store.inspection(id))
        XCTAssertFalse(inspection.record(.fenderFR).done)
        XCTAssertNotEqual(mark(.fenderFR, inspection), .clear)
        XCTAssertFalse(store.freeInspectionUsed)
    }

    func testDismissedFindingIsNotNamed() {''')])
G=' -UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL';B=' -lookVariant bold'
E='-shotStage 2 -startTab garage';U='-shotStage 2 -seedDemo YES -shotScan YES -shotUnclear YES'
sub('screenshots.txt',[('00b-leere-berichte',f'00n-leere-garage-neu {E}{B}\n00n-leere-garage-neu-gross {E}{B}{G}\ndark\n00n-leere-garage-neu-dunkel {E}{B}\nlight\n00b-leere-berichte'),
('10n-profil-unten-neu',f'04c-foto-unklar {U}\n04cn-foto-unklar-neu {U}{B}\n04cn-foto-unklar-neu-gross {U}{B}{G}\n10n-profil-unten-neu'),
('d3-rundgang-dunkel',f'd4cn-foto-unklar-neu-dunkel {U}{B}\nd3-rundgang-dunkel')])
sub('APP.md',[('Ohne Rundgang und bei sehr großer Schrift gilt der bisherige Aufbau.','''Vor dem ersten Foto (leere Garage, Auto ohne Rundgang) zeigt dieselbe Tafel die zwölf Stellen in kräftigen Zeichnungen, Station 1 in Grün; „gratis“ steht nur da, solange es stimmt.
Reicht ein Foto nicht, liegt neben dem eigenen Foto die Zeichnung „So soll das Foto aussehen“, darunter der Tipp und dass die Station noch nicht als geprüft gilt.
Bei sehr großer Schrift gilt in der Garage der bisherige Aufbau, beim unklaren Foto steht die Zeichnung unter den Knöpfen.''')])
