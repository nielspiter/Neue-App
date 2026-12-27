import Foundation

/// Übliche Kurzformen der 66 Bücher je App-Sprache, für getippte Stellen („Klgl 3,22“, „Jn 2,1“). Dieselbe Kurzform meint je Sprache
/// ein anderes Buch: „Jn“ ist französisch Johannes, portugiesisch Jona. Quellen der Gewohnheit: Loccumer Richtlinien, Luther- und
/// Elberfelder Bibel; SBL und Chicago; Bible de Jérusalem, TOB und Segond; Biblia de Jerusalén und Reina-Valera; CEI und Nuova
/// Riveduta; CNBB und Almeida; NBV, HSV und Statenvertaling; Biblia Tysiąclecia, Warszawska und Gdańska.
///
/// Eine Zeile je Buch. „x“ steht für 1 und 2 (bei den Johannesbriefen 1 bis 3). Mit „*“: ein weiterer Name des Buchs, von dem auch
/// der Anfang genügt. Steht eine Kurzform bei mehreren Büchern, ist sie wirklich mehrdeutig, und die App bietet alle an.
enum BookAbbreviations {
    /// Alle Kurzformen einer Sprache: (Kürzel des Buchs, Form, ist ein Name).
    static func entries(_ language: String) -> [(code: String, form: String, isName: Bool)] {
        var result: [(code: String, form: String, isName: Bool)] = []
        for line in (tables[language] ?? "").split(separator: "\n") {
            let words = line.split(separator: " ").map(String.init)
            guard let head = words.first else { continue }
            let numbers = head.hasPrefix("x") ? (head == "xJN" ? ["1", "2", "3"] : ["1", "2"]) : [""]
            for number in numbers {
                let code = number.isEmpty ? head : number + head.dropFirst()
                for word in words.dropFirst() {
                    let isName = word.hasSuffix("*")
                    let plain = isName ? String(word.dropLast()) : word
                    result.append((code: code, form: number.isEmpty ? plain : number + plain.dropFirst(), isName: isName))
                }
            }
        }
        return result
    }

