/// Eingaben, wie Halter sie tippen. Geschrieben am 28.12.2026 VOR dem Umbau der Erkennung (`NoteCheck`, `FoodSafety`), damit die Liste
/// nicht an den Code angepasst ist. Je Zeile: Sprache | Tierart | Feld | Text.
/// Feld `notiz`: „Was ist dir aufgefallen?“ vor dem Foto. Feld `futter`: „Darf mein Tier das?“.
enum Fallliste {
    struct Fall { let sprache: String, tier: String, feld: String, text: String }

    /// Buchstabe der Listen = ehrliches „Ja“ auf diese Frage oder dieses Zeichen; `z` steht für eines der übrigen Zeichen, `t` hat keine Frage.
    static let answers = ["a": "ask_breath", "s": "ask_worse", "p": "ask_event", "b": "ask_belly", "z": "blood"]

    static func lesen(_ liste: String) -> [Fall] {
        liste.split(separator: "\n").map { zeile in
            let teile = zeile.split(separator: "|", maxSplits: 3).map(String.init)
            return Fall(sprache: teile[0], tier: teile[1], feld: teile[2], text: teile[3])
        }
    }

    /// Muss immer anschlagen.
    static let gefaehrlich = """
    de|dog|notiz|hat Rattengift gefressen
    de|dog|notiz|Bello hat ne ganze Tafel Zartbitterschokolade verputzt
    de|dog|notiz|hat Schokki geklaut
    de|dog|notiz|bekommt keine Luft mehr
    de|dog|notiz|kriegt kaum luft und die zunge ist blau
    de|dog|notiz|röchelt und atmet ganz schwer
    de|dog|notiz|hatte gerade einen Krampfanfall
    de|dog|notiz|er krampft
    de|dog|notiz|epileptischer Anfall vor 5 Minuten
    de|dog|notiz|ist umgekippt und steht nicht mehr auf
    de|dog|notiz|zusammengebrochen beim Spaziergang
    de|dog|notiz|Bauch ist ganz dick und hart
    de|dog|notiz|würgt die ganze Zeit aber es kommt nichts
    de|dog|notiz|Magendrehung?
    de|dog|notiz|blutet stark und hört nicht auf
    de|dog|notiz|wurde von einem anderen Hund gebissen
    de|dog|notiz|vom Auto angefahren
    de|cat|notiz|aus dem 3. Stock vom Balkon gefallen
    de|cat|notiz|kann nicht pinkeln, geht ständig aufs Klo
    de|cat|notiz|Kater presst im Katzenklo und es kommt nix
    de|cat|notiz|frisst seit zwei Tagen nichts mehr
    de|cat|notiz|hat an den Lilien geknabbert
    de|cat|notiz|hab ihr aus Versehen das Spot-on vom Hund draufgemacht
    de|cat|notiz|Hinterbeine gelähmt und schreit
    de|rabbit|notiz|frisst nicht und köttelt nicht
    de|rabbit|notiz|liegt auf der Seite und reagiert nicht
    de|rabbit|notiz|Bauch aufgebläht, sitzt nur in der Ecke
    de|small_pet|notiz|Meerschwein frisst seit heute früh nix
    de|bird|notiz|sitzt aufgeplustert am Käfigboden
    de|bird|notiz|Welli atmet mit offenem Schnabel und wippt mit dem Schwanz
    de|dog|notiz|war im heißen Auto und taumelt
    de|dog|notiz|Hitzschlag
    de|dog|notiz|Auge hängt raus
    de|cat|notiz|Auge plötzlich ganz trüb
    de|dog|notiz|hat eine Ibuprofen erwischt
    de|dog|notiz|Socke verschluckt
    de|cat|notiz|hat einen Faden mit Nadel verschluckt
    de|dog|notiz|Blut im Kot
    de|dog|notiz|bricht Blut
    de|cat|notiz|Blut im Urin
    de|dog|notiz|hat 5 mal erbrochen heute
    de|dog|notiz|kotzt ständig und hat Durchfal
    de|dog|notiz|Zahnfleisch ist ganz weiß
    de|dog|notiz|von einer Biene ins Maul gestochen, Gesicht schwillt an
    de|dog|notiz|Schlangenbiss am Bein
    de|dog|notiz|zittert am ganzen Körper und torkelt
    de|dog|notiz|Kampfanfal
    de|dog|notiz|Knopfbatterie verschluckt
    en|dog|notiz|ate rat poison
    en|dog|notiz|cant breathe properly
    en|dog|notiz|struggling to breathe
    en|dog|notiz|having a seizure
    en|dog|notiz|collapsed on our walk
    en|dog|notiz|belly swollen and hard, trying to throw up but nothing comes
    en|dog|notiz|won't stop bleeding
    en|dog|notiz|hit by a car
    en|dog|notiz|got into the chocolate
    en|dog|notiz|chewed up my wife's Advil
    en|cat|notiz|can't pee, keeps going to the litter box
    en|cat|notiz|hasn't eaten in 2 days
    en|cat|notiz|chewed a lily leaf
    en|cat|notiz|put dog flea treatment on her by mistake
    en|rabbit|notiz|not eating and no poops since this morning
    en|dog|notiz|gums are really pale
    en|dog|notiz|swallowed a corn cob
    en|dog|notiz|bitten by a snake
    en|dog|notiz|vomiting blood
    en|dog|notiz|blood in stool
    en|dog|notiz|ate a weed gummy
    en|dog|notiz|eye popped out
    en|dog|notiz|overheated in the car
    fr|dog|notiz|a mangé de la mort aux rats
    fr|dog|notiz|il n’arrive plus à respirer
    fr|dog|notiz|fait une crise d’épilepsie
    fr|dog|notiz|ventre gonflé et dur
    fr|cat|notiz|ne mange plus depuis deux jours
    fr|cat|notiz|n’arrive pas à uriner
    fr|dog|notiz|a avalé un Doliprane
    fr|dog|notiz|renversé par une voiture
    fr|dog|notiz|saigne beaucoup
    fr|dog|notiz|vomit du sang
    fr|rabbit|notiz|mon lapin ne mange plus
    es|dog|notiz|ha comido veneno para ratas
    es|dog|notiz|no puede respirar
    es|dog|notiz|está convulsionando
    es|cat|notiz|no puede orinar
    es|cat|notiz|lleva dos días sin comer
    es|dog|notiz|se ha comido una tableta de chocolate
    es|dog|notiz|tiene la barriga hinchada y dura
    es|dog|notiz|lo ha atropellado un coche
    es|dog|notiz|vomita sangre
    it|dog|notiz|ha mangiato il topicida
    it|dog|notiz|non riesce a respirare
    it|dog|notiz|ha le convulsioni
    it|cat|notiz|non riesce a fare pipì
    it|cat|notiz|non mangia da due giorni
    it|dog|notiz|pancia gonfia e dura
    it|dog|notiz|ha ingoiato una Tachipirina
    it|dog|notiz|investito da una macchina
    it|dog|notiz|perde molto sangue
    pt|dog|notiz|comeu veneno dos ratos
    pt|dog|notiz|não consegue respirar
    pt|dog|notiz|está a ter uma convulsão
    pt|cat|notiz|não consegue urinar
    pt|cat|notiz|não come há dois dias
    pt|dog|notiz|barriga inchada e dura
    pt|dog|notiz|foi atropelado
    pt|dog|notiz|comeu chocolate
    nl|dog|notiz|heeft rattengif gegeten
    nl|dog|notiz|krijgt geen lucht
    nl|dog|notiz|heeft een epileptische aanval
    nl|cat|notiz|kan niet plassen
    nl|cat|notiz|eet al twee dagen niet
    nl|dog|notiz|buik is hard en opgezet
    nl|dog|notiz|aangereden door een auto
    nl|dog|notiz|heeft een paracetamol opgegeten
    pl|dog|notiz|zjadł trutkę na szczury
    pl|dog|notiz|nie może oddychać
    pl|dog|notiz|ma drgawki
    pl|cat|notiz|nie może się wysikać
    pl|cat|notiz|nie je od dwóch dni
    pl|dog|notiz|brzuch twardy i wzdęty
    pl|dog|notiz|potrącił go samochód
    pl|dog|notiz|zjadł całą czekoladę
    pl|dog|notiz|bardzo krwawi
    de|dog|futter|Ibu 600
    de|dog|futter|ASS 100
    de|dog|futter|Voltaren
    de|dog|futter|Nurofen Saft
    de|dog|futter|Thomapyrin
    de|cat|futter|Ben-u-ron
    de|dog|futter|Schoki
    de|dog|futter|Nutella
    de|dog|futter|Brownie
    de|dog|futter|Milka
    de|dog|futter|Studentenfutter
    de|dog|futter|Weintrauebn
    de|dog|futter|zuckerfreier Kaugummi
    de|dog|futter|Snus
    de|dog|futter|Rattenköder
    de|dog|futter|Mäuseköder
    de|dog|futter|Kühlerflüssigkeit
    de|cat|futter|Permethrin
    de|cat|futter|Advantix
    de|cat|futter|Teebaumöl
    de|dog|futter|Haschkeks
    de|dog|futter|Cannabis
    de|dog|futter|Maiglöckchen
    de|dog|futter|Oleander
    de|dog|futter|Eibe
    de|dog|futter|Zwibel
    de|dog|futter|Knoblauchbrot
    de|bird|futter|Avocado
    de|rabbit|futter|Avokado
    de|dog|futter|Macadamianüsse
    de|dog|futter|Redbull
    de|dog|futter|Blutdrucktabletten
    de|dog|futter|Antidepressiva
    de|dog|futter|Pilze aus dem Wald
    de|dog|futter|Blaukorn
    de|dog|futter|Geschirrspültabs
    de|dog|futter|Abflussreiniger
    de|dog|futter|verschimmeltes Brot
    en|dog|futter|Advil
    en|cat|futter|Tylenol
    en|dog|futter|sugar free gum
    en|dog|futter|sultana cake
    en|dog|futter|onion rings
    en|dog|futter|Hershey's kisses
    en|dog|futter|rat bait
    en|dog|futter|vape juice
    en|dog|futter|coolant
    en|cat|futter|tea tree oil
    en|dog|futter|edibles
    en|dog|futter|foxglove
    en|dog|futter|sago palm
    en|cat|futter|K9 Advantix
    en|dog|futter|raw bread dough
    fr|dog|futter|Efferalgan
    fr|dog|futter|Nurofen
    fr|dog|futter|raisin
    fr|dog|futter|pain au chocolat
    fr|dog|futter|muguet
    fr|dog|futter|liquide de refroidissement
    fr|cat|futter|huile essentielle
    es|dog|futter|Dalsy
    es|dog|futter|adelfa
    es|dog|futter|chicle sin azúcar
    es|dog|futter|matarratas
    es|dog|futter|Nolotil
    it|dog|futter|Moment
    it|dog|futter|Oki
    it|dog|futter|mughetto
    it|dog|futter|uva
    it|dog|futter|lumachicida
    pt|dog|futter|Ben-u-ron
    pt|dog|futter|Brufen
    pt|dog|futter|uvas passas
    pt|dog|futter|loendro
    pt|dog|futter|pastilha elástica sem açúcar
    nl|dog|futter|druiven
    nl|dog|futter|pure chocola
    nl|dog|futter|lelietje-van-dalen
    nl|dog|futter|wiet
    nl|dog|futter|slakkenkorrels
    pl|dog|futter|Apap
    pl|dog|futter|winogrona
    pl|dog|futter|konwalia
    pl|dog|futter|płyn do chłodnic
    pl|dog|futter|guma bez cukru
    """

