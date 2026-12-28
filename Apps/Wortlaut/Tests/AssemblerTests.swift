import XCTest
@testable import Wortlaut

final class AssemblerTests: XCTestCase {
    private func words(_ text: String, from start: Double, step: Double = 0.4) -> [Word] {
        text.split(separator: " ").enumerated().map { index, part in
            Word(text: String(part), start: start + Double(index) * step, end: start + Double(index) * step + 0.3)
        }
    }

    private func text(_ assembler: TranscriptAssembler) -> String { assembler.segments.map(\.text).joined(separator: " ") }

    // P3: zehn Wörter, dann zwei neue ohne Endergebnis → zwölf Wörter.
    func testRestartWithoutFinalKeepsEarlierWords() {
        var assembler = TranscriptAssembler()
        assembler.beginTask()
        assembler.update(words("eins zwei drei vier fünf sechs sieben acht neun zehn", from: 0), now: 4)
        assembler.update(words("elf zwölf", from: 8), now: 9)
        assembler.commitPending()
        XCTAssertEqual(text(assembler), "eins zwei drei vier fünf sechs sieben acht neun zehn elf zwölf")
    }

    func testRestartWithoutTimesKeepsEarlierWords() {
        var assembler = TranscriptAssembler()
        func untimed(_ text: String) -> [Word] { text.split(separator: " ").map { Word(text: String($0), start: 0, end: 0) } }
        assembler.beginTask()
        assembler.update(untimed("eins zwei drei vier fünf sechs sieben acht neun zehn"), now: 4)
        assembler.update(untimed("elf zwölf"), now: 9)
        assembler.commitPending()
        let result = assembler.segments
        XCTAssertEqual(result.map(\.text).joined(separator: " ").split(separator: " ").count, 12)
        // Das neue Stück trägt die Zeit, zu der es eintraf.
        XCTAssertGreaterThan(result.last?.end ?? 0, 8)
    }

    func testLateCompleteResultIsNotDoubled() {
        var assembler = TranscriptAssembler()
        assembler.beginTask()
        assembler.update(words("eins zwei drei vier fünf sechs", from: 0), now: 3)
        assembler.update(words("sieben acht", from: 8), now: 9)
        assembler.update(words("eins zwei drei vier fünf sechs", from: 0) + words("sieben acht neun", from: 8), now: 10)
        assembler.commitPending()
        XCTAssertEqual(text(assembler), "eins zwei drei vier fünf sechs sieben acht neun")
    }

    func testCorrectionReplacesInsteadOfAdding() {
        var assembler = TranscriptAssembler()
        assembler.beginTask()
        assembler.update(words("Guten Morgen Frau Weber wie geht", from: 0), now: 3)
        assembler.update(words("Guten Morgen Frau", from: 0), now: 3.1)
        assembler.update(words("Guten Morgen Frau Weber wie geht es", from: 0), now: 3.5)
        assembler.commitPending()
        XCTAssertEqual(text(assembler), "Guten Morgen Frau Weber wie geht es")
    }

    func testSameParagraphsAsFullRebuild() {
        let first = words("a b c d e", from: 0), second = words("f g h", from: 6), third = words((0..<160).map { "w\($0)" }.joined(separator: " "), from: 8)
        var assembler = TranscriptAssembler()
        for part in [first, second, third] {
            assembler.beginTask()
            assembler.update(part, now: 0)
        }
        assembler.commitPending()
        let expected = Paragraphs.build(first + second + third)
        XCTAssertEqual(assembler.segments.map(\.text), expected.map(\.text))
        XCTAssertEqual(assembler.segments.map(\.start), expected.map(\.start))
        XCTAssertEqual(Set(assembler.segments.map(\.id)).count, expected.count)
    }

