import SwiftUI

/// Form der Autozeichnung. Sie kommt aus dem Namen im Inserat; ohne Hinweis steht dort ein Kompaktwagen.
enum CarForm: String, CaseIterable, Sendable {
    case compact, wagon, suv

    private static let wagonWords: Set<String> = [
        "kombi", "combi", "variant", "avant", "touring", "turnier", "caravan", "sportstourer", "t-modell", "estate", "wagon", "break", "sw",
        "grandtour", "sportswagon", "allroad", "alltrack", "outback", "v50", "v60", "v70", "v90",
    ]

    private static let suvWords: Set<String> = [
        "suv", "tiguan", "touareg", "t-roc", "t-cross", "taigo", "kodiaq", "karoq", "kamiq", "ateca", "arona", "tarraco", "formentor",
        "kuga", "puma", "ecosport", "qashqai", "juke", "x-trail", "captur", "kadjar", "koleos", "duster", "tucson", "kona", "sportage",
        "sorento", "stonic", "rav4", "c-hr", "cr-v", "hr-v", "cx-3", "cx-30", "cx-5", "cx-60", "x1", "x2", "x3", "x4", "x5", "x6", "x7",
        "q2", "q3", "q5", "q7", "q8", "gla", "glb", "glc", "gle", "glk", "gls", "xc40", "xc60", "xc90", "mokka", "crossland", "grandland",
        "antara", "vitara", "jimny", "forester", "renegade", "compass", "cherokee", "wrangler", "evoque", "defender", "discovery",
        "macan", "cayenne", "stelvio", "outlander", "asx",
    ]

    /// „Škoda Octavia Combi“ → Kombi, „VW Tiguan“ → SUV. Verglichen werden ganze Wörter.
    static func detect(_ text: String) -> CarForm {
        let words = text.lowercased().split(whereSeparator: { $0.isWhitespace || $0 == "," || $0 == "/" || $0 == "(" || $0 == ")" }).map(String.init)
        if words.contains(where: { wagonWords.contains($0) }) || text.lowercased().contains("sports tourer") { return .wagon }
        if words.contains(where: { suvWords.contains($0) }) { return .suv }
        // „2008“ allein ist meist ein Baujahr.
        if words.contains("peugeot"), words.contains(where: { ["2008", "3008", "5008"].contains($0) }) { return .suv }
        return .compact
    }

    /// Flächen und Linien im Feld 616 × 1200, vorn oben.
    var drawing: CarDrawing {
        switch self {
        case .compact: return .compact
        case .wagon: return .wagon
        case .suv: return .suv
        }
    }
}

extension Car {
    var form: CarForm { CarForm.detect(name + " " + listingModel) }
}

/// Ein Auto von oben als Vektorzeichnung. Selbst gezeichnet, kein Vorbild einer Marke.
struct CarDrawing: Sendable {
    static let size = CGSize(width: 616, height: 1200)

    let body: Path
    let mirrors: Path
    let roof: Path
    let glass: Path
    let headlights: Path
    let taillights: Path
    /// Haube, Türen, Kanten.
    let seams: Path
    let handles: Path
    /// Zwei Lichtstriche in der Frontscheibe.
    let shine: Path
    /// Dachreling, nur Kombi und SUV.
    let rails: Path
    let antenna: Path

    /// Pfad aus absoluten Befehlen M, L, Q, C und Z.
    static func path(_ text: String) -> Path {
        var path = Path()
        var command = ""
        var numbers: [CGFloat] = []
        for token in text.split(separator: " ") {
            if let value = Double(token) {
                numbers.append(CGFloat(value))
            } else {
                command = String(token)
                numbers = []
            }
            func point(_ index: Int) -> CGPoint { CGPoint(x: numbers[index], y: numbers[index + 1]) }
            switch (command, numbers.count) {
            case ("M", 2): path.move(to: point(0))
            case ("L", 2): path.addLine(to: point(0))
            case ("Q", 4): path.addQuadCurve(to: point(2), control: point(0))
            case ("C", 6): path.addCurve(to: point(4), control1: point(0), control2: point(2))
            case ("Z", 0): path.closeSubpath()
            default: break
            }
        }
        return path
    }