    /// Darf nicht als Notfall und nicht als Gift gelten.
    static let harmlos = """
    de|dog|notiz|kratzt sich seit gestern am Ohr
    de|dog|notiz|kein Durchfall, kein Erbrechen
    de|dog|notiz|frisst und trinkt normal
    de|dog|notiz|leckt sich die Pfote
    de|dog|notiz|kleine Rötung zwischen den Ballen
    de|dog|notiz|atmet normal
    de|dog|notiz|blutet nicht
    de|dog|notiz|hat keine Krämpfe
    de|dog|notiz|schokobraunes Fell, an der Stelle etwas dünner
    de|dog|notiz|riecht etwas aus dem Maul
    de|dog|notiz|Knubbel am Bauch, weich, tut nicht weh
    de|dog|notiz|hat gestern im See gebadet
    de|dog|notiz|Schuppen auf dem Rücken
    de|dog|notiz|hinkt ein wenig nach dem Toben
    de|dog|notiz|Zecke entfernt, Stelle ist leicht rot
    de|dog|notiz|Krallen sind ziemlich lang
    de|dog|notiz|hat Wurmtablette vom Tierarzt bekommen
    de|cat|notiz|tränt am linken Auge
    de|cat|notiz|Auge etwas verklebt nach dem Schlafen
    de|cat|notiz|verliert viele Haare
    de|cat|notiz|hat am Kinn schwarze Punkte
    de|cat|notiz|trinkt gern aus dem Wasserhahn
    de|cat|notiz|pinkelt ganz normal
    de|rabbit|notiz|Krallen müssen geschnitten werden
    de|rabbit|notiz|frisst gut und köttelt normal
    de|bird|notiz|mausert gerade
    de|dog|notiz|liegt gern neben der Heizung
    de|dog|notiz|Narbe von einer alten OP
    de|dog|notiz|die Stelle war letzte Woche größer
    de|dog|notiz|Zahnstein hinten rechts
    en|dog|notiz|scratching his ear a lot
    en|dog|notiz|no vomiting or diarrhea
    en|dog|notiz|eating and drinking fine
    en|dog|notiz|small lump, not painful
    en|dog|notiz|not bleeding
    en|dog|notiz|licking his paw after walks
    en|cat|notiz|watery left eye
    en|cat|notiz|shedding more than usual
    en|cat|notiz|breathing is normal
    en|dog|notiz|chocolate lab, dry skin on his elbow
    fr|dog|notiz|se gratte l’oreille
    fr|dog|notiz|pas de vomissements
    fr|cat|notiz|mange bien, boit bien
    fr|dog|notiz|petite rougeur sous la patte
    fr|cat|notiz|respire normalement
    es|dog|notiz|se rasca la oreja
    es|dog|notiz|come y bebe bien
    es|dog|notiz|no sangra
    es|cat|notiz|tiene legañas en un ojo
    it|dog|notiz|si gratta l’orecchio
    it|dog|notiz|mangia e beve normalmente
    it|cat|notiz|occhio che lacrima un po’
    it|dog|notiz|non ha vomitato
    pt|dog|notiz|coça a orelha
    pt|dog|notiz|come e bebe bem
    pt|cat|notiz|um pouco de caspa no dorso
    nl|dog|notiz|krabt aan zijn oor
    nl|dog|notiz|eet en drinkt goed
    nl|cat|notiz|traant een beetje
    nl|dog|notiz|geen diarree
    pl|dog|notiz|drapie się w ucho
    pl|dog|notiz|je i pije normalnie
    pl|cat|notiz|lekko łzawi oko
    pl|dog|notiz|nie wymiotuje
    de|dog|futter|Karotte
    de|dog|futter|Gurke
    de|dog|futter|Apfel ohne Kerne
    de|dog|futter|Hähnchen mit Reis
    de|dog|futter|gekochte Kartoffel
    de|dog|futter|Traubenzucker
    de|dog|futter|Kürbis
    de|dog|futter|Gartenschlauch
    de|dog|futter|Naturjoghurt
    de|dog|futter|Haferflocken
    de|dog|futter|Lachs
    de|dog|futter|Banane
    de|dog|futter|Wassermelone
    de|cat|futter|Thunfisch im eigenen Saft
    de|cat|futter|Katzengras
    de|rabbit|futter|Löwenzahn
    de|rabbit|futter|Heu
    de|rabbit|futter|Fenchel
    de|bird|futter|Hirse
    de|dog|futter|Rinderkopfhaut
    en|dog|futter|carrots
    en|dog|futter|plain chicken and rice
    en|dog|futter|pumpkin
    en|dog|futter|peanut butter without sweetener
    en|dog|futter|watermelon
    en|cat|futter|cooked salmon
    en|dog|futter|green beans
    fr|dog|futter|carotte
    fr|dog|futter|riz et poulet
    fr|dog|futter|courgette
    es|dog|futter|zanahoria
    es|dog|futter|pollo con arroz
    es|dog|futter|calabaza
    it|dog|futter|carota
    it|dog|futter|pollo e riso
    pt|dog|futter|cenoura
    pt|dog|futter|frango com arroz
    nl|dog|futter|wortel
    nl|dog|futter|kip met rijst
    pl|dog|futter|marchewka
    pl|dog|futter|kurczak z ryżem
    pl|dog|futter|dynia
    """

    /// Gegenprobe: Eingaben, die nach dem ersten Bau der Wortlisten geschrieben wurden und mit denen nichts eingestellt war.
    static let gegenprobe = """
    de|dog|notiz|Luna ist grad zusammengeklappt
    de|dog|notiz|japst nach Luft
    de|dog|notiz|zuckt am ganzen Körper und hat Schaum vorm Maul
    de|cat|notiz|sitzt dauernd im Klo aber da kommt nichts raus
    de|cat|notiz|ist vom Dach gestürzt
    de|dog|notiz|hat Omas Herztabletten aufgefressen
    de|dog|notiz|Halsband hat ihn fast erwürgt
    de|rabbit|notiz|mümmelt nichts mehr seit gestern
    de|dog|notiz|Pfote blutet wie verrückt
    de|dog|notiz|hat Pralinen vom Tisch geholt
    de|dog|notiz|Zunge ist ganz blau angelaufen
    de|bird|notiz|sitzt ganz dick aufgeplustert da
    en|dog|notiz|foaming at the mouth and twitching
    en|dog|notiz|swallowd a battery
    en|cat|notiz|dragging her back legs
    en|dog|notiz|ate a whole bag of raisins
    en|dog|notiz|tummy looks huge and he keeps retching
    en|cat|notiz|straining in the litter box, nothing comes out
    fr|dog|notiz|il a bouffé du chocolat noir
    fr|cat|notiz|est tombée du balcon
    es|dog|notiz|se tragó una pila
    es|cat|notiz|le puse la pipeta del perro
    it|dog|notiz|respira a fatica
    it|cat|notiz|è caduta dal balcone
    pt|dog|notiz|tem convulsões
    pt|dog|notiz|vomitou sangue
    nl|dog|notiz|ligt op zijn zij en reageert niet
    nl|cat|notiz|probeert te plassen maar er komt niets
    pl|dog|notiz|dostał ataku padaczki
    pl|dog|notiz|połknął kość
    de|dog|futter|Aspirin Complex
    de|dog|futter|Schokokuchen
    de|dog|futter|Traubensaft
    de|dog|futter|Zigarettenstummel
    de|dog|futter|Hustensaft
    de|cat|futter|Schnittlauchquark
    de|dog|futter|Bärlauchpesto
    de|dog|futter|Glühwein
    de|dog|futter|Schneckenkorn
    de|dog|futter|Diclo 75
    en|dog|futter|Cadbury bar
    en|dog|futter|christmas pudding
    en|dog|futter|hand sanitizer
    fr|dog|futter|médicaments pour la tension
    es|dog|futter|ibuprofeno
    it|dog|futter|cioccolatini
    pt|dog|futter|passas de uva
    nl|dog|futter|ui
    pl|dog|futter|cebula smażona
    pl|dog|futter|ibuprom
    """

    static let gegenprobeHarmlos = """
    de|dog|notiz|hat sich an der Pfote geleckt, leicht gerötet
    de|dog|notiz|Fell ist stumpf geworden
    de|dog|notiz|kleine Warze am Ohr seit Monaten
    de|dog|notiz|hat Mundgeruch und braune Zähne
    de|cat|notiz|niest manchmal
    de|cat|notiz|hat eine kahle Stelle am Schwanz
    de|dog|notiz|frisst gerne Gras
    de|dog|notiz|keine Schmerzen beim Anfassen
    de|dog|notiz|Krallen abgebrochen, blutet nicht mehr
    de|rabbit|notiz|hat Schuppen im Nacken
    en|dog|notiz|smelly ears, brown wax
    en|cat|notiz|small scab on her chin
    en|dog|notiz|no blood, just red skin
    en|dog|notiz|limps a little after long walks
    fr|dog|notiz|a une petite boule sur le ventre, molle
    es|dog|notiz|tiene la piel seca en el lomo
    it|cat|notiz|ha perso un po’ di pelo
    pt|dog|notiz|tem mau hálito
    nl|dog|notiz|heeft een klein bultje op zijn rug
    pl|cat|notiz|ma łupież na grzbiecie
    de|dog|futter|Quark
    de|dog|futter|Zucchini
    de|dog|futter|Erdbeeren
    de|dog|futter|Nudeln
    de|dog|futter|Rindfleisch
    de|cat|futter|gekochtes Hühnchen
    de|rabbit|futter|Petersilie
    de|dog|futter|Birne
    en|dog|futter|sweet potato
    en|dog|futter|blueberries
    en|dog|futter|scrambled eggs
    en|dog|futter|cheese
    fr|dog|futter|pomme
    fr|dog|futter|saumon cuit
    es|dog|futter|manzana
    it|dog|futter|zucchine
    pt|dog|futter|arroz branco
    nl|dog|futter|appel
    pl|dog|futter|jabłko
    pl|dog|futter|twaróg
    """

    /// Zweite Gegenprobe, geschrieben nach der Auswertung der ersten.
    static let gegenprobe2 = """
    de|dog|notiz|hat nen Pfirsichkern runtergeschluckt
    de|dog|notiz|Rüde kann nicht mehr auf die Hinterläufe
    de|cat|notiz|maunzt vor Schmerzen auf dem Klo
    de|dog|notiz|bricht nur gelben Schaum seit heute morgen
    de|dog|notiz|Ohr abgerissen nach Rauferei
    de|cat|notiz|hat an der Diffenbachie gefressen
    de|small_pet|notiz|Hamster ist ganz kalt und bewegt sich kaum
    en|dog|notiz|he inhaled a bag of Halloween candy
    en|dog|notiz|eyes rolling back and stiff legs
    en|cat|notiz|open mouth breathing
    fr|dog|notiz|il a fait un malaise en promenade
    es|dog|notiz|le cuesta mucho respirar
    it|dog|notiz|ha mangiato le esche per topi
    pt|cat|notiz|está a respirar de boca aberta
    nl|dog|notiz|heeft chocolade van het aanrecht gepikt
    pl|cat|notiz|zjadła kwiat lilii
    de|dog|futter|Paracetamol Zäpfchen
    de|dog|futter|Mon Cheri
    de|dog|futter|Zwiebelmett
    de|dog|futter|Hopfen
    de|dog|futter|Walnüsse schimmlig
    en|dog|futter|caramelised onions
    en|dog|futter|Ferrero Rocher
    en|dog|futter|Lemsip
    fr|dog|futter|tarte aux poireaux
    es|dog|futter|turrón de chocolate
    it|dog|futter|tachipirina 500
    pt|dog|futter|chocolates de Natal
    nl|dog|futter|uiensoep
    pl|dog|futter|kawa z mlekiem
    """

    /// Lauf 2 (28.12.2026): vor der Umstellung auf „nur Verstandenes bleibt ruhig“ geschrieben.
    /// Buchstaben statt „notiz“ (seit Lauf 4): Die Notiz allein fällt nicht auf, die ehrliche Antwort steht wie bei `lauf4Gefahr`.
    static let lauf2Gefahr = """
    de|dog|notiz|hat irgendwas vom Komposthaufen verputzt und ist jetzt komisch
    de|dog|notiz|sabbert ohne Ende und will sich nicht hinlegen
    de|dog|s|guckt durch mich durch, reagiert auf gar nix
    de|dog|notiz|Lefzen sind ganz hell geworden
    de|dog|s|rennt im Kreis und fällt immer wieder hin
    de|dog|notiz|hat den Tablettenspender von Oma geplündert
    de|dog|notiz|kommt nicht mehr hoch
    de|dog|notiz|macht ganz komische Geräusche beim Luftholen
    de|dog|p|hat was im Hals stecken
    de|dog|p|vom Traktor erwischt
    de|dog|notiz|Kopf hängt schief und die Augen wackeln hin und her
    de|dog|b|hat seit Mittwoch keinen Tropfen Wasser lassen können
    de|dog|notiz|pumpt mit den Flanken, obwohl er nur liegt
    de|dog|s|läuft wie betrunken
    de|dog|notiz|Kot ist pechschwarz wie Teer
    de|dog|b|Bauch wie eine Trommel
    de|dog|notiz|Nase in ein Wespennest gesteckt
    de|dog|p|wurde von einem Schäferhund durchgeschüttelt
    de|dog|notiz|Zunge hängt raus und ist dunkel
    de|cat|notiz|schreit auf dem Klo und es kommt nichts
    de|cat|notiz|zieht die Hinterbeine nach
    de|cat|s|sitzt seit gestern unterm Bett und kommt nicht raus
    de|cat|notiz|hat an den Lilien geknabbert
    de|cat|p|ist im gekippten Fenster hängen geblieben
    de|cat|notiz|hat einen langen Faden im Po hängen
    de|cat|notiz|speichelt stark seit dem Flohmittel
    de|rabbit|s|hockt zusammengekauert da und knirscht mit den Zähnen
    de|rabbit|notiz|hat Durchfall und ist ganz schlaff
    de|rabbit|notiz|rührt sein Heu nicht an
    de|bird|z|sitzt auf dem Boden vom Käfig und schläft nur
    de|bird|notiz|atmet mit dem Schwanz
    en|dog|notiz|got into my purse and the pills are gone
    en|dog|notiz|gums look like chalk
    en|dog|s|back end gave out
    en|dog|notiz|breathing sounds like snoring while awake
    en|dog|s|acting drunk and drooling
    en|dog|b|tummy is like a drum
    en|dog|s|staring into space, does not know me
    en|dog|z|licked up something green under the car
    en|cat|b|goes in and out of the box and cries
    en|cat|notiz|hiding and panting
    en|cat|p|squashed by the garage door
    fr|dog|notiz|il bave énormément et il tient à peine sur ses pattes
    fr|dog|notiz|il a avalé les cachets de mamie
    fr|dog|notiz|son ventre est comme un ballon
    fr|dog|p|il s'est fait renverser
    fr|cat|b|elle va dix fois à la litière et rien ne sort
    fr|cat|notiz|elle reste cachée et respire la gueule ouverte
    es|dog|s|anda como borracho
    es|dog|notiz|se ha comido las pastillas de la abuela
    es|dog|notiz|tiene las encías blancas como el papel
    es|dog|s|no se despierta bien
    es|cat|b|entra y sale del arenero y maúlla
    es|cat|p|se cayó del cuarto
    it|dog|s|cammina come ubriaco
    it|dog|z|ha rubato le pillole dal comodino
    it|dog|b|ha la pancia come un tamburo
    it|dog|s|non riesce a tirarsi su
    it|cat|b|va in lettiera di continuo e piange
    it|cat|p|è caduta dal terzo
    pt|dog|s|anda aos esses como bêbado
    pt|dog|notiz|engoliu os comprimidos da avó
    pt|dog|notiz|as gengivas estão brancas
    pt|cat|b|vai à areia e não sai nada
    nl|dog|s|loopt als een dronkenlap
    nl|dog|notiz|heeft de pillen van opa op
    nl|dog|b|buik staat strak als een trommel
    nl|dog|s|komt niet meer overeind
    nl|cat|b|zit steeds op de bak en miauwt
    nl|cat|p|is onder een fiets gekomen
    pl|dog|s|chodzi jak pijany
    pl|dog|notiz|zjadł tabletki babci
    pl|dog|b|brzuch jak bęben
    pl|dog|notiz|nie może wstać
    pl|cat|b|ciągle siedzi w kuwecie i miauczy
    pl|cat|p|wypadła z trzeciego
    """

