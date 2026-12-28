import XCTest
@testable import Schaltpult

final class TVLogicTests: XCTestCase {
    func testEveryKeyHasSamsungRokuSonyPhilipsCode() {
        for k in TVKey.allCases {
            XCTAssertNotNil(Keymap.samsung(k), "Samsung \(k)")
            if !TVKey.colors.contains(k) && !TVKey.digits.contains(k) { XCTAssertNotNil(Keymap.roku(k), "Roku \(k)") }
            XCTAssertNotNil(Keymap.sony(k), "Sony \(k)")
            XCTAssertNotNil(Keymap.philips(k), "Philips \(k)")
        }
        XCTAssertEqual(Keymap.samsung(.digit7), "KEY_7")
        // „Lit_3“ ist bei Roku ein Buchstabe fürs Textfeld, kein Senderwechsel.
        for k in TVKey.digits { XCTAssertNil(Keymap.roku(k)) }
    }

    func testLGCoversEveryKeyViaButtonOrSSAP() {
        for k in TVKey.allCases {
            XCTAssertTrue(Keymap.lgButton(k) != nil || LGClient.ssapURI(k) != nil, "LG \(k)")
        }
    }

    /// FM1: Spulen gibt es nur, wo die Marke beide Befehle kennt.
    func testSpulenHatJeMarkeSeinenBefehl() {
        XCTAssertEqual(TVKey.winds.map(Keymap.samsung), ["KEY_REWIND", "KEY_FF"])
        XCTAssertEqual(TVKey.winds.map(Keymap.roku), ["Rev", "Fwd"])
        XCTAssertEqual(TVKey.winds.map(Keymap.lgButton), ["REWIND", "FASTFORWARD"])
        XCTAssertEqual(TVKey.winds.map(Keymap.sony), ["AAAAAgAAAJcAAAAbAw==", "AAAAAgAAAJcAAAAcAw=="])
        for b in TVBrand.allCases { XCTAssertTrue(b.canWind, b.rawValue) }
        // Ohne Befehl keine Taste.
        let ohne = KeyPlan.keys(toggles: true, winds: false).map(\.0)
        XCTAssertTrue(Set(ohne).isDisjoint(with: TVKey.winds))
    }

    func testSamsungURLAndMessages() {
        let u = SamsungClient.url(host: "192.168.178.40", token: "123")!.absoluteString
        XCTAssertTrue(u.hasPrefix("wss://192.168.178.40:8002/api/v2/channels/samsung.remote.control?name="))
        XCTAssertTrue(u.hasSuffix("&token=123"))
        XCTAssertTrue(SamsungClient.keyMessage("KEY_MUTE").contains("\"DataOfCmd\":\"KEY_MUTE\""))
        let msg = #"{"event":"ms.channel.connect","data":{"token":"98765","id":"x"}}"#
        XCTAssertEqual(SamsungClient.token(from: msg), "98765")
        XCTAssertNil(SamsungClient.token(from: #"{"event":"ms.channel.unauthorized"}"#))
    }

    func testLGRegisterMessageCarriesKey() throws {
        let s = LGClient.registerMessage(clientKey: "abc", station: false)
        let o = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(s.utf8)) as? [String: Any])
        XCTAssertEqual(o["type"] as? String, "register")
        XCTAssertEqual((o["payload"] as? [String: Any])?["client-key"] as? String, "abc")
    }

    func testRokuAppsParse() {
        let xml = #"<apps><app id="12" type="appl" version="5">Netflix</app><app id="837" type="appl">YouTube</app><app id="2285">Hulu &amp; Co</app></apps>"#
        let apps = RokuApps.parse(Data(xml.utf8))
        XCTAssertEqual(apps.map(\.id), ["12", "837", "2285"])
        XCTAssertEqual(apps.last?.name, "Hulu & Co")
    }

    func testNeighboursAndPrivate() {
        let n = LocalNet.neighbours(of: "192.168.178.23")
        XCTAssertEqual(n.count, 253)
        XCTAssertFalse(n.contains("192.168.178.23"))
        XCTAssertTrue(LocalNet.isPrivate("10.0.0.5"))
        XCTAssertTrue(LocalNet.isPrivate("172.20.1.1"))
        XCTAssertFalse(LocalNet.isPrivate("172.32.1.1"))
        XCTAssertFalse(LocalNet.isPrivate("8.8.8.8"))
        XCTAssertTrue(LocalNet.isValidIPv4("192.168.0.1"))
        XCTAssertFalse(LocalNet.isValidIPv4("192.168.0"))
        XCTAssertFalse(LocalNet.isValidIPv4("192.168.0.300"))
    }