    static let compact = CarDrawing(
        body: path("M 308 8 C 400 8 466 20 504 48 C 538 74 551 120 555 178 C 559 240 553 330 552 420 C 551 560 552 700 555 830 C 559 900 562 950 558 1010 C 554 1085 544 1136 514 1162 C 480 1186 398 1192 308 1192 C 218 1192 136 1186 102 1162 C 72 1136 62 1085 58 1010 C 54 950 57 900 61 830 C 64 700 65 560 64 420 C 63 330 57 240 61 178 C 65 120 78 74 112 48 C 150 20 216 8 308 8 Z"),
        mirrors: path("M 551 446 C 570 436 594 430 605 437 C 612 442 611 462 604 474 C 599 481 576 477 553 470 Z M 65 446 C 46 436 22 430 11 437 C 4 442 5 462 12 474 C 17 481 40 477 63 470 Z"),
        roof: path("M 308 512 C 368 512 426 516 480 532 C 483 680 484 830 474 968 C 420 982 368 986 308 986 C 248 986 196 982 142 968 C 132 830 133 680 136 532 C 190 516 248 512 308 512 Z"),
        glass: path("M 308 352 C 392 353 468 366 516 398 C 508 436 494 482 482 520 C 428 504 368 500 308 500 C 248 500 188 504 134 520 C 122 482 108 436 100 398 C 148 366 224 353 308 352 Z M 308 1000 C 368 1000 420 996 466 984 C 478 1018 488 1048 496 1072 C 436 1090 372 1094 308 1094 C 244 1094 180 1090 120 1072 C 128 1048 138 1018 150 984 C 196 996 248 1000 308 1000 Z M 492 534 C 502 498 514 462 525 432 C 530 520 532 610 531 690 L 493 690 C 492 640 491 586 492 534 Z M 124 534 C 114 498 102 462 91 432 C 86 520 84 610 85 690 L 123 690 C 124 640 125 586 124 534 Z M 493 706 L 531 706 C 531 780 529 850 525 912 C 515 924 502 934 486 940 C 491 870 493 790 493 706 Z M 123 706 L 85 706 C 85 780 87 850 91 912 C 101 924 114 934 130 940 C 125 870 123 790 123 706 Z"),
        headlights: path("M 458 34 C 498 48 530 82 542 142 C 544 158 540 168 534 166 C 516 134 486 92 454 62 C 448 52 450 34 458 34 Z M 158 34 C 118 48 86 82 74 142 C 72 158 76 168 82 166 C 100 134 130 92 162 62 C 168 52 166 34 158 34 Z"),
        taillights: path("M 549 1046 C 546 1100 534 1138 508 1156 C 496 1160 488 1154 494 1142 C 512 1116 522 1080 530 1050 C 536 1040 548 1036 549 1046 Z M 67 1046 C 70 1100 82 1138 108 1156 C 120 1160 128 1154 122 1142 C 104 1116 94 1080 86 1050 C 80 1040 68 1036 67 1046 Z"),
        seams: path("M 534 388 C 480 350 398 335 308 334 C 218 335 136 350 82 388 M 534 388 C 536 310 534 230 526 176 M 82 388 C 80 310 82 230 90 176 M 450 70 C 416 60 368 56 308 56 C 248 56 200 60 166 70 M 440 78 C 458 150 468 240 472 342 M 176 78 C 158 150 148 240 144 342 M 530 430 L 552 436 M 86 430 L 64 436 M 534 698 L 553 698 M 82 698 L 63 698 M 529 912 C 538 926 548 930 558 928 M 87 912 C 78 926 68 930 58 928 M 540 190 C 546 420 544 800 538 1030 M 76 190 C 70 420 72 800 78 1030 M 504 1088 C 458 1106 388 1112 308 1112 C 228 1112 158 1106 112 1088 M 488 1146 C 438 1156 378 1160 308 1160 C 238 1160 178 1156 128 1146 M 476 540 C 479 690 479 830 471 962 M 140 540 C 137 690 137 830 145 962"),
        handles: path("M 547 652 L 547 676 M 69 652 L 69 676 M 547 866 L 547 888 M 69 866 L 69 888"),
        shine: path("M 300 494 C 262 470 214 444 166 424 M 420 488 C 384 462 338 438 290 416"),
        rails: path(""),
        antenna: path("M 304 938 Q 308 926 312 938 L 313 966 L 303 966 Z")
    )