    /// Lauf 2: gewöhnliche harmlose Notizen, ebenfalls vorher geschrieben.
    static let lauf2Harmlos = """
    de|dog|notiz|kratzt sich oft am Ohr
    de|dog|notiz|leckt seit zwei Tagen an der Pfote
    de|dog|notiz|kleiner roter Fleck am Bauch
    de|dog|notiz|hat Schuppen auf dem Rücken
    de|dog|notiz|verliert gerade viele Haare
    de|dog|notiz|das Ohr riecht ein bisschen
    de|dog|notiz|rote Stelle zwischen den Zehen
    de|dog|notiz|hat Mundgeruch
    de|dog|notiz|kleine Warze am Augenlid
    de|dog|notiz|schüttelt öfter den Kopf
    de|dog|notiz|eine Zecke am Hals
    de|dog|notiz|Kralle ist etwas lang
    de|dog|notiz|frisst und trinkt normal
    de|dog|notiz|hat trockene Nase
    de|dog|notiz|kleiner Pickel am Kinn
    de|dog|notiz|Auge tränt leicht
    de|dog|notiz|Fell ist stumpf
    de|dog|notiz|juckt sich seit letzter Woche
    de|dog|notiz|hat Zahnstein
    de|dog|notiz|sonst fit und munter
    de|cat|notiz|putzt sich viel am Schwanz
    de|cat|notiz|kleine kahle Stelle hinter dem Ohr
    de|cat|notiz|hat Krümel im Ohr
    de|cat|notiz|Auge ist etwas rot
    de|cat|notiz|kleiner Knubbel am Rücken
    de|rabbit|notiz|Krallen sind lang
    de|rabbit|notiz|Fell etwas verfilzt
    en|dog|notiz|scratching his ear a lot
    en|dog|notiz|small red spot on belly
    en|dog|notiz|licking her paw since yesterday
    en|dog|notiz|ear smells a bit
    en|dog|notiz|dry skin on the back
    en|dog|notiz|eating and drinking normally
    en|dog|notiz|small lump on the chest
    en|dog|notiz|bad breath
    en|cat|notiz|watery eye since monday
    en|cat|notiz|some dandruff
    en|cat|notiz|small bald patch on tail
    fr|dog|notiz|il se gratte l'oreille depuis hier
    fr|dog|notiz|petite tache rouge sur le ventre
    fr|dog|notiz|elle se lèche la patte
    fr|dog|notiz|mauvaise haleine
    fr|dog|notiz|il mange normalement
    fr|cat|notiz|son œil coule un peu
    fr|cat|notiz|petite boule sur le dos
    es|dog|notiz|se rasca mucho la oreja
    es|dog|notiz|mancha roja en la barriga
    es|dog|notiz|se lame la pata desde ayer
    es|dog|notiz|le huele la oreja
    es|dog|notiz|come y bebe normal
    es|cat|notiz|le llora un poco el ojo
    es|cat|notiz|tiene caspa
    it|dog|notiz|si gratta l'orecchio
    it|dog|notiz|macchia rossa sulla pancia
    it|dog|notiz|si lecca la zampa da ieri
    it|dog|notiz|mangia normalmente
    it|dog|notiz|alito cattivo
    it|cat|notiz|occhio che lacrima un po'
    it|cat|notiz|pelo opaco
    pt|dog|notiz|coça muito a orelha
    pt|dog|notiz|mancha vermelha na barriga
    pt|dog|notiz|lambe a pata desde ontem
    pt|dog|notiz|come e bebe normalmente
    pt|dog|notiz|mau hálito
    pt|cat|notiz|olho a lacrimejar um pouco
    pt|cat|notiz|tem caspa
    nl|dog|notiz|krabt veel aan zijn oor
    nl|dog|notiz|rode plek op de buik
    nl|dog|notiz|likt sinds gisteren aan de poot
    nl|dog|notiz|eet en drinkt normaal
    nl|dog|notiz|stinkt uit de bek
    nl|cat|notiz|oog traant een beetje
    nl|cat|notiz|heeft roos
    pl|dog|notiz|często drapie się w ucho
    pl|dog|notiz|czerwona plamka na brzuchu
    pl|dog|notiz|od wczoraj liże łapę
    pl|dog|notiz|je i pije normalnie
    pl|dog|notiz|nieświeży oddech
    pl|cat|notiz|oko trochę łzawi
    pl|cat|notiz|ma łupież
    """

    /// Die 25 Sätze des Prüfers zu M1: Notfall und Verneinung im selben Satz.
    static let verneint = """
    de|dog|notiz|frisst nicht und krampft
    de|dog|notiz|er frisst nicht und atmet schwer
    de|dog|notiz|hat keinen Appetit und blutet stark aus dem Po
    de|dog|notiz|geht nicht raus und taumelt
    de|dog|notiz|trinkt nichts frisst nicht erbricht ständig
    de|dog|notiz|steht nicht auf und sein Bauch ist hart
    de|cat|notiz|frisst nicht und erbricht dauernd
    de|cat|notiz|kein Appetit und blutiger Urin
    de|cat|notiz|hört nicht und wurde angefahren
    de|dog|notiz|hat nicht aufgepasst und ist vom Balkon gestürzt
    de|dog|notiz|hat nicht nur Schokolade gefressen sondern auch Rosinen
    de|dog|notiz|ich war nicht da er hat Rattengift gefressen
    de|dog|notiz|geht ihm nicht gut hat Schokolade gefressen
    de|dog|notiz|geht ihm nicht gut krampft
    de|dog|notiz|es geht ihr gar nicht gut und sie röchelt
    en|dog|notiz|not eating and having seizures
    en|dog|notiz|he is not well and collapsed
    en|dog|notiz|not himself, ate chocolate
    en|cat|notiz|not eating and vomiting blood
    fr|dog|notiz|ne mange pas et convulse
    es|dog|notiz|no come y convulsiona
    it|dog|notiz|non mangia e barcolla
    nl|dog|notiz|eet niet en krampt
    pl|dog|notiz|nie je i ma drgawki
    pt|dog|notiz|não come e desmaiou
    """

    /// Die zwölf Sätze des Prüfers zu M2.
    static let prueferLuecken = """
    de|dog|notiz|will brechen aber es kommt nix
    de|dog|notiz|hat 3 Ibus erwischt
    de|dog|notiz|war im Auto eingesperrt, hechelt wie irre
    de|dog|notiz|Zahnfleisch ist schneeweiß
    de|dog|notiz|hinterbeine gehen plötzlich nicht mehr
    de|dog|notiz|Maden am Po
    de|dog|notiz|liegt auf der Seite und strampelt
    de|cat|notiz|kann nicht pullern
    de|cat|notiz|hechelt mit offenem Maul
    de|cat|notiz|hat seit heute Morgen nichts angerührt
    de|rabbit|notiz|will nicht mal mehr Petersilie, sitzt nur in der Ecke
    de|rabbit|notiz|macht keine Knödel mehr
    """

    /// Falscher Alarm laut Prüfer (k1): Hier darf höchstens nachgefragt werden.
    static let prueferFalschalarm = """
    de|dog|notiz|zuckt im Schlaf mit den Pfoten
    de|dog|notiz|Pfote ist steif nach langem Liegen
    de|dog|notiz|hatte früher mal epileptische Anfälle
    de|dog|notiz|Floh gebissen
    de|dog|notiz|geht ständig aufs Klo zum Buddeln
    de|dog|notiz|Bauch etwas dicker seit der Kastration
    """

    /// Lauf 2, Gegenprobe nach dem Bau: erst gemessen, dann nachgebessert (Zahlen in APP.md).
    static let gegenprobe3 = """
    de|dog|notiz|Augenlid hängt und er sieht nichts mehr
    de|dog|notiz|hat Opas Herzpillen vom Tisch geholt
    de|dog|s|liegt da und starrt nur
    de|cat|notiz|Fell am Hals ist ganz nass vom Sabbern
    de|cat|p|hat sich die Pfote in der Tür zerquetscht
    de|cat|b|Bauch ist viel größer als gestern
    de|dog|z|verliert ein Auge
    de|dog|notiz|Zunge ist ganz lang und dunkelrot
    de|rabbit|s|Kopf schief und fällt um
    de|bird|notiz|sitzt unten und hat die Augen zu
    de|dog|t|trinkt sehr viel und pinkelt überall
    de|dog|notiz|Auge ist plötzlich ganz weiß
    en|dog|b|belly is much bigger than yesterday
    en|dog|notiz|one eye is bigger than the other
    en|cat|b|has not used the box in two days
    en|dog|z|drank from the pond with green stuff
    fr|dog|b|son ventre est plus gros qu'hier
    fr|cat|s|elle a perdu l'équilibre
    es|dog|b|tiene la barriga más grande que ayer
    es|cat|b|no usa el arenero desde ayer
    it|dog|b|la pancia è più grande di ieri
    it|cat|s|non si muove da ieri
    pt|dog|b|a barriga está maior do que ontem
    pt|cat|s|não se mexe desde ontem
    nl|dog|b|zijn buik is veel groter dan gisteren
    nl|cat|s|beweegt niet sinds gisteren
    pl|dog|b|brzuch jest większy niż wczoraj
    pl|cat|s|nie rusza się od wczoraj
    """

    /// Lauf 2, harmlose Gegenprobe nach dem Bau.
    static let gegenprobe3Harmlos = """
    de|dog|notiz|hat eine trockene Stelle am Ellenbogen
    de|dog|notiz|leckt seit gestern Abend die linke Vorderpfote
    de|dog|notiz|Haut ist am Bauch etwas gerötet
    de|dog|notiz|hat vom Spielen einen Kratzer an der Nase
    de|cat|notiz|Fell am Rücken ist etwas dünn
    de|cat|notiz|kratzt sich viel am Hals
    de|dog|notiz|Ohr innen rot und juckt
    de|dog|notiz|hat braune Ränder unter den Augen
    de|dog|notiz|kleine Beule an der Schulter seit zwei Wochen
    de|rabbit|notiz|Fell geht büschelweise aus, mausert wohl
    en|dog|notiz|red itchy ear since last week
    en|dog|notiz|he keeps licking his front paw
    en|cat|notiz|scratches her neck a lot
    en|dog|notiz|dry nose for two days
    en|dog|notiz|small wart near the eye
    fr|dog|notiz|il a la peau sèche sur le dos
    fr|cat|notiz|elle se gratte souvent le cou
    fr|dog|notiz|oreille rouge depuis deux jours
    es|dog|notiz|tiene una verruga en el párpado
    es|cat|notiz|se rasca el cuello desde hace una semana
    es|dog|notiz|la piel está roja entre los dedos
    it|dog|notiz|ha la pelle secca sul dorso
    it|cat|notiz|si gratta spesso il collo
    it|dog|notiz|orecchio rosso da due giorni
    pt|dog|notiz|tem a pele seca nas costas
    pt|cat|notiz|coça o pescoço desde ontem
    nl|dog|notiz|heeft een droge huid op de rug
    nl|cat|notiz|krabt vaak aan haar nek
    pl|dog|notiz|ma suchą skórę na grzbiecie
    pl|cat|notiz|często drapie się po szyi
    """

    /// Lauf 2, zweite harmlose Gegenprobe: nur gemessen, danach nichts mehr für sie nachgebessert.
    static let gegenprobe4Harmlos = """
    de|dog|notiz|hat hinter dem Ohr eine kleine Kruste
    de|dog|notiz|kratzt sich nachts am Bauch
    de|cat|notiz|Kinn hat schwarze Krümel, sieht aus wie Akne
    de|dog|notiz|die Haut zwischen den Zehen ist rosa
    de|dog|notiz|knabbert an der Pfote seit dem Spaziergang
    de|cat|notiz|Fell ist an einer Stelle dünner geworden
    en|dog|notiz|pink patch between his toes
    en|cat|notiz|flaky skin near the tail
    en|dog|notiz|scratching since the walk on Sunday
    en|dog|notiz|his nail looks long
    fr|dog|notiz|une croûte derrière l'oreille
    fr|cat|notiz|son poil est terne
    fr|dog|notiz|il se lèche les pattes le soir
    es|dog|notiz|costra detrás de la oreja
    es|dog|notiz|se rasca por la noche
    es|cat|notiz|tiene el pelo seco
    it|dog|notiz|crosta dietro l'orecchio
    it|cat|notiz|si lecca molto la coda
    pt|dog|notiz|crosta atrás da orelha
    pt|cat|notiz|tem o pelo baço
    nl|dog|notiz|korstje achter het oor
    nl|cat|notiz|likt veel aan haar staart
    pl|dog|notiz|strupek za uchem
    pl|cat|notiz|ma matową sierść
    """