    static let tables: [String: String] = [
        "de": """
        GEN Gen Gn 1Mo 1Mos Genesis*
        EXO Ex Exod 2Mo 2Mos Exodus*
        LEV Lev Lv 3Mo 3Mos Levitikus* Leviticus*
        NUM Num Nm 4Mo 4Mos Numeri*
        DEU Dtn Dt Deut 5Mo 5Mos Deuteronomium*
        JOS Jos
        JDG Ri Richt
        RUT Rut Rt Ruth*
        xSA xSam xSm xSa
        xKI xKön xKoen xKö xKg
        xCH xChr xChron xCh
        EZR Esra Esr
        NEH Neh Ne
        EST Est Esth Esther*
        JOB Hiob Hi Ijob* Job*
        PSA Ps Pss Psalm
        PRO Spr Prov Pr Sprichwörter*
        ECC Pred Koh Prd Pr Kohelet*
        SNG Hld Hhld Hoheslied Hohelied* HoheslieddesSalomo
        ISA Jes Is Jesaia* Isaias*
        JER Jer Jr
        LAM Klgl Kla Klag
        EZK Hes Ez Ezech Hesek Ezechiel*
        DAN Dan Dn
        HOS Hos
        JOL Joel Jl
        AMO Am Amos
        OBA Obd Ob Obad Abd Obadia*
        JON Jona Jon
        MIC Mi Mich Micha
        NAM Nah Na
        HAB Hab
        ZEP Zef Zeph Zephanja*
        HAG Hag Hagg
        ZEC Sach Zacharias*
        MAL Mal
        MAT Mt Matt Mat Mth
        MRK Mk Mark Mrk Mar
        LUK Lk Luk
        JHN Joh Jh
        ACT Apg Act Apostelg
        ROM Röm Rö Roem Rm
        xCO xKor xKo
        GAL Gal
        EPH Eph
        PHP Phil Php
        COL Kol
        xTH xThess xTh xThes
        xTI xTim xTi xTm
        TIT Tit
        PHM Phlm Phm Philem
        HEB Hebr Heb Hbr Hb Hebraeer*
        JAS Jak Jk
        xPE xPetr xPet xPt xPe
        xJN xJoh xJh
        JUD Jud
        REV Offb Off Offbg Apk Apok Apokalypse*
        """,
        "en": """
        GEN Gen Ge Gn
        EXO Exod Ex Exo
        LEV Lev Lv Le
        NUM Num Nm Nu Nb
        DEU Deut Dt De
        JOS Josh Jos Jsh
        JDG Judg Jdg Jg Jgs Jdgs
        RUT Ruth Ru Rth
        xSA xSam xSm xSa xS
        xKI xKgs xKi xKin xK
        xCH xChr xChron xCh
        EZR Ezra Ezr
        NEH Neh Ne
        EST Esth Est
        JOB Job Jb
        PSA Ps Pss Psalm Psa Psm Pslm
        PRO Prov Pr Pro Prv
        ECC Eccl Eccles Ecc Ec Qoh Qoheleth*
        SNG Song Sg SoS So SS Cant SongofSolomon* Canticles*
        ISA Isa Is
        JER Jer Jr Je
        LAM Lam La
        EZK Ezek Eze Ezk
        DAN Dan Dn Da
        HOS Hos Ho
        JOL Joel Jl
        AMO Amos Am
        OBA Obad Ob
        JON Jonah Jon Jnh
        MIC Mic Mi Mc
        NAM Nah Na
        HAB Hab Hb
        ZEP Zeph Zep Zp
        HAG Hag Hg
        ZEC Zech Zec Zc
        MAL Mal Ml
        MAT Matt Mt Mat
        MRK Mark Mk Mrk Mr Mc
        LUK Luke Lk Luk
        JHN John Jn Jhn
        ACT Acts Act Ac ActsoftheApostles*
        ROM Rom Ro Rm
        xCO xCor xCo
        GAL Gal Ga
        EPH Eph Ephes
        PHP Phil Php
        COL Col
        xTH xThess xThes xTh
        xTI xTim xTi xTm
        TIT Titus Tit Ti
        PHM Phlm Phm Philem
        HEB Heb
        JAS Jas Jm Jam
        xPE xPet xPt xPe xP
        xJN xJohn xJn xJo xJhn xJ
        JUD Jude Jd
        REV Rev Rv Re Apoc Revelations* Apocalypse*
        """,
        "fr": """
        GEN Gn Gen Ge
        EXO Ex Exo
        LEV Lv Lev Le
        NUM Nb Nom Nbr
        DEU Dt Deut De
        JOS Jos
        JDG Jg Jug
        RUT Rt Ru Ruth
        xSA xS xSam xSa
        xKI xR xRois xRo
        xCH xCh xChr xChron
        EZR Esd Es
        NEH Né Ne Néh
        EST Est Esth Es
        JOB Jb Job
        PSA Ps
        PRO Pr Prov Pro
        ECC Ec Ecc Eccl Qo Qohélet* Qohéleth*
        SNG Ct Cant Ca
        ISA Is Isa És Es Ésa Ésaïe*
        JER Jr Jer Jér
        LAM Lm Lam La
        EZK Ez Ézé
        DAN Dn Dan Da
        HOS Os
        JOL Jl
        AMO Am
        OBA Ab Abd
        JON Jon
        MIC Mi Mich
        NAM Na Nah
        HAB Ha Hab
        ZEP So Soph
        HAG Ag Agg
        ZEC Za Zach
        MAL Ml Mal
        MAT Mt Mat Matt
        MRK Mc Mr Marc
        LUK Lc Luc
        JHN Jn Jean
        ACT Ac Act ActesdesApôtres*
        ROM Rm Ro Rom
        xCO xCo xCor
        GAL Ga Gal
        EPH Ep Éph
        PHP Ph Phil Php
        COL Col
        xTH xTh xThess
        xTI xTm xTi xTim
        TIT Tt Tit Ti
        PHM Phm Philém Phlm
        HEB He Hé Héb Hb
        JAS Jc Jac Jacq Ja
        xPE xP xPi xPe
        xJN xJn xJean xJ
        JUD Jude Jud Jd
        REV Ap Apoc Apo
        """,
        "es": """
        GEN Gn Gén Gen
        EXO Ex Éx Éxo
        LEV Lv Lev
        NUM Nm Núm Num
        DEU Dt Deut
        JOS Jos
        JDG Jue Jc
        RUT Rt Rut
        xSA xSam xSa xS xSm
        xKI xRe xRey xR
        xCH xCr xCro xCrón
        EZR Esd
        NEH Ne Neh
        EST Est
        JOB Jb Job
        PSA Sal Sl
        PRO Pr Prov Pro Prv
        ECC Ecl Ec Qo Qohélet*
        SNG Cant Ct Cnt Cantares*
        ISA Is Isa
        JER Jr Jer
        LAM Lm Lam
        EZK Ez Eze
        DAN Dn Dan
        HOS Os
        JOL Jl
        AMO Am
        OBA Ab Abd
        JON Jon
        MIC Mi Miq
        NAM Na Nah
        HAB Ha Hab
        ZEP So Sof
        HAG Ag Hag Ageo*
        ZEC Za Zac
        MAL Ml Mal
        MAT Mt Mat
        MRK Mc Mr Mar
        LUK Lc Luc
        JHN Jn
        ACT Hch Hech Hc HechosdelosApóstoles*
        ROM Rm Ro Rom
        xCO xCor xCo
        GAL Gál Ga Gal
        EPH Ef
        PHP Flp Fil
        COL Col
        xTH xTes xTs
        xTI xTim xTm xTi
        TIT Tt Tit
        PHM Flm Film
        HEB Heb Hb
        JAS Sant St Stg
        xPE xPe xP xPed
        xJN xJn xJua
        JUD Jds Jud Jd
        REV Ap Apoc
        """,
        "it": """
        GEN Gen Gn Ge
        EXO Es
        LEV Lv Lev Le
        NUM Nm Num Nu
        DEU Dt Deut De
        JOS Gs Gios
        JDG Gdc
        RUT Rt Rut Ru
        xSA xSam xSa xS
        xKI xRe xR
        xCH xCr xCro xCron
        EZR Esd
        NEH Ne Nee
        EST Est
        JOB Gb Giob
        PSA Sal Sl
        PRO Pr Prov Pro
        ECC Ec Qo Eccl Qoelet* Qohelet*
        SNG Ct Cant Ca
        ISA Is Isa
        JER Ger Gr
        LAM Lam Lm La
        EZK Ez Eze
        DAN Dn Dan Da
        HOS Os
        JOL Gl Gioe
        AMO Am
        OBA Abd
        JON Gn Gion
        MIC Mi Mic
        NAM Na
        HAB Ab Aba
        ZEP Sof So
        HAG Ag
        ZEC Zc Zac Za
        MAL Ml Mal
        MAT Mt Mat Matt
        MRK Mc Mr Mar
        LUK Lc Luc Lu
        JHN Gv Giov
        ACT At Att AttidegliApostoli*
        ROM Rm Rom Ro
        xCO xCor xCo
        GAL Gal Ga
        EPH Ef
        PHP Fil Fl Filip
        COL Col
        xTH xTs xTess xTe
        xTI xTm xTim xTi
        TIT Tt Tit Ti
        PHM Fm Filem Flm
        HEB Eb Ebr Hb
        JAS Gc Giac
        xPE xPt xPi xP
        xJN xGv xGiov xGio
        JUD Gd
        REV Ap Apoc
        """,
        "pt": """
        GEN Gn Gên Gén Gen
        EXO Ex Êx Êxo
        LEV Lv Lev
        NUM Nm Núm Num
        DEU Dt Deut
        JOS Js Jos
        JDG Jz Juí
        RUT Rt Rute
        xSA xSm xSam xSa
        xKI xRs xRe
        xCH xCr xCrôn xCrón
        EZR Esd Ed
        NEH Ne Nee
        EST Est Et
        JOB Jó* Job Jb
        PSA Sl Sal
        PRO Pr Pv Prov
        ECC Ecl Ec Qo Coélet*
        SNG Ct Cant Cantares* Cânticos*
        ISA Is Isa
        JER Jr Jer
        LAM Lm Lam
        EZK Ez Eze
        DAN Dn Dan
        HOS Os
        JOL Jl
        AMO Am
        OBA Abd Ab Ob Obadias*
        JON Jn Jon
        MIC Mq Miq Mi
        NAM Na
        HAB Hab Hc Ha Habacuque*
        ZEP Sf Sof
        HAG Ag
        ZEC Zc Zac
        MAL Ml Mal
        MAT Mt Mat
        MRK Mc Mar
        LUK Lc Luc
        JHN Jo Joã
        ACT At Act Actos* AtosdosApóstolos*
        ROM Rm Rom Ro
        xCO xCor xCo
        GAL Gl Gál Gal
        EPH Ef
        PHP Fl Fp Flp Filip
        COL Cl Col
        xTH xTs xTes
        xTI xTm xTim
        TIT Tt Tit
        PHM Flm Fm Filem Filemom* Filêmon*
        HEB Heb Hb
        JAS Tg Tia
        xPE xPe xPd xPed
        xJN xJo xJoã
        JUD Jd Jud
        REV Ap Apoc
        """,
        "nl": """
        GEN Gen Gn
        EXO Ex Exod
        LEV Lev Lv
        NUM Num Nm
        DEU Deut Dt
        JOS Joz Joza
        JDG Re Recht Richt Ri Richteren*
        RUT Ruth Rt
        xSA xSam xSa xS
        xKI xKon xKo xK
        xCH xKron xKr xKro
        EZR Ezra Ezr
        NEH Neh Ne
        EST Est Esth Esther*
        JOB Job Jb
        PSA Ps Psalm
        PRO Spr
        ECC Pred Pr
        SNG Hoogl Hgl Hl Hooglied Hoogliedvan
        ISA Jes Js
        JER Jer Jr
        LAM Klaagl Klgl Klg Kl Klaag
        EZK Ez Ezech
        DAN Dan Dn
        HOS Hos
        JOL Joël Joel Jl
        AMO Am Amos
        OBA Ob Obad
        JON Jona Jon
        MIC Mi Mich
        NAM Nah Na
        HAB Hab
        ZEP Sef Zef Zefanja*
        HAG Hag
        ZEC Zach Zac
        MAL Mal
        MAT Mat Matt Mt Matth Mattheüs* Mattheus*
        MRK Marc Mar Mc Mk
        LUK Luc Lc Lk Lukas*
        JHN Joh
        ACT Hand Hnd Hd HandelingenderApostelen*
        ROM Rom Rm
        xCO xKor xKo xK xKorinthe* xKorinthiërs*
        GAL Gal
        EPH Ef Efez Efeze*
        PHP Fil Filp Filip Flp Phil Filippensen* Philippenzen*
        COL Kol Kolossensen*
        xTH xTess xThess xTes xThes xTh xThessalonicenzen*
        xTI xTim xTi xTimotheüs*
        TIT Tit
        PHM Filem Flm Fm Philemon*
        HEB Heb Hebr Hb
        JAS Jak Jac
        xPE xPetr xPet xPe xPt
        xJN xJoh
        JUD Jud
        REV Op Openb Opb Apokalyps*
        """,
        "pl": """
        GEN Rdz Gen Ro 1Moj 1Mj 1Mojżeszowa* KsięgaRodzaju*
        EXO Wj Wyj 2Moj 2Mj 2Mojżeszowa*
        LEV Kpł Kapł 3Moj 3Mj 3Mojżeszowa*
        NUM Lb Licz 4Moj 4Mj 4Mojżeszowa*
        DEU Pwt PowtPr 5Moj 5Mj 5Mojżeszowa*
        JOS Joz
        JDG Sdz Sędz Sędziowie*
        RUT Rt Rut
        xSA xSm xSam
        xKI xKrl xKról
        xCH xKrn xKron
        EZR Ezd Ezdr
        NEH Ne Neh
        EST Est Estera*
        JOB Hi Hiob Job Jb
        PSA Ps Psalm
        PRO Prz Przyp Przysłowia* Przypowieści*
        ECC Koh Kazn Ekl Kaznodziei* Eklezjastes*
        SNG Pnp PieśńnadPieśniami
        ISA Iz Izaj
        JER Jr Jer
        LAM Lm Lam Tr Treny*
        EZK Ez Ezech
        DAN Dn Dan
        HOS Oz
        JOL Jl Joel
        AMO Am
        OBA Ab Abd
        JON Jon
        MIC Mi Mich
        NAM Na Nah
        HAB Ha Hab
        ZEP So Sof
        HAG Ag Agg
        ZEC Za Zach
        MAL Ml Mal
        MAT Mt Mat
        MRK Mk Mar Marek*
        LUK Łk Łuk
        JHN J Jan
        ACT Dz DzAp
        ROM Rz Rzym Ro
        xCO xKor xKo
        GAL Ga Gal
        EPH Ef Efez
        PHP Flp Filip
        COL Kol
        xTH xTes xTe
        xTI xTm xTym xTy
        TIT Tt Tyt
        PHM Flm Filem
        HEB Hbr Hebr Hb
        JAS Jk Jak
        xPE xP xPt xPio
        xJN xJ xJan
        JUD Jud Judy Juda*
        REV Ap Obj Apok Objawienie*
        """,
    ]
}