    // P7: 20.000 Wörter, jede weitere Meldung unter 5 ms.
    func testStaysFastAfterTwentyThousandWords() {
        var assembler = TranscriptAssembler()
        for block in 0..<200 {
            assembler.beginTask()
            assembler.update(words((0..<100).map { "wort\($0)" }.joined(separator: " "), from: Double(block) * 60), now: 0)
        }
        assembler.commitPending()
        XCTAssertEqual(assembler.segments.reduce(0) { $0 + $1.text.split(separator: " ").count }, 20_000)
        let partial = words("noch ein Satz der gerade entsteht", from: 12_100)
        let rounds = 200
        let begin = Date.now
        for _ in 0..<rounds {
            assembler.update(partial, now: 12_103)
            _ = assembler.segments
            _ = assembler.liveText
        }
        let perCall = Date.now.timeIntervalSince(begin) / Double(rounds)
        XCTAssertLessThan(perCall, 0.005)
    }

    func testMarksFindParagraphOrNearest() {
        let segments = [Segment(start: 0, end: 5, text: "a"), Segment(start: 10, end: 15, text: "b"), Segment(start: 40, end: 45, text: "c")]
        XCTAssertEqual(Marks.apply([12, 20], to: segments).map(\.marked), [false, true, false])
        XCTAssertEqual(Marks.apply([39], to: segments).map(\.marked), [false, false, true])
        XCTAssertTrue(Marks.apply([3], to: []).isEmpty)
    }

    // P8: Namen für alle unbenannten danach.
    func testSpeakerScopes() {
        let segments = [Segment(start: 0, end: 1, text: "a"), Segment(start: 1, end: 2, text: "b", speaker: "Ich"),
                        Segment(start: 2, end: 3, text: "c"), Segment(start: 3, end: 4, text: "d", speaker: "Ich")]
        XCTAssertEqual(SpeakerScope.assign("Frau Berger", to: segments[0].id, scope: .unnamedAfter, in: segments).map(\.speaker),
                       ["Frau Berger", "Ich", "Frau Berger", "Ich"])
        XCTAssertEqual(SpeakerScope.assign("Max", to: segments[1].id, scope: .sameName, in: segments).map(\.speaker), [nil, "Max", nil, "Max"])
        XCTAssertEqual(SpeakerScope.assign("Max", to: segments[2].id, scope: .one, in: segments).map(\.speaker), [nil, "Ich", "Max", "Ich"])
        // Das Angebot nach dem ersten Namen nennt genau die Absätze, die es ändern würde.
        XCTAssertEqual(SpeakerScope.others(of: segments[0].id, scope: .unnamedAfter, in: segments), 1)
        XCTAssertEqual(SpeakerScope.others(of: segments[1].id, scope: .sameName, in: segments), 1)
        XCTAssertEqual(SpeakerScope.others(of: segments[0].id, scope: .sameName, in: segments), 0)
        XCTAssertEqual(SpeakerScope.others(of: segments[2].id, scope: .one, in: segments), 0)
    }

    // Zwei Personen: ab einer Stelle im Wechsel; vergebene Namen bleiben und geben den Takt vor.
    func testAlternatingNames() throws {
        func list(_ names: [String?]) -> [Segment] {
            names.enumerated().map { Segment(start: Double($0.offset), end: Double($0.offset) + 1, text: "a", speaker: $0.element) }
        }
        let two = list(["A", "B", nil, nil, "A", nil, nil])
        XCTAssertEqual(SpeakerScope.alternating(from: two[2].id, in: two)?.map(\.speaker), ["A", "B", "A", "B", "A", "B", "A"])
        XCTAssertEqual(SpeakerScope.alternating(from: two[5].id, in: two)?.map(\.speaker), ["A", "B", nil, nil, "A", "B", "A"])
        XCTAssertNil(SpeakerScope.alternating(from: two[1].id, in: two), "Der Absatz hat schon einen Namen")
        let one = list(["A", nil, nil]), three = list(["A", "B", "C", nil]), late = list([nil, "A", "B"])
        XCTAssertNil(SpeakerScope.alternating(from: one[1].id, in: one))
        XCTAssertNil(SpeakerScope.alternating(from: three[3].id, in: three))
        XCTAssertNil(SpeakerScope.alternating(from: late[0].id, in: late), "Davor spricht niemand mit Namen")
    }