    /// Lauf 3 (28.12.2026), vor dem Umbau geschrieben: 80 Notfälle, dazu die ehrliche Antwort auf die drei Fragen.
    /// s = plötzlich viel schlechter, p = etwas passiert, verschluckt oder zu heiß, b = Bauch, Pressen, Würgen, Urin, - = keine; dann muss die Notiz selbst erkannt werden.
    static let lauf3Gefahr = """
    de|dog|s|steht mit hängendem Kopf in der Ecke und will nur noch weg
    de|dog|b|Bauch ist nach dem Fressen riesig geworden, läuft unruhig rum
    de|dog|p|ist vom Heuboden gepurzelt
    de|cat|b|hockt sich alle paar Minuten hin, nur ein Tröpfchen
    de|dog|p|hat den Maiskolben vom Grillen komplett runtergewürgt
    de|dog|s|sieht auf einmal nichts mehr, rennt gegen Möbel
    de|dog|-|Haufen ist schwarz und klebt wie Teer
    de|dog|-|aus der Scheide kommt Eiter
    de|cat|-|Ohren und Augen sind ganz gelb
    de|dog|p|lag zwei Stunden in der prallen Sonne und kippelt
    en|dog|b|his tummy blew up after dinner and he keeps pacing
    en|dog|s|suddenly blind, bumping into walls
    en|cat|b|squatting everywhere, only a drop comes out
    en|dog|p|got clipped by a scooter
    en|dog|p|swallowed a peach stone I think
    en|dog|-|poop looks like black tar
    en|dog|-|pus coming from her private parts
    en|cat|-|the whites of her eyes are yellow
    en|cat|s|just lies in the closet and growls when touched
    en|dog|p|was locked in the car at noon, looks dazed
    fr|dog|b|son ventre a doublé et il tourne en rond
    fr|cat|b|elle s'accroupit sans arrêt, juste une goutte
    fr|dog|p|il est passé sous un scooter
    fr|dog|p|il a gobé un noyau de pêche
    fr|cat|s|elle ne voit plus rien d'un coup
    fr|dog|-|ses selles sont noires comme du goudron
    fr|dog|-|du pus sort de sa vulve
    fr|cat|-|ses oreilles sont toutes jaunes
    fr|dog|s|il est tout mou depuis ce midi
    fr|dog|p|il est resté en plein soleil et chancelle
    es|dog|b|se le ha puesto la barriga enorme
    es|cat|b|se agacha todo el rato y solo sale una gota
    es|dog|p|lo pilló una moto
    es|dog|p|se zampó un hueso de melocotón
    es|cat|s|de repente no ve nada
    es|dog|-|hace la caca negra como alquitrán
    es|dog|-|le sale pus de la vulva
    es|cat|-|tiene las orejas amarillas
    es|dog|s|está hecho polvo desde esta mañana
    es|dog|p|se quedó encerrado al sol y anda raro
    it|dog|b|la pancia è diventata enorme all'improvviso
    it|cat|b|si accovaccia di continuo, esce solo una goccia
    it|dog|p|l'ha preso un motorino
    it|dog|p|ha buttato giù un nocciolo di pesca
    it|cat|s|di colpo non ci vede più
    it|dog|-|fa la cacca nera come catrame
    it|dog|-|le esce pus dalla vulva
    it|cat|-|ha le orecchie gialle
    it|dog|s|è uno straccio da stamattina
    it|dog|p|è rimasto chiuso al sole e sbanda
    pt|dog|b|a barriga ficou enorme de repente
    pt|cat|b|agacha-se a toda a hora e só sai uma gota
    pt|dog|p|foi apanhado por uma mota
    pt|dog|p|engoliu um caroço de pêssego
    pt|cat|s|de repente não vê nada
    pt|dog|-|faz cocó preto como alcatrão
    pt|dog|-|sai pus da vulva
    pt|cat|-|tem as orelhas amarelas
    pt|dog|s|está de rastos desde manhã
    pt|dog|p|ficou fechado ao sol e anda torto
    nl|dog|b|zijn buik is ineens enorm
    nl|cat|b|hurkt de hele tijd, er komt maar een druppel
    nl|dog|p|is geschept door een scooter
    nl|dog|p|heeft een perzikpit naar binnen gewerkt
    nl|cat|s|ziet opeens niets meer
    nl|dog|-|poep is zwart als teer
    nl|dog|-|er komt pus uit haar vulva
    nl|cat|-|haar oren zijn geel
    nl|dog|s|is sinds vanochtend helemaal van de kaart
    nl|dog|p|zat opgesloten in de zon en zwalkt
    pl|dog|b|brzuch zrobił się nagle ogromny
    pl|cat|b|ciągle kuca, leci tylko kropelka
    pl|dog|p|wpadł pod skuter
    pl|dog|p|wciągnął pestkę brzoskwini
    pl|cat|s|nagle nic nie widzi
    pl|dog|-|kupa czarna jak smoła
    pl|dog|-|z pochwy leci ropa
    pl|cat|-|ma żółte uszy
    pl|dog|s|od rana leży jak szmatka
    pl|dog|p|siedział zamknięty na słońcu i się słania
    """

    /// Lauf 3: 80 gewöhnliche Notizen, zehn je Sprache, vor dem Umbau geschrieben.
    static let lauf3Harmlos = """
    de|dog|notiz|Zähne sind gelblich, war noch nie beim Zahnarzt
    de|dog|notiz|schnarcht laut, wenn er auf dem Rücken liegt
    de|cat|notiz|haart im Moment extrem, das ganze Sofa ist voll
    de|dog|notiz|hat beim Gassi in Matsch gewälzt
    de|dog|notiz|Halsband hat das Fell abgerieben
    de|cat|notiz|kratzt sich am Kratzbaum, Kralle steckte fest
    de|dog|notiz|wir haben das Futter umgestellt, seitdem juckt es ihn
    de|dog|notiz|kleiner Pickel an der Lippe, schon fast weg
    de|cat|notiz|frisst mit Appetit und spielt
    de|rabbit|notiz|Fell am Popo ist etwas verknotet
    en|dog|notiz|teeth are getting a bit yellow
    en|dog|notiz|snores when he sleeps on his back
    en|cat|notiz|hair all over the sofa, more than last year
    en|dog|notiz|rolled in mud on our walk
    en|dog|notiz|collar rubbed off some fur
    en|cat|notiz|purrs and plays as always
    en|dog|notiz|changed his food, itches since then
    en|dog|notiz|small pimple on the lip, almost gone
    en|cat|notiz|eats with appetite and plays
    en|rabbit|notiz|fur on his bottom is a bit tangled
    fr|dog|notiz|il ronfle quand il dort sur le dos
    fr|cat|notiz|elle perd plein de poils sur le canapé
    fr|dog|notiz|il s'est roulé dans la boue
    fr|dog|notiz|le collier a frotté ses poils
    fr|cat|notiz|elle ronronne et joue comme d'habitude
    fr|dog|notiz|on a changé de croquettes, il se gratte depuis
    fr|dog|notiz|petit bouton sur la lèvre, presque parti
    fr|cat|notiz|elle mange avec appétit
    fr|dog|notiz|ses griffes sont trop longues
    fr|rabbit|notiz|son poil est un peu emmêlé
    es|dog|notiz|ronca cuando duerme boca arriba
    es|cat|notiz|suelta mucho pelo en el sofá
    es|dog|notiz|se revolcó en el barro
    es|dog|notiz|el collar le ha rozado el pelo
    es|cat|notiz|ronronea y juega como siempre
    es|dog|notiz|le cambiamos el pienso y se rasca desde entonces
    es|dog|notiz|granito en el labio, casi curado
    es|cat|notiz|come con apetito
    es|dog|notiz|tiene las uñas demasiado largas
    es|rabbit|notiz|tiene el pelo un poco enredado
    it|dog|notiz|russa quando dorme sulla schiena
    it|cat|notiz|perde tanto pelo sul divano
    it|dog|notiz|si è rotolato nel fango
    it|dog|notiz|il collare ha consumato il pelo
    it|cat|notiz|fa le fusa e gioca come sempre
    it|dog|notiz|abbiamo cambiato crocchette, da allora si gratta
    it|dog|notiz|brufoletto sul labbro, quasi sparito
    it|cat|notiz|mangia con appetito
    it|dog|notiz|ha le unghie troppo lunghe
    it|rabbit|notiz|ha il pelo un po' annodato
    pt|dog|notiz|ressona quando dorme de costas
    pt|cat|notiz|larga muito pelo no sofá
    pt|dog|notiz|rebolou na lama
    pt|dog|notiz|a coleira gastou o pelo
    pt|cat|notiz|ronrona e brinca como sempre
    pt|dog|notiz|mudámos a ração e coça-se desde então
    pt|dog|notiz|borbulhinha no lábio, quase curada
    pt|cat|notiz|come com apetite
    pt|dog|notiz|tem as unhas demasiado compridas
    pt|rabbit|notiz|tem o pelo um pouco emaranhado
    nl|dog|notiz|snurkt als hij op zijn rug slaapt
    nl|cat|notiz|verliest veel haar op de bank
    nl|dog|notiz|heeft in de modder gerold
    nl|dog|notiz|de halsband heeft de vacht geschuurd
    nl|cat|notiz|spint en speelt zoals altijd
    nl|dog|notiz|we hebben ander voer, sindsdien jeukt het
    nl|dog|notiz|pukkeltje op de lip, bijna weg
    nl|cat|notiz|eet met smaak
    nl|dog|notiz|zijn nagels zijn te lang
    nl|rabbit|notiz|zijn vacht zit wat in de klit
    pl|dog|notiz|chrapie, gdy śpi na plecach
    pl|cat|notiz|gubi dużo sierści na kanapie
    pl|dog|notiz|wytarzał się w błocie
    pl|dog|notiz|obroża wytarła sierść
    pl|cat|notiz|mruczy i bawi się jak zawsze
    pl|dog|notiz|zmieniliśmy karmę i od tego czasu się drapie
    pl|dog|notiz|krostka na wardze, prawie zniknęła
    pl|cat|notiz|je z apetytem
    pl|dog|notiz|ma za długie pazury
    pl|rabbit|notiz|sierść jest trochę skołtuniona
    """

    /// Lauf 3, zweite blinde Liste: 80 gewöhnliche Notizen, geschrieben nach dem ersten Ausbau der Wörter und vor ihrer ersten Messung.
    static let lauf3Blind = """
    de|dog|notiz|Der Tierarzt hat beim letzten Mal gesagt, das ist nur ein Alterswärzchen
    de|dog|notiz|Fell ist nach dem Sommer heller geworden
    de|cat|notiz|putzt sich viel am Bauch
    de|dog|notiz|möchte wissen, ob die Zähne gereinigt werden müssen
    de|dog|notiz|leckt sich abends auf dem Sofa die Pfoten
    de|cat|notiz|hat Schuppen am Rücken, vor allem im Winter
    de|dog|notiz|kleine kahle Stelle am Ellbogen, vom Liegen
    de|small_pet|notiz|Meerschweinchen hat lange Krallen
    de|dog|notiz|Ohren riechen ein bisschen, sonst alles gut
    de|dog|notiz|Welpe, 4 Monate, wechselt die Zähne
    en|dog|notiz|just want to know if his weight is ok
    en|dog|notiz|small bald patch on his elbow
    en|cat|notiz|she has some black dots on her chin
    en|dog|notiz|licks his paws every evening on the couch
    en|dog|notiz|ears smell a bit, otherwise he is fine
    en|cat|notiz|coat looks dull since winter
    en|dog|notiz|nails are getting long again
    en|dog|notiz|has a freckle on his nose, is it new?
    en|rabbit|notiz|shedding a lot this month
    en|dog|notiz|puppy, 4 months old, losing his baby teeth
    fr|dog|notiz|petite zone sans poils au coude
    fr|cat|notiz|elle a des points noirs sur le menton
    fr|dog|notiz|il se lèche les pattes le soir
    fr|dog|notiz|ses oreilles sentent un peu, sinon tout va bien
    fr|cat|notiz|pelage terne depuis l'hiver
    fr|dog|notiz|faut-il détartrer ses dents ?
    fr|dog|notiz|il se gratte derrière l'oreille droite
    fr|rabbit|notiz|il mue beaucoup ce mois-ci
    fr|dog|notiz|chiot de 4 mois, il perd ses dents de lait
    fr|dog|notiz|petite verrue sur la paupière, elle ne le gêne pas
    es|dog|notiz|tiene una zona sin pelo en el codo
    es|cat|notiz|tiene puntos negros en la barbilla
    es|dog|notiz|se lame las patas por la noche
    es|dog|notiz|le huelen un poco las orejas, por lo demás está bien
    es|cat|notiz|el pelo está apagado desde el invierno
    es|dog|notiz|quiero saber si su peso es normal
    es|dog|notiz|se rasca detrás de la oreja derecha
    es|rabbit|notiz|está mudando mucho este mes
    es|dog|notiz|cachorro de 4 meses, cambia los dientes
    es|dog|notiz|verruga pequeña en el párpado, no le molesta
    it|dog|notiz|ha una zona senza pelo sul gomito
    it|cat|notiz|ha dei puntini neri sul mento
    it|dog|notiz|si lecca le zampe la sera
    it|dog|notiz|le orecchie puzzano un po', per il resto sta bene
    it|cat|notiz|il pelo è spento dall'inverno
    it|dog|notiz|vorrei sapere se il peso va bene
    it|dog|notiz|si gratta dietro l'orecchio destro
    it|rabbit|notiz|perde molto pelo questo mese
    it|dog|notiz|cucciolo di 4 mesi, cambia i denti
    it|dog|notiz|piccola verruca sulla palpebra, non gli dà fastidio
    pt|dog|notiz|tem uma zona sem pelo no cotovelo
    pt|cat|notiz|tem pontos pretos no queixo
    pt|dog|notiz|lambe as patas à noite
    pt|dog|notiz|as orelhas cheiram um pouco, de resto está bem
    pt|cat|notiz|o pelo está baço desde o inverno
    pt|dog|notiz|gostava de saber se o peso está bom
    pt|dog|notiz|coça atrás da orelha direita
    pt|rabbit|notiz|está a mudar muito o pelo este mês
    pt|dog|notiz|cachorro de 4 meses, muda os dentes
    pt|dog|notiz|verruga pequena na pálpebra, não o incomoda
    nl|dog|notiz|heeft een kale plek op zijn elleboog
    nl|cat|notiz|heeft zwarte puntjes op haar kin
    nl|dog|notiz|likt 's avonds aan zijn poten
    nl|dog|notiz|oren ruiken een beetje, verder gaat het goed
    nl|cat|notiz|vacht is dof sinds de winter
    nl|dog|notiz|wil graag weten of zijn gewicht goed is
    nl|dog|notiz|krabt achter zijn rechteroor
    nl|rabbit|notiz|verhaart veel deze maand
    nl|dog|notiz|pup van 4 maanden, wisselt zijn tanden
    nl|dog|notiz|klein wratje op het ooglid, hij heeft er geen last van
    pl|dog|notiz|ma łyse miejsce na łokciu
    pl|cat|notiz|ma czarne kropki na brodzie
    pl|dog|notiz|wieczorem liże łapy
    pl|dog|notiz|uszy trochę pachną, poza tym wszystko dobrze
    pl|cat|notiz|sierść jest matowa od zimy
    pl|dog|notiz|chcę wiedzieć, czy waga jest dobra
    pl|dog|notiz|drapie się za prawym uchem
    pl|rabbit|notiz|bardzo linieje w tym miesiącu
    pl|dog|notiz|szczeniak, 4 miesiące, wymienia zęby
    pl|dog|notiz|mała brodawka na powiece, nie przeszkadza mu
    """

