import Foundation

/// Tasten-Namen je Marke. Reine Tabellen, getestet in SchaltpultTests.
enum Keymap {
    /// Samsung Tizen (Kanal samsung.remote.control, Methode ms.remote.control).
    static func samsung(_ k: TVKey) -> String? {
        switch k {
        case .power: "KEY_POWER"
        case .up: "KEY_UP"
        case .down: "KEY_DOWN"
        case .left: "KEY_LEFT"
        case .right: "KEY_RIGHT"
        case .ok: "KEY_ENTER"
        case .back: "KEY_RETURN"
        case .home: "KEY_HOME"
        case .menu: "KEY_MENU"
        case .volumeUp: "KEY_VOLUP"
        case .volumeDown: "KEY_VOLDOWN"
        case .mute: "KEY_MUTE"
        case .channelUp: "KEY_CHUP"
        case .channelDown: "KEY_CHDOWN"
        case .source: "KEY_SOURCE"
        case .info: "KEY_INFO"
        case .play: "KEY_PLAY"
        case .pause: "KEY_PAUSE"
        case .rewind: "KEY_REWIND"
        case .forward: "KEY_FF"
        case .red: "KEY_RED"
        case .green: "KEY_GREEN"
        case .yellow: "KEY_YELLOW"
        case .blue: "KEY_CYAN"
        default: TVKey.digits.firstIndex(of: k).map { "KEY_\($0)" }
        }
    }

    /// Roku External Control Protocol (POST /keypress/<Name>).
    static func roku(_ k: TVKey) -> String? {
        switch k {
        case .power: "Power"
        case .up: "Up"
        case .down: "Down"
        case .left: "Left"
        case .right: "Right"
        case .ok: "Select"
        case .back: "Back"
        case .home: "Home"
        case .menu, .info: "Info"
        case .volumeUp: "VolumeUp"
        case .volumeDown: "VolumeDown"
        case .mute: "VolumeMute"
        case .channelUp: "ChannelUp"
        case .channelDown: "ChannelDown"
        case .source: "InputHDMI1"
        case .play, .pause: "Play"
        case .rewind: "Rev"
        case .forward: "Fwd"
        // Ziffern gibt es nur als Text („Lit_1“), sie wechseln keinen Sender.
        default: nil
        }
    }

    /// LG webOS: Tasten über den Zeiger-Kanal (type:button, name:…); Lautstärke/Ein-Aus über SSAP-Befehle (siehe LGClient).
    static func lgButton(_ k: TVKey) -> String? {
        switch k {
        case .up: "UP"
        case .down: "DOWN"
        case .left: "LEFT"
        case .right: "RIGHT"
        case .ok: "ENTER"
        case .back: "BACK"
        case .home: "HOME"
        case .menu: "MENU"
        case .info: "INFO"
        case .volumeUp: "VOLUMEUP"
        case .volumeDown: "VOLUMEDOWN"
        case .mute: "MUTE"
        case .channelUp: "CHANNELUP"
        case .channelDown: "CHANNELDOWN"
        case .play: "PLAY"
        case .pause: "PAUSE"
        case .rewind: "REWIND"
        case .forward: "FASTFORWARD"
        case .power, .source: nil
        case .red: "RED"
        case .green: "GREEN"
        case .yellow: "YELLOW"
        case .blue: "BLUE"
        default: TVKey.digits.firstIndex(of: k).map { "\($0)" }
        }
    }