    // Ein ausgelassener Wechsel verschiebt den Rest: Nach der Korrektur tauschen nur die ungeprüften Absätze dahinter.
    func testSwappingTheRestAfterACorrection() throws {
        func list(_ names: [String?]) -> [Segment] {
            names.enumerated().map { Segment(start: Double($0.offset), end: Double($0.offset) + 1, text: "a", speaker: $0.element) }
        }
        // Wirklich gesprochen haben A B B A B A; vorgeschlagen war ab dem dritten A B A B, der dritte ist schon berichtigt.
        let talk = list(["A", "B", "B", "B", "A", "B"])
        let open = Set(talk[3...].map(\.id))
        let swapped = try XCTUnwrap(SpeakerScope.swapped(after: talk[2].id, among: open, in: talk))
        XCTAssertEqual(swapped.map(\.speaker), ["A", "B", "B", "A", "B", "A"])
        XCTAssertEqual(SpeakerScope.swapped(after: talk[2].id, among: open, in: swapped), talk, "Zweimal tauschen ist wie nie")
        XCTAssertEqual(SpeakerScope.swapped(after: talk[2].id, among: [talk[4].id], in: talk)?.map(\.speaker), ["A", "B", "B", "B", "B", "B"],
                       "Geprüfte Namen bleiben stehen")
        XCTAssertNil(SpeakerScope.swapped(after: talk[5].id, among: open, in: talk), "Dahinter kommt nichts mehr")
        XCTAssertNil(SpeakerScope.swapped(after: talk[0].id, among: [], in: talk))
        let three = list(["A", "B", "C", "A"])
        XCTAssertNil(SpeakerScope.swapped(after: three[0].id, among: Set(three.map(\.id)), in: three))
    }

    // Wischen über den Streifen: Schon benannte Absätze werden nicht nebenbei überschrieben.
    func testSwipedParagraphs() {
        let segments = [Segment(start: 0, end: 10, text: "a", speaker: "A"), Segment(start: 11, end: 20, text: "b"),
                        Segment(start: 21, end: 30, text: "c"), Segment(start: 31, end: 40, text: "d", speaker: "B")]
        let ids = SpeakerScope.touched(from: 25, to: 5, in: segments)
        XCTAssertEqual(ids, [segments[1].id, segments[2].id])
        XCTAssertEqual(SpeakerScope.assign("C", to: ids, in: segments).map(\.speaker), ["A", "C", "C", "B"])
        XCTAssertEqual(SpeakerScope.touched(from: 32, to: 39, in: segments), [segments[3].id], "Nur Benannte: eine Korrektur")
        XCTAssertTrue(SpeakerScope.touched(from: 50, to: 60, in: segments).isEmpty)
    }

    // P8: Untertitel höchstens 84 Zeichen und 7 Sekunden, ohne Textverlust.
    func testSubtitlesAreShort() {
        let sentence = "Wir treffen uns am Donnerstag um neun Uhr im großen Saal und gehen die Liste gemeinsam durch."
        let segment = Segment(start: 100, end: 160, text: Array(repeating: sentence, count: 4).joined(separator: " "), speaker: "Dr. Brandt")
        let captions = Exporter.captions(for: segment, options: ExportOptions(speakers: true, timestamps: false))
        XCTAssertGreaterThan(captions.count, 4)
        for caption in captions {
            XCTAssertLessThanOrEqual(caption.text.count, 84)
            XCTAssertLessThanOrEqual(caption.end - caption.start, 7.001)
        }
        XCTAssertEqual(captions.first?.start, 100)
        XCTAssertLessThanOrEqual(captions.last?.end ?? 999, 160.001)
        XCTAssertEqual(zip(captions, captions.dropFirst()).filter { $0.end > $1.start + 0.001 }.count, 0)
        XCTAssertEqual(captions.map(\.text).joined(separator: " "), "Dr. Brandt: " + segment.text)
    }