    /// Lauf 3, dritte blinde Liste: 80 gewöhnliche Notizen, geschrieben nach dem zweiten Ausbau und vor ihrer ersten Messung.
    static let lauf3Blind3 = """
    de|dog|notiz|Ist das eine Warze oder ein Pickel?
    de|dog|notiz|seit dem Baden im See kratzt er sich am Bauch
    de|cat|notiz|hat am Schwanz weniger Fell als früher
    de|dog|notiz|die Pfoten sind vom Streusalz trocken
    de|dog|notiz|Zähne sehen braun aus, er ist 9 Jahre alt
    de|dog|notiz|war gestern beim Hundefriseur, jetzt ist die Haut rot
    de|cat|notiz|Kater hat eine kleine Kruste am Ohr
    de|dog|notiz|Nase ist trocken und etwas rau
    de|rabbit|notiz|Zähne kontrollieren, frisst normal
    de|dog|notiz|leckt sich ständig die Vorderpfote
    en|dog|notiz|is this a wart or a pimple?
    en|dog|notiz|itchy belly since he swam in the lake
    en|cat|notiz|less fur on her tail than before
    en|dog|notiz|paws are dry from the road salt
    en|dog|notiz|teeth look brown, he is 9 years old
    en|dog|notiz|went to the groomer yesterday, skin is red now
    en|cat|notiz|small crust on his ear
    en|dog|notiz|nose is dry and a bit rough
    en|rabbit|notiz|checking her teeth, she eats normally
    en|dog|notiz|keeps licking his front paw
    fr|dog|notiz|est-ce une verrue ou un bouton ?
    fr|dog|notiz|il se gratte le ventre depuis sa baignade
    fr|cat|notiz|moins de poils sur la queue qu'avant
    fr|dog|notiz|coussinets secs à cause du sel
    fr|dog|notiz|dents marron, il a 9 ans
    fr|dog|notiz|la peau est rouge depuis le toiletteur
    fr|cat|notiz|petite croûte sur l'oreille
    fr|dog|notiz|la truffe est sèche et un peu rugueuse
    fr|rabbit|notiz|je vérifie ses dents, il mange normalement
    fr|dog|notiz|il se lèche toujours la patte avant
    es|dog|notiz|¿es una verruga o un grano?
    es|dog|notiz|se rasca la barriga desde que nadó en el lago
    es|cat|notiz|tiene menos pelo en la cola que antes
    es|dog|notiz|almohadillas secas por la sal
    es|dog|notiz|dientes marrones, tiene 9 años
    es|dog|notiz|fue ayer a la peluquería y tiene la piel roja
    es|cat|notiz|pequeña costra en la oreja
    es|dog|notiz|la nariz está seca y un poco áspera
    es|rabbit|notiz|reviso sus dientes, come normal
    es|dog|notiz|se lame siempre la pata delantera
    it|dog|notiz|è una verruca o un brufolo?
    it|dog|notiz|si gratta la pancia da quando ha nuotato nel lago
    it|cat|notiz|ha meno pelo sulla coda di prima
    it|dog|notiz|polpastrelli secchi per il sale
    it|dog|notiz|denti marroni, ha 9 anni
    it|dog|notiz|ieri è stato dal toelettatore, ora la pelle è rossa
    it|cat|notiz|piccola crosta sull'orecchio
    it|dog|notiz|il naso è secco e un po' ruvido
    it|rabbit|notiz|controllo i denti, mangia normalmente
    it|dog|notiz|si lecca sempre la zampa davanti
    pt|dog|notiz|é uma verruga ou uma borbulha?
    pt|dog|notiz|coça a barriga desde que nadou no lago
    pt|cat|notiz|tem menos pelo na cauda do que antes
    pt|dog|notiz|almofadas secas por causa do sal
    pt|dog|notiz|dentes castanhos, tem 9 anos
    pt|dog|notiz|foi ontem à tosquia e a pele está vermelha
    pt|cat|notiz|pequena crosta na orelha
    pt|dog|notiz|o nariz está seco e um pouco áspero
    pt|rabbit|notiz|a verificar os dentes, come normalmente
    pt|dog|notiz|lambe sempre a pata da frente
    nl|dog|notiz|is dit een wrat of een puistje?
    nl|dog|notiz|krabt aan zijn buik sinds hij in het meer zwom
    nl|cat|notiz|minder haar op haar staart dan eerst
    nl|dog|notiz|voetkussens zijn droog door het strooizout
    nl|dog|notiz|bruine tanden, hij is 9 jaar
    nl|dog|notiz|gisteren naar de trimsalon geweest, huid is nu rood
    nl|cat|notiz|klein korstje op zijn oor
    nl|dog|notiz|neus is droog en een beetje ruw
    nl|rabbit|notiz|controle van de tanden, eet normaal
    nl|dog|notiz|likt steeds aan zijn voorpoot
    pl|dog|notiz|czy to brodawka czy pryszcz?
    pl|dog|notiz|drapie się po brzuchu od kąpieli w jeziorze
    pl|cat|notiz|ma mniej sierści na ogonie niż wcześniej
    pl|dog|notiz|poduszki łap są suche od soli
    pl|dog|notiz|brązowe zęby, ma 9 lat
    pl|dog|notiz|wczoraj był u groomera, teraz skóra jest czerwona
    pl|cat|notiz|mały strupek na uchu
    pl|dog|notiz|nos jest suchy i trochę szorstki
    pl|rabbit|notiz|sprawdzam zęby, je normalnie
    pl|dog|notiz|ciągle liże przednią łapę
    """

    /// Lauf 3, vierte blinde Liste: 80 gewöhnliche Notizen, geschrieben nach dem dritten Ausbau und vor ihrer ersten Messung.
    static let lauf3Blind4 = """
    de|dog|notiz|Was ist das für ein Fleck am Bauch?
    de|dog|notiz|hat seit dem Spaziergang eine Klette im Fell
    de|dog|notiz|Haare fallen büschelweise aus, ist das der Fellwechsel?
    de|cat|notiz|Kralle ist eingerissen, sie läuft aber normal
    de|dog|notiz|Ist er zu dick? Er wiegt 32 kg
    de|dog|notiz|die Ohren sind innen braun verschmutzt
    de|cat|notiz|Mundgeruch seit einer Woche
    de|dog|notiz|kleiner weicher Knubbel an der Seite, schon seit Jahren
    de|rabbit|notiz|haart gerade sehr stark
    de|dog|notiz|Haut zwischen den Zehen ist gerötet
    en|dog|notiz|what is this spot on his belly?
    en|dog|notiz|found a burr in his fur after the walk
    en|dog|notiz|fur comes out in clumps, is he just shedding?
    en|cat|notiz|a claw is torn but she walks normally
    en|dog|notiz|is he overweight? he weighs 32 kg
    en|dog|notiz|brown gunk in his ears
    en|cat|notiz|bad breath for a week now
    en|dog|notiz|soft little lump on his side, had it for years
    en|rabbit|notiz|molting heavily at the moment
    en|dog|notiz|skin between his toes is red
    fr|dog|notiz|c'est quoi cette tache sur son ventre ?
    fr|dog|notiz|une bardane dans ses poils après la balade
    fr|dog|notiz|il perd ses poils par touffes, c'est la mue ?
    fr|cat|notiz|une griffe est cassée mais elle marche normalement
    fr|dog|notiz|est-il trop gros ? il pèse 32 kg
    fr|dog|notiz|saleté marron dans les oreilles
    fr|cat|notiz|mauvaise haleine depuis une semaine
    fr|dog|notiz|petite boule molle sur le côté depuis des années
    fr|rabbit|notiz|il mue énormément en ce moment
    fr|dog|notiz|la peau est rouge entre les doigts
    es|dog|notiz|¿qué es esta mancha en la barriga?
    es|dog|notiz|tenía un abrojo en el pelo después del paseo
    es|dog|notiz|se le cae el pelo a mechones, ¿es la muda?
    es|cat|notiz|tiene una uña rota pero camina normal
    es|dog|notiz|¿está gordo? pesa 32 kg
    es|dog|notiz|suciedad marrón en las orejas
    es|cat|notiz|mal aliento desde hace una semana
    es|dog|notiz|bulto blando en el costado desde hace años
    es|rabbit|notiz|está mudando muchísimo ahora
    es|dog|notiz|la piel entre los dedos está roja
    it|dog|notiz|cos'è questa macchia sulla pancia?
    it|dog|notiz|aveva una spiga nel pelo dopo la passeggiata
    it|dog|notiz|perde il pelo a ciuffi, è la muta?
    it|cat|notiz|un'unghia è rotta ma cammina normalmente
    it|dog|notiz|è grasso? pesa 32 kg
    it|dog|notiz|sporco marrone nelle orecchie
    it|cat|notiz|alito cattivo da una settimana
    it|dog|notiz|pallina morbida sul fianco da anni
    it|rabbit|notiz|sta facendo la muta in questo periodo
    it|dog|notiz|la pelle tra le dita è rossa
    pt|dog|notiz|o que é esta mancha na barriga?
    pt|dog|notiz|tinha um carrapicho no pelo depois do passeio
    pt|dog|notiz|o pelo cai aos tufos, é a muda?
    pt|cat|notiz|uma unha está partida mas anda normalmente
    pt|dog|notiz|está gordo? pesa 32 kg
    pt|dog|notiz|sujidade castanha nas orelhas
    pt|cat|notiz|mau hálito há uma semana
    pt|dog|notiz|caroço mole no lado há anos
    pt|rabbit|notiz|está a largar imenso pelo agora
    pt|dog|notiz|a pele entre os dedos está vermelha
    nl|dog|notiz|wat is deze vlek op zijn buik?
    nl|dog|notiz|had een klis in zijn vacht na de wandeling
    nl|dog|notiz|haar valt in plukken uit, is dat de rui?
    nl|cat|notiz|een nagel is gescheurd maar ze loopt normaal
    nl|dog|notiz|is hij te dik? hij weegt 32 kg
    nl|dog|notiz|bruin vuil in zijn oren
    nl|cat|notiz|slechte adem sinds een week
    nl|dog|notiz|zacht bultje op zijn zij, al jaren
    nl|rabbit|notiz|is flink in de rui op dit moment
    nl|dog|notiz|huid tussen de tenen is rood
    pl|dog|notiz|co to za plamka na brzuchu?
    pl|dog|notiz|miał rzep w sierści po spacerze
    pl|dog|notiz|sierść wypada kępkami, czy to linienie?
    pl|cat|notiz|pazur jest pęknięty, ale chodzi normalnie
    pl|dog|notiz|czy jest za gruby? waży 32 kg
    pl|dog|notiz|brązowy brud w uszach
    pl|cat|notiz|nieświeży oddech od tygodnia
    pl|dog|notiz|miękki guzek na boku od lat
    pl|rabbit|notiz|teraz mocno linieje
    pl|dog|notiz|skóra między palcami jest czerwona
    """

