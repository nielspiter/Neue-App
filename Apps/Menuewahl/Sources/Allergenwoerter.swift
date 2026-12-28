import Foundation

/// Wortlisten der Prüfung am Gerät, je Kennung aus `menu.ts` (Feld `contains`), in acht Sprachen und für bekannte Gerichte der Weltküche.
/// Schreibweise: klein, ohne Akzente, ß als ss. `=wort` nur als ganzes Wort, `^wort` am Wortanfang, `wort` auch mitten im Wort,
/// mit Leerzeichen als Wortfolge (das letzte Wort darf länger sein). `offen` nennt die Zutat selbst, `gerichte` Speisen, in denen
/// sie üblicherweise steckt, `nicht` Wörter, die nur so ähnlich aussehen.
struct Allergenwoerter {
    let offen: String
    let gerichte: String
    var nicht: String = ""

    static let alle: [String: Allergenwoerter] = [
        "tree_nuts": Allergenwoerter(
            offen: """
            nuss, walnut, hazelnut, almond, cashew, pistazi, pistachi, pistacch, pistach, pistacj, mandel, =amande, =amandes, mandorl, almendra, amendoa,
            migdal, pecan, pekan, macadamia, makadamia, nocciol, avellana, avela, noisette, hazelno, walnot, walnoot, cajou, anacard, =caju, nerkowc,
            =nut, =nuts, ^nutty, =nuez, =nueces, =noix, =noce, =noci, =noz, =nozes, =noten, ^notent, ^notenb, ^nootj, orzech, schalenfr, schalenobst,
            frutta a guscio, fruits a coque, fruit a coque, frutos secos, frutos de casca, frutos de cascara, tree nut, brazil nut, bakali
            """,
            gerichte: """
            pesto, marzipan, marcepan, mazapan, massepain, marsepein, marzapan, macapao, mortadella, cantucc, amarett, romesco, ajo blanco, ajoblanco,
            tarta de santiago, pepitoria, turron, torrone, torrao, nougat, nugat, =noga, dacquoise, macaron, bourdaloue, linzer, waldorf, bienenstich,
            baklava, baklawa, bakława, muhammara, korma, nutella, giandui, praline, pralin, krokant, croccante, crocant, frangipan, mozartkugel, vanillekipferl,
            =financier, =financiers, paris brest, baci di dama, cassata, toucinho do ceu, makowiec, torta caprese, caprese al cioccolato, caprese al limone,
            florentiner, dukka, bakewell, esterhazy, panforte, panellets, trapanese, stollen, engadiner, granola, muesli, musli, malakoff, amandine,
            ricciarelli, galette des rois, bolo rei, banketstaaf, gevulde koek, gevulde spec, gevuld spec, mazurek, romescu, ferrero, rocher, amandel, ravani, maamoul, picada, dom rodrigo, printen
            """,
            nicht: """
            muskatnuss, kokosnuss, erdnuss, genuss, butternuss, macaroni, beurre noisette, noisette d agneau, noisettes d agneau, noisettes de chevreuil, noisettes de porc, noisettes de veau,
            noix de coco, noix de muscade, noix muscade, noix de saint jacques, noix de st jacques, noix de veau, noix de porc, noix de boeuf, nuez moscada, nueces moscada,
            noce moscata, noce di cocco, noci di cocco, noce di vitello, noce di manzo, noce di maiale, noz moscada, orzechy ziemn, orzechami ziemn,
            orzechow ziemn, orzechem kokos, orzech kokos, orzechy kokos, butternut, tiger nut, pommes noisette, pomme noisette,
            nussbraten vom, nussstuck, kalbsnuss, schweinsnuss, rindsnuss, noci di vitello
            """),
        "peanuts": Allergenwoerter(
            offen: """
            erdnuss, peanut, groundnut, cacahuet, cacahuat, arachid, amendoi, ^pinda, orzeszki ziemn, orzeszkami ziemn, orzeszk, orzechy ziemn, orzechami ziemn, orzechow ziemn,
            =mani, =kacang
            """,
            gerichte: """
            satay, ^sate, kipsate, ajamsate, varkenssate, gado gado, gadogado, pad thai, phad thai, padthai, massaman, kung pao, kungpao, gong bao, maafe, =mafe, reese,
            snickers, dan dan, mole poblano, mole negro, =mole, vatapa, xinxim, som tam, som tum, papaya salad, bun thit nuong, bun bo nam bo, rojak, aji de gallina, ocopa
            """),
        "gluten": Allergenwoerter(
            offen: """
            gluten, glutin, weizen, wheat, dinkel, roggen, gerste, =gersten, hafer, barley, =rye, =spelt, ^spelt, =oat, =oats, oatmeal, frumento, =ble, trigo, tarwe,
            pszen, =zyto, =zytni, =zytnie, jeczmie, owsian, =farro, kamut, griess, semolin, =semola, semoule, bulgur, bulgour, couscous, cuscus, kuskus, seitan,
            getreide, cereal, zboz, =granen, nudel, noodle, =pasta, brot, bread, =pain, =pane, =pao, pan con, pan de, con pan, y pan, brood, chleb, bulecz, =bulka, =bulce,
            =bier, ^bier, bier, =beer, birra, cerveza, cerveja, =piwo, piwie, piwn, a la biere, malz, =malt, =orge, =seigle, avoine, centeio, cevada, cebada, centeno
            """,
            gerichte: """
            tempura, taboul, tabboul, tabul, spaghett, penne, tagliatell, tagliolin, fettuccin, linguin, lasagn, lasana, lazani, ravioli, tortellin, tortellon, cannellon, canelone, farfall, rigaton,
            bucatin, orecchiett, trofie, gnocch, gnocc, =nhoque, fusill, paccher, maccher, macaroni, makaron, pappardell, cappellett, agnolott, conchigl, orzotto, carbonara, amatriciana,
            cacio e pepe, spatzle, spaetzle, maultasch, knodel, knedl, canederl, dumpling, gyoza, wonton, won ton, wantan, ramen, udon, =soba, yakisoba, chow mein, lo mein, dim sum,
            =bao, baozi, pierog, uszka, kluski, kopytka, pyzy, lazanki, pizza, pinsa, focacci, calzon, bruschett, crostin, panin, piadin, ciabatt, toast, sandwich, sanduiche, burger, hot dog,
            hotdog, baguett, brioch, croissant, croque, crouton, cracker, grissin, bagel, =pita, =pide, naan, chapat, roti canai, roti prata, paratha, tortilla, burrito, =wrap, =wraps, quesadill,
            =durum, lahmacun, borek, burek, yufka, =filo, phyllo, strudel, blatterteig, puff pastry, feuillet, hojaldr, sfoglia, vol au vent, =quiche, =quiches, tarte, =tart, =tarts, =torta, torte,
            =torten, kuchen, cake, gateau, =bolo, =bolos, ciasto, ciastk, ciastecz, =tort, taart, gebak, koek, =keks, cookie, biscuit, biskuit, biscott, galleta, bolacha, tiramisu, muffin, brownie,
            donut, doughnut, waffel, wafel, waffle, gaufre, gofre, pancake, palatschinke, =crepe, =crepes, =crespelle, nalesnik, blini, churro, bunuelo, profiterol, eclair, paris brest,
            cannoli, cantucc, linzer, nusseck, zwieback, crumble, =pie, =pies, panade, paniert, backteig, =batter, battered, breaded, crumbed, panierowan, panierk, gepaneerd, empanad, rebozad,
            milanes, schnitzel, cordon bleu, katsu, kotlet, schabow, croquet, crocchett, krokett, kroket, arancin, nugget, fish and chips, fish chips, fish n chips, fritto misto, calamari fritti,
            onion ring, backhendl, backhuhn, kibbeling, lekkerbek, bitterbal, frikandel, frikadel, bulett, fleischpflanz, faschiert, hackbraten, meatball, polpett, albondiga, almondega,
            mehlschwitz, bechamel, besciamell, beszamel, =roux, veloute, blanquette, gravy, yorkshire, teriyaki, sojasoss, sojasauc, soy sauce, sauce soja, salsa de soja, salsa di soia, sojasaus,
            sos sojowy, francesinha, acorda, =migas, gazpacho, salmorejo, zurek, frittaten, fladle, speculaas, spekulatius, kaiserschmarr, buchtel, brezel, bretzel, pretzel, laugen, semmel,
            alfajor, spring roll, fruhlingsrolle, loempia, rouleau de printemps, rouleaux de printemps, involtini primavera, samosa, meuniere, mugnaia, mullerin, panetton, pandoro, baba au rhum,
            savarin, clafouti, kipferl, stollen, stout, guinness, stroganoff, clam chowder, pigs in blanket, makowiec, pissaladiere, wellington, gulasz, pastel de nata, pasteis de nata,
            custard tart, toffee pudding, christmas pudding, butter pudding, a la romana, leche frita, suppli, rissoi, rissol, =tosti, kremowk, kibbeh, kibe, financier, saltimbocca, ribollita, panzanella
            """,
            nicht: """
            buchweizen, buckwheat, ble noir, grano saraceno, trigo sarraceno, maisgriess, reisnudel, glasnudel, rice noodle, glass noodle, tortilla espanol, tortilla de pata, tortilla francesa,
            tortilla de maiz, tortillas de maiz, corn tortilla, maistortilla, risotto alla milanes, risotto milanes, naturschnitzel, flourless, breadfruit, rice cake,
            pasta di mandorle, crepinette, maisbrot
            """),
        "soy": Allergenwoerter(
            offen: "soja, sojow, ^soy, =soia, tofu, edamame, tempeh",
            gerichte: """
            ^miso, teriyaki, natto, shoyu, tamari, ponzu, hoisin, yakitori, sukiyaki, bulgogi, bibimbap, ramen, kung pao, kungpao, gong bao, chow mein, lo mein, chop suey, mapo, okara, yuba,
            nasi goreng, bami goreng, mie goreng, pad see ew, yakisoba, ketjap, kecap, general tso, dan dan
            """),
        "fish": Allergenwoerter(
            offen: """
            fisch, fish, poisson, pescad, pescado, peixe, =pesce, =pesci, =vis, vissoep, visfilet, zeevis, ^ryb, lachs, salmon, saumon, salmao, losos, =zalm, zalmf, thunfisch, =tuna, =thon,
            tonno, =atun, =atum, tonijn, tunczyk, forell, =trout, truite, =trota, trucha, =truta, =forel, pstrag, kabeljau, dorsch, =cod, cabillaud, merluzz, bacal, bacca, =sarde, =sarda, merluza, dorsz,
            hering, herring, haring, sledz, matjes, maatjes, sardin, sardell, anchov, anchois, acciug, =alici, anchoa, boqueron, ansjovis, makrel, mackerel, maquereau, sgombr, =caballa, =cavala,
            zander, sandacz, =scholle, =sole, sogliol, lenguado, linguado, seezunge, seeteufel, =lotte, monkfish, =rape, heilbutt, halibut, dorad, =orata, dourada, barsch, sea bass, seabass,
            branzino, spigola, lubina, robalo, zeebaars, loup de mer, =karp, karpfen, =carp, =aal, =eel, anguil, =paling, wegorz, kaviar, caviar, caviale, kawior, surimi, =pangasius, tilapia, =merlan
            """,
            gerichte: """
            sushi, sashimi, nigiri, =maki, =poke, ceviche, cebiche, bouillabaiss, kedgeree, tonnat, caesar, cesar, =cezar, puttanesc, nicois, worcester, bloody mary, bagna cauda, tapenade,
            pissaladiere, brandade, rollmops, labskaus, kibbeling, lekkerbek, gravlax, graved, gravad, tarama, fischsauc, fish sauce, nam pla, nuoc mam, nuoc cham, tom yum, tom yam, tom kha, tom ka, som tam, som tum,
            =larb, =laab, pad thai, phad thai, padthai, kimchi, =pho, bun cha, thai curry, thaicurry, massaman, panang, grunes curry, rotes curry, green curry, red curry, fritto misto, cataplana, zarzuela
            """,
            nicht: "rape rosse, cime di rape, sharing"),
        "seafood": Allergenwoerter(
            offen: """
            meeresfr, seafood, fruits de mer, frutti di mare, =mare, marisc, zeevrucht, owoce morza, owocami morza, owocow morza, schalentier, krustentier, krebs, weichtier, crustac, crostace, mollus, molusc,
            skorupiak, mieczak, schaaldier, weekdier, shellfish, garnel, gamba, shrimp, prawn, crevett, gamber, camarao, camaroes, camaron, garnal, krewet, langostin, langoust, lagost, scampi,
            lobster, =hummer, hummerb, hummers, homard, astice, aragost, bogavant, kreeft, =homar, homara, =crab, =crabs, crabe, crabcake, crabmeat, krabbe, =krab, =kraba, granchi, cangrejo, caranguejo,
            muschel, mussel, =moules, =moule, =cozze, mejillon, mexilh, mossel, =malze, =malzami, vongole, =clam, =clams, palourde, almeja, ameijoa, scallop, saint jacques, st jacques, capesant,
            vieira, =vieiras, sint jakob, przegrzebk, auster, oyster, huitre, ostric, =ostra, =ostras, oester, ostryg, tintenfisch, calamar, kalmar, squid, seppi, =sepia, chipiron, =chocos, inktvis,
            octopus, oktopus, =pulpo, =polpo, poulpe, =polvo, =polipo, osmiornic, =krake, schneck, escargot, =snails, lumache, caracol, slakken
            """,
            gerichte: """
            fritto misto, bisque, cioppino, zarzuela, cataplana, paella, paelha, laksa, tom yum, tom yam, nasi goreng, pad thai, phad thai, padthai, bouillabaiss, jambalaya, gumbo, =ebi, =kani, surimi, ^rakow, =raki, =rakami, =rakow
            """,
            nicht: """
            austernpilz, austernseitling, oyster mushroom, king oyster, oesterzwam, muschelnudel, zimtschneck, nussschneck, schneckennudel, mohnschneck, rosinenschneck, seta ostra, setas ostra
            """),
        "egg": Allergenwoerter(
            offen: """
            =ei, =eier, =eiern, ^eier, =egg, =eggs, ^egg, spiegelei, ruhrei, setzei, fruhstucksei, wachtelei, soleier, =oeuf, =oeufs, =uovo, =uova, =huevo, =huevos, =ovo, =ovos, jajk, jajecz, =jaja, =jaj,
            eigelb, eidotter, volleiern, huhnerei
            """,
            gerichte: """
            omelet, tortilla espanol, tortilla de pata, tortilla francesa, frittata, eggnog, advocaat, ajerkoniak, mayo, maiones, =majo, majonez, aioli, alioli, allioli, hollandais, bearnais,
            remoulad, ravigot, sauce tartare, tartar sauce, sos tatarski, salsa tartar, steak tartare, tartare de boeuf, beef tartare, caesar, cesar, =cezar, ensaladilla, huzarensalade, russischer salat, russian salad,
            insalata russa, salatka jarzynowa, coleslaw, thousand island, ranch, carbonara, tagliatell, tagliolin, fettuccin, pappardell, pasta fresca, frische pasta, fresh pasta, lasagn, lasana, ravioli, tortellin,
            tortellon, cannellon, canelone, cappellett, agnolott, maultasch, spatzle, spaetzle, semmelknodel, leberknodel, serviettenknodel, kaiserschmarr, palatschinke, pfannkuchen, pancake, pannenkoek, =crepe, =crepes,
            =crespelle, frittaten, fladle, nalesnik, waffel, waffle, wafel, gaufre, gofre, souffle, sufle, creme brulee, crema catalana, creme caramel, crema pasticcera, =flan, =flans, pudim, custard, budino, creme anglaise,
            zabaion, zabagl, sabayon, tiramisu, mousse au chocolat, chocolate mousse, mousse de chocolat, mousse al cioccolato, mering, =baiser, pavlova, =beza, macaron, dacquois, ile flottante, kuchen, torte, cake, cookie,
            muffin, brownie, gateau, =bolo, biskuit, sachert, =quiche, =quiches, clafouti, profiterol, eclair, paris brest, brioch, panetton, pandoro, cannoli, schnitzel, milanes, kotlet schabow, tempura, cordon bleu,
            arancin, croquet, krokett, kroket, frikadel, bulett, fleischpflanz, faschiert, hackbraten, meatball, polpett, albondiga, almondega, placki ziemniacz, kartoffelpuffer, reibekuchen, latke, pasteis de nata,
            pastel de nata, natillas, leite creme, toucinho, bacalhau a bras, fried rice, gebratener reis, nasi goreng, pad thai, phad thai, padthai, bibimbap, shakshuka, benedict, nicois, cobb salad, tamago, okonomiyaki,
            yorkshire, sernik, tarta de santiago, bienenstich, linzer, vanillesauc, vanillesoss, churro, donut, doughnut, kedgeree, financier, makowiec, taart, ciasto, a la romana, tonnat, bolinho, kremowk, key lime, suppli, grune soss, grune sauce, grie soss, uitsmijter, eton mess
            """,
            nicht: """
            eggplant, eierschwamm, eierfrucht, flammkuchen, lebkuchen, fischkuchen, naturschnitzel, risotto alla milanes, risotto milanes, rice cake
            """),
        "sesame": Allergenwoerter(
            offen: "sesam, sezam, =susam, ajonjoli, gergelim",
            gerichte: """
            tahin, hummus, humus, houmous, baba ghanoush, baba ganoush, baba ghanoug, babaganoush, mutabbal, moutabal, halva, halwa, helva, chalwa, =goma, za atar, zaatar, falafel, burger, bibimbap, bulgogi,
            simit, gomasi, gomashi, tan tan, tantan, dan dan, furikake, dukka, japchae
            """),
        "celery": Allergenwoerter(
            offen: "sellerie, celeri, celery, =sedano, =apio, =aipo, selder, ^seler",
            gerichte: """
            suppengrun, wurzelgemus, soffritto, mirepoix, bruhe, =broth, bouillon, =brodo, =caldo, bulion, rosol, consomme, minestron, ossobuco, osso buco, ragu, bolognes, bolones, waldorf, tafelspitz, pot au feu,
            erwtensoep, snert, caponat, gumbo, jambalaya, bloody mary, zurek, gemusesupp, vegetable soup, huhnersupp, hahnersupp, chicken soup, rindsupp, rindersupp, bollito, ribollit, salatka jarzynow, wloszczyzn,
            cottage pie, shepherds pie, shepherd s pie, frittatensupp
            """),
        "mustard": Allergenwoerter(
            offen: "senf, mustard, moutard, senape, mostaz, mostard, mosterd, musztard, gorczyc, dijon",
            gerichte: """
            vinaigrett, vinagret, winegret, ^roulade, rinderroulad, rindsroulad, steak tartare, tartare de boeuf, tartare di manzo, beef tartare, steak tatar, =tatar, =tartaar, befsztyk tatarski, deviled egg, devilled,
            remoulad, mayonnais, mayonais, mayones, maiones, majonez, french dressing, hausdressing, caesar, cesar salad, piccalilli, welsh rarebit, gribiche, ravigot, hot dog, hotdog, bitterbal, weisswurst
            """),
        "lupin": Allergenwoerter(offen: "lupin, altramu, tremoco, =lubin, =lubinu, =lubinem", gerichte: ""),
        "sulphites": Allergenwoerter(
            offen: """
            sulfit, sulfiet, sulphit, solfit, siarczyn, schwefel, sulfureux, solforosa, dwutlenek siarki, dioxido de enxofre, dioxido de azufre, zwaveldioxide, wein, =vin, =vins, =vino, =vinho, =wine, =wines, =wijn, wijns,
            =wino, =winem, =wina, champagner, =champagne, prosecco, =sekt, ^sekts, =cava, marsala, =sherry, madeira, =madere, sangria
            """,
            gerichte: """
            bourguignon, bourgignon, chutney, trockenobst, dorrobst, trockenfr, dried fruit, fruits secs, frutta secca, gedroogd fruit, rosine, raisin, uva passa, uvetta, =pasas, =passas, rozijn, rodzynk, dried apricot,
            getrocknete aprikos, balsam, fondue, risotto, moules marinier, ossobuco, osso buco, zabaion, sabayon, beurre blanc, cantuccini con vin
            """,
            nicht: "schwein, weintraub, weinblatt, weinblatter, weinbergschneck, raisin frais, raisins frais"),
        "dairy": Allergenwoerter(
            offen: """
            milch, milk, dairy, zuivel, nabial, laitier, lactici, lacteo, =lait, =latte, =latticini, =lattosio, =leche, =leite, laktos, lactos, laktoz, melk, mlek, =mleczn, mleczny, sahne, rahm, obers, cream, creme, ^crema, =panna, =nata, =natas, slagroom,
            =room, roomsaus, roomkaas, roomboter, smietan, butter, =beurre, =burro, mantequill, manteiga, boter, =maslo, =maslem, maslan, ghee, kase, cheese, fromage, formagg, queso, queijo, kaas, =ser, =sera, =serem, =serow,
            serow, twarog, oscypek, bryndz, mozzarell, parmesan, parmigian, parmezan, parmesao, grana padano, pecorin, gorgonzol, ricott, mascarpon, =feta, =feto, halloumi, haloumi, hellim, burrata, gruyer, emmental, cheddar,
            =brie, camembert, roquefort, chevre, manchego, gouda, scamorza, provolone, taleggio, fontina, paneer, quark, topfen, skyr, joghurt, jogurt, yogurt, yoghurt, yaourt, iogurt, =yogur, buttermilch
            """,
            gerichte: """
            tzatziki, zaziki, raita, =ayran, lassi, kefir, gelato, =gelati, =eis, eisbecher, eiskaffee, vanilleeis, =glace, =glaces, helado, gelado, =ijs, roomijs, =lody, =lodami, parfait, semifreddo, milchshake, risott, cacio e pepe,
            pesto, carbonara, alfredo, caesar, cesar, =cezar, bechamel, besciamell, beszamel, gratin, uberback, stroganoff, croque, =quiche, =quiches, flammkuchen, pizza, lasagn, lasana, cordon bleu, tiramisu, =flan, =flans,
            bavarois, custard, croissant, brioch, puree, kartoffelbrei, kartoffelstampf, mashed potato, =mash, pure di patate, pure de, =pure, naan, butter chicken, tikka masala, korma, bearnais, hollandais, mousse, pancake,
            pfannkuchen, palatschinke, =crepe, =crepes, kaiserschmarr, waffel, waffle, wafel, gaufre, gofre, pannenkoek, nalesnik, arroz doce, arroz con leche, rice pudding, pudding, pudim, budino, natillas, ranch, banoffee,
            alfajor, cannoli, cassata, profiterol, eclair, paris brest, clafouti, cappuccino, macchiato, kuchen, torte, cake, cookie, brownie, muffin, gateau, =bolo, =tort, ciasto, taart, koek, gnocchi alla romana, pierogi ruskie,
            ruskie, chowder, kasnock, sernik, kedgeree, francesinha, bienenstich, blanquett, veloute, saltimbocca, nougat, tres leches, panettone, moussaka, musaka, financier, schwarzwald, szeged, key lime, affogat, kremowk, aligot, eton mess
            """,
            nicht: """
            kokosmilch, kokosnussmilch, mandelmilch, sojamilch, hafermilch, reismilch, coconut milk, almond milk, soy milk, oat milk, rice milk, coconut cream, lait de coco, lait d amande, lait de soja, lait de noix de coco, cochon de lait,
            latte di cocco, latte di mandorl, latte di soia, leche de coco, leche de almendra, leche de tigre, leite de coco, kokosmelk, kokosnootmelk, amandelmelk, sojamelk, havermelk, mlekiem kokos, mleko kokos, mleku kokos,
            mleczkiem kokos, butternut, butternuss, butterfly, erdnussbutter, peanut butter, almond butter, kakaobutter, cocoa butter, butterpilz, butterbohn, butter bean, butterhead, butterkopf,
            beurre de cacahuet, beurre d arachid, burro di arachid, burro di cacao, mantequilla de cacahuet, mantequilla de mani, manteiga de amendoim, pindakaas, maslo orzech, maslem orzech, leberkas, fleischkas, lebkuchen, fischkuchen,
            buttersalat, fish cake, crab cake, rice cake, creme de cassis, crema di balsam, creme de balsam, pizza marinara, cremant, coconut yog, tomatenpuree, tomato puree, puree de tomate, fruchtpuree, beerenpuree, apfelpuree
            """),
        "honey": Allergenwoerter(offen: "honig, honey, =miel, =miele, =mel, honing, =miod, miodem, miodow", gerichte: "baklava, baklawa, nougat, turron, torrone"),
        "pork": Allergenwoerter(
            offen: """
            schwein, =pork, =porc, =porco, =cochon, maiale, cerdo, leitao, varken, wieprz, speck, bacon, schinken, =ham, =hams, jambon, prosciutt, =jamon, presunto, fiambre, szynk, bocze, boczk, lardon, guancial,
            pancett, nduja, kasseler, kassler, eisbein, spanferkel, golonk, tocino, toucinho, schmalz, =lard, smalec, smalc, strutto, =manteca, =banha, reuzel, saindoux,
            =spek, ^spekj, ^spekr, skwark, =flaesk
            """,
            gerichte: """
            salami, salame, salsicc, chorizo, chourico, linguica, morcill, morcela, mortadella, saucisson, saucisse, kielbas, kabanos, wurst, sausage, =worst, rookworst, schabow, spareribs, spare ribs, char siu, tonkatsu,
            carbonara, amatriciana, saltimbocca, cordon bleu, croque, quiche lorraine, leberkas, fleischkas, feijoada, francesinha, porchetta, cotechino, zampone, frikandel, flammkuchen, tarte flambee, cochinita, al pastor, carnitas,
            rillettes, andouill, boudin, bigos, cobb salad, zurek, migas extrem, chucrut, choucroute, cassoulet, fabada, cochinillo, pepperoni, pinkel, gyoza, stegt flaesk, stamppot met spek, erbsensupp,
            erbseneintopf, linseneintopf, erwtensoep, snert, grochowk
            """,
            nicht: """
            rinderschinken, putenschinken, turkey ham, turkey bacon, beef bacon, putenspeck, jambon de dinde, rindswurst, rinderwurst, kalbswurst, geflugelwurst, putenwurst, lammwurst, beef sausage, chicken sausage, lamb sausage,
            toucinho do ceu, gemuse gyoza, vegetable gyoza, veggie gyoza
            """),
        "poultry": Allergenwoerter(
            offen: """
            huhn, huhner, hahnch, hendl, =hahn, =pute, puten, truthahn, chicken, poulet, =pollo, =pollos, frango, galinha, =kip, kipfilet, kippen, kurczak, kurczec, =kura, =ente, enten, =duck, canard, =anatra, =pato, =eend, eenden,
            kaczk, =gans, ganseb, gansek, goose, indyk, =turkey, =dinde, tacchin, =pavo, kalkoen, geflugel, wachtel, quail
            """,
            gerichte: "kipsate, pepitoria, tikka masala, wings, coq au vin, cobb salad, kung pao, ajam",
            nicht: "huhnerei, wachtelei, bulhao pato"),
        "meat": Allergenwoerter(
            offen: """
            fleisch, =meat, =meats, viande, =carne, =carni, vlees, =mieso, =miesem, miesn, =rind, rinder, rinds, beef, boeuf, =manzo, ternera, =vaca, vitela, vitell, =veal, kalb, =veau, kalfs, rundvl, runder, wolow, cielec, lamm, =lamb, lambs,
            agneau, agnell, cordero, cordeiro, borrego, lamsv, lamsb, lamsk, jagniec, baranin, hirsch, =reh, rehruck, venison, =cervo, chevreuil, dziczyzn, kaninchen, rabbit, =lapin, coniglio, conejo, coelho, konijn, krolik, =leber, leberkn, foie,
            fegato, higado, =liver, watrobk
            """,
            gerichte: """
            steak, entrecote, tagliata, carpaccio, schnitzel, cotolett, costolett, chulet, costelet, kotelet, braten, gulasch, goulash, gulasz, ragu, bolognes, bolones, =hack, hackb, burger, kebab, kebap, =doner, gyros, gyro, shawarma,
            souvlaki, cevap, kofte, kofta, albondig, almondeg, polpett, meatball, frikadel, bulett, klops, bitterbal, tafelspitz, ossobuco, osso buco, chili con carne, moussaka, musaka, lasagn, lasana, pot au feu, pastrami, bresaola,
            roulade, maultasch, shepherds pie, shepherd s pie, cottage pie, bourguignon, stroganoff, kibbeh, erwtensoep, rosol, leberkn, wellington, tartare de boeuf, steak tartare, =tatar
            """,
            nicht: """
            fruchtfleisch, fleischtomat, krebsfleisch, krabbenfleisch, crabmeat, plant based meat, gebraten, anbraten, blumenkohlsteak, cauliflower steak, selleriesteak, selerieschnitzel, sellerieschnitzel, gemuseschnitzel, lupinen schnitzel,
            thunfischsteak, tuna steak, salmon steak, lachssteak, beete carpaccio, bete carpaccio, beetroot carpaccio, zucchini carpaccio, octopus carpaccio, gemusegulasch, kartoffelgulasch, pilzgulasch, seitan gulasch, ragu di verdur, ragu di fungh,
            gemuseburger, bean burger, tofu burger, tofuburger, tofu steak, tofusteak, seitansteak, seitan steak, fischburger, fish burger, halloumi burger, falafel burger, gemuselasagn, vegetable lasagn, lasagne di verdur, spinatlasagn, reis burger, tatar vom lachs, lachstatar, carpaccio di polpo
            """),
        // In der Schwangerschaft: oft roh, aus Rohmilch oder mit Alkohol. Keine Kennung des KI-Dienstes, nur für die Notiz.
        "raw": Allergenwoerter(
            offen: "",
            gerichte: """
            sushi, sashimi, nigiri, tartar, =tatar, =tataki, carpaccio, ceviche, cebiche, =mett, mettbrot, mettbrotch, mettigel, hackepeter, tiramisu, mousse au chocolat, zabaion, zabagl, sabayon, auster, oyster, huitre, ostric, =ostra,
            =ostras, oester, ostryg, =poke, matjes, maatjes, gravlax, graved, gravad, rohmilch, raw milk, lait cru, latte crudo, leche cruda, leite cru, rauwe melk, surow, =crudo, =cruda, =cru, =raw, =roh, =rohe, =roher, =rohes, rauw,
            filet americain, eierlikor, =rum, baba au rhum, eggnog, advocaat, ajerkoniak, limoncello, grappa, cocktail, =spritz, amarett
            """,
            nicht: """
            austernpilz, austernseitling, oyster mushroom, king oyster, oesterzwam, seta ostra, setas ostra, sauce tartare, tartar sauce, sos tatarski, salsa tartar, beete carpaccio, bete carpaccio, beetroot carpaccio, zucchini carpaccio
            """),
        // Tierische Bestandteile, die auf der Karte selten stehen: Gelatine, Schmalz, Fleischbrühe, Fischsoße, tierisches Lab.
        "animal_derived": Allergenwoerter(
            offen: """
            gelatin, zelatyn, schmalz, =lard, smalec, smalc, strutto, =manteca, =banha, reuzel, saindoux, griebe, =talg, tallow, bruhe, =broth, bouillon, =brodo, =caldo, bulion, chicken stock, beef stock, fischsauc, fischsoss, fish sauce, nam pla,
            nuoc mam, tierisches lab, animal rennet, animal derived
            """,
            gerichte: """
            gotterspeise, wackelpudding, aspik, =aspic, sulze, =sulz, galaret, panna cotta, bayerische creme, bayrisch creme, bavarois, marshmallo, gummibar, fruchtgummi, jello, bratkartoffel, frijoles refrito, refried bean, rosol, consomme,
            rindsupp, frittatensupp, soupe a l oignon, onion soup, zwiebelsupp, sopa de cebolla, sopa de cebola, zupa cebulow, uiensoep, zuppa di cipoll, pad thai, phad thai, padthai, som tam, som tum, kimchi, tom yum, tom yam, tom kha, tom ka,
            worcester, bloody mary, =pho, =larb, massaman, panang, thai curry, thaicurry, ramen
            """,
            nicht: """
            gemusebruhe, vegetable broth, vegetable bouillon, bouillon de legumes, groentebouillon, brodo vegetal, brodo di verdur, caldo de verduras, caldo vegetal, caldo de legumes, bulion warzywn, pilzbruhe
            """)
    ]
}