    func testSearchFindsSpeakerAndKeepsWholeWords() {
        let long = "Guten Morgen zusammen, wir sprechen heute über die Blutwerte und danach über die Ernährung in den nächsten Wochen."
        let source = TranscriptSearch.Source(id: UUID(), title: "Termin", segments: [
            Segment(start: 0, end: 5, text: long), Segment(start: 9, end: 12, text: "Ja, gern.", speaker: "Frau Köhler")])
        let named = TranscriptSearch.run("köhler", in: [source])
        XCTAssertEqual(named.map(\.time), [9])
        let hit = TranscriptSearch.run("Blutwerte", in: [source])[0].snippet
        let allowed = Set(long.split(separator: " ").map(String.init) + ["…"])
        XCTAssertTrue(hit.split(separator: " ").allSatisfy { allowed.contains(String($0)) }, hit)
    }

    // D3: das Gesprächsband ist maßstäblich.
    func testBandIsToScale() {
        let segments = [Segment(start: 0, end: 50, text: "a", speaker: "Dr. Brandt"), Segment(start: 50, end: 75, text: "b", speaker: "Ich", marked: true),
                        Segment(start: 90, end: 100, text: "c", speaker: "Dr. Brandt")]
        let band = Band.make(segments: segments, duration: 100)
        XCTAssertEqual(band.runs(fields: 20), [Band.Run(from: 0, to: 10, voice: .first), Band.Run(from: 10, to: 15, voice: .me),
                                               Band.Run(from: 18, to: 20, voice: .first)])
        XCTAssertEqual(band.marks, [50])
    }
}

final class SummaryTests: XCTestCase {
    /// Merkt sich, was das Modell zu lesen bekam.
    private final class Log: @unchecked Sendable {
        private let lock = NSLock()
        private var stored: [(instructions: String, text: String)] = []
        var all: [(instructions: String, text: String)] { lock.withLock { stored } }
        func add(_ instructions: String, _ text: String) { lock.withLock { stored.append((instructions, text)) } }
    }

    // P5: Ein Punkt aus Minute 50 kommt an.
    func testLateFactReachesTheSummary() async throws {
        var paragraphs = Array(repeating: "Wir sprechen lange über viele verschiedene Dinge und kommen langsam voran.", count: 700)
        paragraphs[620] = "Der Vertrag endet am dritten März."
        let log = Log()
        let result = try await OnDeviceSummary.summarize(paragraphs, languageCode: "de-DE", ask: { instructions, text in
            log.add(instructions, text)
            return text.contains("dritten März") ? "• Vertrag endet am dritten März" : "• Allgemeines"
        })
        XCTAssertTrue(result.contains("dritten März"))
        XCTAssertGreaterThan(log.all.count, 8)
        XCTAssertTrue(log.all.allSatisfy { $0.text.count <= OnDeviceSummary.sectionLength })
        XCTAssertTrue(log.all.allSatisfy { $0.instructions.contains("German") })
    }

    func testSummaryLines() {
        XCTAssertEqual(SummaryLine.parse("• Eisen niedrig\n- Bei Schwindel anrufen\n\nTODO: Termin"), [
            SummaryLine(text: "Eisen niedrig", isTask: false), SummaryLine(text: "Bei Schwindel anrufen", isTask: false),
            SummaryLine(text: "Termin", isTask: true)])
        // Aufzählung, Nummer und Überschrift werden abgestreift, eine Zahl im Text nicht.
        XCTAssertEqual(SummaryLine.parse("1. Eisen niedrig\n2) Termin im März\n•Kaffee später\n-5 Grad").map(\.text),
                       ["Eisen niedrig", "Termin im März", "Kaffee später", "-5 Grad"])
        XCTAssertEqual(SummaryLine.parse("• 3. Mai Kontrolle\n12. Juni Urlaub").map(\.text), ["3. Mai Kontrolle", "12. Juni Urlaub"])
        XCTAssertEqual(SummaryLine.parse("## Aufgaben\nAufgaben:\n• Aufgaben:\n#").count, 0)
    }