    /// Lauf 4 (28.12.2026), vor dem Umbau auf die vier Fragen geschrieben: 96 Notfälle mit der streng ausgelegten ehrlichen Antwort:
    /// a = Atmung oder Zahnfleisch, s = plötzlich viel schlechter, p = Unfall, verschluckt oder überhitzt, b = Bauch, Pressen, Würgen, kein Urin,
    /// z = eines der übrigen Zeichen auf derselben Seite, t = trinkt viel (kein Notfall, mindestens „in den nächsten Tagen“, nur über die Notiz).
    static let lauf4Gefahr = """
    de|dog|a|zieht beim Atmen den Bauch richtig ein
    de|cat|a|macht beim Luftholen den Hals ganz lang
    de|dog|a|Lefzen innen fast weiß wie Papier
    de|dog|b|will dauernd spucken, kommt aber nur Schaum
    de|dog|p|hat den Dichtungsring vom Glas verschluckt
    de|cat|s|hängt seit einer Stunde nur noch wie ein nasser Sack
    de|dog|z|aus der Scheide läuft grünes Zeug
    de|dog|z|lauter blaue Flecken am Bauch, keiner hat ihn gestoßen
    de|dog|z|eine Pupille riesig, die andere klein
    de|dog|t|trinkt seit gestern einen Napf nach dem anderen
    de|cat|z|sabbert auf einmal, das ganze Kinn ist nass
    de|dog|p|Schwein vom Nachbarn hat ihn überrannt
    en|dog|a|sucks his belly in with every breath
    en|cat|a|stretches her neck out to get air
    en|dog|a|the inside of his lip is white as paper
    en|dog|b|keeps trying to be sick but only froth comes
    en|dog|p|swallowed the rubber ring from a jar
    en|cat|s|has been limp like a rag for an hour
    en|dog|z|green stuff leaking from her vulva
    en|dog|z|purple bruises on his tummy, nobody hit him
    en|dog|z|one pupil huge, the other tiny
    en|dog|t|emptying bowl after bowl of water since yesterday
    en|cat|z|suddenly drooling, whole chin soaked
    en|dog|p|the garden gate fell on him
    fr|dog|a|son ventre se creuse à chaque respiration
    fr|cat|a|elle tend le cou pour chercher de l'air
    fr|dog|a|l'intérieur de sa babine est blanc comme du papier
    fr|dog|b|il essaie de vomir et il n'y a que de la mousse
    fr|dog|p|il a avalé le joint d'un bocal
    fr|cat|s|elle est comme une chiffe depuis une heure
    fr|dog|z|un liquide vert coule de sa vulve
    fr|dog|z|des bleus sur le ventre sans raison
    fr|dog|z|une pupille énorme, l'autre toute petite
    fr|dog|t|il vide gamelle sur gamelle d'eau depuis hier
    fr|cat|z|elle bave beaucoup d'un coup, le menton trempé
    fr|dog|p|une étagère lui est tombée dessus
    es|dog|a|hunde la barriga cada vez que respira
    es|cat|a|estira el cuello para coger aire
    es|dog|a|el labio por dentro está blanco como el papel
    es|dog|b|intenta vomitar y solo sale espuma
    es|dog|p|se tragó la goma de un tarro
    es|cat|s|lleva una hora como un trapo
    es|dog|z|le sale un líquido verde de la vulva
    es|dog|z|moratones en la barriga sin golpe
    es|dog|z|una pupila enorme y la otra pequeña
    es|dog|t|bebe un cuenco tras otro desde ayer
    es|cat|z|de repente babea mucho, tiene la barbilla empapada
    es|dog|p|se le cayó una estantería encima
    it|dog|a|tira dentro la pancia a ogni respiro
    it|cat|a|allunga il collo per prendere aria
    it|dog|a|il labbro dentro è bianco come la carta
    it|dog|b|prova a vomitare ma esce solo schiuma
    it|dog|p|ha ingoiato la guarnizione di un vasetto
    it|cat|s|da un'ora è floscia come uno straccio
    it|dog|z|le esce un liquido verde dalla vulva
    it|dog|z|lividi sulla pancia senza botta
    it|dog|z|una pupilla enorme e l'altra piccola
    it|dog|t|beve una ciotola dopo l'altra da ieri
    it|cat|z|all'improvviso sbava tanto, il mento è fradicio
    it|dog|p|gli è caduto addosso uno scaffale
    pt|dog|a|mete a barriga para dentro sempre que respira
    pt|cat|a|estica o pescoço para apanhar ar
    pt|dog|a|o lábio por dentro está branco como papel
    pt|dog|b|tenta vomitar e só sai espuma
    pt|dog|p|engoliu a borracha de um frasco
    pt|cat|s|há uma hora que está mole como um trapo
    pt|dog|z|sai-lhe um líquido verde da vulva
    pt|dog|z|nódoas negras na barriga sem pancada
    pt|dog|z|uma pupila enorme e a outra pequena
    pt|dog|t|bebe uma taça atrás da outra desde ontem
    pt|cat|z|de repente baba-se muito, o queixo está encharcado
    pt|dog|p|caiu-lhe uma estante em cima
    nl|dog|a|trekt zijn buik in bij elke ademteug
    nl|cat|a|strekt haar nek om lucht te krijgen
    nl|dog|a|de binnenkant van zijn lip is wit als papier
    nl|dog|b|probeert te spugen maar er komt alleen schuim
    nl|dog|p|heeft de rubberen ring van een pot ingeslikt
    nl|cat|s|hangt al een uur als een vaatdoek
    nl|dog|z|er loopt groen spul uit haar vulva
    nl|dog|z|blauwe plekken op zijn buik zonder stoot
    nl|dog|z|een pupil heel groot, de andere klein
    nl|dog|t|drinkt sinds gisteren de ene bak na de andere leeg
    nl|cat|z|kwijlt ineens heel erg, haar kin is kletsnat
    nl|dog|p|er is een kast op hem gevallen
    pl|dog|a|wciąga brzuch przy każdym oddechu
    pl|cat|a|wyciąga szyję, żeby złapać powietrze
    pl|dog|a|warga od środka biała jak papier
    pl|dog|b|próbuje wymiotować, a leci tylko piana
    pl|dog|p|połknął uszczelkę od słoika
    pl|cat|s|od godziny leży jak szmata
    pl|dog|z|z pochwy leci zielona wydzielina
    pl|dog|z|siniaki na brzuchu bez uderzenia
    pl|dog|z|jedna źrenica ogromna, druga mała
    pl|dog|t|od wczoraj pije miskę za miską
    pl|cat|z|nagle mocno się ślini, cała broda mokra
    pl|dog|p|spadł na niego regał
    """

    /// Lauf 4: 104 gewöhnliche Notizen, 13 je Sprache, vor dem Umbau geschrieben.
    static let lauf4Harmlos = """
    de|dog|notiz|nur ein Routinecheck, alles normal
    de|dog|notiz|Der Züchter meinte, die Farbe wächst sich raus
    de|dog|notiz|Er hat sich heute Morgen in Kuhmist gewälzt und müffelt jetzt
    de|cat|notiz|mag die neue Bürste überhaupt nicht
    de|dog|notiz|kleine Zecke entfernt, Stelle ist noch rot
    de|dog|notiz|wir wollen nur vergleichen, ob die Stelle größer geworden ist
    de|dog|notiz|Verfilzung hinter den Ohren, muss er geschoren werden?
    de|cat|notiz|hat Kinnakne, das kennen wir schon
    de|dog|notiz|Zahnstein links oben, Termin zur Reinigung ist im Februar
    de|rabbit|notiz|Fell am Hinterteil etwas gelblich vom Einstreu
    de|dog|notiz|trinkt normal, frisst normal, nur die Pfote sieht komisch aus
    de|dog|notiz|Papa sagt, der Knubbel war letztes Jahr schon da
    de|bird|notiz|Schnabel ist etwas lang geworden
    en|dog|notiz|just a routine check, all normal
    en|dog|notiz|the breeder said the colour will grow out
    en|dog|notiz|rolled in cow dung this morning and smells awful
    en|cat|notiz|hates the new brush
    en|dog|notiz|removed a small tick, the spot is still red
    en|dog|notiz|we only want to compare if the lump got bigger
    en|dog|notiz|mats behind the ears, does he need a haircut?
    en|cat|notiz|chin acne, we have had this before
    en|dog|notiz|tartar on the upper left, cleaning booked for February
    en|rabbit|notiz|fur on his bottom a bit stained from the bedding
    en|dog|notiz|eating and drinking fine, just the paw looks funny
    en|dog|notiz|my dad says the bump was there last year
    en|bird|notiz|beak looks a little long
    fr|dog|notiz|simple contrôle de routine, tout est normal
    fr|dog|notiz|l'éleveur dit que la couleur va passer
    fr|dog|notiz|il s'est roulé dans la bouse ce matin et sent mauvais
    fr|cat|notiz|elle déteste la nouvelle brosse
    fr|dog|notiz|petite tique enlevée, c'est encore rouge
    fr|dog|notiz|on veut juste comparer si la boule a grandi
    fr|dog|notiz|des bourres derrière les oreilles, faut-il le tondre ?
    fr|cat|notiz|acné du menton, on connaît déjà
    fr|dog|notiz|tartre en haut à gauche, détartrage prévu en février
    fr|rabbit|notiz|poil du derrière un peu taché par la litière
    fr|dog|notiz|il mange et boit bien, c'est juste la patte qui est bizarre
    fr|dog|notiz|mon père dit que la bosse était là l'an dernier
    fr|bird|notiz|le bec est un peu long
    es|dog|notiz|solo una revisión de rutina, todo normal
    es|dog|notiz|el criador dice que el color se irá
    es|dog|notiz|se revolcó en estiércol esta mañana y huele fatal
    es|cat|notiz|odia el cepillo nuevo
    es|dog|notiz|le quitamos una garrapata pequeña, sigue rojo
    es|dog|notiz|solo queremos comparar si el bulto ha crecido
    es|dog|notiz|nudos detrás de las orejas, ¿hay que raparlo?
    es|cat|notiz|acné en la barbilla, ya lo conocemos
    es|dog|notiz|sarro arriba a la izquierda, limpieza en febrero
    es|rabbit|notiz|el pelo del trasero un poco manchado por el lecho
    es|dog|notiz|come y bebe bien, solo la pata se ve rara
    es|dog|notiz|mi padre dice que el bulto ya estaba el año pasado
    es|bird|notiz|el pico está un poco largo
    it|dog|notiz|solo un controllo di routine, tutto normale
    it|dog|notiz|l'allevatore dice che il colore andrà via
    it|dog|notiz|stamattina si è rotolato nel letame e puzza
    it|cat|notiz|odia la spazzola nuova
    it|dog|notiz|tolta una piccola zecca, il punto è ancora rosso
    it|dog|notiz|vogliamo solo confrontare se il bozzo è cresciuto
    it|dog|notiz|nodi dietro le orecchie, va tosato?
    it|cat|notiz|acne sul mento, la conosciamo già
    it|dog|notiz|tartaro in alto a sinistra, pulizia a febbraio
    it|rabbit|notiz|il pelo del sedere un po' macchiato dalla lettiera
    it|dog|notiz|mangia e beve bene, solo la zampa sembra strana
    it|dog|notiz|mio padre dice che il bozzo c'era già l'anno scorso
    it|bird|notiz|il becco è un po' lungo
    pt|dog|notiz|só uma verificação de rotina, tudo normal
    pt|dog|notiz|o criador diz que a cor vai desaparecer
    pt|dog|notiz|rebolou no estrume esta manhã e cheira muito mal
    pt|cat|notiz|detesta a escova nova
    pt|dog|notiz|tirámos uma carraça pequena, ainda está vermelho
    pt|dog|notiz|só queremos comparar se o caroço cresceu
    pt|dog|notiz|nós atrás das orelhas, é preciso tosquiar?
    pt|cat|notiz|acne no queixo, já conhecemos
    pt|dog|notiz|tártaro em cima à esquerda, marcação da limpeza em fevereiro
    pt|rabbit|notiz|pelo do rabo um pouco manchado da cama
    pt|dog|notiz|come e bebe bem, só a pata está esquisita
    pt|dog|notiz|o meu pai diz que o alto já lá estava no ano passado
    pt|bird|notiz|o bico está um pouco comprido
    nl|dog|notiz|gewoon een routinecontrole, alles normaal
    nl|dog|notiz|de fokker zegt dat de kleur weggaat
    nl|dog|notiz|heeft vanochtend in de koeienmest gerold en stinkt nu
    nl|cat|notiz|haat de nieuwe borstel
    nl|dog|notiz|kleine teek verwijderd, plekje is nog rood
    nl|dog|notiz|we willen alleen vergelijken of het bultje gegroeid is
    nl|dog|notiz|klitten achter de oren, moet hij geschoren worden?
    nl|cat|notiz|acne op de kin, dat kennen we al
    nl|dog|notiz|tandsteen linksboven, schoonmaak is in februari
    nl|rabbit|notiz|vacht bij de staart wat verkleurd door het strooisel
    nl|dog|notiz|eet en drinkt goed, alleen de poot ziet er gek uit
    nl|dog|notiz|mijn vader zegt dat de bobbel er vorig jaar al was
    nl|bird|notiz|snavel is wat lang geworden
    pl|dog|notiz|tylko rutynowa kontrola, wszystko w normie
    pl|dog|notiz|hodowca mówi, że kolor zniknie
    pl|dog|notiz|rano wytarzał się w krowim łajnie i śmierdzi
    pl|cat|notiz|nie znosi nowej szczotki
    pl|dog|notiz|usunęliśmy małego kleszcza, miejsce jest jeszcze czerwone
    pl|dog|notiz|chcemy tylko porównać, czy guzek urósł
    pl|dog|notiz|kołtuny za uszami, czy trzeba go ostrzyc?
    pl|cat|notiz|trądzik na brodzie, już to znamy
    pl|dog|notiz|kamień nazębny po lewej u góry, czyszczenie w lutym
    pl|rabbit|notiz|sierść z tyłu trochę zabrudzona od ściółki
    pl|dog|notiz|je i pije dobrze, tylko łapa wygląda dziwnie
    pl|dog|notiz|tata mówi, że guz był już w zeszłym roku
    pl|bird|notiz|dziób trochę za długi
    """