    /// Sony Bravia IRCC-Codes (Standard-Fernbedienung).
    static func sony(_ k: TVKey) -> String? {
        switch k {
        case .power: "AAAAAQAAAAEAAAAVAw=="
        case .up: "AAAAAQAAAAEAAAB0Aw=="
        case .down: "AAAAAQAAAAEAAAB1Aw=="
        case .left: "AAAAAQAAAAEAAAA0Aw=="
        case .right: "AAAAAQAAAAEAAAAzAw=="
        case .ok: "AAAAAQAAAAEAAABlAw=="
        case .back: "AAAAAgAAAJcAAAAjAw=="
        case .home: "AAAAAQAAAAEAAABgAw=="
        case .volumeUp: "AAAAAQAAAAEAAAASAw=="
        case .volumeDown: "AAAAAQAAAAEAAAATAw=="
        case .mute: "AAAAAQAAAAEAAAAUAw=="
        case .channelUp: "AAAAAQAAAAEAAAAQAw=="
        case .channelDown: "AAAAAQAAAAEAAAARAw=="
        case .source: "AAAAAQAAAAEAAAAlAw=="
        case .info: "AAAAAQAAAAEAAAA6Aw=="
        case .play: "AAAAAgAAAJcAAAAaAw=="
        case .pause: "AAAAAgAAAJcAAAAZAw=="
        case .rewind: "AAAAAgAAAJcAAAAbAw=="
        case .forward: "AAAAAgAAAJcAAAAcAw=="
        case .menu: "AAAAAgAAAJcAAAA2Aw=="
        case .digit0: "AAAAAQAAAAEAAAAJAw=="
        case .digit1: "AAAAAQAAAAEAAAAAAw=="
        case .digit2: "AAAAAQAAAAEAAAABAw=="
        case .digit3: "AAAAAQAAAAEAAAACAw=="
        case .digit4: "AAAAAQAAAAEAAAADAw=="
        case .digit5: "AAAAAQAAAAEAAAAEAw=="
        case .digit6: "AAAAAQAAAAEAAAAFAw=="
        case .digit7: "AAAAAQAAAAEAAAAGAw=="
        case .digit8: "AAAAAQAAAAEAAAAHAw=="
        case .digit9: "AAAAAQAAAAEAAAAIAw=="
        case .red: "AAAAAgAAAJcAAAAlAw=="
        case .green: "AAAAAgAAAJcAAAAmAw=="
        case .yellow: "AAAAAgAAAJcAAAAnAw=="
        case .blue: "AAAAAgAAAJcAAAAkAw=="
        }
    }

    /// Philips JointSpace (POST /<v>/input/key, {"key": …}).
    static func philips(_ k: TVKey) -> String? {
        switch k {
        case .power: "Standby"
        case .up: "CursorUp"
        case .down: "CursorDown"
        case .left: "CursorLeft"
        case .right: "CursorRight"
        case .ok: "Confirm"
        case .back: "Back"
        case .home: "Home"
        case .menu: "Options"
        case .info: "Info"
        case .volumeUp: "VolumeUp"
        case .volumeDown: "VolumeDown"
        case .mute: "Mute"
        case .channelUp: "ChannelStepUp"
        case .channelDown: "ChannelStepDown"
        case .source: "Source"
        // JointSpace kennt „PlayPause“ (schaltet um), „Play“ allein nicht überall.
        case .play: "PlayPause"
        case .pause: "Pause"
        case .rewind: "Rewind"
        case .forward: "FastForward"
        case .red: "RedColour"
        case .green: "GreenColour"
        case .yellow: "YellowColour"
        case .blue: "BlueColour"
        default: TVKey.digits.firstIndex(of: k).map { "Digit\($0)" }
        }
    }

    /// Google TV / Android TV: Android-Tastencodes (KeyEvent), gesendet über RemoteKeyInject.
    static func androidTV(_ k: TVKey) -> Int? {
        switch k {
        case .power: 26
        case .up: 19
        case .down: 20
        case .left: 21
        case .right: 22
        case .ok: 23
        case .back: 4
        case .home: 3
        case .menu: 82
        case .volumeUp: 24
        case .volumeDown: 25
        case .mute: 164
        case .channelUp: 166
        case .channelDown: 167
        case .source: 178
        case .info: 165
        // KEYCODE_MEDIA_PLAY_PAUSE: schaltet um. 126 (nur Abspielen) könnte nie anhalten.
        case .play: 85
        case .pause: 127
        case .rewind: 89
        case .forward: 90
        case .red: 183
        case .green: 184
        case .yellow: 185
        case .blue: 186
        default: TVKey.digits.firstIndex(of: k).map { 7 + $0 }
        }
    }
}