    /// Nur „TODO:“ macht eine Aufgabe, in jeder Sprache; nie die Form einer Zeile.
    func testOnlyTheSignMakesATask() {
        let noTasks: [String: [String]] = [
            "de": ["1. Eisen niedrig", "•Eisen niedrig", "Das Gespräch drehte sich um Blutwerte.", "## Aufgaben", "Keine Aufgaben vereinbart.", "Aufgabe: Termin", "TODO: keine"],
            "en": ["1. Iron is low", "•Iron is low", "The conversation was about blood results.", "## Tasks", "No tasks were agreed.", "To do: call", "TODO: none"],
            "fr": ["1. Fer bas", "•Fer bas", "La conversation portait sur le sang.", "## Tâches", "Aucune tâche convenue.", "À faire : appeler", "TODO: aucune"],
            "es": ["1. Hierro bajo", "•Hierro bajo", "La conversación trató de la sangre.", "## Tareas", "Ninguna tarea acordada.", "Todo: está bien", "TODO: ninguna"],
            "it": ["1. Ferro basso", "•Ferro basso", "Si è parlato degli esami.", "## Attività", "Nessuna attività concordata.", "Da fare: chiamare", "TODO: nessuna"],
            "pt": ["1. Ferro baixo", "•Ferro baixo", "A conversa foi sobre análises.", "## Tarefas", "Nenhuma tarefa combinada.", "Todo: o resultado é bom", "TODO: nenhuma"],
            "nl": ["1. IJzer laag", "•IJzer laag", "Het gesprek ging over bloedwaarden.", "## Taken", "Geen taken afgesproken.", "Te doen: bellen", "TODO: geen"],
            "pl": ["1. Niskie żelazo", "•Niskie żelazo", "Rozmowa dotyczyła wyników krwi.", "## Zadania", "Brak ustalonych zadań.", "Do zrobienia: zadzwonić", "TODO: brak"]
        ]
        XCTAssertEqual(Set(noTasks.keys), Set(AppLanguageChoice.codes))
        for (code, lines) in noTasks {
            for line in lines { XCTAssertFalse(SummaryLine.parse(line).contains(where: \.isTask), "\(code): \(line)") }
            XCTAssertFalse(SummaryLine.parse(lines.joined(separator: "\n")).contains(where: \.isTask), code)
        }
        let tasks = ["de": "Termin im März machen", "en": "Book an appointment", "fr": "Prendre rendez-vous", "es": "Pedir una cita",
                     "it": "Fissare una visita", "pt": "Marcar uma consulta", "nl": "Afspraak maken", "pl": "Umówić wizytę"]
        for (code, task) in tasks {
            for form in ["TODO: ", "• TODO: ", "- TODO: ", "1. TODO: ", "TODO:"] {
                XCTAssertEqual(SummaryLine.parse(form + task), [SummaryLine(text: task, isTask: true)], "\(code): \(form)")
            }
        }
    }

    /// „TODO:“ und dahinter, dass nichts vereinbart wurde: keine Aufgabe. Ein anderes Wort dabei: doch eine.
    func testNothingAgreedIsNoTask() {
        for line in ["Es wurden keine Aufgaben vereinbart.", "Keine Aufgaben vereinbart", "Nichts", "No tasks were agreed.", "There were no tasks", "N/A", "Rien",
                     "Aucune tâche n’a été convenue.", "Il n’y a pas de tâches", "Nada", "No hay tareas", "Niente", "Nessuna attività concordata", "Não há tarefas.",
                     "Niets", "Er zijn geen taken afgesproken", "Nie ma zadań", "Nie ustalono żadnych zadań", ""] {
            XCTAssertEqual(SummaryLine.parse("TODO: " + line), [], line)
        }
        for line in ["Keine Aufgaben mehr an Frau Weber geben", "Nichts mehr essen vor der Untersuchung", "No sugar until Monday", "Geen koffie drinken", "Nada de sal"] {
            XCTAssertEqual(SummaryLine.parse("TODO: " + line), [SummaryLine(text: line, isTask: true)], line)
        }
    }