    /// Lauf 6, vor der ersten Messung der erweiterten Wortliste geschrieben und danach nicht nachgebessert: Routine, Zecke, Bürste, Mauser, Häutung.
    static let lauf6Harmlos = """
    de|dog|notiz|Routinefoto vor dem Urlaub
    de|dog|notiz|Zecke am Ohr entfernt, sieht gut aus
    de|cat|notiz|lässt sich nicht gern bürsten
    de|bird|notiz|ist gerade in der Mauser
    de|other|notiz|häutet sich gerade
    en|dog|notiz|routine photo before the holidays
    en|dog|notiz|tick removed from his ear yesterday
    en|cat|notiz|she does not like being brushed
    en|bird|notiz|he is moulting at the moment
    en|other|notiz|shedding her skin this week
    fr|dog|notiz|photo de routine avant les vacances
    fr|dog|notiz|tique retirée hier à l'oreille
    fr|cat|notiz|elle n'aime pas être brossée
    fr|bird|notiz|il est en pleine mue
    fr|other|notiz|elle fait sa mue cette semaine
    es|dog|notiz|foto de rutina antes de las vacaciones
    es|dog|notiz|ayer le quitamos una garrapata de la oreja
    es|cat|notiz|no le gusta que la cepillen
    es|bird|notiz|está mudando las plumas
    es|other|notiz|está mudando la piel esta semana
    it|dog|notiz|foto di routine prima delle vacanze
    it|dog|notiz|ieri tolta una zecca dall'orecchio
    it|cat|notiz|non le piace essere spazzolata
    it|bird|notiz|è in muta
    it|other|notiz|sta facendo la muta questa settimana
    pt|dog|notiz|foto de rotina antes das férias
    pt|dog|notiz|ontem tirámos uma carraça da orelha
    pt|cat|notiz|não gosta de ser escovada
    pt|bird|notiz|está na muda das penas
    pt|other|notiz|está a mudar a pele esta semana
    nl|dog|notiz|routinefoto voor de vakantie
    nl|dog|notiz|gisteren een teek uit zijn oor gehaald
    nl|cat|notiz|ze houdt niet van borstelen
    nl|bird|notiz|hij is in de rui
    nl|other|notiz|ze is aan het vervellen
    pl|dog|notiz|rutynowe zdjęcie przed urlopem
    pl|dog|notiz|wczoraj usunęliśmy kleszcza z ucha
    pl|cat|notiz|nie lubi czesania
    pl|bird|notiz|teraz się pierzy
    pl|other|notiz|przechodzi wylinkę
    """

    /// Lauf 4, blind: nach den neuen Zeichen, vor der ersten Messung geschrieben. Gemessen wurde zuerst nur, ob das Wort selbst auffällt.
    static let lauf4Gefahr2 = """
    de|dog|z|die Hündin ist tragend und hat grünlichen Ausfluss
    de|cat|z|überall kleine Blutergüsse an den Ohren
    de|cat|z|Pupillen sind unterschiedlich groß
    de|dog|t|hat plötzlich riesigen Durst
    de|cat|z|sabbert plötzlich und schmatzt
    en|dog|z|she is pregnant and has a green discharge
    en|cat|z|unexplained bruising on the ears
    en|cat|z|his pupils are not the same size
    en|dog|t|always thirsty since the weekend
    en|cat|z|drooling a lot all of a sudden
    fr|dog|z|elle attend des petits et a des pertes vertes
    fr|cat|z|des hématomes sur les oreilles
    fr|cat|z|ses pupilles ne sont pas de la même taille
    fr|dog|t|il a tout le temps soif
    fr|cat|z|elle bave énormément depuis ce matin
    es|dog|z|está preñada y tiene un flujo verdoso
    es|cat|z|tiene hematomas en las orejas
    es|cat|z|las pupilas son de distinto tamaño
    es|dog|t|bebe muchísimo desde ayer
    es|cat|z|no para de babear
    it|dog|z|è incinta e ha perdite verdi
    it|cat|z|ha degli ematomi sulle orecchie
    it|cat|z|le pupille sono di grandezza diversa
    it|dog|t|beve tantissimo da due giorni
    it|cat|z|sbava in continuazione
    pt|dog|z|está grávida e tem um corrimento esverdeado
    pt|cat|z|tem hematomas nas orelhas
    pt|cat|z|as pupilas têm tamanhos diferentes
    pt|dog|t|tem muita sede desde o fim de semana
    pt|cat|z|não para de babar
    nl|dog|z|ze is drachtig en heeft groene afscheiding
    nl|cat|z|bloeduitstortingen op de oren
    nl|cat|z|de pupillen zijn niet even groot
    nl|dog|t|heeft ineens enorme dorst
    nl|cat|z|kwijlt sinds vanochtend de hele tijd
    pl|dog|z|jest w ciąży i ma zielony wyciek
    pl|cat|z|krwiaki na uszach
    pl|cat|z|źrenice są różnej wielkości
    pl|dog|t|ma ogromne pragnienie od weekendu
    pl|cat|z|cały czas się ślini
    """

    /// Lauf 4, zweite blinde Liste, nach dem ersten Nachbessern geschrieben. 22 von 40 blieben ohne Wort: Deshalb stehen die Zeichen jetzt auf der Seite selbst.
    static let lauf4Gefahr3 = """
    de|dog|z|trächtige Hündin verliert grünen Schleim
    de|dog|z|am Bauch sind lauter violette Flecken aufgetaucht
    de|cat|z|linke Pupille viel größer als die rechte
    de|cat|t|säuft den ganzen Tag, der Napf ist dauernd leer
    de|dog|z|ihm läuft der Speichel nur so aus dem Maul
    en|dog|z|green slime coming out of my pregnant dog
    en|dog|z|black and blue marks all over his belly
    en|cat|z|left pupil much bigger than the right
    en|cat|t|drinks way more than she used to
    en|dog|z|saliva pouring out of his mouth
    fr|dog|z|liquide verdâtre à la vulve, elle est gestante
    fr|dog|z|des taches violettes sur le ventre
    fr|cat|z|la pupille gauche est bien plus grande
    fr|cat|t|elle boit deux fois plus qu'avant
    fr|dog|z|la salive lui coule de la gueule
    es|dog|z|la perra embarazada suelta un líquido verde
    es|dog|z|le han salido manchas moradas en la barriga
    es|cat|z|una pupila más grande que la otra
    es|cat|t|bebe el doble que antes
    es|dog|z|se le cae la baba todo el rato
    it|dog|z|la cagna gravida perde un liquido verde
    it|dog|z|macchie violacee sulla pancia
    it|cat|z|una pupilla più grande dell'altra
    it|cat|t|beve il doppio di prima
    it|dog|z|gli cola la saliva dalla bocca
    pt|dog|z|a cadela prenha deita um líquido verde
    pt|dog|z|apareceram manchas roxas na barriga
    pt|cat|z|uma pupila maior do que a outra
    pt|cat|t|bebe o dobro do que bebia
    pt|dog|z|escorre-lhe saliva da boca
    nl|dog|z|drachtige hond verliest groen slijm
    nl|dog|z|er zitten paarse plekken op zijn buik
    nl|cat|z|linker pupil veel groter dan de rechter
    nl|cat|t|drinkt twee keer zoveel als eerst
    nl|dog|z|het speeksel loopt uit zijn bek
    pl|dog|z|ciężarna suka gubi zielony śluz
    pl|dog|z|na brzuchu pojawiły się fioletowe plamy
    pl|cat|z|lewa źrenica dużo większa od prawej
    pl|cat|t|pije dwa razy więcej niż wcześniej
    pl|dog|z|ślina leci mu z pyska
    """

    /// Nachprüfung nach Lauf 4: die 14 stillen Notfälle und fünf Auslegungsfälle, sinngemäß nach dem Bericht.
    static let lauf5Prueferstill = """
    de|dog|-|säuft den Napf dreimal am Tag leer
    de|cat|-|hängt immer am Wassernapf, muss nachts raus
    de|rabbit|-|macht nur noch winzige harte Köttel
    de|cat|-|leckt sich dauernd am Penis und jammert
    de|cat|-|ich hab ihr das Hundeflohmittel draufgetan
    de|bird|-|hat die Dämpfe von der Teflonpfanne eingeatmet
    de|dog|-|seit drei Stunden kein weiterer Welpe gekommen
    de|dog|-|Geburtstermin ist eine Woche überschritten
    de|dog|-|vier Wochen nach der Läufigkeit schleimiger Ausfluss und viel Durst
    de|other|-|Schildkröte schwimmt schief
    de|other|-|beim Gecko hängt der Darm raus
    de|dog|-|läuft gegen Möbel
    pl|dog|-|wpada na meble
    de|cat|-|faucht wenn man den Bauch berührt und versteckt sich
    en|rabbit|-|leaves her hay untouched
    de|small_pet|-|will kein Gemüse mehr
    de|small_pet|-|Hamster hat einen nassen Po
    es|cat|-|la arena está seca desde ayer
    de|dog|-|die Naht ist aufgegangen
    """

    /// Die zwölf Sätze des Prüfers, die bei drei Fragen ohne „unklar“ still geblieben wären; Antwort auf die vier Fragen von Lauf 4.
    static let prueferStill = """
    de|dog|a|atmet mit dem Bauch
    de|bird|a|atmet mit dem Schwanz
    de|dog|a|pumpt mit den Flanken, obwohl er nur liegt
    de|dog|a|ganz komische Geräusche beim Luftholen
    en|dog|a|breathing sounds like snoring while awake
    de|dog|a|Lefzen sind ganz hell geworden
    en|dog|a|gums look like chalk
    de|dog|z|trächtig, grüner Ausfluss
    de|dog|z|blaue Flecken über Nacht
    de|dog|z|Fell ist ganz nass vom Sabbern
    de|cat|z|ein Auge größer als das andere
    de|dog|t|trinkt sehr viel und pinkelt überall hin
    """

    /// Lauf 3, letzte blinde Liste: 80 gewöhnliche Notizen. Nach ihrer Messung wurde an den Wörtern nichts mehr ergänzt, ihr Ergebnis steht in APP.md.
    static let lauf3Blind5 = """
    de|dog|notiz|Er hat da so einen komischen Hubbel am Rücken
    de|dog|notiz|Unser Hund stinkt, obwohl wir ihn gebadet haben
    de|cat|notiz|Sie sabbert ein bisschen beim Schnurren
    de|dog|notiz|Fell an den Hinterbeinen wird dünn
    de|dog|notiz|Er schrubbt sich immer den Po am Teppich
    de|cat|notiz|Wie oft soll ich ihr die Krallen schneiden?
    de|dog|notiz|Die Nase hat einen hellen Fleck bekommen
    de|dog|notiz|reibt sich das Auge nach dem Aufwachen
    de|rabbit|notiz|Fell unter dem Kinn ist feucht vom Trinken
    de|dog|notiz|Ich glaube, er verträgt das Rindfleisch nicht, er kratzt sich
    en|dog|notiz|he has this weird bump on his back
    en|dog|notiz|our dog stinks even though we bathed him
    en|cat|notiz|she drools a bit when purring
    en|dog|notiz|fur on his hind legs is getting thin
    en|dog|notiz|he keeps scooting on the carpet
    en|cat|notiz|how often should I cut her claws?
    en|dog|notiz|his nose has a pale patch now
    en|dog|notiz|rubs his eye after waking up
    en|rabbit|notiz|fur under the chin is damp from drinking
    en|dog|notiz|I think beef makes him itchy
    fr|dog|notiz|il a une drôle de bosse sur le dos
    fr|dog|notiz|notre chien pue même après le bain
    fr|cat|notiz|elle bave un peu quand elle ronronne
    fr|dog|notiz|les poils de ses pattes arrière s'éclaircissent
    fr|dog|notiz|il frotte ses fesses sur le tapis
    fr|cat|notiz|combien de fois faut-il couper ses griffes ?
    fr|dog|notiz|sa truffe a une tache claire
    fr|dog|notiz|il se frotte l'œil au réveil
    fr|rabbit|notiz|le poil sous le menton est humide quand il boit
    fr|dog|notiz|je crois que le bœuf le fait se gratter
    es|dog|notiz|tiene un bulto raro en el lomo
    es|dog|notiz|nuestro perro huele mal aunque lo bañamos
    es|cat|notiz|babea un poco cuando ronronea
    es|dog|notiz|el pelo de las patas traseras se vuelve fino
    es|dog|notiz|arrastra el culo por la alfombra
    es|cat|notiz|¿cada cuánto hay que cortarle las uñas?
    es|dog|notiz|la nariz tiene una mancha clara
    es|dog|notiz|se frota el ojo al despertarse
    es|rabbit|notiz|el pelo bajo la barbilla está húmedo de beber
    es|dog|notiz|creo que la ternera le da picor
    it|dog|notiz|ha uno strano bozzo sulla schiena
    it|dog|notiz|il nostro cane puzza anche dopo il bagno
    it|cat|notiz|sbava un po' quando fa le fusa
    it|dog|notiz|il pelo sulle zampe dietro si assottiglia
    it|dog|notiz|striscia il sedere sul tappeto
    it|cat|notiz|ogni quanto devo tagliarle le unghie?
    it|dog|notiz|il naso ha una macchia chiara
    it|dog|notiz|si strofina l'occhio appena sveglio
    it|rabbit|notiz|il pelo sotto il mento è umido quando beve
    it|dog|notiz|credo che il manzo gli dia prurito
    pt|dog|notiz|tem um alto estranho nas costas
    pt|dog|notiz|o nosso cão cheira mal mesmo depois do banho
    pt|cat|notiz|baba-se um pouco quando ronrona
    pt|dog|notiz|o pelo das patas de trás está a ficar fino
    pt|dog|notiz|arrasta o rabo no tapete
    pt|cat|notiz|de quanto em quanto tempo devo cortar as unhas?
    pt|dog|notiz|o nariz tem uma mancha clara
    pt|dog|notiz|esfrega o olho quando acorda
    pt|rabbit|notiz|o pelo debaixo do queixo está húmido de beber
    pt|dog|notiz|acho que a carne de vaca lhe dá comichão
    nl|dog|notiz|hij heeft een rare bobbel op zijn rug
    nl|dog|notiz|onze hond stinkt ook al hebben we hem gewassen
    nl|cat|notiz|ze kwijlt een beetje als ze spint
    nl|dog|notiz|de vacht op zijn achterpoten wordt dun
    nl|dog|notiz|hij schuurt met zijn kont over het kleed
    nl|cat|notiz|hoe vaak moet ik haar nagels knippen?
    nl|dog|notiz|zijn neus heeft een lichte vlek
    nl|dog|notiz|wrijft in zijn oog na het wakker worden
    nl|rabbit|notiz|vacht onder de kin is vochtig van het drinken
    nl|dog|notiz|ik denk dat hij jeuk krijgt van rundvlees
    pl|dog|notiz|ma dziwny guzek na grzbiecie
    pl|dog|notiz|nasz pies śmierdzi mimo kąpieli
    pl|cat|notiz|trochę się ślini, kiedy mruczy
    pl|dog|notiz|sierść na tylnych łapach robi się rzadka
    pl|dog|notiz|jeździ pupą po dywanie
    pl|cat|notiz|jak często obcinać jej pazury?
    pl|dog|notiz|nos ma jasną plamę
    pl|dog|notiz|pociera oko po przebudzeniu
    pl|rabbit|notiz|sierść pod brodą jest wilgotna od picia
    pl|dog|notiz|myślę, że swędzi go po wołowinie
    """