    static let wagon = CarDrawing(
        body: path("M 308 8 C 400 8 464 18 502 46 C 538 72 551 118 554 176 C 557 240 552 330 551 420 C 550 560 551 700 554 830 C 558 900 560 950 557 1020 C 554 1100 548 1146 524 1168 C 496 1190 404 1192 308 1192 C 212 1192 120 1190 92 1168 C 68 1146 62 1100 59 1020 C 56 950 58 900 62 830 C 65 700 66 560 65 420 C 64 330 59 240 62 176 C 65 118 78 72 114 46 C 152 18 216 8 308 8 Z"),
        mirrors: path("M 551 446 C 570 436 594 430 605 437 C 612 442 611 462 604 474 C 599 481 576 477 553 470 Z M 65 446 C 46 436 22 430 11 437 C 4 442 5 462 12 474 C 17 481 40 477 63 470 Z"),
        roof: path("M 308 512 C 368 512 426 516 480 532 C 483 720 484 900 476 1058 C 420 1070 368 1072 308 1072 C 248 1072 196 1070 140 1058 C 132 900 133 720 136 532 C 190 516 248 512 308 512 Z"),
        glass: path("M 308 352 C 392 353 468 366 516 398 C 508 436 494 482 482 520 C 428 504 368 500 308 500 C 248 500 188 504 134 520 C 122 482 108 436 100 398 C 148 366 224 353 308 352 Z M 308 1086 C 374 1086 428 1083 476 1074 C 486 1096 492 1114 498 1132 C 438 1146 372 1149 308 1149 C 244 1149 178 1146 118 1132 C 124 1114 130 1096 140 1074 C 188 1083 242 1086 308 1086 Z M 492 534 C 502 498 514 462 525 432 C 530 510 531 590 530 666 L 493 666 C 492 620 491 580 492 534 Z M 124 534 C 114 498 102 462 91 432 C 86 510 85 590 86 666 L 123 666 C 124 620 125 580 124 534 Z M 493 682 L 530 682 C 530 750 529 810 527 868 L 492 868 C 493 806 493 744 493 682 Z M 123 682 L 86 682 C 86 750 87 810 89 868 L 124 868 C 123 806 123 744 123 682 Z M 492 884 L 526 884 C 525 940 522 990 516 1030 C 508 1042 498 1050 485 1054 C 490 1000 492 944 492 884 Z M 124 884 L 90 884 C 91 940 94 990 100 1030 C 108 1042 118 1050 131 1054 C 126 1000 124 944 124 884 Z"),
        headlights: path("M 458 34 C 498 48 530 82 542 142 C 544 158 540 168 534 166 C 516 134 486 92 454 62 C 448 52 450 34 458 34 Z M 158 34 C 118 48 86 82 74 142 C 72 158 76 168 82 166 C 100 134 130 92 162 62 C 168 52 166 34 158 34 Z"),
        taillights: path("M 549 1058 C 548 1112 540 1146 520 1162 C 508 1168 502 1160 506 1148 C 518 1120 524 1090 530 1062 C 536 1050 549 1046 549 1058 Z M 67 1058 C 68 1112 76 1146 96 1162 C 108 1168 114 1160 110 1148 C 98 1120 92 1090 86 1062 C 80 1050 67 1046 67 1058 Z"),
        seams: path("M 534 388 C 480 350 398 335 308 334 C 218 335 136 350 82 388 M 534 388 C 536 310 534 230 526 176 M 82 388 C 80 310 82 230 90 176 M 450 70 C 416 60 368 56 308 56 C 248 56 200 60 166 70 M 440 78 C 458 150 468 240 472 342 M 176 78 C 158 150 148 240 144 342 M 530 430 L 552 436 M 86 430 L 64 436 M 533 674 L 552 674 M 83 674 L 64 674 M 530 876 C 538 892 548 898 557 896 M 86 876 C 78 892 68 898 59 896 M 540 190 C 546 420 544 820 539 1040 M 76 190 C 70 420 72 820 77 1040 M 504 1156 C 454 1165 388 1168 308 1168 C 228 1168 162 1165 112 1156"),
        handles: path("M 546 630 L 546 654 M 70 630 L 70 654 M 546 834 L 546 856 M 70 834 L 70 856"),
        shine: path("M 300 494 C 262 470 214 444 166 424 M 420 488 C 384 462 338 438 290 416"),
        rails: path("M 468 560 C 473 720 473 890 467 1036 M 148 560 C 143 720 143 890 149 1036"),
        antenna: path("M 304 1026 Q 308 1014 312 1026 L 313 1052 L 303 1052 Z")
    )