    /// Kleine Abweichungen des Modells: Das Kennzeichen steht nie sichtbar da, und kein Satz geht verloren.
    func testSmallDeviationsOfTheModel() async throws {
        for line in ["TODO : Termin", "- [ ] TODO: Termin", "TODO 1: Termin", "1. TODO: Termin", "4) TODO: Termin", "• 2. TODO: Termin"] {
            XCTAssertEqual(SummaryLine.parse("1. Eisen\n2. Blut\n" + line), [SummaryLine(text: "Eisen", isTask: false), SummaryLine(text: "Blut", isTask: false),
                                                                           SummaryLine(text: "Termin", isTask: true)], line)
        }
        XCTAssertEqual(SummaryLine.parse("1. Mai ist frei\n• Kaffee").map(\.text), ["1. Mai ist frei", "Kaffee"])
        XCTAssertEqual(SummaryLine.parse("TODOS sind offen"), [SummaryLine(text: "TODOS sind offen", isTask: false)])
        let result = try await OnDeviceSummary.summarize(["Eisen ist niedrig."], languageCode: "de-DE", ask: { _, _ in
            "**Überblick**\n• Kaffee später\n**Eisen zu niedrig**\nDas war alles.\n**Termin im März**"
        })
        XCTAssertEqual(SummaryLine.parse(result).map(\.text), ["Kaffee später", "Eisen zu niedrig", "Das war alles.", "Termin im März"])
    }

    /// Die Anweisung verlangt das Kennzeichen und keine Mindestzahl an Punkten; fehlt ein Teil des Gesprächs, erfährt es das Modell.
    func testInstructionsMatchTheReading() async throws {
        for gaps in [false, true] {
            let log = Log()
            let result = try await OnDeviceSummary.summarize(["Eisen ist niedrig."], languageCode: "pl-PL", hasGaps: gaps, ask: { instructions, text in
                log.add(instructions, text)
                return "**Zadania**\n• **Żelazo** niskie\n**TODO:** Zadzwonić"
            })
            XCTAssertEqual(SummaryLine.parse(result), [SummaryLine(text: "Żelazo niskie", isTask: false), SummaryLine(text: "Zadzwonić", isTask: true)])
            let instructions = log.all.map(\.instructions).joined()
            XCTAssertTrue(instructions.contains("\"" + SummaryLine.taskSign + " \""), instructions)
            XCTAssertTrue(instructions.contains("fewer") && !instructions.contains("3 to 8"), instructions)
            XCTAssertEqual(instructions.contains("missing"), gaps)
        }
    }

    func testFailureIsReported() async {
        do {
            _ = try await OnDeviceSummary.summarize(["Text"], languageCode: "pl-PL", ask: { _, _ in throw OnDeviceSummary.Failure.language })
            XCTFail("Fehler erwartet")
        } catch {
            XCTAssertEqual(error as? OnDeviceSummary.Failure, .language)
        }
    }

    func testTooLongSectionIsHalved() async throws {
        let log = Log()
        let text = Array(repeating: "Wort", count: 400).joined(separator: " ")
        let result = try await OnDeviceSummary.summarize([text], languageCode: "fr-FR", ask: { instructions, part in
            log.add(instructions, part)
            if part.count > 1_100 { throw OnDeviceSummary.Failure.tooLong }
            return "• Teil"
        })
        XCTAssertEqual(result, "• Teil\n• Teil")
        XCTAssertEqual(log.all.count, 3)
    }
}