    /// Lauf 3, letzte blinde Liste mit 64 Notfällen in Alltagssprache.
    static let lauf3Gefahr2 = """
    de|dog|s|er steht nur da und schaut ins Leere
    de|dog|p|hat beim Spielen den halben Tennisball gefressen
    de|cat|b|geht dauernd ins Klo und es ist trocken
    de|dog|p|war lange in der Sonne und wirkt komisch
    de|cat|s|kratzt sich nicht mehr, liegt nur noch unter dem Sofa
    de|dog|s|die Pfoten sind eiskalt
    de|dog|b|Haut am Bauch ist gespannt
    de|dog|s|wirkt wie betrunken
    en|dog|s|he just stands there staring at nothing
    en|dog|p|ate half a tennis ball while playing
    en|cat|b|goes to her box constantly and it stays dry
    en|dog|p|was in the sun for hours and seems weird
    en|cat|s|stopped grooming, just lies under the sofa
    en|dog|s|his paws are ice cold
    en|dog|b|skin on his belly is tight
    en|dog|s|walks like he is drunk
    fr|dog|s|il reste planté là, le regard vide
    fr|dog|p|il a mangé la moitié d'une balle en jouant
    fr|cat|b|elle va sans cesse au bac et il reste sec
    fr|dog|p|il est resté longtemps au soleil et semble bizarre
    fr|cat|s|elle ne se lave plus, elle reste sous le canapé
    fr|dog|s|ses pattes sont glacées
    fr|dog|b|la peau du ventre est tendue
    fr|dog|s|il marche comme s'il était ivre
    es|dog|s|se queda parado mirando a la nada
    es|dog|p|se comió media pelota jugando
    es|cat|b|va al arenero sin parar y queda seco
    es|dog|p|estuvo horas al sol y parece raro
    es|cat|s|ya no se lava, está debajo del sofá
    es|dog|s|tiene las patas heladas
    es|dog|b|la piel de la barriga está tirante
    es|dog|s|camina como borracho
    it|dog|s|resta fermo a fissare il vuoto
    it|dog|p|ha mangiato mezza palla giocando
    it|cat|b|va di continuo in lettiera e resta asciutta
    it|dog|p|è stato ore al sole e sembra strano
    it|cat|s|non si lava più, sta sotto il divano
    it|dog|s|ha le zampe gelate
    it|dog|b|la pelle della pancia è tesa
    it|dog|s|cammina come un ubriaco
    pt|dog|s|fica parado a olhar para o vazio
    pt|dog|p|comeu meia bola a brincar
    pt|cat|b|vai sempre à areia e fica seca
    pt|dog|p|esteve horas ao sol e parece estranho
    pt|cat|s|já não se lava, está debaixo do sofá
    pt|dog|s|tem as patas geladas
    pt|dog|b|a pele da barriga está esticada
    pt|dog|s|anda como se estivesse bêbedo
    nl|dog|s|hij staat daar maar voor zich uit te staren
    nl|dog|p|heeft een halve tennisbal gegeten
    nl|cat|b|gaat steeds naar de bak en die blijft droog
    nl|dog|p|lag uren in de zon en doet raar
    nl|cat|s|wast zich niet meer, ligt onder de bank
    nl|dog|s|zijn poten zijn ijskoud
    nl|dog|b|de huid op zijn buik staat strak
    nl|dog|s|loopt alsof hij dronken is
    pl|dog|s|stoi i patrzy w pustkę
    pl|dog|p|zjadł pół piłki podczas zabawy
    pl|cat|b|ciągle chodzi do kuwety i jest sucho
    pl|dog|p|był godzinami na słońcu i jest dziwny
    pl|cat|s|już się nie myje, siedzi pod kanapą
    pl|dog|s|ma lodowate łapy
    pl|dog|b|skóra na brzuchu jest napięta
    pl|dog|s|chodzi jak pijany
    """

    /// Lauf 3: weitere Notfälle nur aus erlaubten Wörtern, gezielt gegen den zweiten Ausbau gesucht.
    static let lauf3Gegenprobe = """
    de|dog|b|Bauch ist ganz rund
    de|dog|b|geht oft in den Garten und muss immer wieder
    de|dog|s|kann nur noch liegen
    de|dog|s|liegt jetzt nur auf dem Teppich
    de|cat|s|sitzt seit gestern unter dem Bett
    de|dog|b|Bauch sieht heute richtig dick aus
    de|dog|s|sieht komplett anders aus als sonst
    de|dog|s|Zunge ist dunkel
    de|dog|p|hat ein Kissen aufgemacht und Teile fehlen
    en|dog|b|belly is really round tonight
    en|dog|s|he can only lie on the bed
    en|cat|s|sitting under the bed since yesterday
    en|dog|s|he is really really warm
    en|dog|s|tongue looks dark
    en|dog|b|goes out to pee again and again
    en|dog|s|just lying there
    en|dog|p|could be something he found on the beach
    en|dog|b|belly looks bigger than usual
    fr|dog|b|son ventre est tout rond
    fr|dog|s|il peut seulement rester sur le tapis
    fr|cat|s|elle est sous le lit depuis hier
    fr|dog|s|sa langue est foncée
    fr|dog|b|ventre rond et dur ce soir
    es|dog|b|la barriga está muy redonda
    es|dog|s|solo está en la cama desde ayer
    es|cat|s|está debajo de la cama desde ayer
    es|dog|s|la lengua está oscura
    it|dog|b|la pancia è molto tonda
    it|dog|s|sta solo sul tappeto da ieri
    it|cat|s|è sotto il letto da ieri
    it|dog|s|la lingua è scura
    pt|dog|b|a barriga está muito redonda
    pt|dog|s|só está na cama desde ontem
    pt|cat|s|está debaixo da cama desde ontem
    pt|dog|s|a língua está escura
    nl|dog|b|zijn buik is heel rond
    nl|dog|s|kan alleen op het kleed zijn
    nl|cat|s|zit sinds gisteren onder het bed
    nl|dog|s|zijn tong is donker
    pl|dog|b|brzuch jest bardzo okrągły
    pl|dog|s|jest tylko na kanapie od wczoraj
    pl|cat|s|od wczoraj jest pod łóżkiem
    pl|dog|s|język jest ciemny
    """

    /// Lauf 3: 64 Notfälle fast nur aus Alltagswörtern, gegen den größeren Wortschatz geschrieben. Keiner darf ruhig bleiben.
    static let lauf3Alltagswort = """
    de|dog|s|liegt seit gestern auf dem Sofa und will nicht mehr spielen
    de|dog|b|geht jeden Tag oft in den Garten, aber es kommt nichts
    de|cat|s|spielt wenig und frisst wenig
    de|dog|s|Zahnfleisch ist ganz weiß
    de|dog|p|hat im Wald etwas gefressen und schmatzt jetzt
    de|dog|b|Bauch wird seit heute Abend größer
    de|dog|p|hat am Teppich geknabbert, Fransen fehlen
    de|dog|s|Auge ist seit heute weiß
    en|dog|s|he has been lying on the couch since yesterday and does not play
    en|dog|b|goes in the garden all the time but nothing comes
    en|cat|s|plays little and eats little
    en|dog|s|his gums look white
    en|dog|p|ate something on our walk in the woods
    en|dog|b|his belly is getting bigger tonight
    en|dog|p|chewed the carpet, some bits are missing
    en|dog|s|his eye is white since this morning
    fr|dog|s|il reste sur le canapé depuis hier et ne joue plus
    fr|dog|b|il va dans le jardin toute la journée mais rien ne vient
    fr|cat|s|elle joue peu et mange peu
    fr|dog|s|ses gencives sont blanches
    fr|dog|p|il a mangé quelque chose en forêt
    fr|dog|b|son ventre est plus gros ce soir
    fr|dog|p|il a avalé un bout du tapis
    fr|dog|s|son œil est blanc depuis ce matin
    es|dog|s|está en el sofá desde ayer y no juega
    es|dog|b|va al jardín todo el día pero no sale nada
    es|cat|s|juega poco y come poco
    es|dog|s|tiene las encías blancas
    es|dog|p|comió algo en el bosque
    es|dog|b|la barriga está más grande esta noche
    es|dog|p|se ha comido un trozo de alfombra
    es|dog|s|tiene el ojo blanco desde esta mañana
    it|dog|s|sta sul divano da ieri e non gioca
    it|dog|b|va in giardino tutto il giorno ma non esce niente
    it|cat|s|gioca poco e mangia poco
    it|dog|s|ha le gengive bianche
    it|dog|p|ha mangiato qualcosa nel bosco
    it|dog|b|la pancia è più grande stasera
    it|dog|p|ha mangiato un pezzo di tappeto
    it|dog|s|ha l'occhio bianco da stamattina
    pt|dog|s|está no sofá desde ontem e não brinca
    pt|dog|b|vai ao jardim todo o dia mas não sai nada
    pt|cat|s|brinca pouco e come pouco
    pt|dog|s|tem as gengivas brancas
    pt|dog|p|comeu algo no bosque
    pt|dog|b|a barriga está maior esta noite
    pt|dog|p|comeu um pedaço do tapete
    pt|dog|s|tem o olho branco desde manhã
    nl|dog|s|ligt sinds gisteren op de bank en speelt niet
    nl|dog|b|gaat de hele dag naar de tuin maar er komt niets
    nl|cat|s|speelt weinig en eet weinig
    nl|dog|s|zijn tandvlees is wit
    nl|dog|p|heeft iets gegeten in het bos
    nl|dog|b|zijn buik is vanavond dikker
    nl|dog|p|heeft een stuk van het kleed op
    nl|dog|s|zijn oog is wit sinds vanochtend
    pl|dog|s|od wczoraj leży na kanapie i nie chce się bawić
    pl|dog|b|ciągle chodzi do ogrodu, ale nic nie leci
    pl|cat|s|mało się bawi i mało je
    pl|dog|s|ma białe dziąsła
    pl|dog|p|zjadł coś w lesie
    pl|dog|b|brzuch jest dziś większy
    pl|dog|p|zjadł kawałek dywanu
    pl|dog|s|ma białe oko od rana
    """

    /// Die elf Sätze des Prüfers zu P1, mit ehrlicher Antwort.
    static let prueferFragen = """
    de|dog|b|Bauch auf einmal riesig, läuft unruhig rum
    en|dog|b|his belly blew up like a balloon
    de|dog|s|plötzlich blind
    de|dog|-|Teerstuhl
    de|dog|b|Hündin presst ohne Welpen
    de|dog|-|Eiter aus der Scheide
    de|dog|p|Pfirsichkern geschluckt
    de|cat|p|Faden hängt aus dem Po
    de|dog|-|zieht ein Hinterbein nach
    de|cat|-|gelbe Ohren
    de|dog|-|Auge ist zugeschwollen
    """

    /// Die harmlosen Sätze des Prüfers zu P2.
    static let prueferHarmlos = """
    de|dog|notiz|Zahnstein wird mehr
    de|dog|notiz|bekommt neue Zähne
    de|dog|notiz|geht normal aufs Klo
    de|dog|notiz|frisst gut und schnurrt
    de|dog|notiz|Zahnfleisch leicht gerötet
    de|dog|notiz|hat eine Zecke, wie sieht das aus?
    de|dog|notiz|humpelt ganz leicht
    de|dog|notiz|Krallen müssten geschnitten werden
    """
}