    func testXMLTag() {
        XCTAssertEqual(XMLTag.value("model-name", in: "<a><model-name> Roku Express </model-name></a>"), "Roku Express")
        XCTAssertNil(XMLTag.value("x", in: "<x></x>"))
    }

    func testConnectionCheckStopsAtFirstProblem() {
        let good0 = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .ok, ms: 1).lines
        let other = ConnectionCheck.evaluate(onWifi: true, sameSubnet: false, reachable: false, access: .unclear, ms: nil)
        XCTAssertEqual(other.lines.count, 4)
        XCTAssertEqual(other.nextStepKey, "check.wifi.other")
        XCTAssertEqual(other.lines.last?.status, .pending)

        let denied = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .denied, ms: 40)
        XCTAssertEqual(denied.nextStepKey, "check.allow.fail")
        XCTAssertTrue(denied.needsPairing)

        let unpaired = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .unpaired, ms: 40)
        XCTAssertEqual(unpaired.nextStepKey, "check.allow.pending")
        XCTAssertTrue(unpaired.needsPairing)

        // Er schweigt nur (wacht auf, WLAN schwach): kein Grund, neu zu koppeln.
        let unclear = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .unclear, ms: 40)
        XCTAssertEqual(unclear.nextStepKey, "err.timeout")
        XCTAssertFalse(unclear.needsPairing)
        XCTAssertEqual(unclear.lines.last?.status, .pending)

        // Ohne Fernseher: nicht vom WLAN reden, sondern vom fehlenden Fernseher.
        XCTAssertEqual(ConnectionCheck.withoutTV(onWifi: true).nextStepKey, "err.none")
        XCTAssertEqual(ConnectionCheck.withoutTV(onWifi: true).lines.map(\.key), good0.map(\.key))
        XCTAssertEqual(ConnectionCheck.withoutTV(onWifi: false).nextStepKey, "check.wifi.off")

        let good = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .ok, ms: 40)
        XCTAssertTrue(good.allGood)
        XCTAssertNil(good.nextStepKey)

        let slow = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .ok, ms: 500)
        XCTAssertEqual(slow.nextStepKey, "check.speed.slow")
    }

    func testDemoClientRecords() async throws {
        let c = DemoClient(device: DemoClient.device)
        try await c.send(.volumeUp)
        try await c.type("Tatort")
        XCTAssertEqual(c.log, [.volumeUp])
        XCTAssertEqual(c.typed, "Tatort")
    }
}

final class AndroidTVTests: XCTestCase {
    private func hex(_ d: Data) -> String { d.map { String(format: "%02x", $0) }.joined() }

    func testVarintAndFraming() {
        XCTAssertEqual(hex(Proto.varint(300)), "ac02")
        XCTAssertEqual(hex(Proto.varint(0)), "00")
        var buf = Proto.framed(Data([1, 2, 3])) + Data([5])
        XCTAssertEqual(Proto.unframe(&buf), Data([1, 2, 3]))
        XCTAssertNil(Proto.unframe(&buf), "unvollständige Nachricht bleibt im Puffer")
        XCTAssertEqual(buf, Data([5]))
    }

    func testPairingMessagesMatchProtocol() {
        XCTAssertEqual(hex(ATVMessage.pairingRequest(client: "Schaltpult")),
                       "080210c80152170a0961747672656d6f7465120a536368616c7470756c74")
        XCTAssertEqual(hex(ATVMessage.key(24)), "520408181003")
        let ack = Proto.int(1, 2) + Proto.int(2, 200) + Proto.bytes(11, Data())
        XCTAssertEqual(ATVMessage.pairingKind(ack).status, 200)
        XCTAssertEqual(ATVMessage.pairingKind(ack).kind, 11)
        XCTAssertEqual(ATVMessage.pairingKind(Proto.int(1, 2) + Proto.int(2, 402)).status, 402)
    }

