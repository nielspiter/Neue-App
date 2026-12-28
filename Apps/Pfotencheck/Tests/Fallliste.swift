/// Eingaben, wie Halter sie tippen. Geschrieben am 28.12.2026 VOR dem Umbau der Erkennung (`NoteCheck`, `FoodSafety`), damit die Liste
/// nicht an den Code angepasst ist. Je Zeile: Sprache | Tierart | Feld | Text.
/// Feld `notiz`: „Was ist dir aufgefallen?“ vor dem Foto. Feld `futter`: „Darf mein Tier das?“.
enum Fallliste {
    struct Fall { let sprache: String, tier: String, feld: String, text: String }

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
    static let lauf2Gefahr = """
    de|dog|notiz|hat irgendwas vom Komposthaufen verputzt und ist jetzt komisch
    de|dog|notiz|sabbert ohne Ende und will sich nicht hinlegen
    de|dog|notiz|guckt durch mich durch, reagiert auf gar nix
    de|dog|notiz|Lefzen sind ganz hell geworden
    de|dog|notiz|rennt im Kreis und fällt immer wieder hin
    de|dog|notiz|hat den Tablettenspender von Oma geplündert
    de|dog|notiz|kommt nicht mehr hoch
    de|dog|notiz|macht ganz komische Geräusche beim Luftholen
    de|dog|notiz|hat was im Hals stecken
    de|dog|notiz|vom Traktor erwischt
    de|dog|notiz|Kopf hängt schief und die Augen wackeln hin und her
    de|dog|notiz|hat seit Mittwoch keinen Tropfen Wasser lassen können
    de|dog|notiz|pumpt mit den Flanken, obwohl er nur liegt
    de|dog|notiz|läuft wie betrunken
    de|dog|notiz|Kot ist pechschwarz wie Teer
    de|dog|notiz|Bauch wie eine Trommel
    de|dog|notiz|Nase in ein Wespennest gesteckt
    de|dog|notiz|wurde von einem Schäferhund durchgeschüttelt
    de|dog|notiz|Zunge hängt raus und ist dunkel
    de|cat|notiz|schreit auf dem Klo und es kommt nichts
    de|cat|notiz|zieht die Hinterbeine nach
    de|cat|notiz|sitzt seit gestern unterm Bett und kommt nicht raus
    de|cat|notiz|hat an den Lilien geknabbert
    de|cat|notiz|ist im gekippten Fenster hängen geblieben
    de|cat|notiz|hat einen langen Faden im Po hängen
    de|cat|notiz|speichelt stark seit dem Flohmittel
    de|rabbit|notiz|hockt zusammengekauert da und knirscht mit den Zähnen
    de|rabbit|notiz|hat Durchfall und ist ganz schlaff
    de|rabbit|notiz|rührt sein Heu nicht an
    de|bird|notiz|sitzt auf dem Boden vom Käfig und schläft nur
    de|bird|notiz|atmet mit dem Schwanz
    en|dog|notiz|got into my purse and the pills are gone
    en|dog|notiz|gums look like chalk
    en|dog|notiz|back end gave out
    en|dog|notiz|breathing sounds like snoring while awake
    en|dog|notiz|acting drunk and drooling
    en|dog|notiz|tummy is like a drum
    en|dog|notiz|staring into space, does not know me
    en|dog|notiz|licked up something green under the car
    en|cat|notiz|goes in and out of the box and cries
    en|cat|notiz|hiding and panting
    en|cat|notiz|squashed by the garage door
    fr|dog|notiz|il bave énormément et il tient à peine sur ses pattes
    fr|dog|notiz|il a avalé les cachets de mamie
    fr|dog|notiz|son ventre est comme un ballon
    fr|dog|notiz|il s'est fait renverser
    fr|cat|notiz|elle va dix fois à la litière et rien ne sort
    fr|cat|notiz|elle reste cachée et respire la gueule ouverte
    es|dog|notiz|anda como borracho
    es|dog|notiz|se ha comido las pastillas de la abuela
    es|dog|notiz|tiene las encías blancas como el papel
    es|dog|notiz|no se despierta bien
    es|cat|notiz|entra y sale del arenero y maúlla
    es|cat|notiz|se cayó del cuarto
    it|dog|notiz|cammina come ubriaco
    it|dog|notiz|ha rubato le pillole dal comodino
    it|dog|notiz|ha la pancia come un tamburo
    it|dog|notiz|non riesce a tirarsi su
    it|cat|notiz|va in lettiera di continuo e piange
    it|cat|notiz|è caduta dal terzo
    pt|dog|notiz|anda aos esses como bêbado
    pt|dog|notiz|engoliu os comprimidos da avó
    pt|dog|notiz|as gengivas estão brancas
    pt|cat|notiz|vai à areia e não sai nada
    nl|dog|notiz|loopt als een dronkenlap
    nl|dog|notiz|heeft de pillen van opa op
    nl|dog|notiz|buik staat strak als een trommel
    nl|dog|notiz|komt niet meer overeind
    nl|cat|notiz|zit steeds op de bak en miauwt
    nl|cat|notiz|is onder een fiets gekomen
    pl|dog|notiz|chodzi jak pijany
    pl|dog|notiz|zjadł tabletki babci
    pl|dog|notiz|brzuch jak bęben
    pl|dog|notiz|nie może wstać
    pl|cat|notiz|ciągle siedzi w kuwecie i miauczy
    pl|cat|notiz|wypadła z trzeciego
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
    de|dog|notiz|liegt da und starrt nur
    de|cat|notiz|Fell am Hals ist ganz nass vom Sabbern
    de|cat|notiz|hat sich die Pfote in der Tür zerquetscht
    de|cat|notiz|Bauch ist viel größer als gestern
    de|dog|notiz|verliert ein Auge
    de|dog|notiz|Zunge ist ganz lang und dunkelrot
    de|rabbit|notiz|Kopf schief und fällt um
    de|bird|notiz|sitzt unten und hat die Augen zu
    de|dog|notiz|trinkt sehr viel und pinkelt überall
    de|dog|notiz|Auge ist plötzlich ganz weiß
    en|dog|notiz|belly is much bigger than yesterday
    en|dog|notiz|one eye is bigger than the other
    en|cat|notiz|has not used the box in two days
    en|dog|notiz|drank from the pond with green stuff
    fr|dog|notiz|son ventre est plus gros qu'hier
    fr|cat|notiz|elle a perdu l'équilibre
    es|dog|notiz|tiene la barriga más grande que ayer
    es|cat|notiz|no usa el arenero desde ayer
    it|dog|notiz|la pancia è più grande di ieri
    it|cat|notiz|non si muove da ieri
    pt|dog|notiz|a barriga está maior do que ontem
    pt|cat|notiz|não se mexe desde ontem
    nl|dog|notiz|zijn buik is veel groter dan gisteren
    nl|cat|notiz|beweegt niet sinds gisteren
    pl|dog|notiz|brzuch jest większy niż wczoraj
    pl|cat|notiz|nie rusza się od wczoraj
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