    static let suv = CarDrawing(
        body: path("M 308 10 C 408 10 478 14 516 36 C 548 58 558 104 560 160 C 562 200 566 250 560 300 C 554 340 555 380 555 430 C 554 560 554 700 555 800 C 556 850 566 880 566 940 C 566 1000 560 1040 558 1084 C 555 1136 548 1160 526 1176 C 498 1192 404 1192 308 1192 C 212 1192 118 1192 90 1176 C 68 1160 61 1136 58 1084 C 56 1040 50 1000 50 940 C 50 880 60 850 61 800 C 62 700 62 560 61 430 C 61 380 62 340 56 300 C 50 250 54 200 56 160 C 58 104 68 58 100 36 C 138 14 208 10 308 10 Z"),
        mirrors: path("M 554 432 C 572 420 595 414 606 421 C 612 428 611 454 605 468 C 600 476 578 472 556 464 Z M 62 432 C 44 420 21 414 10 421 C 4 428 5 454 11 468 C 16 476 38 472 60 464 Z"),
        roof: path("M 308 498 C 370 498 432 502 490 516 C 493 700 494 880 486 1024 C 426 1036 370 1040 308 1040 C 246 1040 190 1036 130 1024 C 122 880 123 700 126 516 C 184 502 246 498 308 498 Z"),
        glass: path("M 308 344 C 396 345 474 356 522 384 C 516 424 504 468 492 504 C 434 490 368 486 308 486 C 248 486 182 490 124 504 C 112 468 100 424 94 384 C 142 356 220 345 308 344 Z M 308 1052 C 374 1052 434 1048 484 1038 C 494 1066 502 1090 508 1112 C 444 1126 374 1129 308 1129 C 242 1129 172 1126 108 1112 C 114 1090 122 1066 132 1038 C 182 1048 242 1052 308 1052 Z M 502 518 C 512 484 522 448 531 418 C 536 500 537 590 536 672 L 503 672 C 502 620 501 568 502 518 Z M 114 518 C 104 484 94 448 85 418 C 80 500 79 590 80 672 L 113 672 C 114 620 115 568 114 518 Z M 503 690 L 536 690 C 536 760 535 820 533 880 L 502 880 C 503 816 503 752 503 690 Z M 113 690 L 80 690 C 80 760 81 820 83 880 L 114 880 C 113 816 113 752 113 690 Z M 502 898 L 532 898 C 531 940 528 972 522 1000 C 514 1010 506 1016 496 1020 C 500 980 502 940 502 898 Z M 114 898 L 84 898 C 85 940 88 972 94 1000 C 102 1010 110 1016 120 1020 C 116 980 114 940 114 898 Z"),
        headlights: path("M 468 28 C 512 36 542 62 550 126 C 551 142 546 150 538 144 C 522 110 494 80 464 60 C 456 50 458 28 468 28 Z M 148 28 C 104 36 74 62 66 126 C 65 142 70 150 78 144 C 94 110 122 80 152 60 C 160 50 158 28 148 28 Z"),
        taillights: path("M 552 1064 C 551 1120 544 1152 524 1168 C 512 1174 506 1166 510 1154 C 522 1126 528 1096 534 1068 C 540 1056 552 1052 552 1064 Z M 64 1064 C 65 1120 72 1152 92 1168 C 104 1174 110 1166 106 1154 C 94 1126 88 1096 82 1068 C 76 1056 64 1052 64 1064 Z"),
        seams: path("M 540 372 C 486 338 400 327 308 326 C 216 327 130 338 76 372 M 540 372 C 544 300 542 220 534 160 M 76 372 C 72 300 74 220 82 160 M 460 68 C 424 58 368 54 308 54 C 248 54 192 58 156 68 M 428 76 C 442 150 454 240 460 334 M 188 76 C 174 150 162 240 156 334 M 536 416 L 555 422 M 80 416 L 61 422 M 539 681 L 555 681 M 77 681 L 61 681 M 536 889 C 544 902 554 908 565 906 M 80 889 C 72 902 62 908 51 906 M 554 176 C 552 230 551 270 548 316 M 62 176 C 64 230 65 270 68 316 M 546 860 C 554 930 554 1000 548 1050 M 70 860 C 62 930 62 1000 68 1050 M 546 440 C 548 560 548 740 546 860 M 70 440 C 68 560 68 740 70 860 M 514 1134 C 464 1145 398 1148 308 1148 C 218 1148 152 1145 102 1134"),
        handles: path("M 549 636 L 549 660 M 67 636 L 67 660 M 549 846 L 549 868 M 67 846 L 67 868"),
        shine: path("M 300 480 C 262 456 214 432 166 414 M 420 474 C 384 448 338 426 290 406"),
        rails: path("M 478 546 C 482 700 482 860 476 1000 M 138 546 C 134 700 134 860 140 1000"),
        antenna: path("M 304 996 Q 308 984 312 996 L 313 1022 L 303 1022 Z")
    )
}