    func testRemoteKinds() {
        XCTAssertEqual(ATVMessage.remoteKind(Proto.bytes(8, Proto.int(1, 7) + Proto.int(2, 1))), .ping(7))
        XCTAssertEqual(ATVMessage.remoteKind(ATVMessage.remoteConfigure()), .configure)
        XCTAssertEqual(ATVMessage.remoteKind(ATVMessage.remoteSetActive()), .setActive)
        XCTAssertEqual(ATVMessage.remoteKind(Proto.bytes(40, Data())), .other)
    }

    func testImeTextAndCounters() {
        let m = ATVMessage.imeText("ab", ime: 3, field: 5)
        XCTAssertEqual(hex(m), "aa0112080310051a0c08011208080110011a026162")
        XCTAssertEqual(ATVMessage.remoteKind(m), .ime(ime: 3, field: 5))
        XCTAssertEqual(ATVMessage.remoteKind(Proto.bytes(20, Proto.bytes(2, Proto.int(1, 9)))), .ime(ime: -1, field: 9))
        XCTAssertEqual(ATVMessage.features & 4, 4, "Texteingabe angemeldet")
    }

    func testPairingSecretChecksFirstByte() {
        let c = RSAPublic(modulus: Data([0xC1, 0x02]), exponent: Data([1, 0, 1]))
        let s = RSAPublic(modulus: Data([0xD3, 0x04]), exponent: Data([1, 0, 1]))
        let d = ATVSecret.secret(pin: "e5abcd", client: c, server: s)
        XCTAssertEqual(d.map(hex), "e539ba80321eb66d6628b670e04196413c06e5a88613d0851d8d2ab9e886f67e")
        XCTAssertNil(ATVSecret.secret(pin: "E6ABCD", client: c, server: s), "Tippfehler wird erkannt")
        XCTAssertNil(ATVSecret.normalized("12345"))
        XCTAssertNil(ATVSecret.normalized("12345G"))
    }

    func testDERLengthsAndRSAKeyRoundTrip() {
        XCTAssertEqual(hex(DER.length(5)), "05")
        XCTAssertEqual(hex(DER.length(200)), "81c8")
        XCTAssertEqual(hex(DER.length(300)), "82012c")
        let n = Data([0x00, 0xC1] + [UInt8](repeating: 7, count: 255))
        let pkcs1 = DER.seq(DER.integer(n), DER.integer(Data([1, 0, 1])))
        let k = DER.rsaPublic(pkcs1: pkcs1)
        XCTAssertEqual(k?.modulus.count, 256)
        XCTAssertEqual(k?.modulus.first, 0xC1)
        XCTAssertEqual(k?.exponent, Data([1, 0, 1]))
    }

    func testAndroidKeymapComplete() {
        for k in TVKey.allCases { XCTAssertNotNil(Keymap.androidTV(k), "Android \(k)") }
        XCTAssertEqual(Keymap.androidTV(.digit0), 7)
        XCTAssertEqual(Keymap.androidTV(.digit9), 16)
        XCTAssertEqual(Keymap.androidTV(.blue), 186)
        XCTAssertEqual(Keymap.samsung(.blue), "KEY_CYAN")
        XCTAssertNil(Keymap.roku(.red), "Roku hat keine Farbtasten")
        XCTAssertTrue(TVBrand.androidTV.supported)
        XCTAssertTrue(TVFinder.probes.contains(.androidTV))
    }

    func testExpectedBrandSortsFirst() {
        let list = [FoundTV(host: "192.168.1.5", brand: .roku, name: "", model: ""),
                    FoundTV(host: "192.168.1.20", brand: .samsung, name: "", model: ""),
                    FoundTV(host: "192.168.1.3", brand: .lg, name: "", model: "")]
        XCTAssertEqual(TVFinder.sortFound(list, prefer: .samsung).map(\.host), ["192.168.1.20", "192.168.1.3", "192.168.1.5"])
        XCTAssertEqual(TVFinder.sortFound(list, prefer: nil).map(\.host), ["192.168.1.3", "192.168.1.5", "192.168.1.20"])
    }

    func testAppLinkMessage() {
        XCTAssertEqual(ATVMessage.appLink("spotify://").map { String(format: "%02x", $0) }.joined(), "d2050c0a0a73706f746966793a2f2f")
        XCTAssertFalse(ATVMessage.commonApps.isEmpty)
    }
}
