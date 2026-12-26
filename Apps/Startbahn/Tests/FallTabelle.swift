/// Erzeugt in Python (Runde 12), nicht von Hand ändern.
///
/// `reisen`: Name | Flüge | wahre Antworten | was wirklich zusteht | Ergebnis ohne Betrag | Fälle am Anfang | Fälle nach allen Antworten.
/// Was zusteht, rechnet bei „Zufall …“ die Rechtsrechnung des Prüfers (recht.py) aus der wirklichen Reise, bei den übrigen eine eigene; beide
/// kennen die Regeln der App nicht. Zeiten in Minuten.
/// Flug: Nummer, von, nach, Abflug, Dauer, Ankunft, annulliert, nicht mitgenommen, Ersatz, Grund, ersetzt durch, gefordert.
/// Antwort: Flug, eine Buchung mit dem davor, geblieben, Vorlauf, Ersatz, Airline, Ankunft, mitgeflogen.
/// `berichtigungen`: Abflug, Minuten zu spät | neuer Abflug, neue geplante Ankunft, eingetragene Ankunft danach (leer: neu fragen), Ortszeit Wien.
enum FallTabelle {
    static let reisen = """
Umstieg FRA-JFK 0/0 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/0 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/100 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/100 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/200 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 0/200 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|300||A1+B1:booking:0|A1:none:0 B1:depends:300
Umstieg FRA-JFK 0/400 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 0/400 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|600||A1+B1:booking:0|A1:none:0 B1:depends:600
Umstieg FRA-JFK 60/0 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/0 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/100 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/100 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/200 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 60/200 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|300||A1+B1:booking:0|A1:none:0 B1:depends:300
Umstieg FRA-JFK 60/400 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 60/400 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|600||A1+B1:booking:0|A1:none:0 B1:depends:600
Umstieg FRA-JFK 130/0 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1135,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 130/0 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1135,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/0 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1135,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/100 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1235,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 130/100 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1235,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/100 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1235,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/200 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1335,0;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 130/200 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1335,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg FRA-JFK 130/200 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1335,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/400 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1535,0;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 130/400 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1535,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg FRA-JFK 130/400 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1535,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/0 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1135,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 240/0 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1135,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg FRA-JFK 240/0 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1135,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/100 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1235,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 240/100 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1235,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg FRA-JFK 240/100 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1235,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/200 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1335,0;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 240/200 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1335,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg FRA-JFK 240/200 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1335,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/400 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1535,0;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 240/400 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1535,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg FRA-JFK 240/400 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1535,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 0/0 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/0 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/100 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/100 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/200 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 0/200 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 0/400 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 0/400 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 60/0 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/0 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/100 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/100 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/200 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 60/200 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 60/400 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 60/400 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 130/0 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,665,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 130/0 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/0 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 130/100 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,765,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 130/100 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/100 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 130/200 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,865,0;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 130/200 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,865,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/200 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,865,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 130/400 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,1065,0;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 130/400 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,1065,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/400 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,1065,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/0 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,665,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 240/0 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/0 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/100 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,765,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 240/100 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/100 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/200 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,865,0;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 240/200 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/200 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/400 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,1065,0;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 240/400 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1065,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/400 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1065,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 0/0 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/0 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/100 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/100 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/200 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 0/200 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/400 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 0/400 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/0 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/0 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/100 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/100 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/200 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 60/200 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/400 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 60/400 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,0,0,,,,,1;A1,,,,,,,1|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 130/0 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1175,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 130/0 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1175,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/0 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1175,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/100 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1275,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 130/100 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1275,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/100 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1275,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/200 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1375,0;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 130/200 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1375,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg IST-BKK 130/200 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1375,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/400 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1575,0;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 130/400 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1575,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg IST-BKK 130/400 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1575,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 240/0 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1175,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 240/0 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1175,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg IST-BKK 240/0 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1175,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 240/100 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1275,0;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 240/100 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1275,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg IST-BKK 240/100 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1275,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 240/200 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1375,0;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 240/200 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1375,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg IST-BKK 240/200 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1375,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 240/400 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1575,0;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 240/400 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1575,0,0,,,,|B1,1,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg IST-BKK 240/400 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1575,0,0,,,,|B1,0,0,,,,,0;A1,,,,,,,1;C1,,,,,,,1|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Hin/Rück direkt 0/0|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|0||A1:none:0 Z1:none:0|A1:none:0 Z1:none:0
Hin/Rück umstieg zurück 0/0|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|0||A1:none:0 Z1:none:0 Z2:none:0|A1:none:0 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 0/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|0||A1:none:0 A2:none:0 Z1:none:0|A1:none:0 A2:none:0 Z1:none:0
Hin/Rück beide 0/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|0||A1:none:0 A2:none:0 Z1:none:0 Z2:none:0|A1:none:0 A2:none:0 Z1:none:0 Z2:none:0
Hin/Rück direkt 0/200|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 0/200|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 0/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 0/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 0/400|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 0/400|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 0/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 0/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 90/0|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|0||A1:none:0 Z1:none:0|A1:none:0 Z1:none:0
Hin/Rück umstieg zurück 90/0|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|0||A1:none:0 Z1:none:0 Z2:none:0|A1:none:0 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 90/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|0||A1:none:0 A2:none:0 Z1:none:0|A1:none:0 A2:none:0 Z1:none:0
Hin/Rück beide 90/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|0||A1:none:0 A2:none:0 Z1:none:0 Z2:none:0|A1:none:0 A2:none:0 Z1:none:0 Z2:none:0
Hin/Rück direkt 90/200|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 90/200|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 90/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 90/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 90/400|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 90/400|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 90/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 90/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 200/0|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|250||A1:depends:250 Z1:none:0|A1:depends:250 Z1:none:0
Hin/Rück umstieg zurück 200/0|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 200/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|250||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:none:0
Hin/Rück beide 200/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+A2:booking:0 Z1:none:0 Z2:none:0|A1+A2:depends:250 Z1:none:0 Z2:none:0
Hin/Rück direkt 200/200|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 200/200|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 200/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 200/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Hin/Rück direkt 200/400|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 200/400|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 200/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 200/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Hin/Rück direkt 260/0|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|250||A1:depends:250 Z1:none:0|A1:depends:250 Z1:none:0
Hin/Rück umstieg zurück 260/0|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 260/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|250||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:none:0
Hin/Rück beide 260/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|250||A1+A2:booking:0 Z1:none:0 Z2:none:0|A1+A2:depends:250 Z1:none:0 Z2:none:0
Hin/Rück direkt 260/200|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 260/200|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 260/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 260/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Hin/Rück direkt 260/400|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 260/400|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 260/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 260/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,,1;A2,1,0,,,,,1;Z1,1,1,,,,,1;Z2,1,0,,,,,1|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Dreieck Mitte annulliert 1 Tage ext=False|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,1,0,,,1;C1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1:none:0 B1:depends:250 C1:none:0
Dreieck Mitte annulliert 1 Tage ext=True|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,ext,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,1,0,,,1;C1,1,1,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck Mitte annulliert 10 Tage ext=False|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,10,0,,,1;C1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1:none:0 B1:depends:250 C1:none:0
Dreieck Mitte annulliert 10 Tage ext=True|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,ext,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,10,0,,,1;C1,1,1,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck Mitte annulliert 20 Tage ext=False|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,20,0,,,1;C1,1,1,,,,,1;A1,,,,,,,1|0||A1+B1+C1:stay:0|A1:none:0 B1:none:0 C1:none:0
Dreieck Mitte annulliert 20 Tage ext=True|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,ext,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,20,0,,,1;C1,1,1,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck, geblieben in FRA 0/0|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,1,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck, geblieben in BER 0/0|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,0,,,,,1;C1,1,1,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck, geblieben in FRA 0/200|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,1,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1:none:0 B1+C1:depends:250
Dreieck, geblieben in BER 0/200|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,0,,,,,1;C1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1:none:0 B1:none:0 C1:depends:250
Dreieck, geblieben in FRA 200/0|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,1,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1:depends:250 B1:none:0 C1:none:0
Dreieck, geblieben in BER 200/0|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,1070,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,0,,,,,1;C1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1+B1:depends:250 C1:none:0
Dreieck, geblieben in FRA 200/200|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,1,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|500||A1+B1+C1:stay:0|A1:depends:250 B1+C1:depends:250
Dreieck, geblieben in BER 200/200|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,1070,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,0,,,,,1;C1,1,1,,,,,1;A1,,,,,,,1|500||A1+B1+C1:stay:0|A1+B1:depends:250 C1:depends:250
Dreieck, geblieben in FRA 260/0|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,1,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1:depends:250 B1:none:0 C1:none:0
Dreieck, geblieben in BER 260/0|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,1130,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,0,,,,,1;C1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1+C1:stay:0|A1+B1:depends:250 C1:none:0
Dreieck, geblieben in FRA 260/200|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,1,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|500||A1+B1+C1:stay:0|A1:depends:250 B1+C1:depends:250
Dreieck, geblieben in BER 260/200|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,1130,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,0,,,,,1;C1,1,1,,,,,1;A1,,,,,,,1|500||A1+B1+C1:stay:0|A1+B1:depends:250 C1:depends:250
Annulliert einzeln 2 Tage Ersatz=None l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,0,,,1|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 2 Tage Ersatz=None l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,0,,,1|0||X1:none:0|X1:none:0
Annulliert einzeln 2 Tage Ersatz=None l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,0,,,1|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 2 Tage Ersatz=None l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,0,,,1|0||X1:none:0|X1:none:0
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=False gesagt=True|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|125||E1+X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=False gesagt=None|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|125||E1:none:0 X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=True gesagt=True|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=True gesagt=None|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=False gesagt=True|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=False gesagt=None|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=True gesagt=True|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=True gesagt=None|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:none:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=False gesagt=True|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=False gesagt=None|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=True gesagt=True|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=True gesagt=None|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=False gesagt=True|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=False gesagt=None|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=True gesagt=True|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=True gesagt=None|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:none:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||X1:needsNotice:0 E1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||X1:none:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:none:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1|250||X1:none:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=None l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,0,,,1|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 10 Tage Ersatz=None l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,0,,,1|0||X1:none:0|X1:none:0
Annulliert einzeln 10 Tage Ersatz=None l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,0,,,1|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 10 Tage Ersatz=None l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,0,,,1|0||X1:none:0|X1:none:0
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=False gesagt=True|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|125||E1+X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=False gesagt=None|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|125||E1:none:0 X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=True gesagt=True|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=True gesagt=None|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=False gesagt=True|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=False gesagt=None|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=True gesagt=True|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=True gesagt=None|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:none:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=False gesagt=True|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=False gesagt=None|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=True gesagt=True|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=True gesagt=None|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=False gesagt=True|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=False gesagt=None|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=True gesagt=True|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=True gesagt=None|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:none:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||X1:needsNotice:0 E1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||X1:none:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:none:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1|250||X1:none:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=None l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,0,,,1|0||X1:needsNotice:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=None l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,0,,,1|0||X1:none:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=None l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,0,,,1|0||X1:needsNotice:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=None l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,0,,,1|0||X1:none:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=False gesagt=True|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=False gesagt=None|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=True gesagt=True|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=True gesagt=None|E1,VIE,BER,450,75,525,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=False gesagt=True|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=False gesagt=None|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=True gesagt=True|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=True gesagt=None|E1,VIE,BER,450,75,825,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:none:0|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=False gesagt=True|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=False gesagt=None|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=True gesagt=True|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=True gesagt=None|E1,VIE,BER,560,75,635,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=False gesagt=True|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=False gesagt=None|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=True gesagt=True|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,1,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=True gesagt=None|E1,VIE,BER,560,75,935,0,0,,,,;X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1:needsReroute:0 X1:none:0|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||X1:needsNotice:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:needsReroute:0|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||X1:none:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:needsNotice:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||X1:needsNotice:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:needsNotice:0|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||X1:needsNotice:0 E1:needsReroute:0|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1|250||X1:none:0 E1:needsReroute:0|E1+X1:depends:250
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=False gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=False gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=True gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=True gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=False gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=False gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=True gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=True gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=False gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=False gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=True gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=True gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=False gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=False gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=True gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=True gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,2,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=False gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=False gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=True gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=True gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=False gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=False gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=True gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=True gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=False gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=False gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=True gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=True gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=False gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=False gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=True gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=True gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,10,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=False gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=False gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=True gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=True gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=False gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=False gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=True gesagt=True|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=True gesagt=None|E1,VIE,FRA,260,85,345,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=False gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=False gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=True gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=True gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=False gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=False gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=True gesagt=True|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=True gesagt=None|E1,VIE,FRA,370,85,455,0,0,,,,;X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,500,85,585,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;E1,VIE,FRA,710,85,795,0,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,|X1,1,0,20,1,,,1;B1,1,0,,,,,1;E1,1,0,,,,,1|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=None l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,2,0,,,1;A1,,,,,,,1|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=None l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,2,0,,,1;A1,,,,,,,1|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 2 Tage Ersatz=None l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,2,0,,,1;A1,,,,,,,1|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=None l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,2,0,,,1;A1,,,,,,,1|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=None l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,10,0,,,1;A1,,,,,,,1|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=None l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,10,0,,,1;A1,,,,,,,1|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 10 Tage Ersatz=None l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,10,0,,,1;A1,,,,,,,1|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=None l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,10,0,,,1;A1,,,,,,,1|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=None l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,20,0,,,1;A1,,,,,,,1|0||A1+X1:booking:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=None l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,20,0,,,1;A1,,,,,,,1|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=None l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,20,0,,,1;A1,,,,,,,1|0||A1+X1:booking:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=None l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,20,0,,,1;A1,,,,,,,1|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1:none:0 E1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1:none:0 E1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,,1;E1,1,0,,,,,1;A1,,,,,,,1|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Zwei Anschlüsse 0/0 neu=False|A1,GRZ,VIE,300,45,345,0,0,,,,;B1,VIE,FRA,460,85,545,0,0,,,,;C1,FRA,JFK,660,530,1190,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Zwei Anschlüsse 0/200 neu=False|A1,GRZ,VIE,300,45,345,0,0,,,,;B1,VIE,FRA,460,85,545,0,0,,,,;C1,FRA,JFK,660,530,1390,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Zwei Anschlüsse 0/420 neu=False|A1,GRZ,VIE,300,45,345,0,0,,,,;B1,VIE,FRA,460,85,545,0,0,,,,;C1,FRA,JFK,660,530,1610,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Zwei Anschlüsse 100/0 neu=False|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,1190,1;A1,,,,,,,1|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Zwei Anschlüsse 100/0 neu=True|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;N1,VIE,FRA,515,85,600,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,N2,;N2,FRA,JFK,680,530,1210,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1;N1,,,,,,,1;N2,,,,,,,1|0||A1:none:0 B1:none:0 N1:none:0 C1:advise:0 N2:none:0|A1:none:0 B1:none:0 N1:none:0 C1:advise:0 N2:none:0
Zwei Anschlüsse 100/200 neu=False|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,1390,1;A1,,,,,,,1|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Zwei Anschlüsse 100/200 neu=True|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;N1,VIE,FRA,515,85,600,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,N2,;N2,FRA,JFK,680,530,1390,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1;N1,,,,,,,1;N2,,,,,,,1|300||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:300
Zwei Anschlüsse 100/420 neu=False|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,1610,1;A1,,,,,,,1|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Zwei Anschlüsse 100/420 neu=True|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;N1,VIE,FRA,515,85,600,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,N2,;N2,FRA,JFK,680,530,1610,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1;N1,,,,,,,1;N2,,,,,,,1|600||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:600
Zwei Anschlüsse 240/0 neu=False|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,1190,1;A1,,,,,,,1|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Zwei Anschlüsse 240/0 neu=True|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;N1,VIE,FRA,655,85,740,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,N2,;N2,FRA,JFK,820,530,1350,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1;N1,,,,,,,1;N2,,,,,,,1|0||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:none:0
Zwei Anschlüsse 240/200 neu=False|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,1390,1;A1,,,,,,,1|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Zwei Anschlüsse 240/200 neu=True|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;N1,VIE,FRA,655,85,740,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,N2,;N2,FRA,JFK,820,530,1390,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1;N1,,,,,,,1;N2,,,,,,,1|300||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:300
Zwei Anschlüsse 240/420 neu=False|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,1610,1;A1,,,,,,,1|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Zwei Anschlüsse 240/420 neu=True|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;N1,VIE,FRA,655,85,740,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,N2,;N2,FRA,JFK,820,530,1610,0,0,,,,|B1,1,0,,,,,1;C1,1,0,,,,,1;A1,,,,,,,1;N1,,,,,,,1;N2,,,,,,,1|600||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:600
Über Mitternacht 110 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1485,130,1615,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 110 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1485,130,1815,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Über Mitternacht 230 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1605,130,1735,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 230 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1605,130,1935,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:booking:0|A1+B1:depends:250
Über Mitternacht 300 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1675,130,1805,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 300 min, geblieben=True 0|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,1675,130,1805,0,0,,,,|B1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1:stay:0|A1:depends:250 B1:none:0
Über Mitternacht 300 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1675,130,2005,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:stay:0|A1+B1:depends:250
Über Mitternacht 300 min, geblieben=True 200|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,1675,130,2005,0,0,,,,|B1,1,1,,,,,1;A1,,,,,,,1|500||A1+B1:stay:0|A1:depends:250 B1:depends:250
Über Mitternacht 900 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2275,130,2405,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 900 min, geblieben=True 0|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2275,130,2405,0,0,,,,|B1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1:stay:0|A1:depends:250 B1:none:0
Über Mitternacht 900 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2275,130,2605,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:stay:0|A1+B1:depends:250
Über Mitternacht 900 min, geblieben=True 200|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2275,130,2605,0,0,,,,|B1,1,1,,,,,1;A1,,,,,,,1|500||A1+B1:stay:0|A1:depends:250 B1:depends:250
Über Mitternacht 1300 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2675,130,2805,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 1300 min, geblieben=True 0|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2675,130,2805,0,0,,,,|B1,1,1,,,,,1;A1,,,,,,,1|250||A1+B1:stay:0|A1:depends:250 B1:none:0
Über Mitternacht 1300 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2675,130,3005,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|250||A1+B1:stay:0|A1+B1:depends:250
Über Mitternacht 1300 min, geblieben=True 200|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2675,130,3005,0,0,,,,|B1,1,1,,,,,1;A1,,,,,,,1|500||A1+B1:stay:0|A1:depends:250 B1:depends:250
LAX-JFK-FRA EU/EU 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,EU,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA EU/X 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,X,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA X/EU 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,EU,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA X/X 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,X,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
JFK-FRA-DXB 0|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,DXB,600,370,970,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
MAN-LHR-JFK 0|A1,MAN,LHR,0,60,60,0,0,,,,;B1,LHR,JFK,180,480,660,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-LHR 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,LHR,450,420,870,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
JFK-FRA-VIE EU 0|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,655,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
JFK-FRA-VIE X 0|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,655,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,,,1|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA EU/EU 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,EU,,1|300||A1+B1:booking:0|A1+B1:depends:300
LAX-JFK-FRA EU/X 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,X,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/EU 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,EU,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/X 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,X,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
JFK-FRA-DXB 200|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,DXB,600,370,1170,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
MAN-LHR-JFK 200|A1,MAN,LHR,0,60,60,0,0,,,,;B1,LHR,JFK,180,480,860,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0|uk|A1+B1:booking:0|A1+B1:uk:0
LAX-JFK-LHR 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,LHR,450,420,1070,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0|uk|A1+B1:booking:0|A1+B1:uk:0
JFK-FRA-VIE EU 200|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,855,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,,,1|300||A1+B1:booking:0|A1+B1:depends:300
JFK-FRA-VIE X 200|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,855,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA EU/EU 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,EU,,1|600||A1+B1:booking:0|A1+B1:depends:600
LAX-JFK-FRA EU/X 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,X,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/EU 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,EU,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/X 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,X,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
JFK-FRA-DXB 300|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,DXB,600,370,1270,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
MAN-LHR-JFK 300|A1,MAN,LHR,0,60,60,0,0,,,,;B1,LHR,JFK,180,480,960,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0|uk|A1+B1:booking:0|A1+B1:uk:0
LAX-JFK-LHR 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,LHR,450,420,1170,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0|uk|A1+B1:booking:0|A1+B1:uk:0
JFK-FRA-VIE EU 300|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,955,0,0,,,,|A1,,,,,EU,,1;B1,1,0,,,,,1|600||A1+B1:booking:0|A1+B1:depends:600
JFK-FRA-VIE X 300|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,955,0,0,,,,|A1,,,,,X,,1;B1,1,0,,,,,1|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
Schon gefordert A1, dann eine Buchung|A1,VIE,FRA,410,85,735,0,0,,,,1;B1,FRA,JFK,605,530,1555,0,0,,,,|B1,1,0,,,,,1;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:depends:600
Schon gefordert B1, dann eine Buchung|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,1555,0,0,,,,1|B1,1,0,,,,,1;A1,,,,,,,1|0||A1+B1:booking:0|A1+B1:depends:600
Schon gefordert A1, Hin/Rück|A1,VIE,HAM,420,95,755,0,0,,,,1;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|Z1,1,1,,,,,1;Z2,1,0,,,,,1;A1,,,,,,,1|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Schon gefordert Z2, Hin/Rück|A1,VIE,HAM,420,95,755,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,1|Z1,1,1,,,,,1;Z2,1,0,,,,,1;A1,,,,,,,1|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Nicht mitgenommen 100|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1235,0,1,,,,|B1,1,0,,,,,1;A1,,,,,,,1|300||A1+B1:booking:0|A1+B1:likely:300
Nicht mitgenommen 300|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1435,0,1,,,,|B1,1,0,,,,,1;A1,,,,,,,1|600||A1+B1:booking:0|A1+B1:likely:600
Zufall schritte 1 500002|L0,HAM,ORD,4726,565,5291,0,0,,,,;L1,ORD,LHR,6167,528,6935,0,0,,,,;L2,LHR,HAM,6998,97,7095,0,0,,,,|L0,,0,,,EU,5291,1;L1,0,1,,,EU,6935,1;L2,0,0,,,EU,7095,1|0||L0+L1+L2:stay:0|L0:none:0 L1:uk:0 L2:none:0
Zufall schritte 1 500004|L0,FRA,LIS,5153,184,5537,0,0,,,,;L1,LIS,HRG,5417,360,,0,0,,,NL1,;L2,HRG,IST,5850,165,,0,0,,,NL2,;NL1,LIS,HRG,5903,360,6273,0,0,,,,;NL2,HRG,IST,6657,165,6832,0,0,,,,|L0,,0,,,EU,5537,1;L1,1,0,,,X,6273,0;L2,0,0,,,EU,6832,0;NL1,1,0,,,X,6273,1;NL2,0,0,,,EU,6832,1|400||L0+L1+L2+NL1+NL2:booking:0|L0+L1+NL1:depends:400 L2:none:0 NL2:none:0
Zufall schritte 1 500006|L0,BER,MUC,4861,75,4936,0,0,,,,;L1,MUC,BER,6224,75,,1,0,,,,;EL1,MUC,BER,6374,75,6459,0,0,,,,|L0,,0,,,EU,4936,1;L1,1,1,0,1,X,6459,0;EL1,1,1,,,X,6459,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1+L1:depends:250
Zufall schritte 1 500007|L0,LIS,HRG,5525,360,6085,0,0,,,,|L0,,0,,,X,6085,1|300||L0:depends:300|L0:depends:300
Zufall schritte 1 500008|L0,HAM,VIE,5585,99,5864,0,0,,,,;L1,VIE,MUC,5828,67,,0,0,,,NL1,;NL1,VIE,MUC,5990,67,6057,0,0,,,,|L0,,0,,,EU,5864,1;L1,1,0,,,EU,6057,0;NL1,1,0,,,EU,6057,1|0||L0+L1+NL1:booking:0|L0+L1+NL1:none:0
Zufall schritte 1 500009|L0,IST,MAD,5639,247,5986,0,0,,,,|L0,,0,,,X,5986,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500010|L0,HAM,JFK,4630,510,5145,0,0,,,,;L1,JFK,FRA,5268,516,5784,0,0,,,,;L2,FRA,LHR,6361,90,6481,0,0,,,,;L3,LHR,HAM,7705,97,7822,0,0,,,,|L0,,0,,,X,5145,1;L1,1,0,,,EU,5784,1;L2,0,0,,,EU,6481,1;L3,0,1,,,EU,7822,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500011|L0,MUC,HAM,5176,86,5442,0,0,,,,;L1,HAM,VIE,5490,99,5594,0,0,,,,;L2,VIE,BER,6824,80,6924,0,0,,,,;L3,BER,MUC,7004,75,7099,0,0,,,,|L0,,0,,,X,5442,1;L1,1,0,,,EU,5594,1;L2,1,1,,,X,6924,1;L3,1,0,,,EU,7099,1|0||L0+L1+L2+L3:stay:0|L0+L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500014|L0,ORD,VIE,4999,622,5791,0,0,,,,|L0,,0,,,EU,5791,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500015|L0,ORD,LHR,5037,528,5565,0,0,,,,;L1,LHR,VIE,5800,138,6138,0,0,,,,;L2,VIE,MUC,6165,67,6252,0,0,,,,|L0,,0,,,X,5565,1;L1,0,0,,,EU,6138,1;L2,1,0,,,EU,6252,1|0||L0+L1+L2:booking:0|L0:none:0 L1+L2:none:0
Zufall schritte 1 500016|L0,LHR,MUC,5173,112,5290,0,0,,,,;L1,MUC,DXB,5472,391,5863,0,0,,,,;L2,DXB,VIE,6083,364,6452,0,0,,,,;L3,VIE,IST,7078,134,7392,0,0,,,,|L0,,0,,,EU,5290,1;L1,1,0,,,EU,5863,1;L2,1,0,,,EU,6452,1;L3,1,1,,,EU,7392,1|250||L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 L2:none:0 L3:depends:250
Zufall schritte 1 500018|L0,MUC,BER,5701,75,5781,0,0,,,,;L1,BER,HAM,5966,61,6267,0,0,,,,;L2,HAM,MUC,7001,86,7107,0,0,,,,|L0,,0,,,EU,5781,1;L1,1,0,,,X,6267,1;L2,1,1,,,EU,7107,1|250||L0+L1+L2:stay:0|L0+L1:depends:250 L2:none:0
Zufall schritte 1 500019|L0,LHR,MAD,5575,135,5730,0,0,,,,;L1,MAD,DXB,6216,474,6695,0,0,,,,;L2,DXB,LHR,6784,462,,1,0,,,,|L0,,0,,,X,5730,1;L1,1,1,,,EU,6695,1;L2,1,0,0,0,EU,,0|250||L0+L1+L2:stay:0|L0:none:0 L1+L2:depends:250
Zufall schritte 1 500020|L0,MAD,IST,5066,247,5313,0,0,,,,;L1,IST,MAD,5679,247,6026,0,0,,,,|L0,,0,,,X,5313,1;L1,1,1,,,X,6026,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500021|L0,LIS,MAD,4529,79,4608,0,0,,,,;L1,MAD,FRA,5348,149,5737,0,0,,,,;L2,FRA,LIS,5722,184,,0,0,,,NL2,;NL2,FRA,LIS,5816,184,6010,0,0,,,,|L0,,0,,,EU,4608,1;L1,0,1,,,EU,5737,1;L2,0,0,,,X,6010,0;NL2,0,0,,,X,6010,1|250||L0+L1+L2+NL2:stay:0|L0:none:0 L1:depends:250 L2:none:0 NL2:none:0
Zufall schritte 1 500022|L0,VIE,BER,4613,80,,1,0,,,,|L0,,0,7,0,EU,,0|250||L0:needsNotice:0|L0:depends:250
Zufall schritte 1 500023|L0,BKK,FRA,5589,732,6351,0,0,,,,;L1,FRA,HRG,6692,295,6992,0,0,,,,|L0,,0,,,EU,6351,1;L1,1,0,,,EU,6992,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500024|L0,MAD,ORD,4485,558,5063,0,0,,,,;EL1,ORD,MAD,5714,558,6282,0,0,,,,;L1,ORD,MAD,5804,558,,1,0,,,,|L0,,0,,,X,5063,1;L1,1,1,14,1,EU,6282,0;EL1,1,1,,,EU,6282,1|0||L0:none:0 EL1+L1:carrier:0|L0:none:0 EL1:none:0 L1:none:0
Zufall schritte 1 500025|L0,VIE,BER,4874,80,5134,0,0,,,,;L1,BER,MAD,5727,182,5914,0,0,,,,|L0,,0,,,EU,5134,1;L1,1,1,,,EU,5914,1|250||L0+L1:stay:0|L0:depends:250 L1:none:0
Zufall schritte 1 500026|L0,VIE,BER,5577,80,5657,0,0,,,,;L1,BER,MUC,5796,75,6041,0,0,,,,|L0,,0,,,EU,5657,1;L1,1,0,,,EU,6041,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500027|EL0,BER,HAM,4356,61,4417,0,0,,,,;L0,BER,HAM,4356,61,,1,0,,,,|L0,,0,7,1,X,4417,0;EL0,,0,,,X,4417,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall schritte 1 500028|L0,LHR,VIE,5098,138,5236,0,0,,,,;L1,VIE,BKK,5408,690,6098,0,0,,,,;L2,BKK,BER,6171,703,6879,0,0,,,,;L3,BER,FRA,6990,73,,1,0,,,,|L0,,0,,,X,5236,1;L1,1,0,,,X,6098,1;L2,1,0,,,EU,6879,1;L3,1,0,0,0,X,,0|0||L0+L1+L2+L3:booking:0|L0+L1+L2+L3:uk:0
Zufall schritte 1 500029|L0,LIS,FRA,5259,184,5463,0,0,,,,;L1,FRA,BER,5777,73,6050,0,0,,,,;L2,BER,LIS,6404,217,6626,0,0,,,,|L0,,0,,,EU,5463,1;L1,1,0,,,EU,6050,1;L2,1,1,,,EU,6626,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall schritte 1 500030|L0,IST,MAD,4751,247,5168,0,0,,,,;L1,MAD,VIE,5504,178,5682,0,0,,,,|L0,,0,,,EU,5168,1;L1,1,1,,,X,5682,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500031|L0,VIE,MUC,5495,67,5592,0,0,,,,;L1,MUC,BER,5795,75,5870,0,0,,,,;L2,BER,HAM,5957,61,6023,0,0,,,,|L0,,0,,,X,5592,1;L1,1,0,,,EU,5870,1;L2,1,0,,,EU,6023,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500032|L0,VIE,IST,5092,134,5231,0,0,,,,;L1,IST,VIE,5682,134,6055,0,0,,,,|L0,,0,,,EU,5231,1;L1,1,1,,,EU,6055,1|250||L0:none:0 L1:carrier:0|L0:none:0 L1:depends:250
Zufall schritte 1 500033|L0,LIS,HAM,4634,209,4843,0,0,,,,;L1,HAM,VIE,4940,99,5059,0,0,,,,;L2,VIE,MUC,5550,67,5617,0,0,,,,;EL3,MUC,MAD,5851,155,6206,0,0,,,,;L3,MUC,MAD,5851,155,,1,0,,,,|L0,,0,,,EU,4843,1;L1,1,0,,,X,5059,1;L2,1,0,,,EU,5617,1;L3,1,0,14,1,EU,6206,0;EL3,1,0,,,EU,6206,1|250||EL3+L0+L1+L2+L3:stay:0|EL3+L0+L1+L2:depends:250 L3:none:0
Zufall schritte 1 500034|L0,MUC,FRA,5062,63,5225,0,0,,,,|L0,,0,,,EU,5225,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500035|L0,FRA,MAD,4333,149,4482,0,0,,,,;L1,MAD,DXB,5453,474,5927,0,0,,,,;L2,DXB,FRA,6090,412,6742,0,0,,,,|L0,,0,,,X,4482,1;L1,1,1,,,X,5927,1;L2,0,0,,,EU,6742,1|600||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:600
Zufall schritte 1 500036|EL0,MAD,HAM,5200,176,5376,0,0,,,,;L0,MAD,HAM,5245,176,,1,0,,,,;L1,HAM,LIS,5835,209,6044,0,0,,,,|L0,,0,14,1,X,5376,0;L1,1,0,,,X,6044,1;EL0,,0,,,X,5376,1|0||EL0+L0+L1:stay:0|EL0+L1:none:0 L0:none:0
Zufall schritte 1 500038|L0,LHR,FRA,5674,90,5769,0,0,,,,;L1,FRA,JFK,6020,516,6706,0,0,,,,;L2,JFK,DXB,6879,886,7765,0,0,,,,;L3,DXB,MAD,7977,474,8456,0,0,,,,|L0,,0,,,X,5769,1;L1,0,0,,,EU,6706,1;L2,0,0,,,EU,7765,1;L3,1,0,,,EU,8456,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500039|L0,VIE,HAM,5295,99,5394,0,0,,,,;L1,HAM,LIS,5546,209,6055,0,0,,,,;L2,LIS,VIE,6566,217,6788,0,0,,,,|L0,,0,,,EU,5394,1;L1,1,0,,,EU,6055,1;L2,1,1,,,X,6788,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall schritte 1 500040|L0,MUC,BER,5061,75,5436,0,0,,,,;L1,BER,MAD,6015,182,6197,0,0,,,,|L0,,0,,,X,5436,1;L1,1,1,,,EU,6197,1|250||L0+L1:stay:0|L0:depends:250 L1:none:0
Zufall schritte 1 500041|L0,LIS,BKK,5466,863,6629,0,0,,,,|L0,,0,,,X,6629,1|600||L0:depends:600|L0:depends:600
Zufall schritte 1 500042|L0,MAD,BKK,5748,824,6742,0,0,,,,;L1,BKK,FRA,6773,732,7525,0,0,,,,;L2,FRA,JFK,8631,516,9152,0,0,,,,|L0,,0,,,EU,6742,1;L1,1,0,,,EU,7525,1;L2,0,1,,,EU,9152,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500043|L0,MUC,LHR,4325,112,4676,0,0,,,,;L1,LHR,MUC,4810,112,4922,0,0,,,,|L0,,0,,,X,4676,1;L1,0,1,,,EU,4922,1|250||L0:depends:250 L1:none:0|L0:depends:250 L1:none:0
Zufall schritte 1 500044|EL0,DXB,LHR,5403,462,5865,0,0,,,,;L0,DXB,LHR,5403,462,,1,0,,,,;L1,LHR,VIE,6096,138,6239,0,0,,,,|L0,,0,0,1,EU,5865,0;L1,1,0,,,EU,6239,1;EL0,,0,,,EU,5865,1|0||EL0+L0+L1:booking:0|EL0+L0+L1:none:0
Zufall schritte 1 500045|EL0,LIS,IST,5204,287,5491,0,0,,,,;L0,LIS,IST,5204,287,,1,0,,,,|L0,,0,0,1,X,5491,0;EL0,,0,,,X,5491,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall schritte 1 500046|L0,LIS,MUC,4994,192,5191,0,0,,,,;L1,MUC,LIS,5661,192,6353,0,0,,,,|L0,,0,,,EU,5191,1;L1,0,1,,,EU,6353,1|400||L0:none:0 L1:depends:400|L0:none:0 L1:depends:400
Zufall schritte 1 500047|L0,BER,FRA,5533,73,5611,0,0,,,,;L1,FRA,IST,5754,181,,1,0,,,,;EL1,FRA,IST,6054,181,6435,0,0,,,,|L0,,0,,,EU,5611,1;L1,1,0,14,1,EU,6435,0;EL1,1,0,,,EU,6435,1|400||EL1+L0+L1:booking:0|EL1+L0:depends:400 L1:none:0
Zufall schritte 1 500048|L0,IST,DXB,5547,272,6319,0,0,,,,|L0,,0,,,EU,6319,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500049|L0,HAM,FRA,4739,71,4830,0,0,,,,;L1,FRA,LIS,5463,184,5647,0,0,,,,;L2,LIS,HAM,5799,209,6248,0,0,,,,|L0,,0,,,EU,4830,1;L1,0,1,,,EU,5647,1;L2,0,0,,,X,6248,1|400||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:400
Zufall schritte 1 500050|L0,HAM,MUC,4546,86,4932,0,0,,,,|L0,,0,,,EU,4932,1|250||L0:depends:250|L0:depends:250
Zufall schritte 1 500051|L0,JFK,IST,5679,657,6506,0,0,,,,;L1,IST,MUC,6874,159,7033,0,0,,,,|L0,,0,,,EU,6506,1;L1,1,0,,,EU,7033,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500052|L0,JFK,DXB,5340,886,6726,0,0,,,,|L0,,0,,,EU,6726,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500053|L0,MAD,HAM,4639,176,4915,0,0,,,,;L1,HAM,BER,4983,61,5044,0,0,,,,;L2,BER,LIS,5949,217,6186,0,0,,,,;L3,LIS,MAD,6727,79,6806,0,0,,,,|L0,,0,,,EU,4915,1;L1,0,0,,,EU,5044,1;L2,0,1,,,EU,6186,1;L3,0,0,,,EU,6806,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500054|EL0,DXB,MAD,4707,474,5191,0,0,,,,;L0,DXB,MAD,4752,474,,1,0,,,,;L1,MAD,HAM,5375,176,5551,0,0,,,,|L0,,0,14,1,EU,5191,0;L1,1,0,,,EU,5551,1;EL0,,0,,,EU,5191,1|0||EL0+L0+L1:booking:0|EL0+L1:none:0 L0:none:0
Zufall schritte 1 500057|L0,BER,MAD,4665,182,4847,0,0,,,,;L1,MAD,BER,5204,182,,1,0,,,,;EL1,MAD,BER,5264,182,5456,0,0,,,,|L0,,0,,,X,4847,1;L1,1,1,14,1,EU,5456,0;EL1,1,1,,,EU,5456,1|0||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 L1:none:0 EL1:none:0
Zufall schritte 1 500058|L0,FRA,IST,4349,181,4630,0,0,,,,|L0,,0,,,X,4630,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500059|L0,LIS,MAD,5047,79,5156,0,0,,,,;L1,MAD,LIS,5814,79,5913,0,0,,,,|L0,,0,,,EU,5156,1;L1,0,1,,,X,5913,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500060|L0,MAD,VIE,5492,178,5870,0,0,,,,|L0,,0,,,X,5870,1|400||L0:depends:400|L0:depends:400
Zufall schritte 1 500063|L0,LIS,VIE,5153,217,,1,0,,,,;EL0,LIS,VIE,5213,217,5430,0,0,,,,|L0,,0,14,1,EU,5430,0;EL0,,0,,,EU,5430,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall schritte 1 500064|L0,FRA,VIE,5247,87,,1,0,,,,|L0,,0,7,0,EU,,0|250||L0:needsNotice:0|L0:depends:250
Zufall schritte 1 500065|L0,BER,VIE,5351,80,5431,0,0,,,,;L1,VIE,MUC,5648,67,,1,0,,,,;EL1,VIE,MUC,6148,67,6225,0,0,,,,;L2,MUC,FRA,6391,63,6474,0,0,,,,|L0,,0,,,X,5431,1;L1,0,0,0,1,EU,6225,0;L2,1,1,,,EU,6474,1;EL1,0,0,,,EU,6225,1|250||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1:depends:250 L2:none:0
Zufall schritte 1 500066|L0,MUC,LIS,4581,192,4803,0,0,,,,|L0,,0,,,X,4803,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500067|EL0,HAM,LIS,4340,209,4559,0,0,,,,;L0,HAM,LIS,4340,209,,1,0,,,,|L0,,0,14,1,X,4559,0;EL0,,0,,,X,4559,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall schritte 1 500068|L0,JFK,MAD,5336,483,5839,0,0,,,,;L1,MAD,LHR,6335,135,6709,0,0,,,,;L2,LHR,JFK,6700,466,,0,0,,,NL2,;NL2,LHR,JFK,7071,466,7547,0,0,,,,|L0,,0,,,EU,5839,1;L1,1,1,,,X,6709,1;L2,1,0,,,EU,7547,0;NL2,1,0,,,EU,7547,1|600||L0+L1+L2+NL2:stay:0|L0:none:0 L1+L2+NL2:depends:600
Zufall schritte 1 500069|L0,MAD,HAM,4597,176,4793,0,0,,,,;L1,HAM,LIS,5376,209,5885,0,0,,,,;L2,LIS,BER,5803,217,,0,0,,,NL2,;L3,BER,MUC,6134,75,,0,0,,,NL3,;NL2,LIS,BER,6173,217,6400,0,0,,,,;NL3,BER,MUC,6756,75,6841,0,0,,,,|L0,,0,,,X,4793,1;L1,1,1,,,EU,5885,1;L2,1,0,,,EU,6400,0;L3,0,0,,,X,6841,0;NL2,1,0,,,EU,6400,1;NL3,0,0,,,X,6841,1|250||L0+L1+L2+L3+NL2+NL3:stay:0|L0:none:0 L1+L2+NL2:depends:250 L3:none:0 NL3:none:0
Zufall schritte 1 500070|L0,DXB,BER,5410,394,5804,0,0,,,,;L1,BER,HRG,5896,291,6687,0,0,,,,;L2,HRG,DXB,7389,206,7595,0,0,,,,|L0,,0,,,EU,5804,1;L1,0,0,,,X,6687,1;L2,1,1,,,EU,7595,1|400||L0+L1+L2:stay:0|L0:none:0 L1:depends:400 L2:none:0
Zufall schritte 1 500071|L0,BKK,IST,4502,617,5358,0,0,,,,|L0,,0,,,X,5358,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500072|L0,BER,FRA,5557,73,5635,0,0,,,,;EL1,FRA,MUC,6085,63,6148,0,0,,,,;L1,FRA,MUC,6085,63,,1,0,,,,|L0,,0,,,EU,5635,1;L1,0,0,7,1,X,6148,0;EL1,0,0,,,X,6148,1|0||EL1+L0+L1:stay:0|L0:none:0 EL1+L1:none:0
Zufall schritte 1 500074|L0,ORD,DXB,4852,935,6027,0,0,,,,|L0,,0,,,X,6027,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500075|L0,LHR,HAM,4525,97,4622,0,0,,,,;EL1,HAM,JFK,5068,510,5778,0,0,,,,;L1,HAM,JFK,5158,510,,1,0,,,,;L2,JFK,FRA,6800,516,7321,0,0,,,,|L0,,0,,,EU,4622,1;L1,1,0,14,1,EU,5778,0;L2,1,1,,,EU,7321,1;EL1,1,0,,,EU,5778,1|0||EL1+L0+L1+L2:stay:0|EL1+L0+L1:uk:0 L2:none:0
Zufall schritte 1 500076|L0,IST,DXB,5044,272,5336,0,0,,,,;L1,DXB,ORD,5407,935,,1,0,,,,|L0,,0,,,X,5336,1;L1,1,0,0,0,X,,0|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500077|L0,MUC,DXB,4655,391,5046,0,0,,,,;L1,DXB,BER,5221,394,5785,0,0,,,,;L2,BER,BKK,6132,703,6835,0,0,,,,;L3,BKK,MUC,7382,716,8098,0,0,,,,|L0,,0,,,EU,5046,1;L1,0,0,,,X,5785,1;L2,0,1,,,EU,6835,1;L3,1,0,,,EU,8098,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500078|L0,LHR,VIE,4774,138,4912,0,0,,,,;EL1,VIE,LHR,5461,138,5799,0,0,,,,;L1,VIE,LHR,5551,138,,1,0,,,,|L0,,0,,,EU,4912,1;L1,1,1,14,1,EU,5799,0;EL1,1,1,,,EU,5799,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1:depends:250 L1:none:0
Zufall schritte 1 500079|L0,BER,MAD,4583,182,4945,0,0,,,,;L1,MAD,VIE,6013,178,6191,0,0,,,,|L0,,0,,,X,4945,1;L1,1,1,,,X,6191,1|400||L0+L1:stay:0|L0:depends:400 L1:none:0
Zufall schritte 1 500080|EL0,HRG,VIE,5331,252,5783,0,0,,,,;L0,HRG,VIE,5421,252,,1,0,,,,;L1,VIE,LIS,6752,217,6969,0,0,,,,|L0,,0,7,1,EU,5783,0;L1,1,1,,,EU,6969,1;EL0,,0,,,EU,5783,1|400||EL0+L0+L1:stay:0|EL0+L0:depends:400 L1:none:0
Zufall schritte 1 500081|L0,FRA,MAD,4703,149,4852,0,0,,,,;L1,MAD,MUC,5410,155,5570,0,0,,,,;L2,MUC,HAM,5645,86,5970,0,0,,,,;L3,HAM,LIS,6060,209,6274,0,0,,,,|L0,,0,,,EU,4852,1;L1,1,1,,,EU,5570,1;L2,1,0,,,EU,5970,1;L3,1,0,,,EU,6274,1|0||L0+L1+L2+L3:stay:0|L0:none:0 L1+L2+L3:none:0
Zufall schritte 1 500082|EL0,FRA,MAD,4719,149,4878,0,0,,,,;L0,FRA,MAD,4764,149,,1,0,,,,|L0,,0,14,1,EU,4878,0;EL0,,0,,,EU,4878,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall schritte 1 500083|L0,LIS,VIE,5331,217,5748,0,0,,,,;L1,VIE,MUC,6525,67,6597,0,0,,,,;L2,MUC,LIS,6739,192,6936,0,0,,,,|L0,,0,,,EU,5748,1;L1,1,1,,,X,6597,1;L2,1,0,,,X,6936,1|400||L0+L1+L2:stay:0|L0:depends:400 L1:none:0 L2:none:0
Zufall schritte 1 500084|L0,HRG,IST,5249,165,5654,0,0,,,,|L0,,0,,,EU,5654,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500086|L0,HAM,MUC,4825,86,4941,0,0,,,,;L1,MUC,LIS,5333,192,5545,0,0,,,,;L2,LIS,FRA,5936,184,6140,0,0,,,,|L0,,0,,,EU,4941,1;L1,1,0,,,EU,5545,1;L2,0,0,,,EU,6140,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500088|L0,ORD,MAD,5312,558,5870,0,0,,,,;L1,MAD,LIS,6415,79,6514,0,0,,,,;EL2,LIS,ORD,6972,535,7517,0,0,,,,;L2,LIS,ORD,7017,535,,1,0,,,,|L0,,0,,,EU,5870,1;L1,1,1,,,X,6514,1;L2,1,0,7,1,X,7517,0;EL2,1,0,,,X,7517,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 EL2+L1+L2:none:0
Zufall schritte 1 500089|EL0,MUC,FRA,5444,63,5707,0,0,,,,;L0,MUC,FRA,5534,63,,1,0,,,,;L1,FRA,HAM,6123,71,6199,0,0,,,,;L2,HAM,MAD,6738,176,6919,0,0,,,,;L3,MAD,MUC,7024,155,7179,0,0,,,,|L0,,0,7,1,X,5707,0;L1,1,0,,,EU,6199,1;L2,1,1,,,EU,6919,1;L3,1,0,,,EU,7179,1;EL0,,0,,,X,5707,1|0||EL0+L0+L1+L2+L3:stay:0|EL0+L0+L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500090|L0,BER,MAD,5099,182,,1,0,,,,;EL0,BER,MAD,5599,182,5981,0,0,,,,;L1,MAD,BER,6188,182,6390,0,0,,,,|L0,,0,0,1,EU,5981,0;L1,1,1,,,EU,6390,1;EL0,,0,,,EU,5981,1|400||EL0+L0:needsNotice:0 L1:none:0|EL0+L0:depends:400 L1:none:0
Zufall schritte 1 500091|L0,MAD,FRA,5365,149,5519,0,0,,,,;L1,FRA,MUC,5692,63,5775,0,0,,,,;L2,MUC,BER,6140,75,,1,0,,,,;EL2,MUC,BER,6200,75,6275,0,0,,,,|L0,,0,,,EU,5519,1;L1,0,0,,,EU,5775,1;L2,0,0,7,1,X,6275,0;EL2,0,0,,,X,6275,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0
Zufall schritte 1 500092|L0,FRA,HAM,5167,71,5258,0,0,,,,;L1,HAM,FRA,5903,71,,1,0,,,,;EL1,HAM,FRA,6053,71,6124,0,0,,,,|L0,,0,,,EU,5258,1;L1,1,1,0,1,EU,6124,0;EL1,1,1,,,EU,6124,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1+L1:depends:250
Zufall schritte 1 500093|L0,ORD,BER,5153,586,5744,0,0,,,,;L1,BER,VIE,6717,80,6997,0,0,,,,;L2,VIE,IST,6966,134,,0,0,,,NL2,;L3,IST,ORD,7197,715,,0,0,,,NL3,;NL2,VIE,IST,7350,134,7484,0,0,,,,;NL3,IST,ORD,7767,715,8482,0,0,,,,|L0,,0,,,EU,5744,1;L1,0,1,,,X,6997,1;L2,1,0,,,EU,7484,0;L3,1,0,,,EU,8482,0;NL2,1,0,,,EU,7484,1;NL3,1,0,,,EU,8482,1|600||L0+L1+L2+L3+NL2+NL3:stay:0|L0:none:0 L1+L2+L3+NL2+NL3:depends:600
Zufall schritte 1 500095|L0,LIS,BER,5188,217,5425,0,0,,,,;EL1,BER,FRA,5482,73,5565,0,0,,,,;L1,BER,FRA,5572,73,,1,0,,,,;L2,FRA,VIE,6084,87,6171,0,0,,,,|L0,,0,,,X,5425,1;L1,0,0,0,1,EU,5565,0;L2,1,0,,,X,6171,1;EL1,0,0,,,EU,5565,1|125||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1+L2:depends:125
Zufall schritte 1 500096|EL0,LIS,FRA,5259,184,5453,0,0,,,,;L0,LIS,FRA,5259,184,,1,0,,,,;L1,FRA,MUC,5975,63,6058,0,0,,,,|L0,,0,0,1,EU,5453,0;L1,0,0,,,EU,6058,1;EL0,,0,,,EU,5453,1|0||EL0+L0+L1:stay:0|EL0+L0:none:0 L1:none:0
Zufall schritte 1 500097|L0,MUC,JFK,4730,538,5268,0,0,,,,;L1,JFK,BKK,6329,1112,7741,0,0,,,,;L2,BKK,MAD,7611,824,,0,0,,,NL2,;NL2,BKK,MAD,7900,824,8724,0,0,,,,|L0,,0,,,EU,5268,1;L1,1,1,,,EU,7741,1;L2,1,0,,,X,8724,0;NL2,1,0,,,X,8724,1|0||L0+L1+L2+NL2:stay:0|L0:none:0 L1+L2+NL2:unclear:0
Zufall schritte 1 500098|L0,FRA,BER,5434,73,5507,0,0,,,,;L1,BER,HAM,6131,61,6197,0,0,,,,;EL2,HAM,FRA,6585,71,6666,0,0,,,,;L2,HAM,FRA,6675,71,,1,0,,,,|L0,,0,,,EU,5507,1;L1,1,1,,,X,6197,1;L2,1,0,14,1,EU,6666,0;EL2,1,0,,,EU,6666,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2:none:0 L2:none:0
Zufall schritte 1 500099|L0,BER,LHR,5269,113,5562,0,0,,,,|L0,,0,,,X,5562,1|250||L0:depends:250|L0:depends:250
Zufall schritte 1 500100|L0,BKK,LHR,5465,776,6261,0,0,,,,;L1,LHR,MUC,6472,112,,1,0,,,,;L2,MUC,JFK,6655,538,,0,0,,,NL2,;EL1,LHR,MUC,6972,112,7084,0,0,,,,;NL2,MUC,JFK,7398,538,7936,0,0,,,,|L0,,0,,,EU,6261,1;L1,1,0,14,1,X,7084,0;L2,0,0,,,X,7936,0;EL1,1,0,,,X,7084,1;NL2,0,0,,,X,7936,1|0||EL1+L0+L1+L2+NL2:booking:0|EL1+L0+L1:unclear:0 L2:none:0 NL2:none:0
Zufall schritte 1 500102|L0,HAM,FRA,4562,71,4633,0,0,,,,;L1,FRA,MAD,4763,149,5212,0,0,,,,;L2,MAD,BER,5254,182,5436,0,0,,,,|L0,,0,,,EU,4633,1;L1,0,0,,,EU,5212,1;L2,0,0,,,EU,5436,1|250||L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:none:0
Zufall schritte 1 500103|L0,MAD,FRA,5065,149,5219,0,0,,,,;L1,FRA,VIE,5880,87,5967,0,0,,,,;L2,VIE,MUC,6460,67,,1,0,,,,;EL2,VIE,MUC,6520,67,6597,0,0,,,,|L0,,0,,,EU,5219,1;L1,1,1,,,EU,5967,1;L2,1,0,14,1,X,6597,0;EL2,1,0,,,X,6597,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:none:0 EL2:none:0
Zufall schritte 1 500104|L0,BKK,FRA,4407,732,5144,0,0,,,,;L1,FRA,MUC,5315,63,5378,0,0,,,,;L2,MUC,BKK,6352,716,,1,0,,,,;EL2,MUC,BKK,6852,716,7768,0,0,,,,|L0,,0,,,EU,5144,1;L1,0,0,,,X,5378,1;L2,0,1,14,1,EU,7768,0;EL2,0,1,,,EU,7768,1|300||L0+L1+L2:stay:0 EL2:needsReroute:0|L0:none:0 L1:none:0 L2:none:0 EL2:depends:300
Zufall schritte 1 500105|L0,MUC,FRA,4718,63,4781,0,0,,,,;L1,FRA,LIS,4953,184,5307,0,0,,,,|L0,,0,,,X,4781,1;L1,0,0,,,EU,5307,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500106|L0,MAD,VIE,4427,178,4625,0,0,,,,;L1,VIE,JFK,4788,563,5351,0,0,,,,;L2,JFK,MAD,6573,483,7295,0,0,,,,|L0,,0,,,EU,4625,1;L1,0,0,,,EU,5351,1;L2,1,1,,,EU,7295,1|300||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:300
Zufall schritte 1 500107|L0,BKK,HRG,4463,582,5050,0,0,,,,;L1,HRG,BKK,5994,582,,1,0,,,,;EL1,HRG,BKK,6294,582,6876,0,0,,,,|L0,,0,,,X,5050,1;L1,1,1,7,1,EU,6876,0;EL1,1,1,,,EU,6876,1|0||L0:none:0 EL1+L1:none:0|L0:none:0 EL1+L1:none:0
Zufall schritte 1 500108|L0,VIE,HRG,5202,252,5484,0,0,,,,;L1,HRG,HAM,6074,311,6405,0,0,,,,|L0,,0,,,EU,5484,1;L1,0,1,,,EU,6405,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500109|L0,MAD,FRA,5475,149,,1,0,,,,;L1,FRA,HAM,5712,71,,0,0,,,NL1,;EL0,MAD,FRA,5975,149,6124,0,0,,,,;NL1,FRA,HAM,6463,71,6534,0,0,,,,;L2,HAM,MAD,6984,176,7180,0,0,,,,|L0,,0,14,1,X,6124,0;L1,1,0,,,X,6534,0;L2,0,1,,,EU,7180,1;EL0,,0,,,X,6124,1;NL1,1,0,,,X,6534,1|0||EL0+L0+L1+L2+NL1:stay:0|L0:none:0 L1:none:0 EL0:none:0 NL1:none:0 L2:none:0
Zufall schritte 1 500110|L0,BER,JFK,5223,531,,1,0,,,,;EL0,BER,JFK,5283,531,5814,0,0,,,,;L1,JFK,LIS,6171,455,6626,0,0,,,,;L2,LIS,BKK,7008,863,7891,0,0,,,,|L0,,0,14,1,EU,5814,0;L1,1,0,,,X,6626,1;L2,1,0,,,EU,7891,1;EL0,,0,,,EU,5814,1|0||EL0+L0+L1+L2:stay:0|L0:none:0 EL0+L1+L2:none:0
Zufall schritte 1 500111|L0,BER,MAD,4490,182,4702,0,0,,,,|L0,,0,,,EU,4702,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500112|EL0,LIS,MAD,4725,79,4804,0,0,,,,;L0,LIS,MAD,4725,79,,1,0,,,,;L1,MAD,MUC,4882,155,5037,0,0,,,,;L2,MUC,LIS,5357,192,5554,0,0,,,,|L0,,0,14,1,EU,4804,0;L1,1,0,,,X,5037,1;L2,0,1,,,X,5554,1;EL0,,0,,,EU,4804,1|0||EL0+L0+L1+L2:stay:0|EL0+L1:none:0 L0:none:0 L2:none:0
Zufall schritte 1 500114|L0,ORD,IST,5086,715,5801,0,0,,,,;EL1,IST,VIE,6477,134,6611,0,0,,,,;L1,IST,VIE,6477,134,,1,0,,,,;L2,VIE,ORD,6757,622,7379,0,0,,,,|L0,,0,,,X,5801,1;L1,1,1,14,1,EU,6611,0;L2,0,0,,,EU,7379,1;EL1,1,1,,,EU,6611,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500116|L0,MUC,LIS,4615,192,5107,0,0,,,,;L1,LIS,MUC,5876,192,6088,0,0,,,,|L0,,0,,,EU,5107,1;L1,0,1,,,X,6088,1|400||L0:depends:400 L1:none:0|L0:depends:400 L1:none:0
Zufall schritte 1 500117|L0,MUC,HAM,4858,86,4964,0,0,,,,;L1,HAM,MAD,5071,176,5247,0,0,,,,;L2,MAD,MUC,6116,155,6371,0,0,,,,|L0,,0,,,EU,4964,1;L1,0,0,,,X,5247,1;L2,0,1,,,EU,6371,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500118|L0,LIS,BKK,4870,863,5763,0,0,,,,|L0,,0,,,EU,5763,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500119|L0,ORD,VIE,4599,622,5521,0,0,,,,;L1,VIE,HAM,5485,99,,0,0,,,NL1,;NL1,VIE,HAM,5661,99,5760,0,0,,,,|L0,,0,,,EU,5521,1;L1,1,0,,,EU,5760,0;NL1,1,0,,,EU,5760,1|0||L0+L1+NL1:stay:0|L0+L1+NL1:none:0
Zufall schritte 1 500121|L0,HAM,VIE,5466,99,5565,0,0,,,,;EL1,VIE,MAD,5947,178,6325,0,0,,,,;L1,VIE,MAD,5992,178,,1,0,,,,;L2,MAD,FRA,6938,149,7087,0,0,,,,;L3,FRA,HAM,7297,71,7388,0,0,,,,|L0,,0,,,X,5565,1;L1,1,0,14,1,X,6325,0;L2,1,1,,,X,7087,1;L3,1,0,,,X,7388,1;EL1,1,0,,,X,6325,1|400||EL1+L0+L1+L2+L3:stay:0|EL1+L0:depends:400 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500122|L0,HAM,IST,5322,190,5692,0,0,,,,;L1,IST,MUC,6790,159,6954,0,0,,,,;L2,MUC,HAM,7330,86,7436,0,0,,,,|L0,,0,,,X,5692,1;L1,1,1,,,EU,6954,1;L2,1,0,,,EU,7436,1|400||L0+L1+L2:stay:0|L0:depends:400 L1:none:0 L2:none:0
Zufall schritte 1 500123|L0,HAM,MUC,5131,86,5217,0,0,,,,;L1,MUC,HAM,6395,86,6581,0,0,,,,|L0,,0,,,X,5217,1;L1,1,1,,,EU,6581,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500124|L0,JFK,ORD,5160,131,5291,0,0,,,,;L1,ORD,MAD,5645,558,6208,0,0,,,,;EL2,MAD,LIS,6631,79,6720,0,0,,,,;L2,MAD,LIS,6721,79,,1,0,,,,;L3,LIS,FRA,7000,184,7184,0,0,,,,|L0,,0,,,EU,5291,1;L1,0,0,,,X,6208,1;L2,0,0,7,1,EU,6720,0;L3,0,0,,,X,7184,1;EL2,0,0,,,EU,6720,1|0||EL2+L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0 L3:none:0
Zufall schritte 1 500125|L0,MAD,MUC,4445,155,4600,0,0,,,,;EL1,MUC,VIE,5392,67,5459,0,0,,,,;L1,MUC,VIE,5437,67,,1,0,,,,;L2,VIE,MAD,5642,178,5820,0,0,,,,|L0,,0,,,EU,4600,1;L1,1,1,0,1,EU,5459,0;L2,0,0,,,X,5820,1;EL1,1,1,,,EU,5459,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1:none:0 L2:none:0
Zufall schritte 1 500126|L0,DXB,BKK,5000,417,5917,0,0,,,,;L1,BKK,VIE,5737,690,,0,0,,,NL1,;NL1,BKK,VIE,6260,690,6960,0,0,,,,|L0,,0,,,X,5917,1;L1,1,0,,,X,6960,0;NL1,1,0,,,X,6960,1|0||L0+L1+NL1:stay:0|L0+L1+NL1:unclear:0
Zufall schritte 1 500128|EL0,VIE,MUC,5284,67,5551,0,0,,,,;L0,VIE,MUC,5284,67,,1,0,,,,;L1,MUC,MAD,5702,155,5857,0,0,,,,;L2,MAD,BER,5959,182,6146,0,0,,,,;L3,BER,FRA,6364,73,6437,0,0,,,,|L0,,0,0,1,EU,5551,0;L1,0,0,,,X,5857,1;L2,0,0,,,EU,6146,1;L3,0,0,,,EU,6437,1;EL0,,0,,,EU,5551,1|250||EL0+L0+L1+L2+L3:stay:0|EL0+L0:depends:250 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 1 500129|L0,MAD,BER,4411,182,4593,0,0,,,,;L1,BER,HAM,4734,61,4815,0,0,,,,;L2,HAM,MUC,4909,86,5025,0,0,,,,|L0,,0,,,X,4593,1;L1,0,0,,,X,4815,1;L2,0,0,,,EU,5025,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500132|L0,LIS,MAD,4590,79,4839,0,0,,,,|L0,,0,,,EU,4839,1|0||L0:none:0|L0:none:0
Zufall schritte 1 500133|L0,LHR,ORD,5716,528,,1,0,,,,;EL0,LHR,ORD,5776,528,6504,0,0,,,,;L1,ORD,MUC,7223,599,7822,0,0,,,,|L0,,0,0,1,EU,6504,0;L1,0,1,,,EU,7822,1;EL0,,0,,,EU,6504,1|0||EL0+L0+L1:stay:0|EL0+L0:uk:0 L1:none:0
Zufall schritte 1 500134|L0,VIE,FRA,5069,87,5156,0,0,,,,;L1,FRA,BER,5364,73,5457,0,0,,,,;L2,BER,HAM,5511,61,6072,0,0,,,,|L0,,0,,,EU,5156,1;L1,1,0,,,EU,5457,1;L2,1,0,,,EU,6072,1|250||L0+L1+L2:booking:0|L0+L1+L2:depends:250
Zufall schritte 1 500135|L0,BER,MUC,4441,75,4816,0,0,,,,|L0,,0,,,X,4816,1|250||L0:depends:250|L0:depends:250
Zufall schritte 1 500136|EL0,HRG,HAM,5082,311,5393,0,0,,,,;L0,HRG,HAM,5082,311,,1,0,,,,;L1,HAM,LHR,6464,97,6561,0,0,,,,;L2,LHR,HRG,6942,342,7284,0,0,,,,|L0,,0,14,1,EU,5393,0;L1,1,1,,,X,6561,1;L2,1,0,,,X,7284,1;EL0,,0,,,EU,5393,1|0||EL0+L0+L1+L2:stay:0|EL0:none:0 L0:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500141|L0,MUC,MAD,4877,155,5532,0,0,,,,;L1,MAD,FRA,5102,149,,0,0,,,NL1,;L2,FRA,VIE,5688,87,,0,0,,,NL2,;NL1,MAD,FRA,5818,149,5977,0,0,,,,;NL2,FRA,VIE,6160,87,6247,0,0,,,,|L0,,0,,,X,5532,1;L1,1,0,,,EU,5977,0;L2,1,1,,,X,6247,0;NL1,1,0,,,EU,5977,1;NL2,0,1,,,X,6247,1|250||L0+L1+L2+NL1+NL2:stay:0|L0+L1+NL1:depends:250 L2:none:0 NL2:none:0
Zufall schritte 1 500142|L0,ORD,BKK,4901,1098,,1,0,,,,;EL0,ORD,BKK,5051,1098,6349,0,0,,,,|L0,,0,14,1,EU,6349,0;EL0,,0,,,EU,6349,1|0||L0:none:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall schritte 1 500143|L0,VIE,LIS,4595,217,5012,0,0,,,,;L1,LIS,HAM,5718,209,5927,0,0,,,,|L0,,0,,,X,5012,1;L1,1,1,,,EU,5927,1|400||L0+L1:stay:0|L0:depends:400 L1:none:0
Zufall schritte 1 500144|L0,HAM,FRA,5239,71,5810,0,0,,,,;L1,FRA,LIS,5474,184,,0,0,,,NL1,;NL1,FRA,LIS,6075,184,6269,0,0,,,,|L0,,0,,,X,5810,1;L1,1,0,,,EU,6269,0;NL1,1,0,,,EU,6269,1|400||L0+L1+NL1:booking:0|L0+L1+NL1:depends:400
Zufall schritte 1 500145|L0,HRG,JFK,4544,763,,1,0,,,,;EL0,HRG,JFK,4844,763,5807,0,0,,,,;L1,JFK,FRA,5516,516,,0,0,,,NL1,;NL1,JFK,FRA,6108,516,6624,0,0,,,,;L2,FRA,BKK,6621,732,,0,0,,,NL2,;NL2,FRA,BKK,7015,732,7757,0,0,,,,;L3,BKK,HRG,7482,582,,0,0,,,NL3,;NL3,BKK,HRG,8093,582,8675,0,0,,,,|L0,,0,0,1,EU,5807,0;L1,1,0,,,EU,6624,0;L2,1,1,,,EU,7757,0;L3,1,0,,,EU,8675,0;EL0,,0,,,EU,5807,1;NL1,1,0,,,EU,6624,1;NL2,0,1,,,EU,7757,1;NL3,0,0,,,EU,8675,1|400||EL0+L0+L1+L2+L3+NL1+NL2+NL3:stay:0|EL0+L0+L1+NL1:depends:400 L2+L3+NL2+NL3:none:0
Zufall schritte 1 500146|L0,FRA,HAM,5746,71,5822,0,0,,,,;L1,HAM,HRG,5972,311,6283,0,0,,,,;L2,HRG,IST,6929,165,,1,0,,,,;EL2,HRG,IST,7079,165,7244,0,0,,,,|L0,,0,,,X,5822,1;L1,0,0,,,EU,6283,1;L2,0,1,0,1,X,7244,0;EL2,0,1,,,X,7244,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0
Zufall schritte 1 500147|L0,HRG,IST,4890,165,,1,0,,,,;EL0,HRG,IST,4950,165,5115,0,0,,,,|L0,,0,14,1,EU,5115,0;EL0,,0,,,EU,5115,1|0||L0:none:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall schritte 1 500148|L0,LHR,BKK,5594,776,6370,0,0,,,,;L1,BKK,LHR,7524,776,8470,0,0,,,,|L0,,0,,,EU,6370,1;L1,0,1,,,EU,8470,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 1 500149|L0,MAD,ORD,5164,558,5727,0,0,,,,;L1,ORD,FRA,5856,576,6612,0,0,,,,;L2,FRA,LHR,6565,90,,0,0,,,NL2,;NL2,FRA,LHR,6898,90,6988,0,0,,,,|L0,,0,,,EU,5727,1;L1,0,0,,,X,6612,1;L2,0,0,,,EU,6988,0;NL2,0,0,,,EU,6988,1|0||L0+L1+L2+NL2:booking:0|L0:none:0 L1:none:0 L2:none:0 NL2:none:0
Zufall schritte 1 500150|L0,VIE,IST,5245,134,5379,0,0,,,,;L1,IST,VIE,6358,134,6731,0,0,,,,|L0,,0,,,EU,5379,1;L1,0,1,,,X,6731,1|0||L0:none:0 L1:carrier:0|L0:none:0 L1:none:0
Zufall schritte 1 500151|L0,MAD,HAM,4505,176,4681,0,0,,,,;L1,HAM,LIS,4884,209,5093,0,0,,,,;L2,LIS,MUC,5205,192,,1,0,,,,|L0,,0,,,X,4681,1;L1,0,0,,,EU,5093,1;L2,1,0,0,0,X,,0|250||L0+L1+L2:booking:0|L0:none:0 L1+L2:depends:250
Zufall schritte 1 500152|L0,FRA,ORD,4823,576,5899,0,0,,,,|L0,,0,,,EU,5899,1|600||L0:depends:600|L0:depends:600
Zufall schritte 1 500153|L0,IST,LHR,4815,231,5046,0,0,,,,;L1,LHR,MAD,5317,135,5691,0,0,,,,;L2,MAD,IST,6662,247,6909,0,0,,,,|L0,,0,,,EU,5046,1;L1,1,0,,,EU,5691,1;L2,0,1,,,X,6909,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall schritte 1 500154|L0,LIS,FRA,5358,184,5542,0,0,,,,;EL1,FRA,ORD,6713,576,7289,0,0,,,,;L1,FRA,ORD,6758,576,,1,0,,,,;L2,ORD,VIE,7733,622,8355,0,0,,,,|L0,,0,,,EU,5542,1;L1,0,1,14,1,EU,7289,0;L2,1,0,,,EU,8355,1;EL1,0,1,,,EU,7289,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:none:0 L1:none:0 L2:none:0
Zufall schritte 1 500155|L0,FRA,JFK,5735,516,6251,0,0,,,,;L1,JFK,IST,7209,657,7866,0,0,,,,;L2,IST,FRA,8047,181,8528,0,0,,,,|L0,,0,,,X,6251,1;L1,1,1,,,X,7866,1;L2,1,0,,,X,8528,1|0||L0+L1+L2:stay:0|L0:none:0 L1+L2:unclear:0
Zufall schritte 1 500156|L0,BER,MUC,4983,75,,1,0,,,,;L1,MUC,MAD,5159,155,,0,0,,,NL1,;EL0,BER,MUC,5283,75,5358,0,0,,,,;NL1,MUC,MAD,5489,155,5644,0,0,,,,|L0,,0,14,1,EU,5358,0;L1,1,0,,,EU,5644,0;EL0,,0,,,EU,5358,1;NL1,1,0,,,EU,5644,1|0||EL0+L0+L1+NL1:booking:0|L0:none:0 L1:none:0 EL0:none:0 NL1:none:0
Zufall hand 1 500002|L0,HAM,ORD,4726,565,5291,0,0,,,,;L1,ORD,LHR,6167,528,6935,0,0,,,,;L2,LHR,HAM,6998,97,7095,0,0,,,,|L0,,0,,,EU,5291,1;L1,0,1,,,EU,6935,1;L2,0,0,,,EU,7095,1|0||L0+L1+L2:stay:0|L0:none:0 L1:uk:0 L2:none:0
Zufall hand 1 500004|L0,FRA,LIS,5153,184,5537,0,0,,,,;L1,LIS,HRG,5417,360,,0,0,,,NL1,;L2,HRG,IST,5850,165,,0,0,,,,;NL1,LIS,HRG,5903,360,6273,0,0,,,,;NL2,HRG,IST,6657,165,6832,0,0,,,,|L0,,0,,,EU,5537,1;L1,1,0,,,X,6273,0;L2,0,0,,,EU,6832,0;NL1,1,0,,,X,6273,1;NL2,0,0,,,EU,6832,1|400||L0+L1+L2+NL1:booking:0 NL2:none:0|L0+L1+NL1:depends:400 L2:none:0 NL2:none:0
Zufall hand 1 500006|L0,BER,MUC,4861,75,4936,0,0,,,,;L1,MUC,BER,6224,75,,1,0,,,,;EL1,MUC,BER,6374,75,6459,0,0,,,,|L0,,0,,,EU,4936,1;L1,1,1,0,1,X,6459,0;EL1,1,1,,,X,6459,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1+L1:depends:250
Zufall hand 1 500007|L0,LIS,HRG,5525,360,6085,0,0,,,,|L0,,0,,,X,6085,1|300||L0:depends:300|L0:depends:300
Zufall hand 1 500008|L0,HAM,VIE,5585,99,5864,0,0,,,,;L1,VIE,MUC,5828,67,,0,0,,,NL1,;NL1,VIE,MUC,5990,67,6057,0,0,,,,|L0,,0,,,EU,5864,1;L1,1,0,,,EU,6057,0;NL1,1,0,,,EU,6057,1|0||L0+L1+NL1:booking:0|L0+L1+NL1:none:0
Zufall hand 1 500009|L0,IST,MAD,5639,247,5986,0,0,,,,|L0,,0,,,X,5986,1|0||L0:none:0|L0:none:0
Zufall hand 1 500010|L0,HAM,JFK,4630,510,5145,0,0,,,,;L1,JFK,FRA,5268,516,5784,0,0,,,,;L2,FRA,LHR,6361,90,6481,0,0,,,,;L3,LHR,HAM,7705,97,7822,0,0,,,,|L0,,0,,,X,5145,1;L1,1,0,,,EU,5784,1;L2,0,0,,,EU,6481,1;L3,0,1,,,EU,7822,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500011|L0,MUC,HAM,5176,86,5442,0,0,,,,;L1,HAM,VIE,5490,99,5594,0,0,,,,;L2,VIE,BER,6824,80,6924,0,0,,,,;L3,BER,MUC,7004,75,7099,0,0,,,,|L0,,0,,,X,5442,1;L1,1,0,,,EU,5594,1;L2,1,1,,,X,6924,1;L3,1,0,,,EU,7099,1|0||L0+L1+L2+L3:stay:0|L0+L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500014|L0,ORD,VIE,4999,622,5791,0,0,,,,|L0,,0,,,EU,5791,1|0||L0:none:0|L0:none:0
Zufall hand 1 500015|L0,ORD,LHR,5037,528,5565,0,0,,,,;L1,LHR,VIE,5800,138,6138,0,0,,,,;L2,VIE,MUC,6165,67,6252,0,0,,,,|L0,,0,,,X,5565,1;L1,0,0,,,EU,6138,1;L2,1,0,,,EU,6252,1|0||L0+L1+L2:booking:0|L0:none:0 L1+L2:none:0
Zufall hand 1 500016|L0,LHR,MUC,5173,112,5290,0,0,,,,;L1,MUC,DXB,5472,391,5863,0,0,,,,;L2,DXB,VIE,6083,364,6452,0,0,,,,;L3,VIE,IST,7078,134,7392,0,0,,,,|L0,,0,,,EU,5290,1;L1,1,0,,,EU,5863,1;L2,1,0,,,EU,6452,1;L3,1,1,,,EU,7392,1|250||L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 L2:none:0 L3:depends:250
Zufall hand 1 500018|L0,MUC,BER,5701,75,5781,0,0,,,,;L1,BER,HAM,5966,61,6267,0,0,,,,;L2,HAM,MUC,7001,86,7107,0,0,,,,|L0,,0,,,EU,5781,1;L1,1,0,,,X,6267,1;L2,1,1,,,EU,7107,1|250||L0+L1+L2:stay:0|L0+L1:depends:250 L2:none:0
Zufall hand 1 500019|L0,LHR,MAD,5575,135,5730,0,0,,,,;L1,MAD,DXB,6216,474,6695,0,0,,,,;L2,DXB,LHR,6784,462,,1,0,,,,|L0,,0,,,X,5730,1;L1,1,1,,,EU,6695,1;L2,1,0,0,0,EU,,0|250||L0+L1+L2:stay:0|L0:none:0 L1+L2:depends:250
Zufall hand 1 500020|L0,MAD,IST,5066,247,5313,0,0,,,,;L1,IST,MAD,5679,247,6026,0,0,,,,|L0,,0,,,X,5313,1;L1,1,1,,,X,6026,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500021|L0,LIS,MAD,4529,79,4608,0,0,,,,;L1,MAD,FRA,5348,149,5737,0,0,,,,;L2,FRA,LIS,5722,184,,0,0,,,NL2,;NL2,FRA,LIS,5816,184,6010,0,0,,,,|L0,,0,,,EU,4608,1;L1,0,1,,,EU,5737,1;L2,0,0,,,X,6010,0;NL2,0,0,,,X,6010,1|250||L0+L1+L2+NL2:stay:0|L0:none:0 L1:depends:250 L2:none:0 NL2:none:0
Zufall hand 1 500022|L0,VIE,BER,4613,80,,1,0,,,,|L0,,0,7,0,EU,,0|250||L0:needsNotice:0|L0:depends:250
Zufall hand 1 500023|L0,BKK,FRA,5589,732,6351,0,0,,,,;L1,FRA,HRG,6692,295,6992,0,0,,,,|L0,,0,,,EU,6351,1;L1,1,0,,,EU,6992,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500024|L0,MAD,ORD,4485,558,5063,0,0,,,,;EL1,ORD,MAD,5714,558,6282,0,0,,,,;L1,ORD,MAD,5804,558,,1,0,,,,|L0,,0,,,X,5063,1;L1,1,1,14,1,EU,6282,0;EL1,1,1,,,EU,6282,1|0||L0:none:0 EL1+L1:carrier:0|L0:none:0 EL1:none:0 L1:none:0
Zufall hand 1 500025|L0,VIE,BER,4874,80,5134,0,0,,,,;L1,BER,MAD,5727,182,5914,0,0,,,,|L0,,0,,,EU,5134,1;L1,1,1,,,EU,5914,1|250||L0+L1:stay:0|L0:depends:250 L1:none:0
Zufall hand 1 500026|L0,VIE,BER,5577,80,5657,0,0,,,,;L1,BER,MUC,5796,75,6041,0,0,,,,|L0,,0,,,EU,5657,1;L1,1,0,,,EU,6041,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500027|EL0,BER,HAM,4356,61,4417,0,0,,,,;L0,BER,HAM,4356,61,,1,0,,,,|L0,,0,7,1,X,4417,0;EL0,,0,,,X,4417,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall hand 1 500028|L0,LHR,VIE,5098,138,5236,0,0,,,,;L1,VIE,BKK,5408,690,6098,0,0,,,,;L2,BKK,BER,6171,703,6879,0,0,,,,;L3,BER,FRA,6990,73,,1,0,,,,|L0,,0,,,X,5236,1;L1,1,0,,,X,6098,1;L2,1,0,,,EU,6879,1;L3,1,0,0,0,X,,0|0||L0+L1+L2+L3:booking:0|L0+L1+L2+L3:uk:0
Zufall hand 1 500029|L0,LIS,FRA,5259,184,5463,0,0,,,,;L1,FRA,BER,5777,73,6050,0,0,,,,;L2,BER,LIS,6404,217,6626,0,0,,,,|L0,,0,,,EU,5463,1;L1,1,0,,,EU,6050,1;L2,1,1,,,EU,6626,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall hand 1 500030|L0,IST,MAD,4751,247,5168,0,0,,,,;L1,MAD,VIE,5504,178,5682,0,0,,,,|L0,,0,,,EU,5168,1;L1,1,1,,,X,5682,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500031|L0,VIE,MUC,5495,67,5592,0,0,,,,;L1,MUC,BER,5795,75,5870,0,0,,,,;L2,BER,HAM,5957,61,6023,0,0,,,,|L0,,0,,,X,5592,1;L1,1,0,,,EU,5870,1;L2,1,0,,,EU,6023,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall hand 1 500032|L0,VIE,IST,5092,134,5231,0,0,,,,;L1,IST,VIE,5682,134,6055,0,0,,,,|L0,,0,,,EU,5231,1;L1,1,1,,,EU,6055,1|250||L0:none:0 L1:carrier:0|L0:none:0 L1:depends:250
Zufall hand 1 500033|L0,LIS,HAM,4634,209,4843,0,0,,,,;L1,HAM,VIE,4940,99,5059,0,0,,,,;L2,VIE,MUC,5550,67,5617,0,0,,,,;EL3,MUC,MAD,5851,155,6206,0,0,,,,;L3,MUC,MAD,5851,155,,1,0,,,,|L0,,0,,,EU,4843,1;L1,1,0,,,X,5059,1;L2,1,0,,,EU,5617,1;L3,1,0,14,1,EU,6206,0;EL3,1,0,,,EU,6206,1|250||EL3+L0+L1+L2+L3:stay:0|EL3+L0+L1+L2:depends:250 L3:none:0
Zufall hand 1 500034|L0,MUC,FRA,5062,63,5225,0,0,,,,|L0,,0,,,EU,5225,1|0||L0:none:0|L0:none:0
Zufall hand 1 500035|L0,FRA,MAD,4333,149,4482,0,0,,,,;L1,MAD,DXB,5453,474,5927,0,0,,,,;L2,DXB,FRA,6090,412,6742,0,0,,,,|L0,,0,,,X,4482,1;L1,1,1,,,X,5927,1;L2,0,0,,,EU,6742,1|600||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:600
Zufall hand 1 500036|EL0,MAD,HAM,5200,176,5376,0,0,,,,;L0,MAD,HAM,5245,176,,1,0,,,,;L1,HAM,LIS,5835,209,6044,0,0,,,,|L0,,0,14,1,X,5376,0;L1,1,0,,,X,6044,1;EL0,,0,,,X,5376,1|0||EL0+L0+L1:stay:0|EL0+L1:none:0 L0:none:0
Zufall hand 1 500038|L0,LHR,FRA,5674,90,5769,0,0,,,,;L1,FRA,JFK,6020,516,6706,0,0,,,,;L2,JFK,DXB,6879,886,7765,0,0,,,,;L3,DXB,MAD,7977,474,8456,0,0,,,,|L0,,0,,,X,5769,1;L1,0,0,,,EU,6706,1;L2,0,0,,,EU,7765,1;L3,1,0,,,EU,8456,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500039|L0,VIE,HAM,5295,99,5394,0,0,,,,;L1,HAM,LIS,5546,209,6055,0,0,,,,;L2,LIS,VIE,6566,217,6788,0,0,,,,|L0,,0,,,EU,5394,1;L1,1,0,,,EU,6055,1;L2,1,1,,,X,6788,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall hand 1 500040|L0,MUC,BER,5061,75,5436,0,0,,,,;L1,BER,MAD,6015,182,6197,0,0,,,,|L0,,0,,,X,5436,1;L1,1,1,,,EU,6197,1|250||L0+L1:stay:0|L0:depends:250 L1:none:0
Zufall hand 1 500041|L0,LIS,BKK,5466,863,6629,0,0,,,,|L0,,0,,,X,6629,1|600||L0:depends:600|L0:depends:600
Zufall hand 1 500042|L0,MAD,BKK,5748,824,6742,0,0,,,,;L1,BKK,FRA,6773,732,7525,0,0,,,,;L2,FRA,JFK,8631,516,9152,0,0,,,,|L0,,0,,,EU,6742,1;L1,1,0,,,EU,7525,1;L2,0,1,,,EU,9152,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall hand 1 500043|L0,MUC,LHR,4325,112,4676,0,0,,,,;L1,LHR,MUC,4810,112,4922,0,0,,,,|L0,,0,,,X,4676,1;L1,0,1,,,EU,4922,1|250||L0:depends:250 L1:none:0|L0:depends:250 L1:none:0
Zufall hand 1 500044|EL0,DXB,LHR,5403,462,5865,0,0,,,,;L0,DXB,LHR,5403,462,,1,0,,,,;L1,LHR,VIE,6096,138,6239,0,0,,,,|L0,,0,0,1,EU,5865,0;L1,1,0,,,EU,6239,1;EL0,,0,,,EU,5865,1|0||EL0+L0+L1:booking:0|EL0+L0+L1:none:0
Zufall hand 1 500045|EL0,LIS,IST,5204,287,5491,0,0,,,,;L0,LIS,IST,5204,287,,1,0,,,,|L0,,0,0,1,X,5491,0;EL0,,0,,,X,5491,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall hand 1 500046|L0,LIS,MUC,4994,192,5191,0,0,,,,;L1,MUC,LIS,5661,192,6353,0,0,,,,|L0,,0,,,EU,5191,1;L1,0,1,,,EU,6353,1|400||L0:none:0 L1:depends:400|L0:none:0 L1:depends:400
Zufall hand 1 500047|L0,BER,FRA,5533,73,5611,0,0,,,,;L1,FRA,IST,5754,181,,1,0,,,,;EL1,FRA,IST,6054,181,6435,0,0,,,,|L0,,0,,,EU,5611,1;L1,1,0,14,1,EU,6435,0;EL1,1,0,,,EU,6435,1|400||EL1+L0+L1:booking:0|EL1+L0:depends:400 L1:none:0
Zufall hand 1 500048|L0,IST,DXB,5547,272,6319,0,0,,,,|L0,,0,,,EU,6319,1|0||L0:none:0|L0:none:0
Zufall hand 1 500049|L0,HAM,FRA,4739,71,4830,0,0,,,,;L1,FRA,LIS,5463,184,5647,0,0,,,,;L2,LIS,HAM,5799,209,6248,0,0,,,,|L0,,0,,,EU,4830,1;L1,0,1,,,EU,5647,1;L2,0,0,,,X,6248,1|400||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:400
Zufall hand 1 500050|L0,HAM,MUC,4546,86,4932,0,0,,,,|L0,,0,,,EU,4932,1|250||L0:depends:250|L0:depends:250
Zufall hand 1 500051|L0,JFK,IST,5679,657,6506,0,0,,,,;L1,IST,MUC,6874,159,7033,0,0,,,,|L0,,0,,,EU,6506,1;L1,1,0,,,EU,7033,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500052|L0,JFK,DXB,5340,886,6726,0,0,,,,|L0,,0,,,EU,6726,1|0||L0:none:0|L0:none:0
Zufall hand 1 500053|L0,MAD,HAM,4639,176,4915,0,0,,,,;L1,HAM,BER,4983,61,5044,0,0,,,,;L2,BER,LIS,5949,217,6186,0,0,,,,;L3,LIS,MAD,6727,79,6806,0,0,,,,|L0,,0,,,EU,4915,1;L1,0,0,,,EU,5044,1;L2,0,1,,,EU,6186,1;L3,0,0,,,EU,6806,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500054|EL0,DXB,MAD,4707,474,5191,0,0,,,,;L0,DXB,MAD,4752,474,,1,0,,,,;L1,MAD,HAM,5375,176,5551,0,0,,,,|L0,,0,14,1,EU,5191,0;L1,1,0,,,EU,5551,1;EL0,,0,,,EU,5191,1|0||EL0+L0+L1:booking:0|EL0+L1:none:0 L0:none:0
Zufall hand 1 500057|L0,BER,MAD,4665,182,4847,0,0,,,,;L1,MAD,BER,5204,182,,1,0,,,,;EL1,MAD,BER,5264,182,5456,0,0,,,,|L0,,0,,,X,4847,1;L1,1,1,14,1,EU,5456,0;EL1,1,1,,,EU,5456,1|0||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 L1:none:0 EL1:none:0
Zufall hand 1 500058|L0,FRA,IST,4349,181,4630,0,0,,,,|L0,,0,,,X,4630,1|0||L0:none:0|L0:none:0
Zufall hand 1 500059|L0,LIS,MAD,5047,79,5156,0,0,,,,;L1,MAD,LIS,5814,79,5913,0,0,,,,|L0,,0,,,EU,5156,1;L1,0,1,,,X,5913,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500060|L0,MAD,VIE,5492,178,5870,0,0,,,,|L0,,0,,,X,5870,1|400||L0:depends:400|L0:depends:400
Zufall hand 1 500063|L0,LIS,VIE,5153,217,,1,0,,,,;EL0,LIS,VIE,5213,217,5430,0,0,,,,|L0,,0,14,1,EU,5430,0;EL0,,0,,,EU,5430,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall hand 1 500064|L0,FRA,VIE,5247,87,,1,0,,,,|L0,,0,7,0,EU,,0|250||L0:needsNotice:0|L0:depends:250
Zufall hand 1 500065|L0,BER,VIE,5351,80,5431,0,0,,,,;L1,VIE,MUC,5648,67,,1,0,,,,;EL1,VIE,MUC,6148,67,6225,0,0,,,,;L2,MUC,FRA,6391,63,6474,0,0,,,,|L0,,0,,,X,5431,1;L1,0,0,0,1,EU,6225,0;L2,1,1,,,EU,6474,1;EL1,0,0,,,EU,6225,1|250||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1:depends:250 L2:none:0
Zufall hand 1 500066|L0,MUC,LIS,4581,192,4803,0,0,,,,|L0,,0,,,X,4803,1|0||L0:none:0|L0:none:0
Zufall hand 1 500067|EL0,HAM,LIS,4340,209,4559,0,0,,,,;L0,HAM,LIS,4340,209,,1,0,,,,|L0,,0,14,1,X,4559,0;EL0,,0,,,X,4559,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall hand 1 500068|L0,JFK,MAD,5336,483,5839,0,0,,,,;L1,MAD,LHR,6335,135,6709,0,0,,,,;L2,LHR,JFK,6700,466,,0,0,,,NL2,;NL2,LHR,JFK,7071,466,7547,0,0,,,,|L0,,0,,,EU,5839,1;L1,1,1,,,X,6709,1;L2,1,0,,,EU,7547,0;NL2,1,0,,,EU,7547,1|600||L0+L1+L2+NL2:stay:0|L0:none:0 L1+L2+NL2:depends:600
Zufall hand 1 500069|L0,MAD,HAM,4597,176,4793,0,0,,,,;L1,HAM,LIS,5376,209,5885,0,0,,,,;L2,LIS,BER,5803,217,,0,0,,,NL2,;L3,BER,MUC,6134,75,,0,0,,,,;NL2,LIS,BER,6173,217,6400,0,0,,,,;NL3,BER,MUC,6756,75,6841,0,0,,,,|L0,,0,,,X,4793,1;L1,1,1,,,EU,5885,1;L2,1,0,,,EU,6400,0;L3,0,0,,,X,6841,0;NL2,1,0,,,EU,6400,1;NL3,0,0,,,X,6841,1|250||L0+L1+L2+L3+NL2:stay:0 NL3:none:0|L0:none:0 L1+L2+NL2:depends:250 L3:none:0 NL3:none:0
Zufall hand 1 500070|L0,DXB,BER,5410,394,5804,0,0,,,,;L1,BER,HRG,5896,291,6687,0,0,,,,;L2,HRG,DXB,7389,206,7595,0,0,,,,|L0,,0,,,EU,5804,1;L1,0,0,,,X,6687,1;L2,1,1,,,EU,7595,1|400||L0+L1+L2:stay:0|L0:none:0 L1:depends:400 L2:none:0
Zufall hand 1 500071|L0,BKK,IST,4502,617,5358,0,0,,,,|L0,,0,,,X,5358,1|0||L0:none:0|L0:none:0
Zufall hand 1 500072|L0,BER,FRA,5557,73,5635,0,0,,,,;EL1,FRA,MUC,6085,63,6148,0,0,,,,;L1,FRA,MUC,6085,63,,1,0,,,,|L0,,0,,,EU,5635,1;L1,0,0,7,1,X,6148,0;EL1,0,0,,,X,6148,1|0||EL1+L0+L1:stay:0|L0:none:0 EL1+L1:none:0
Zufall hand 1 500074|L0,ORD,DXB,4852,935,6027,0,0,,,,|L0,,0,,,X,6027,1|0||L0:none:0|L0:none:0
Zufall hand 1 500075|L0,LHR,HAM,4525,97,4622,0,0,,,,;EL1,HAM,JFK,5068,510,5778,0,0,,,,;L1,HAM,JFK,5158,510,,1,0,,,,;L2,JFK,FRA,6800,516,7321,0,0,,,,|L0,,0,,,EU,4622,1;L1,1,0,14,1,EU,5778,0;L2,1,1,,,EU,7321,1;EL1,1,0,,,EU,5778,1|0||EL1+L0+L1+L2:stay:0|EL1+L0+L1:uk:0 L2:none:0
Zufall hand 1 500076|L0,IST,DXB,5044,272,5336,0,0,,,,;L1,DXB,ORD,5407,935,,1,0,,,,|L0,,0,,,X,5336,1;L1,1,0,0,0,X,,0|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500077|L0,MUC,DXB,4655,391,5046,0,0,,,,;L1,DXB,BER,5221,394,5785,0,0,,,,;L2,BER,BKK,6132,703,6835,0,0,,,,;L3,BKK,MUC,7382,716,8098,0,0,,,,|L0,,0,,,EU,5046,1;L1,0,0,,,X,5785,1;L2,0,1,,,EU,6835,1;L3,1,0,,,EU,8098,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500078|L0,LHR,VIE,4774,138,4912,0,0,,,,;EL1,VIE,LHR,5461,138,5799,0,0,,,,;L1,VIE,LHR,5551,138,,1,0,,,,|L0,,0,,,EU,4912,1;L1,1,1,14,1,EU,5799,0;EL1,1,1,,,EU,5799,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1:depends:250 L1:none:0
Zufall hand 1 500079|L0,BER,MAD,4583,182,4945,0,0,,,,;L1,MAD,VIE,6013,178,6191,0,0,,,,|L0,,0,,,X,4945,1;L1,1,1,,,X,6191,1|400||L0+L1:stay:0|L0:depends:400 L1:none:0
Zufall hand 1 500080|EL0,HRG,VIE,5331,252,5783,0,0,,,,;L0,HRG,VIE,5421,252,,1,0,,,,;L1,VIE,LIS,6752,217,6969,0,0,,,,|L0,,0,7,1,EU,5783,0;L1,1,1,,,EU,6969,1;EL0,,0,,,EU,5783,1|400||EL0+L0+L1:stay:0|EL0+L0:depends:400 L1:none:0
Zufall hand 1 500081|L0,FRA,MAD,4703,149,4852,0,0,,,,;L1,MAD,MUC,5410,155,5570,0,0,,,,;L2,MUC,HAM,5645,86,5970,0,0,,,,;L3,HAM,LIS,6060,209,6274,0,0,,,,|L0,,0,,,EU,4852,1;L1,1,1,,,EU,5570,1;L2,1,0,,,EU,5970,1;L3,1,0,,,EU,6274,1|0||L0+L1+L2+L3:stay:0|L0:none:0 L1+L2+L3:none:0
Zufall hand 1 500082|EL0,FRA,MAD,4719,149,4878,0,0,,,,;L0,FRA,MAD,4764,149,,1,0,,,,|L0,,0,14,1,EU,4878,0;EL0,,0,,,EU,4878,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall hand 1 500083|L0,LIS,VIE,5331,217,5748,0,0,,,,;L1,VIE,MUC,6525,67,6597,0,0,,,,;L2,MUC,LIS,6739,192,6936,0,0,,,,|L0,,0,,,EU,5748,1;L1,1,1,,,X,6597,1;L2,1,0,,,X,6936,1|400||L0+L1+L2:stay:0|L0:depends:400 L1:none:0 L2:none:0
Zufall hand 1 500084|L0,HRG,IST,5249,165,5654,0,0,,,,|L0,,0,,,EU,5654,1|0||L0:none:0|L0:none:0
Zufall hand 1 500086|L0,HAM,MUC,4825,86,4941,0,0,,,,;L1,MUC,LIS,5333,192,5545,0,0,,,,;L2,LIS,FRA,5936,184,6140,0,0,,,,|L0,,0,,,EU,4941,1;L1,1,0,,,EU,5545,1;L2,0,0,,,EU,6140,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall hand 1 500088|L0,ORD,MAD,5312,558,5870,0,0,,,,;L1,MAD,LIS,6415,79,6514,0,0,,,,;EL2,LIS,ORD,6972,535,7517,0,0,,,,;L2,LIS,ORD,7017,535,,1,0,,,,|L0,,0,,,EU,5870,1;L1,1,1,,,X,6514,1;L2,1,0,7,1,X,7517,0;EL2,1,0,,,X,7517,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 EL2+L1+L2:none:0
Zufall hand 1 500089|EL0,MUC,FRA,5444,63,5707,0,0,,,,;L0,MUC,FRA,5534,63,,1,0,,,,;L1,FRA,HAM,6123,71,6199,0,0,,,,;L2,HAM,MAD,6738,176,6919,0,0,,,,;L3,MAD,MUC,7024,155,7179,0,0,,,,|L0,,0,7,1,X,5707,0;L1,1,0,,,EU,6199,1;L2,1,1,,,EU,6919,1;L3,1,0,,,EU,7179,1;EL0,,0,,,X,5707,1|0||EL0+L0+L1+L2+L3:stay:0|EL0+L0+L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500090|L0,BER,MAD,5099,182,,1,0,,,,;EL0,BER,MAD,5599,182,5981,0,0,,,,;L1,MAD,BER,6188,182,6390,0,0,,,,|L0,,0,0,1,EU,5981,0;L1,1,1,,,EU,6390,1;EL0,,0,,,EU,5981,1|400||EL0+L0:needsNotice:0 L1:none:0|EL0+L0:depends:400 L1:none:0
Zufall hand 1 500091|L0,MAD,FRA,5365,149,5519,0,0,,,,;L1,FRA,MUC,5692,63,5775,0,0,,,,;L2,MUC,BER,6140,75,,1,0,,,,;EL2,MUC,BER,6200,75,6275,0,0,,,,|L0,,0,,,EU,5519,1;L1,0,0,,,EU,5775,1;L2,0,0,7,1,X,6275,0;EL2,0,0,,,X,6275,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0
Zufall hand 1 500092|L0,FRA,HAM,5167,71,5258,0,0,,,,;L1,HAM,FRA,5903,71,,1,0,,,,;EL1,HAM,FRA,6053,71,6124,0,0,,,,|L0,,0,,,EU,5258,1;L1,1,1,0,1,EU,6124,0;EL1,1,1,,,EU,6124,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1+L1:depends:250
Zufall hand 1 500093|L0,ORD,BER,5153,586,5744,0,0,,,,;L1,BER,VIE,6717,80,6997,0,0,,,,;L2,VIE,IST,6966,134,,0,0,,,NL2,;L3,IST,ORD,7197,715,,0,0,,,,;NL2,VIE,IST,7350,134,7484,0,0,,,,;NL3,IST,ORD,7767,715,8482,0,0,,,,|L0,,0,,,EU,5744,1;L1,0,1,,,X,6997,1;L2,1,0,,,EU,7484,0;L3,1,0,,,EU,8482,0;NL2,1,0,,,EU,7484,1;NL3,1,0,,,EU,8482,1|600||L0+L1+L2+L3+NL2:stay:0 NL3:none:0|L0:none:0 L1+L2+L3+NL2+NL3:depends:600
Zufall hand 1 500095|L0,LIS,BER,5188,217,5425,0,0,,,,;EL1,BER,FRA,5482,73,5565,0,0,,,,;L1,BER,FRA,5572,73,,1,0,,,,;L2,FRA,VIE,6084,87,6171,0,0,,,,|L0,,0,,,X,5425,1;L1,0,0,0,1,EU,5565,0;L2,1,0,,,X,6171,1;EL1,0,0,,,EU,5565,1|125||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1+L2:depends:125
Zufall hand 1 500096|EL0,LIS,FRA,5259,184,5453,0,0,,,,;L0,LIS,FRA,5259,184,,1,0,,,,;L1,FRA,MUC,5975,63,6058,0,0,,,,|L0,,0,0,1,EU,5453,0;L1,0,0,,,EU,6058,1;EL0,,0,,,EU,5453,1|0||EL0+L0+L1:stay:0|EL0+L0:none:0 L1:none:0
Zufall hand 1 500097|L0,MUC,JFK,4730,538,5268,0,0,,,,;L1,JFK,BKK,6329,1112,7741,0,0,,,,;L2,BKK,MAD,7611,824,,0,0,,,NL2,;NL2,BKK,MAD,7900,824,8724,0,0,,,,|L0,,0,,,EU,5268,1;L1,1,1,,,EU,7741,1;L2,1,0,,,X,8724,0;NL2,1,0,,,X,8724,1|0||L0+L1+L2+NL2:stay:0|L0:none:0 L1+L2+NL2:unclear:0
Zufall hand 1 500098|L0,FRA,BER,5434,73,5507,0,0,,,,;L1,BER,HAM,6131,61,6197,0,0,,,,;EL2,HAM,FRA,6585,71,6666,0,0,,,,;L2,HAM,FRA,6675,71,,1,0,,,,|L0,,0,,,EU,5507,1;L1,1,1,,,X,6197,1;L2,1,0,14,1,EU,6666,0;EL2,1,0,,,EU,6666,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2:none:0 L2:none:0
Zufall hand 1 500099|L0,BER,LHR,5269,113,5562,0,0,,,,|L0,,0,,,X,5562,1|250||L0:depends:250|L0:depends:250
Zufall hand 1 500100|L0,BKK,LHR,5465,776,6261,0,0,,,,;L1,LHR,MUC,6472,112,,1,0,,,,;L2,MUC,JFK,6655,538,,0,0,,,,;EL1,LHR,MUC,6972,112,7084,0,0,,,,;NL2,MUC,JFK,7398,538,7936,0,0,,,,|L0,,0,,,EU,6261,1;L1,1,0,14,1,X,7084,0;L2,0,0,,,X,7936,0;EL1,1,0,,,X,7084,1;NL2,0,0,,,X,7936,1|0||EL1+L0+L1+L2+NL2:booking:0|EL1+L0+L1:unclear:0 L2:none:0 NL2:none:0
Zufall hand 1 500102|L0,HAM,FRA,4562,71,4633,0,0,,,,;L1,FRA,MAD,4763,149,5212,0,0,,,,;L2,MAD,BER,5254,182,5436,0,0,,,,|L0,,0,,,EU,4633,1;L1,0,0,,,EU,5212,1;L2,0,0,,,EU,5436,1|250||L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:none:0
Zufall hand 1 500103|L0,MAD,FRA,5065,149,5219,0,0,,,,;L1,FRA,VIE,5880,87,5967,0,0,,,,;L2,VIE,MUC,6460,67,,1,0,,,,;EL2,VIE,MUC,6520,67,6597,0,0,,,,|L0,,0,,,EU,5219,1;L1,1,1,,,EU,5967,1;L2,1,0,14,1,X,6597,0;EL2,1,0,,,X,6597,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:none:0 EL2:none:0
Zufall hand 1 500104|L0,BKK,FRA,4407,732,5144,0,0,,,,;L1,FRA,MUC,5315,63,5378,0,0,,,,;L2,MUC,BKK,6352,716,,1,0,,,,;EL2,MUC,BKK,6852,716,7768,0,0,,,,|L0,,0,,,EU,5144,1;L1,0,0,,,X,5378,1;L2,0,1,14,1,EU,7768,0;EL2,0,1,,,EU,7768,1|300||L0+L1+L2:stay:0 EL2:needsReroute:0|L0:none:0 L1:none:0 L2:none:0 EL2:depends:300
Zufall hand 1 500105|L0,MUC,FRA,4718,63,4781,0,0,,,,;L1,FRA,LIS,4953,184,5307,0,0,,,,|L0,,0,,,X,4781,1;L1,0,0,,,EU,5307,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500106|L0,MAD,VIE,4427,178,4625,0,0,,,,;L1,VIE,JFK,4788,563,5351,0,0,,,,;L2,JFK,MAD,6573,483,7295,0,0,,,,|L0,,0,,,EU,4625,1;L1,0,0,,,EU,5351,1;L2,1,1,,,EU,7295,1|300||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:300
Zufall hand 1 500107|L0,BKK,HRG,4463,582,5050,0,0,,,,;L1,HRG,BKK,5994,582,,1,0,,,,;EL1,HRG,BKK,6294,582,6876,0,0,,,,|L0,,0,,,X,5050,1;L1,1,1,7,1,EU,6876,0;EL1,1,1,,,EU,6876,1|0||L0:none:0 EL1+L1:none:0|L0:none:0 EL1+L1:none:0
Zufall hand 1 500108|L0,VIE,HRG,5202,252,5484,0,0,,,,;L1,HRG,HAM,6074,311,6405,0,0,,,,|L0,,0,,,EU,5484,1;L1,0,1,,,EU,6405,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500109|L0,MAD,FRA,5475,149,,1,0,,,,;L1,FRA,HAM,5712,71,,0,0,,,,;EL0,MAD,FRA,5975,149,6124,0,0,,,,;NL1,FRA,HAM,6463,71,6534,0,0,,,,;L2,HAM,MAD,6984,176,7180,0,0,,,,|L0,,0,14,1,X,6124,0;L1,1,0,,,X,6534,0;L2,0,1,,,EU,7180,1;EL0,,0,,,X,6124,1;NL1,1,0,,,X,6534,1|0||EL0+L0+L1+L2+NL1:stay:0|L0:none:0 L1:none:0 EL0:none:0 NL1:none:0 L2:none:0
Zufall hand 1 500110|L0,BER,JFK,5223,531,,1,0,,,,;EL0,BER,JFK,5283,531,5814,0,0,,,,;L1,JFK,LIS,6171,455,6626,0,0,,,,;L2,LIS,BKK,7008,863,7891,0,0,,,,|L0,,0,14,1,EU,5814,0;L1,1,0,,,X,6626,1;L2,1,0,,,EU,7891,1;EL0,,0,,,EU,5814,1|0||EL0+L0+L1+L2:stay:0|L0:none:0 EL0+L1+L2:none:0
Zufall hand 1 500111|L0,BER,MAD,4490,182,4702,0,0,,,,|L0,,0,,,EU,4702,1|0||L0:none:0|L0:none:0
Zufall hand 1 500112|EL0,LIS,MAD,4725,79,4804,0,0,,,,;L0,LIS,MAD,4725,79,,1,0,,,,;L1,MAD,MUC,4882,155,5037,0,0,,,,;L2,MUC,LIS,5357,192,5554,0,0,,,,|L0,,0,14,1,EU,4804,0;L1,1,0,,,X,5037,1;L2,0,1,,,X,5554,1;EL0,,0,,,EU,4804,1|0||EL0+L0+L1+L2:stay:0|EL0+L1:none:0 L0:none:0 L2:none:0
Zufall hand 1 500114|L0,ORD,IST,5086,715,5801,0,0,,,,;EL1,IST,VIE,6477,134,6611,0,0,,,,;L1,IST,VIE,6477,134,,1,0,,,,;L2,VIE,ORD,6757,622,7379,0,0,,,,|L0,,0,,,X,5801,1;L1,1,1,14,1,EU,6611,0;L2,0,0,,,EU,7379,1;EL1,1,1,,,EU,6611,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:none:0 L1:none:0 L2:none:0
Zufall hand 1 500116|L0,MUC,LIS,4615,192,5107,0,0,,,,;L1,LIS,MUC,5876,192,6088,0,0,,,,|L0,,0,,,EU,5107,1;L1,0,1,,,X,6088,1|400||L0:depends:400 L1:none:0|L0:depends:400 L1:none:0
Zufall hand 1 500117|L0,MUC,HAM,4858,86,4964,0,0,,,,;L1,HAM,MAD,5071,176,5247,0,0,,,,;L2,MAD,MUC,6116,155,6371,0,0,,,,|L0,,0,,,EU,4964,1;L1,0,0,,,X,5247,1;L2,0,1,,,EU,6371,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall hand 1 500118|L0,LIS,BKK,4870,863,5763,0,0,,,,|L0,,0,,,EU,5763,1|0||L0:none:0|L0:none:0
Zufall hand 1 500119|L0,ORD,VIE,4599,622,5521,0,0,,,,;L1,VIE,HAM,5485,99,,0,0,,,NL1,;NL1,VIE,HAM,5661,99,5760,0,0,,,,|L0,,0,,,EU,5521,1;L1,1,0,,,EU,5760,0;NL1,1,0,,,EU,5760,1|0||L0+L1+NL1:stay:0|L0+L1+NL1:none:0
Zufall hand 1 500121|L0,HAM,VIE,5466,99,5565,0,0,,,,;EL1,VIE,MAD,5947,178,6325,0,0,,,,;L1,VIE,MAD,5992,178,,1,0,,,,;L2,MAD,FRA,6938,149,7087,0,0,,,,;L3,FRA,HAM,7297,71,7388,0,0,,,,|L0,,0,,,X,5565,1;L1,1,0,14,1,X,6325,0;L2,1,1,,,X,7087,1;L3,1,0,,,X,7388,1;EL1,1,0,,,X,6325,1|400||EL1+L0+L1+L2+L3:stay:0|EL1+L0:depends:400 L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500122|L0,HAM,IST,5322,190,5692,0,0,,,,;L1,IST,MUC,6790,159,6954,0,0,,,,;L2,MUC,HAM,7330,86,7436,0,0,,,,|L0,,0,,,X,5692,1;L1,1,1,,,EU,6954,1;L2,1,0,,,EU,7436,1|400||L0+L1+L2:stay:0|L0:depends:400 L1:none:0 L2:none:0
Zufall hand 1 500123|L0,HAM,MUC,5131,86,5217,0,0,,,,;L1,MUC,HAM,6395,86,6581,0,0,,,,|L0,,0,,,X,5217,1;L1,1,1,,,EU,6581,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500124|L0,JFK,ORD,5160,131,5291,0,0,,,,;L1,ORD,MAD,5645,558,6208,0,0,,,,;EL2,MAD,LIS,6631,79,6720,0,0,,,,;L2,MAD,LIS,6721,79,,1,0,,,,;L3,LIS,FRA,7000,184,7184,0,0,,,,|L0,,0,,,EU,5291,1;L1,0,0,,,X,6208,1;L2,0,0,7,1,EU,6720,0;L3,0,0,,,X,7184,1;EL2,0,0,,,EU,6720,1|0||EL2+L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0 L3:none:0
Zufall hand 1 500125|L0,MAD,MUC,4445,155,4600,0,0,,,,;EL1,MUC,VIE,5392,67,5459,0,0,,,,;L1,MUC,VIE,5437,67,,1,0,,,,;L2,VIE,MAD,5642,178,5820,0,0,,,,|L0,,0,,,EU,4600,1;L1,1,1,0,1,EU,5459,0;L2,0,0,,,X,5820,1;EL1,1,1,,,EU,5459,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1:none:0 L2:none:0
Zufall hand 1 500126|L0,DXB,BKK,5000,417,5917,0,0,,,,;L1,BKK,VIE,5737,690,,0,0,,,NL1,;NL1,BKK,VIE,6260,690,6960,0,0,,,,|L0,,0,,,X,5917,1;L1,1,0,,,X,6960,0;NL1,1,0,,,X,6960,1|0||L0+L1+NL1:stay:0|L0+L1+NL1:unclear:0
Zufall hand 1 500128|EL0,VIE,MUC,5284,67,5551,0,0,,,,;L0,VIE,MUC,5284,67,,1,0,,,,;L1,MUC,MAD,5702,155,5857,0,0,,,,;L2,MAD,BER,5959,182,6146,0,0,,,,;L3,BER,FRA,6364,73,6437,0,0,,,,|L0,,0,0,1,EU,5551,0;L1,0,0,,,X,5857,1;L2,0,0,,,EU,6146,1;L3,0,0,,,EU,6437,1;EL0,,0,,,EU,5551,1|250||EL0+L0+L1+L2+L3:stay:0|EL0+L0:depends:250 L1:none:0 L2:none:0 L3:none:0
Zufall hand 1 500129|L0,MAD,BER,4411,182,4593,0,0,,,,;L1,BER,HAM,4734,61,4815,0,0,,,,;L2,HAM,MUC,4909,86,5025,0,0,,,,|L0,,0,,,X,4593,1;L1,0,0,,,X,4815,1;L2,0,0,,,EU,5025,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall hand 1 500132|L0,LIS,MAD,4590,79,4839,0,0,,,,|L0,,0,,,EU,4839,1|0||L0:none:0|L0:none:0
Zufall hand 1 500133|L0,LHR,ORD,5716,528,,1,0,,,,;EL0,LHR,ORD,5776,528,6504,0,0,,,,;L1,ORD,MUC,7223,599,7822,0,0,,,,|L0,,0,0,1,EU,6504,0;L1,0,1,,,EU,7822,1;EL0,,0,,,EU,6504,1|0||EL0+L0+L1:stay:0|EL0+L0:uk:0 L1:none:0
Zufall hand 1 500134|L0,VIE,FRA,5069,87,5156,0,0,,,,;L1,FRA,BER,5364,73,5457,0,0,,,,;L2,BER,HAM,5511,61,6072,0,0,,,,|L0,,0,,,EU,5156,1;L1,1,0,,,EU,5457,1;L2,1,0,,,EU,6072,1|250||L0+L1+L2:booking:0|L0+L1+L2:depends:250
Zufall hand 1 500135|L0,BER,MUC,4441,75,4816,0,0,,,,|L0,,0,,,X,4816,1|250||L0:depends:250|L0:depends:250
Zufall hand 1 500136|EL0,HRG,HAM,5082,311,5393,0,0,,,,;L0,HRG,HAM,5082,311,,1,0,,,,;L1,HAM,LHR,6464,97,6561,0,0,,,,;L2,LHR,HRG,6942,342,7284,0,0,,,,|L0,,0,14,1,EU,5393,0;L1,1,1,,,X,6561,1;L2,1,0,,,X,7284,1;EL0,,0,,,EU,5393,1|0||EL0+L0+L1+L2:stay:0|EL0:none:0 L0:none:0 L1:none:0 L2:none:0
Zufall hand 1 500141|L0,MUC,MAD,4877,155,5532,0,0,,,,;L1,MAD,FRA,5102,149,,0,0,,,NL1,;L2,FRA,VIE,5688,87,,0,0,,,,;NL1,MAD,FRA,5818,149,5977,0,0,,,,;NL2,FRA,VIE,6160,87,6247,0,0,,,,|L0,,0,,,X,5532,1;L1,1,0,,,EU,5977,0;L2,1,1,,,X,6247,0;NL1,1,0,,,EU,5977,1;NL2,0,1,,,X,6247,1|250||L0+L1+L2+NL1:stay:0 NL2:none:0|L0+L1+NL1:depends:250 L2:none:0 NL2:none:0
Zufall hand 1 500142|L0,ORD,BKK,4901,1098,,1,0,,,,;EL0,ORD,BKK,5051,1098,6349,0,0,,,,|L0,,0,14,1,EU,6349,0;EL0,,0,,,EU,6349,1|0||L0:none:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall hand 1 500143|L0,VIE,LIS,4595,217,5012,0,0,,,,;L1,LIS,HAM,5718,209,5927,0,0,,,,|L0,,0,,,X,5012,1;L1,1,1,,,EU,5927,1|400||L0+L1:stay:0|L0:depends:400 L1:none:0
Zufall hand 1 500144|L0,HAM,FRA,5239,71,5810,0,0,,,,;L1,FRA,LIS,5474,184,,0,0,,,NL1,;NL1,FRA,LIS,6075,184,6269,0,0,,,,|L0,,0,,,X,5810,1;L1,1,0,,,EU,6269,0;NL1,1,0,,,EU,6269,1|400||L0+L1+NL1:booking:0|L0+L1+NL1:depends:400
Zufall hand 1 500145|L0,HRG,JFK,4544,763,,1,0,,,,;EL0,HRG,JFK,4844,763,5807,0,0,,,,;L1,JFK,FRA,5516,516,,0,0,,,,;NL1,JFK,FRA,6108,516,6624,0,0,,,,;L2,FRA,BKK,6621,732,,0,0,,,,;NL2,FRA,BKK,7015,732,7757,0,0,,,,;L3,BKK,HRG,7482,582,,0,0,,,,;NL3,BKK,HRG,8093,582,8675,0,0,,,,|L0,,0,0,1,EU,5807,0;L1,1,0,,,EU,6624,0;L2,1,1,,,EU,7757,0;L3,1,0,,,EU,8675,0;EL0,,0,,,EU,5807,1;NL1,1,0,,,EU,6624,1;NL2,0,1,,,EU,7757,1;NL3,0,0,,,EU,8675,1|400||EL0+L0+L1+L2+L3+NL1:stay:0 NL2:none:0 NL3:none:0|EL0+L0+L1+NL1:depends:400 L2+L3+NL2:none:0 NL3:none:0
Zufall hand 1 500146|L0,FRA,HAM,5746,71,5822,0,0,,,,;L1,HAM,HRG,5972,311,6283,0,0,,,,;L2,HRG,IST,6929,165,,1,0,,,,;EL2,HRG,IST,7079,165,7244,0,0,,,,|L0,,0,,,X,5822,1;L1,0,0,,,EU,6283,1;L2,0,1,0,1,X,7244,0;EL2,0,1,,,X,7244,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0
Zufall hand 1 500147|L0,HRG,IST,4890,165,,1,0,,,,;EL0,HRG,IST,4950,165,5115,0,0,,,,|L0,,0,14,1,EU,5115,0;EL0,,0,,,EU,5115,1|0||L0:none:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall hand 1 500148|L0,LHR,BKK,5594,776,6370,0,0,,,,;L1,BKK,LHR,7524,776,8470,0,0,,,,|L0,,0,,,EU,6370,1;L1,0,1,,,EU,8470,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall hand 1 500149|L0,MAD,ORD,5164,558,5727,0,0,,,,;L1,ORD,FRA,5856,576,6612,0,0,,,,;L2,FRA,LHR,6565,90,,0,0,,,NL2,;NL2,FRA,LHR,6898,90,6988,0,0,,,,|L0,,0,,,EU,5727,1;L1,0,0,,,X,6612,1;L2,0,0,,,EU,6988,0;NL2,0,0,,,EU,6988,1|0||L0+L1+L2+NL2:booking:0|L0:none:0 L1:none:0 L2:none:0 NL2:none:0
Zufall hand 1 500150|L0,VIE,IST,5245,134,5379,0,0,,,,;L1,IST,VIE,6358,134,6731,0,0,,,,|L0,,0,,,EU,5379,1;L1,0,1,,,X,6731,1|0||L0:none:0 L1:carrier:0|L0:none:0 L1:none:0
Zufall hand 1 500151|L0,MAD,HAM,4505,176,4681,0,0,,,,;L1,HAM,LIS,4884,209,5093,0,0,,,,;L2,LIS,MUC,5205,192,,1,0,,,,|L0,,0,,,X,4681,1;L1,0,0,,,EU,5093,1;L2,1,0,0,0,X,,0|250||L0+L1+L2:booking:0|L0:none:0 L1+L2:depends:250
Zufall hand 1 500152|L0,FRA,ORD,4823,576,5899,0,0,,,,|L0,,0,,,EU,5899,1|600||L0:depends:600|L0:depends:600
Zufall hand 1 500153|L0,IST,LHR,4815,231,5046,0,0,,,,;L1,LHR,MAD,5317,135,5691,0,0,,,,;L2,MAD,IST,6662,247,6909,0,0,,,,|L0,,0,,,EU,5046,1;L1,1,0,,,EU,5691,1;L2,0,1,,,X,6909,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall hand 1 500154|L0,LIS,FRA,5358,184,5542,0,0,,,,;EL1,FRA,ORD,6713,576,7289,0,0,,,,;L1,FRA,ORD,6758,576,,1,0,,,,;L2,ORD,VIE,7733,622,8355,0,0,,,,|L0,,0,,,EU,5542,1;L1,0,1,14,1,EU,7289,0;L2,1,0,,,EU,8355,1;EL1,0,1,,,EU,7289,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:none:0 L1:none:0 L2:none:0
Zufall hand 1 500155|L0,FRA,JFK,5735,516,6251,0,0,,,,;L1,JFK,IST,7209,657,7866,0,0,,,,;L2,IST,FRA,8047,181,8528,0,0,,,,|L0,,0,,,X,6251,1;L1,1,1,,,X,7866,1;L2,1,0,,,X,8528,1|0||L0+L1+L2:stay:0|L0:none:0 L1+L2:unclear:0
Zufall hand 1 500156|L0,BER,MUC,4983,75,,1,0,,,,;L1,MUC,MAD,5159,155,,0,0,,,,;EL0,BER,MUC,5283,75,5358,0,0,,,,;NL1,MUC,MAD,5489,155,5644,0,0,,,,|L0,,0,14,1,EU,5358,0;L1,1,0,,,EU,5644,0;EL0,,0,,,EU,5358,1;NL1,1,0,,,EU,5644,1|0||EL0+L0+L1+NL1:booking:0|L0:none:0 L1:none:0 EL0:none:0 NL1:none:0
Zufall weg 1 500002|L0,HAM,ORD,4726,565,5291,0,0,,,,;L1,ORD,LHR,6167,528,6935,0,0,,,,;L2,LHR,HAM,6998,97,7095,0,0,,,,|L0,,0,,,EU,5291,1;L1,0,1,,,EU,6935,1;L2,0,0,,,EU,7095,1|0||L0+L1+L2:stay:0|L0:none:0 L1:uk:0 L2:none:0
Zufall weg 1 500004|L0,FRA,LIS,5153,184,5537,0,0,,,,;L1,LIS,HRG,5417,360,,0,0,,,,;L2,HRG,IST,5850,165,,0,0,,,,|L0,,0,,,EU,5537,1;L1,1,0,,,X,6273,0;L2,0,0,,,EU,6832,0;NL1,1,0,,,X,6273,1;NL2,0,0,,,EU,6832,1|400||L0+L1+L2:booking:0|L0+L1:depends:400 L2:none:0
Zufall weg 1 500006|L0,BER,MUC,4861,75,4936,0,0,,,,;L1,MUC,BER,6224,75,,1,0,,,,;EL1,MUC,BER,6374,75,6459,0,0,,,,|L0,,0,,,EU,4936,1;L1,1,1,0,1,X,6459,0;EL1,1,1,,,X,6459,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1+L1:depends:250
Zufall weg 1 500007|L0,LIS,HRG,5525,360,6085,0,0,,,,|L0,,0,,,X,6085,1|300||L0:depends:300|L0:depends:300
Zufall weg 1 500008|L0,HAM,VIE,5585,99,5864,0,0,,,,;L1,VIE,MUC,5828,67,,0,0,,,,|L0,,0,,,EU,5864,1;L1,1,0,,,EU,6057,0;NL1,1,0,,,EU,6057,1|0||L0+L1:booking:0|L0+L1:none:0
Zufall weg 1 500009|L0,IST,MAD,5639,247,5986,0,0,,,,|L0,,0,,,X,5986,1|0||L0:none:0|L0:none:0
Zufall weg 1 500010|L0,HAM,JFK,4630,510,5145,0,0,,,,;L1,JFK,FRA,5268,516,5784,0,0,,,,;L2,FRA,LHR,6361,90,6481,0,0,,,,;L3,LHR,HAM,7705,97,7822,0,0,,,,|L0,,0,,,X,5145,1;L1,1,0,,,EU,5784,1;L2,0,0,,,EU,6481,1;L3,0,1,,,EU,7822,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500011|L0,MUC,HAM,5176,86,5442,0,0,,,,;L1,HAM,VIE,5490,99,5594,0,0,,,,;L2,VIE,BER,6824,80,6924,0,0,,,,;L3,BER,MUC,7004,75,7099,0,0,,,,|L0,,0,,,X,5442,1;L1,1,0,,,EU,5594,1;L2,1,1,,,X,6924,1;L3,1,0,,,EU,7099,1|0||L0+L1+L2+L3:stay:0|L0+L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500014|L0,ORD,VIE,4999,622,5791,0,0,,,,|L0,,0,,,EU,5791,1|0||L0:none:0|L0:none:0
Zufall weg 1 500015|L0,ORD,LHR,5037,528,5565,0,0,,,,;L1,LHR,VIE,5800,138,6138,0,0,,,,;L2,VIE,MUC,6165,67,6252,0,0,,,,|L0,,0,,,X,5565,1;L1,0,0,,,EU,6138,1;L2,1,0,,,EU,6252,1|0||L0+L1+L2:booking:0|L0:none:0 L1+L2:none:0
Zufall weg 1 500016|L0,LHR,MUC,5173,112,5290,0,0,,,,;L1,MUC,DXB,5472,391,5863,0,0,,,,;L2,DXB,VIE,6083,364,6452,0,0,,,,;L3,VIE,IST,7078,134,7392,0,0,,,,|L0,,0,,,EU,5290,1;L1,1,0,,,EU,5863,1;L2,1,0,,,EU,6452,1;L3,1,1,,,EU,7392,1|250||L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 L2:none:0 L3:depends:250
Zufall weg 1 500018|L0,MUC,BER,5701,75,5781,0,0,,,,;L1,BER,HAM,5966,61,6267,0,0,,,,;L2,HAM,MUC,7001,86,7107,0,0,,,,|L0,,0,,,EU,5781,1;L1,1,0,,,X,6267,1;L2,1,1,,,EU,7107,1|250||L0+L1+L2:stay:0|L0+L1:depends:250 L2:none:0
Zufall weg 1 500019|L0,LHR,MAD,5575,135,5730,0,0,,,,;L1,MAD,DXB,6216,474,6695,0,0,,,,;L2,DXB,LHR,6784,462,,1,0,,,,|L0,,0,,,X,5730,1;L1,1,1,,,EU,6695,1;L2,1,0,0,0,EU,,0|250||L0+L1+L2:stay:0|L0:none:0 L1+L2:depends:250
Zufall weg 1 500020|L0,MAD,IST,5066,247,5313,0,0,,,,;L1,IST,MAD,5679,247,6026,0,0,,,,|L0,,0,,,X,5313,1;L1,1,1,,,X,6026,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500021|L0,LIS,MAD,4529,79,4608,0,0,,,,;L1,MAD,FRA,5348,149,5737,0,0,,,,;L2,FRA,LIS,5722,184,,0,0,,,,|L0,,0,,,EU,4608,1;L1,0,1,,,EU,5737,1;L2,0,0,,,X,6010,0;NL2,0,0,,,X,6010,1|250||L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:none:0
Zufall weg 1 500022|L0,VIE,BER,4613,80,,1,0,,,,|L0,,0,7,0,EU,,0|250||L0:needsNotice:0|L0:depends:250
Zufall weg 1 500023|L0,BKK,FRA,5589,732,6351,0,0,,,,;L1,FRA,HRG,6692,295,6992,0,0,,,,|L0,,0,,,EU,6351,1;L1,1,0,,,EU,6992,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500024|L0,MAD,ORD,4485,558,5063,0,0,,,,;EL1,ORD,MAD,5714,558,6282,0,0,,,,;L1,ORD,MAD,5804,558,,1,0,,,,|L0,,0,,,X,5063,1;L1,1,1,14,1,EU,6282,0;EL1,1,1,,,EU,6282,1|0||L0:none:0 EL1+L1:carrier:0|L0:none:0 EL1:none:0 L1:none:0
Zufall weg 1 500025|L0,VIE,BER,4874,80,5134,0,0,,,,;L1,BER,MAD,5727,182,5914,0,0,,,,|L0,,0,,,EU,5134,1;L1,1,1,,,EU,5914,1|250||L0+L1:stay:0|L0:depends:250 L1:none:0
Zufall weg 1 500026|L0,VIE,BER,5577,80,5657,0,0,,,,;L1,BER,MUC,5796,75,6041,0,0,,,,|L0,,0,,,EU,5657,1;L1,1,0,,,EU,6041,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500027|EL0,BER,HAM,4356,61,4417,0,0,,,,;L0,BER,HAM,4356,61,,1,0,,,,|L0,,0,7,1,X,4417,0;EL0,,0,,,X,4417,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall weg 1 500028|L0,LHR,VIE,5098,138,5236,0,0,,,,;L1,VIE,BKK,5408,690,6098,0,0,,,,;L2,BKK,BER,6171,703,6879,0,0,,,,;L3,BER,FRA,6990,73,,1,0,,,,|L0,,0,,,X,5236,1;L1,1,0,,,X,6098,1;L2,1,0,,,EU,6879,1;L3,1,0,0,0,X,,0|0||L0+L1+L2+L3:booking:0|L0+L1+L2+L3:uk:0
Zufall weg 1 500029|L0,LIS,FRA,5259,184,5463,0,0,,,,;L1,FRA,BER,5777,73,6050,0,0,,,,;L2,BER,LIS,6404,217,6626,0,0,,,,|L0,,0,,,EU,5463,1;L1,1,0,,,EU,6050,1;L2,1,1,,,EU,6626,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall weg 1 500030|L0,IST,MAD,4751,247,5168,0,0,,,,;L1,MAD,VIE,5504,178,5682,0,0,,,,|L0,,0,,,EU,5168,1;L1,1,1,,,X,5682,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500031|L0,VIE,MUC,5495,67,5592,0,0,,,,;L1,MUC,BER,5795,75,5870,0,0,,,,;L2,BER,HAM,5957,61,6023,0,0,,,,|L0,,0,,,X,5592,1;L1,1,0,,,EU,5870,1;L2,1,0,,,EU,6023,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall weg 1 500032|L0,VIE,IST,5092,134,5231,0,0,,,,;L1,IST,VIE,5682,134,6055,0,0,,,,|L0,,0,,,EU,5231,1;L1,1,1,,,EU,6055,1|250||L0:none:0 L1:carrier:0|L0:none:0 L1:depends:250
Zufall weg 1 500033|L0,LIS,HAM,4634,209,4843,0,0,,,,;L1,HAM,VIE,4940,99,5059,0,0,,,,;L2,VIE,MUC,5550,67,5617,0,0,,,,;EL3,MUC,MAD,5851,155,6206,0,0,,,,;L3,MUC,MAD,5851,155,,1,0,,,,|L0,,0,,,EU,4843,1;L1,1,0,,,X,5059,1;L2,1,0,,,EU,5617,1;L3,1,0,14,1,EU,6206,0;EL3,1,0,,,EU,6206,1|250||EL3+L0+L1+L2+L3:stay:0|EL3+L0+L1+L2:depends:250 L3:none:0
Zufall weg 1 500034|L0,MUC,FRA,5062,63,5225,0,0,,,,|L0,,0,,,EU,5225,1|0||L0:none:0|L0:none:0
Zufall weg 1 500035|L0,FRA,MAD,4333,149,4482,0,0,,,,;L1,MAD,DXB,5453,474,5927,0,0,,,,;L2,DXB,FRA,6090,412,6742,0,0,,,,|L0,,0,,,X,4482,1;L1,1,1,,,X,5927,1;L2,0,0,,,EU,6742,1|600||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:600
Zufall weg 1 500036|EL0,MAD,HAM,5200,176,5376,0,0,,,,;L0,MAD,HAM,5245,176,,1,0,,,,;L1,HAM,LIS,5835,209,6044,0,0,,,,|L0,,0,14,1,X,5376,0;L1,1,0,,,X,6044,1;EL0,,0,,,X,5376,1|0||EL0+L0+L1:stay:0|EL0+L1:none:0 L0:none:0
Zufall weg 1 500038|L0,LHR,FRA,5674,90,5769,0,0,,,,;L1,FRA,JFK,6020,516,6706,0,0,,,,;L2,JFK,DXB,6879,886,7765,0,0,,,,;L3,DXB,MAD,7977,474,8456,0,0,,,,|L0,,0,,,X,5769,1;L1,0,0,,,EU,6706,1;L2,0,0,,,EU,7765,1;L3,1,0,,,EU,8456,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500039|L0,VIE,HAM,5295,99,5394,0,0,,,,;L1,HAM,LIS,5546,209,6055,0,0,,,,;L2,LIS,VIE,6566,217,6788,0,0,,,,|L0,,0,,,EU,5394,1;L1,1,0,,,EU,6055,1;L2,1,1,,,X,6788,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall weg 1 500040|L0,MUC,BER,5061,75,5436,0,0,,,,;L1,BER,MAD,6015,182,6197,0,0,,,,|L0,,0,,,X,5436,1;L1,1,1,,,EU,6197,1|250||L0+L1:stay:0|L0:depends:250 L1:none:0
Zufall weg 1 500041|L0,LIS,BKK,5466,863,6629,0,0,,,,|L0,,0,,,X,6629,1|600||L0:depends:600|L0:depends:600
Zufall weg 1 500042|L0,MAD,BKK,5748,824,6742,0,0,,,,;L1,BKK,FRA,6773,732,7525,0,0,,,,;L2,FRA,JFK,8631,516,9152,0,0,,,,|L0,,0,,,EU,6742,1;L1,1,0,,,EU,7525,1;L2,0,1,,,EU,9152,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall weg 1 500043|L0,MUC,LHR,4325,112,4676,0,0,,,,;L1,LHR,MUC,4810,112,4922,0,0,,,,|L0,,0,,,X,4676,1;L1,0,1,,,EU,4922,1|250||L0:depends:250 L1:none:0|L0:depends:250 L1:none:0
Zufall weg 1 500044|EL0,DXB,LHR,5403,462,5865,0,0,,,,;L0,DXB,LHR,5403,462,,1,0,,,,;L1,LHR,VIE,6096,138,6239,0,0,,,,|L0,,0,0,1,EU,5865,0;L1,1,0,,,EU,6239,1;EL0,,0,,,EU,5865,1|0||EL0+L0+L1:booking:0|EL0+L0+L1:none:0
Zufall weg 1 500045|EL0,LIS,IST,5204,287,5491,0,0,,,,;L0,LIS,IST,5204,287,,1,0,,,,|L0,,0,0,1,X,5491,0;EL0,,0,,,X,5491,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall weg 1 500046|L0,LIS,MUC,4994,192,5191,0,0,,,,;L1,MUC,LIS,5661,192,6353,0,0,,,,|L0,,0,,,EU,5191,1;L1,0,1,,,EU,6353,1|400||L0:none:0 L1:depends:400|L0:none:0 L1:depends:400
Zufall weg 1 500047|L0,BER,FRA,5533,73,5611,0,0,,,,;L1,FRA,IST,5754,181,,1,0,,,,;EL1,FRA,IST,6054,181,6435,0,0,,,,|L0,,0,,,EU,5611,1;L1,1,0,14,1,EU,6435,0;EL1,1,0,,,EU,6435,1|400||EL1+L0+L1:booking:0|EL1+L0:depends:400 L1:none:0
Zufall weg 1 500048|L0,IST,DXB,5547,272,6319,0,0,,,,|L0,,0,,,EU,6319,1|0||L0:none:0|L0:none:0
Zufall weg 1 500049|L0,HAM,FRA,4739,71,4830,0,0,,,,;L1,FRA,LIS,5463,184,5647,0,0,,,,;L2,LIS,HAM,5799,209,6248,0,0,,,,|L0,,0,,,EU,4830,1;L1,0,1,,,EU,5647,1;L2,0,0,,,X,6248,1|400||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:400
Zufall weg 1 500050|L0,HAM,MUC,4546,86,4932,0,0,,,,|L0,,0,,,EU,4932,1|250||L0:depends:250|L0:depends:250
Zufall weg 1 500051|L0,JFK,IST,5679,657,6506,0,0,,,,;L1,IST,MUC,6874,159,7033,0,0,,,,|L0,,0,,,EU,6506,1;L1,1,0,,,EU,7033,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500052|L0,JFK,DXB,5340,886,6726,0,0,,,,|L0,,0,,,EU,6726,1|0||L0:none:0|L0:none:0
Zufall weg 1 500053|L0,MAD,HAM,4639,176,4915,0,0,,,,;L1,HAM,BER,4983,61,5044,0,0,,,,;L2,BER,LIS,5949,217,6186,0,0,,,,;L3,LIS,MAD,6727,79,6806,0,0,,,,|L0,,0,,,EU,4915,1;L1,0,0,,,EU,5044,1;L2,0,1,,,EU,6186,1;L3,0,0,,,EU,6806,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500054|EL0,DXB,MAD,4707,474,5191,0,0,,,,;L0,DXB,MAD,4752,474,,1,0,,,,;L1,MAD,HAM,5375,176,5551,0,0,,,,|L0,,0,14,1,EU,5191,0;L1,1,0,,,EU,5551,1;EL0,,0,,,EU,5191,1|0||EL0+L0+L1:booking:0|EL0+L1:none:0 L0:none:0
Zufall weg 1 500057|L0,BER,MAD,4665,182,4847,0,0,,,,;L1,MAD,BER,5204,182,,1,0,,,,;EL1,MAD,BER,5264,182,5456,0,0,,,,|L0,,0,,,X,4847,1;L1,1,1,14,1,EU,5456,0;EL1,1,1,,,EU,5456,1|0||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 L1:none:0 EL1:none:0
Zufall weg 1 500058|L0,FRA,IST,4349,181,4630,0,0,,,,|L0,,0,,,X,4630,1|0||L0:none:0|L0:none:0
Zufall weg 1 500059|L0,LIS,MAD,5047,79,5156,0,0,,,,;L1,MAD,LIS,5814,79,5913,0,0,,,,|L0,,0,,,EU,5156,1;L1,0,1,,,X,5913,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500060|L0,MAD,VIE,5492,178,5870,0,0,,,,|L0,,0,,,X,5870,1|400||L0:depends:400|L0:depends:400
Zufall weg 1 500063|L0,LIS,VIE,5153,217,,1,0,,,,;EL0,LIS,VIE,5213,217,5430,0,0,,,,|L0,,0,14,1,EU,5430,0;EL0,,0,,,EU,5430,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall weg 1 500064|L0,FRA,VIE,5247,87,,1,0,,,,|L0,,0,7,0,EU,,0|250||L0:needsNotice:0|L0:depends:250
Zufall weg 1 500065|L0,BER,VIE,5351,80,5431,0,0,,,,;L1,VIE,MUC,5648,67,,1,0,,,,;EL1,VIE,MUC,6148,67,6225,0,0,,,,;L2,MUC,FRA,6391,63,6474,0,0,,,,|L0,,0,,,X,5431,1;L1,0,0,0,1,EU,6225,0;L2,1,1,,,EU,6474,1;EL1,0,0,,,EU,6225,1|250||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1:depends:250 L2:none:0
Zufall weg 1 500066|L0,MUC,LIS,4581,192,4803,0,0,,,,|L0,,0,,,X,4803,1|0||L0:none:0|L0:none:0
Zufall weg 1 500067|EL0,HAM,LIS,4340,209,4559,0,0,,,,;L0,HAM,LIS,4340,209,,1,0,,,,|L0,,0,14,1,X,4559,0;EL0,,0,,,X,4559,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall weg 1 500068|L0,JFK,MAD,5336,483,5839,0,0,,,,;L1,MAD,LHR,6335,135,6709,0,0,,,,;L2,LHR,JFK,6700,466,,0,0,,,,|L0,,0,,,EU,5839,1;L1,1,1,,,X,6709,1;L2,1,0,,,EU,7547,0;NL2,1,0,,,EU,7547,1|600||L0+L1+L2:stay:0|L0:none:0 L1+L2:depends:600
Zufall weg 1 500069|L0,MAD,HAM,4597,176,4793,0,0,,,,;L1,HAM,LIS,5376,209,5885,0,0,,,,;L2,LIS,BER,5803,217,,0,0,,,,;L3,BER,MUC,6134,75,,0,0,,,,|L0,,0,,,X,4793,1;L1,1,1,,,EU,5885,1;L2,1,0,,,EU,6400,0;L3,0,0,,,X,6841,0;NL2,1,0,,,EU,6400,1;NL3,0,0,,,X,6841,1|250||L0+L1+L2+L3:stay:0|L0:none:0 L1+L2:depends:250 L3:none:0
Zufall weg 1 500070|L0,DXB,BER,5410,394,5804,0,0,,,,;L1,BER,HRG,5896,291,6687,0,0,,,,;L2,HRG,DXB,7389,206,7595,0,0,,,,|L0,,0,,,EU,5804,1;L1,0,0,,,X,6687,1;L2,1,1,,,EU,7595,1|400||L0+L1+L2:stay:0|L0:none:0 L1:depends:400 L2:none:0
Zufall weg 1 500071|L0,BKK,IST,4502,617,5358,0,0,,,,|L0,,0,,,X,5358,1|0||L0:none:0|L0:none:0
Zufall weg 1 500072|L0,BER,FRA,5557,73,5635,0,0,,,,;EL1,FRA,MUC,6085,63,6148,0,0,,,,;L1,FRA,MUC,6085,63,,1,0,,,,|L0,,0,,,EU,5635,1;L1,0,0,7,1,X,6148,0;EL1,0,0,,,X,6148,1|0||EL1+L0+L1:stay:0|L0:none:0 EL1+L1:none:0
Zufall weg 1 500074|L0,ORD,DXB,4852,935,6027,0,0,,,,|L0,,0,,,X,6027,1|0||L0:none:0|L0:none:0
Zufall weg 1 500075|L0,LHR,HAM,4525,97,4622,0,0,,,,;EL1,HAM,JFK,5068,510,5778,0,0,,,,;L1,HAM,JFK,5158,510,,1,0,,,,;L2,JFK,FRA,6800,516,7321,0,0,,,,|L0,,0,,,EU,4622,1;L1,1,0,14,1,EU,5778,0;L2,1,1,,,EU,7321,1;EL1,1,0,,,EU,5778,1|0||EL1+L0+L1+L2:stay:0|EL1+L0+L1:uk:0 L2:none:0
Zufall weg 1 500076|L0,IST,DXB,5044,272,5336,0,0,,,,;L1,DXB,ORD,5407,935,,1,0,,,,|L0,,0,,,X,5336,1;L1,1,0,0,0,X,,0|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500077|L0,MUC,DXB,4655,391,5046,0,0,,,,;L1,DXB,BER,5221,394,5785,0,0,,,,;L2,BER,BKK,6132,703,6835,0,0,,,,;L3,BKK,MUC,7382,716,8098,0,0,,,,|L0,,0,,,EU,5046,1;L1,0,0,,,X,5785,1;L2,0,1,,,EU,6835,1;L3,1,0,,,EU,8098,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500078|L0,LHR,VIE,4774,138,4912,0,0,,,,;EL1,VIE,LHR,5461,138,5799,0,0,,,,;L1,VIE,LHR,5551,138,,1,0,,,,|L0,,0,,,EU,4912,1;L1,1,1,14,1,EU,5799,0;EL1,1,1,,,EU,5799,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1:depends:250 L1:none:0
Zufall weg 1 500079|L0,BER,MAD,4583,182,4945,0,0,,,,;L1,MAD,VIE,6013,178,6191,0,0,,,,|L0,,0,,,X,4945,1;L1,1,1,,,X,6191,1|400||L0+L1:stay:0|L0:depends:400 L1:none:0
Zufall weg 1 500080|EL0,HRG,VIE,5331,252,5783,0,0,,,,;L0,HRG,VIE,5421,252,,1,0,,,,;L1,VIE,LIS,6752,217,6969,0,0,,,,|L0,,0,7,1,EU,5783,0;L1,1,1,,,EU,6969,1;EL0,,0,,,EU,5783,1|400||EL0+L0+L1:stay:0|EL0+L0:depends:400 L1:none:0
Zufall weg 1 500081|L0,FRA,MAD,4703,149,4852,0,0,,,,;L1,MAD,MUC,5410,155,5570,0,0,,,,;L2,MUC,HAM,5645,86,5970,0,0,,,,;L3,HAM,LIS,6060,209,6274,0,0,,,,|L0,,0,,,EU,4852,1;L1,1,1,,,EU,5570,1;L2,1,0,,,EU,5970,1;L3,1,0,,,EU,6274,1|0||L0+L1+L2+L3:stay:0|L0:none:0 L1+L2+L3:none:0
Zufall weg 1 500082|EL0,FRA,MAD,4719,149,4878,0,0,,,,;L0,FRA,MAD,4764,149,,1,0,,,,|L0,,0,14,1,EU,4878,0;EL0,,0,,,EU,4878,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall weg 1 500083|L0,LIS,VIE,5331,217,5748,0,0,,,,;L1,VIE,MUC,6525,67,6597,0,0,,,,;L2,MUC,LIS,6739,192,6936,0,0,,,,|L0,,0,,,EU,5748,1;L1,1,1,,,X,6597,1;L2,1,0,,,X,6936,1|400||L0+L1+L2:stay:0|L0:depends:400 L1:none:0 L2:none:0
Zufall weg 1 500084|L0,HRG,IST,5249,165,5654,0,0,,,,|L0,,0,,,EU,5654,1|0||L0:none:0|L0:none:0
Zufall weg 1 500086|L0,HAM,MUC,4825,86,4941,0,0,,,,;L1,MUC,LIS,5333,192,5545,0,0,,,,;L2,LIS,FRA,5936,184,6140,0,0,,,,|L0,,0,,,EU,4941,1;L1,1,0,,,EU,5545,1;L2,0,0,,,EU,6140,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall weg 1 500088|L0,ORD,MAD,5312,558,5870,0,0,,,,;L1,MAD,LIS,6415,79,6514,0,0,,,,;EL2,LIS,ORD,6972,535,7517,0,0,,,,;L2,LIS,ORD,7017,535,,1,0,,,,|L0,,0,,,EU,5870,1;L1,1,1,,,X,6514,1;L2,1,0,7,1,X,7517,0;EL2,1,0,,,X,7517,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 EL2+L1+L2:none:0
Zufall weg 1 500089|EL0,MUC,FRA,5444,63,5707,0,0,,,,;L0,MUC,FRA,5534,63,,1,0,,,,;L1,FRA,HAM,6123,71,6199,0,0,,,,;L2,HAM,MAD,6738,176,6919,0,0,,,,;L3,MAD,MUC,7024,155,7179,0,0,,,,|L0,,0,7,1,X,5707,0;L1,1,0,,,EU,6199,1;L2,1,1,,,EU,6919,1;L3,1,0,,,EU,7179,1;EL0,,0,,,X,5707,1|0||EL0+L0+L1+L2+L3:stay:0|EL0+L0+L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500090|L0,BER,MAD,5099,182,,1,0,,,,;EL0,BER,MAD,5599,182,5981,0,0,,,,;L1,MAD,BER,6188,182,6390,0,0,,,,|L0,,0,0,1,EU,5981,0;L1,1,1,,,EU,6390,1;EL0,,0,,,EU,5981,1|400||EL0+L0:needsNotice:0 L1:none:0|EL0+L0:depends:400 L1:none:0
Zufall weg 1 500091|L0,MAD,FRA,5365,149,5519,0,0,,,,;L1,FRA,MUC,5692,63,5775,0,0,,,,;L2,MUC,BER,6140,75,,1,0,,,,;EL2,MUC,BER,6200,75,6275,0,0,,,,|L0,,0,,,EU,5519,1;L1,0,0,,,EU,5775,1;L2,0,0,7,1,X,6275,0;EL2,0,0,,,X,6275,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0
Zufall weg 1 500092|L0,FRA,HAM,5167,71,5258,0,0,,,,;L1,HAM,FRA,5903,71,,1,0,,,,;EL1,HAM,FRA,6053,71,6124,0,0,,,,|L0,,0,,,EU,5258,1;L1,1,1,0,1,EU,6124,0;EL1,1,1,,,EU,6124,1|250||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1+L1:depends:250
Zufall weg 1 500093|L0,ORD,BER,5153,586,5744,0,0,,,,;L1,BER,VIE,6717,80,6997,0,0,,,,;L2,VIE,IST,6966,134,,0,0,,,,;L3,IST,ORD,7197,715,,0,0,,,,|L0,,0,,,EU,5744,1;L1,0,1,,,X,6997,1;L2,1,0,,,EU,7484,0;L3,1,0,,,EU,8482,0;NL2,1,0,,,EU,7484,1;NL3,1,0,,,EU,8482,1|600||L0+L1+L2+L3:stay:0|L0:none:0 L1+L2+L3:depends:600
Zufall weg 1 500095|L0,LIS,BER,5188,217,5425,0,0,,,,;EL1,BER,FRA,5482,73,5565,0,0,,,,;L1,BER,FRA,5572,73,,1,0,,,,;L2,FRA,VIE,6084,87,6171,0,0,,,,|L0,,0,,,X,5425,1;L1,0,0,0,1,EU,5565,0;L2,1,0,,,X,6171,1;EL1,0,0,,,EU,5565,1|125||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1+L2:depends:125
Zufall weg 1 500096|EL0,LIS,FRA,5259,184,5453,0,0,,,,;L0,LIS,FRA,5259,184,,1,0,,,,;L1,FRA,MUC,5975,63,6058,0,0,,,,|L0,,0,0,1,EU,5453,0;L1,0,0,,,EU,6058,1;EL0,,0,,,EU,5453,1|0||EL0+L0+L1:stay:0|EL0+L0:none:0 L1:none:0
Zufall weg 1 500097|L0,MUC,JFK,4730,538,5268,0,0,,,,;L1,JFK,BKK,6329,1112,7741,0,0,,,,;L2,BKK,MAD,7611,824,,0,0,,,,|L0,,0,,,EU,5268,1;L1,1,1,,,EU,7741,1;L2,1,0,,,X,8724,0;NL2,1,0,,,X,8724,1|0||L0+L1+L2:stay:0|L0:none:0 L1+L2:unclear:0
Zufall weg 1 500098|L0,FRA,BER,5434,73,5507,0,0,,,,;L1,BER,HAM,6131,61,6197,0,0,,,,;EL2,HAM,FRA,6585,71,6666,0,0,,,,;L2,HAM,FRA,6675,71,,1,0,,,,|L0,,0,,,EU,5507,1;L1,1,1,,,X,6197,1;L2,1,0,14,1,EU,6666,0;EL2,1,0,,,EU,6666,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2:none:0 L2:none:0
Zufall weg 1 500099|L0,BER,LHR,5269,113,5562,0,0,,,,|L0,,0,,,X,5562,1|250||L0:depends:250|L0:depends:250
Zufall weg 1 500100|L0,BKK,LHR,5465,776,6261,0,0,,,,;L1,LHR,MUC,6472,112,,1,0,,,,;L2,MUC,JFK,6655,538,,0,0,,,,;EL1,LHR,MUC,6972,112,7084,0,0,,,,|L0,,0,,,EU,6261,1;L1,1,0,14,1,X,7084,0;L2,0,0,,,X,7936,0;EL1,1,0,,,X,7084,1;NL2,0,0,,,X,7936,1|0||EL1+L0+L1+L2:booking:0|EL1+L0+L1:unclear:0 L2:none:0
Zufall weg 1 500102|L0,HAM,FRA,4562,71,4633,0,0,,,,;L1,FRA,MAD,4763,149,5212,0,0,,,,;L2,MAD,BER,5254,182,5436,0,0,,,,|L0,,0,,,EU,4633,1;L1,0,0,,,EU,5212,1;L2,0,0,,,EU,5436,1|250||L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:none:0
Zufall weg 1 500103|L0,MAD,FRA,5065,149,5219,0,0,,,,;L1,FRA,VIE,5880,87,5967,0,0,,,,;L2,VIE,MUC,6460,67,,1,0,,,,;EL2,VIE,MUC,6520,67,6597,0,0,,,,|L0,,0,,,EU,5219,1;L1,1,1,,,EU,5967,1;L2,1,0,14,1,X,6597,0;EL2,1,0,,,X,6597,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:none:0 EL2:none:0
Zufall weg 1 500104|L0,BKK,FRA,4407,732,5144,0,0,,,,;L1,FRA,MUC,5315,63,5378,0,0,,,,;L2,MUC,BKK,6352,716,,1,0,,,,;EL2,MUC,BKK,6852,716,7768,0,0,,,,|L0,,0,,,EU,5144,1;L1,0,0,,,X,5378,1;L2,0,1,14,1,EU,7768,0;EL2,0,1,,,EU,7768,1|300||L0+L1+L2:stay:0 EL2:needsReroute:0|L0:none:0 L1:none:0 L2:none:0 EL2:depends:300
Zufall weg 1 500105|L0,MUC,FRA,4718,63,4781,0,0,,,,;L1,FRA,LIS,4953,184,5307,0,0,,,,|L0,,0,,,X,4781,1;L1,0,0,,,EU,5307,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500106|L0,MAD,VIE,4427,178,4625,0,0,,,,;L1,VIE,JFK,4788,563,5351,0,0,,,,;L2,JFK,MAD,6573,483,7295,0,0,,,,|L0,,0,,,EU,4625,1;L1,0,0,,,EU,5351,1;L2,1,1,,,EU,7295,1|300||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:300
Zufall weg 1 500107|L0,BKK,HRG,4463,582,5050,0,0,,,,;L1,HRG,BKK,5994,582,,1,0,,,,;EL1,HRG,BKK,6294,582,6876,0,0,,,,|L0,,0,,,X,5050,1;L1,1,1,7,1,EU,6876,0;EL1,1,1,,,EU,6876,1|0||L0:none:0 EL1+L1:none:0|L0:none:0 EL1+L1:none:0
Zufall weg 1 500108|L0,VIE,HRG,5202,252,5484,0,0,,,,;L1,HRG,HAM,6074,311,6405,0,0,,,,|L0,,0,,,EU,5484,1;L1,0,1,,,EU,6405,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500109|L0,MAD,FRA,5475,149,,1,0,,,,;L1,FRA,HAM,5712,71,,0,0,,,,;EL0,MAD,FRA,5975,149,6124,0,0,,,,;L2,HAM,MAD,6984,176,7180,0,0,,,,|L0,,0,14,1,X,6124,0;L1,1,0,,,X,6534,0;L2,0,1,,,EU,7180,1;EL0,,0,,,X,6124,1;NL1,1,0,,,X,6534,1|0||L0+L1+L2:stay:0 EL0:none:0|L0:none:0 L1:none:0 EL0:none:0 L2:none:0
Zufall weg 1 500110|L0,BER,JFK,5223,531,,1,0,,,,;EL0,BER,JFK,5283,531,5814,0,0,,,,;L1,JFK,LIS,6171,455,6626,0,0,,,,;L2,LIS,BKK,7008,863,7891,0,0,,,,|L0,,0,14,1,EU,5814,0;L1,1,0,,,X,6626,1;L2,1,0,,,EU,7891,1;EL0,,0,,,EU,5814,1|0||EL0+L0+L1+L2:stay:0|L0:none:0 EL0+L1+L2:none:0
Zufall weg 1 500111|L0,BER,MAD,4490,182,4702,0,0,,,,|L0,,0,,,EU,4702,1|0||L0:none:0|L0:none:0
Zufall weg 1 500112|EL0,LIS,MAD,4725,79,4804,0,0,,,,;L0,LIS,MAD,4725,79,,1,0,,,,;L1,MAD,MUC,4882,155,5037,0,0,,,,;L2,MUC,LIS,5357,192,5554,0,0,,,,|L0,,0,14,1,EU,4804,0;L1,1,0,,,X,5037,1;L2,0,1,,,X,5554,1;EL0,,0,,,EU,4804,1|0||EL0+L0+L1+L2:stay:0|EL0+L1:none:0 L0:none:0 L2:none:0
Zufall weg 1 500114|L0,ORD,IST,5086,715,5801,0,0,,,,;EL1,IST,VIE,6477,134,6611,0,0,,,,;L1,IST,VIE,6477,134,,1,0,,,,;L2,VIE,ORD,6757,622,7379,0,0,,,,|L0,,0,,,X,5801,1;L1,1,1,14,1,EU,6611,0;L2,0,0,,,EU,7379,1;EL1,1,1,,,EU,6611,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:none:0 L1:none:0 L2:none:0
Zufall weg 1 500116|L0,MUC,LIS,4615,192,5107,0,0,,,,;L1,LIS,MUC,5876,192,6088,0,0,,,,|L0,,0,,,EU,5107,1;L1,0,1,,,X,6088,1|400||L0:depends:400 L1:none:0|L0:depends:400 L1:none:0
Zufall weg 1 500117|L0,MUC,HAM,4858,86,4964,0,0,,,,;L1,HAM,MAD,5071,176,5247,0,0,,,,;L2,MAD,MUC,6116,155,6371,0,0,,,,|L0,,0,,,EU,4964,1;L1,0,0,,,X,5247,1;L2,0,1,,,EU,6371,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall weg 1 500118|L0,LIS,BKK,4870,863,5763,0,0,,,,|L0,,0,,,EU,5763,1|0||L0:none:0|L0:none:0
Zufall weg 1 500119|L0,ORD,VIE,4599,622,5521,0,0,,,,;L1,VIE,HAM,5485,99,,0,0,,,,|L0,,0,,,EU,5521,1;L1,1,0,,,EU,5760,0;NL1,1,0,,,EU,5760,1|0||L0+L1:stay:0|L0+L1:none:0
Zufall weg 1 500121|L0,HAM,VIE,5466,99,5565,0,0,,,,;EL1,VIE,MAD,5947,178,6325,0,0,,,,;L1,VIE,MAD,5992,178,,1,0,,,,;L2,MAD,FRA,6938,149,7087,0,0,,,,;L3,FRA,HAM,7297,71,7388,0,0,,,,|L0,,0,,,X,5565,1;L1,1,0,14,1,X,6325,0;L2,1,1,,,X,7087,1;L3,1,0,,,X,7388,1;EL1,1,0,,,X,6325,1|400||EL1+L0+L1+L2+L3:stay:0|EL1+L0:depends:400 L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500122|L0,HAM,IST,5322,190,5692,0,0,,,,;L1,IST,MUC,6790,159,6954,0,0,,,,;L2,MUC,HAM,7330,86,7436,0,0,,,,|L0,,0,,,X,5692,1;L1,1,1,,,EU,6954,1;L2,1,0,,,EU,7436,1|400||L0+L1+L2:stay:0|L0:depends:400 L1:none:0 L2:none:0
Zufall weg 1 500123|L0,HAM,MUC,5131,86,5217,0,0,,,,;L1,MUC,HAM,6395,86,6581,0,0,,,,|L0,,0,,,X,5217,1;L1,1,1,,,EU,6581,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500124|L0,JFK,ORD,5160,131,5291,0,0,,,,;L1,ORD,MAD,5645,558,6208,0,0,,,,;EL2,MAD,LIS,6631,79,6720,0,0,,,,;L2,MAD,LIS,6721,79,,1,0,,,,;L3,LIS,FRA,7000,184,7184,0,0,,,,|L0,,0,,,EU,5291,1;L1,0,0,,,X,6208,1;L2,0,0,7,1,EU,6720,0;L3,0,0,,,X,7184,1;EL2,0,0,,,EU,6720,1|0||EL2+L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0 L3:none:0
Zufall weg 1 500125|L0,MAD,MUC,4445,155,4600,0,0,,,,;EL1,MUC,VIE,5392,67,5459,0,0,,,,;L1,MUC,VIE,5437,67,,1,0,,,,;L2,VIE,MAD,5642,178,5820,0,0,,,,|L0,,0,,,EU,4600,1;L1,1,1,0,1,EU,5459,0;L2,0,0,,,X,5820,1;EL1,1,1,,,EU,5459,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1+L1:none:0 L2:none:0
Zufall weg 1 500126|L0,DXB,BKK,5000,417,5917,0,0,,,,;L1,BKK,VIE,5737,690,,0,0,,,,|L0,,0,,,X,5917,1;L1,1,0,,,X,6960,0;NL1,1,0,,,X,6960,1|0||L0+L1:stay:0|L0+L1:unclear:0
Zufall weg 1 500128|EL0,VIE,MUC,5284,67,5551,0,0,,,,;L0,VIE,MUC,5284,67,,1,0,,,,;L1,MUC,MAD,5702,155,5857,0,0,,,,;L2,MAD,BER,5959,182,6146,0,0,,,,;L3,BER,FRA,6364,73,6437,0,0,,,,|L0,,0,0,1,EU,5551,0;L1,0,0,,,X,5857,1;L2,0,0,,,EU,6146,1;L3,0,0,,,EU,6437,1;EL0,,0,,,EU,5551,1|250||EL0+L0+L1+L2+L3:stay:0|EL0+L0:depends:250 L1:none:0 L2:none:0 L3:none:0
Zufall weg 1 500129|L0,MAD,BER,4411,182,4593,0,0,,,,;L1,BER,HAM,4734,61,4815,0,0,,,,;L2,HAM,MUC,4909,86,5025,0,0,,,,|L0,,0,,,X,4593,1;L1,0,0,,,X,4815,1;L2,0,0,,,EU,5025,1|0||L0:none:0 L1:none:0 L2:none:0|L0:none:0 L1:none:0 L2:none:0
Zufall weg 1 500132|L0,LIS,MAD,4590,79,4839,0,0,,,,|L0,,0,,,EU,4839,1|0||L0:none:0|L0:none:0
Zufall weg 1 500133|L0,LHR,ORD,5716,528,,1,0,,,,;EL0,LHR,ORD,5776,528,6504,0,0,,,,;L1,ORD,MUC,7223,599,7822,0,0,,,,|L0,,0,0,1,EU,6504,0;L1,0,1,,,EU,7822,1;EL0,,0,,,EU,6504,1|0||EL0+L0+L1:stay:0|EL0+L0:uk:0 L1:none:0
Zufall weg 1 500134|L0,VIE,FRA,5069,87,5156,0,0,,,,;L1,FRA,BER,5364,73,5457,0,0,,,,;L2,BER,HAM,5511,61,6072,0,0,,,,|L0,,0,,,EU,5156,1;L1,1,0,,,EU,5457,1;L2,1,0,,,EU,6072,1|250||L0+L1+L2:booking:0|L0+L1+L2:depends:250
Zufall weg 1 500135|L0,BER,MUC,4441,75,4816,0,0,,,,|L0,,0,,,X,4816,1|250||L0:depends:250|L0:depends:250
Zufall weg 1 500136|EL0,HRG,HAM,5082,311,5393,0,0,,,,;L0,HRG,HAM,5082,311,,1,0,,,,;L1,HAM,LHR,6464,97,6561,0,0,,,,;L2,LHR,HRG,6942,342,7284,0,0,,,,|L0,,0,14,1,EU,5393,0;L1,1,1,,,X,6561,1;L2,1,0,,,X,7284,1;EL0,,0,,,EU,5393,1|0||EL0+L0+L1+L2:stay:0|EL0:none:0 L0:none:0 L1:none:0 L2:none:0
Zufall weg 1 500141|L0,MUC,MAD,4877,155,5532,0,0,,,,;L1,MAD,FRA,5102,149,,0,0,,,,;L2,FRA,VIE,5688,87,,0,0,,,,|L0,,0,,,X,5532,1;L1,1,0,,,EU,5977,0;L2,1,1,,,X,6247,0;NL1,1,0,,,EU,5977,1;NL2,0,1,,,X,6247,1|250||L0+L1+L2:stay:0|L0+L1:depends:250 L2:none:0
Zufall weg 1 500142|L0,ORD,BKK,4901,1098,,1,0,,,,;EL0,ORD,BKK,5051,1098,6349,0,0,,,,|L0,,0,14,1,EU,6349,0;EL0,,0,,,EU,6349,1|0||L0:none:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall weg 1 500143|L0,VIE,LIS,4595,217,5012,0,0,,,,;L1,LIS,HAM,5718,209,5927,0,0,,,,|L0,,0,,,X,5012,1;L1,1,1,,,EU,5927,1|400||L0+L1:stay:0|L0:depends:400 L1:none:0
Zufall weg 1 500144|L0,HAM,FRA,5239,71,5810,0,0,,,,;L1,FRA,LIS,5474,184,,0,0,,,,|L0,,0,,,X,5810,1;L1,1,0,,,EU,6269,0;NL1,1,0,,,EU,6269,1|400||L0+L1:booking:0|L0+L1:depends:400
Zufall weg 1 500145|L0,HRG,JFK,4544,763,,1,0,,,,;EL0,HRG,JFK,4844,763,5807,0,0,,,,;L1,JFK,FRA,5516,516,,0,0,,,,;L2,FRA,BKK,6621,732,,0,0,,,,;L3,BKK,HRG,7482,582,,0,0,,,,|L0,,0,0,1,EU,5807,0;L1,1,0,,,EU,6624,0;L2,1,1,,,EU,7757,0;L3,1,0,,,EU,8675,0;EL0,,0,,,EU,5807,1;NL1,1,0,,,EU,6624,1;NL2,0,1,,,EU,7757,1;NL3,0,0,,,EU,8675,1|400||L0+L1+L2+L3:stay:0 EL0:none:0|EL0+L0+L1:depends:400 L2+L3:none:0
Zufall weg 1 500146|L0,FRA,HAM,5746,71,5822,0,0,,,,;L1,HAM,HRG,5972,311,6283,0,0,,,,;L2,HRG,IST,6929,165,,1,0,,,,;EL2,HRG,IST,7079,165,7244,0,0,,,,|L0,,0,,,X,5822,1;L1,0,0,,,EU,6283,1;L2,0,1,0,1,X,7244,0;EL2,0,1,,,X,7244,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0
Zufall weg 1 500147|L0,HRG,IST,4890,165,,1,0,,,,;EL0,HRG,IST,4950,165,5115,0,0,,,,|L0,,0,14,1,EU,5115,0;EL0,,0,,,EU,5115,1|0||L0:none:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall weg 1 500148|L0,LHR,BKK,5594,776,6370,0,0,,,,;L1,BKK,LHR,7524,776,8470,0,0,,,,|L0,,0,,,EU,6370,1;L1,0,1,,,EU,8470,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 1 500149|L0,MAD,ORD,5164,558,5727,0,0,,,,;L1,ORD,FRA,5856,576,6612,0,0,,,,;L2,FRA,LHR,6565,90,,0,0,,,,|L0,,0,,,EU,5727,1;L1,0,0,,,X,6612,1;L2,0,0,,,EU,6988,0;NL2,0,0,,,EU,6988,1|0||L0+L1+L2:booking:0|L0:none:0 L1:none:0 L2:none:0
Zufall weg 1 500150|L0,VIE,IST,5245,134,5379,0,0,,,,;L1,IST,VIE,6358,134,6731,0,0,,,,|L0,,0,,,EU,5379,1;L1,0,1,,,X,6731,1|0||L0:none:0 L1:carrier:0|L0:none:0 L1:none:0
Zufall weg 1 500151|L0,MAD,HAM,4505,176,4681,0,0,,,,;L1,HAM,LIS,4884,209,5093,0,0,,,,;L2,LIS,MUC,5205,192,,1,0,,,,|L0,,0,,,X,4681,1;L1,0,0,,,EU,5093,1;L2,1,0,0,0,X,,0|250||L0+L1+L2:booking:0|L0:none:0 L1+L2:depends:250
Zufall weg 1 500152|L0,FRA,ORD,4823,576,5899,0,0,,,,|L0,,0,,,EU,5899,1|600||L0:depends:600|L0:depends:600
Zufall weg 1 500153|L0,IST,LHR,4815,231,5046,0,0,,,,;L1,LHR,MAD,5317,135,5691,0,0,,,,;L2,MAD,IST,6662,247,6909,0,0,,,,|L0,,0,,,EU,5046,1;L1,1,0,,,EU,5691,1;L2,0,1,,,X,6909,1|400||L0+L1+L2:stay:0|L0+L1:depends:400 L2:none:0
Zufall weg 1 500154|L0,LIS,FRA,5358,184,5542,0,0,,,,;EL1,FRA,ORD,6713,576,7289,0,0,,,,;L1,FRA,ORD,6758,576,,1,0,,,,;L2,ORD,VIE,7733,622,8355,0,0,,,,|L0,,0,,,EU,5542,1;L1,0,1,14,1,EU,7289,0;L2,1,0,,,EU,8355,1;EL1,0,1,,,EU,7289,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:none:0 L1:none:0 L2:none:0
Zufall weg 1 500155|L0,FRA,JFK,5735,516,6251,0,0,,,,;L1,JFK,IST,7209,657,7866,0,0,,,,;L2,IST,FRA,8047,181,8528,0,0,,,,|L0,,0,,,X,6251,1;L1,1,1,,,X,7866,1;L2,1,0,,,X,8528,1|0||L0+L1+L2:stay:0|L0:none:0 L1+L2:unclear:0
Zufall weg 1 500156|L0,BER,MUC,4983,75,,1,0,,,,;L1,MUC,MAD,5159,155,,0,0,,,,;EL0,BER,MUC,5283,75,5358,0,0,,,,|L0,,0,14,1,EU,5358,0;L1,1,0,,,EU,5644,0;EL0,,0,,,EU,5358,1;NL1,1,0,,,EU,5644,1|0||L0+L1:booking:0 EL0:none:0|L0:none:0 L1:none:0 EL0:none:0
Zufall schritte 2 500001|L0,FRA,BKK,5357,732,6328,0,0,,,,;L1,BKK,HRG,7192,582,,1,0,,,,;EL1,BKK,HRG,7492,582,8274,0,0,,,,|L0,,0,,,EU,6328,1;L1,1,1,0,1,X,8274,0;EL1,1,1,,,X,8274,1|300||EL1+L0+L1:stay:0|L0:depends:300 EL1+L1:none:0
Zufall schritte 2 500002|L0,HAM,ORD,4726,565,5791,0,0,,,,;EL1,ORD,LHR,6122,528,6660,0,0,,,,;L1,ORD,LHR,6167,528,,1,0,,,,;L2,LHR,HAM,6998,97,7095,0,0,,,,|L0,,0,,,EU,5791,1;L1,0,1,14,1,EU,6660,0;L2,0,0,,,EU,7095,1;EL1,0,1,,,EU,6660,1|600||EL1+L0+L1+L2:stay:0|L0:depends:600 EL1+L1:uk:0 L2:none:0
Zufall schritte 2 500003|L0,LIS,FRA,4514,184,4698,0,0,,,,;L1,FRA,VIE,5979,87,6366,0,0,,,,;L2,VIE,LIS,6655,217,,1,0,,,,;EL2,VIE,LIS,7155,217,7572,0,0,,,,|L0,,0,,,EU,4698,1;L1,1,1,,,EU,6366,1;L2,1,0,0,1,X,7572,0;EL2,1,0,,,X,7572,1|400||EL2+L0+L1+L2:stay:0|L0:none:0 EL2+L1+L2:depends:400
Zufall schritte 2 500004|L0,FRA,LIS,5153,184,,1,0,,,,;EL0,FRA,LIS,5213,184,5397,0,0,,,,;L1,LIS,HRG,5417,360,,0,0,,,NL1,;NL1,LIS,HRG,5722,360,6282,0,0,,,,;L2,HRG,IST,5850,165,,0,0,,,NL2,;NL2,HRG,IST,6469,165,6734,0,0,,,,|L0,,0,7,1,EU,5397,0;L1,1,0,,,X,6282,0;L2,0,0,,,EU,6734,0;EL0,,0,,,EU,5397,1;NL1,1,0,,,X,6282,1;NL2,0,0,,,EU,6734,1|400||EL0+L0+L1+L2+NL1+NL2:booking:0|EL0+L0+L1+NL1:depends:400 L2:none:0 NL2:none:0
Zufall schritte 2 500005|L0,LIS,VIE,5203,217,5440,0,0,,,,;L1,VIE,BER,5577,80,5687,0,0,,,,;L2,BER,LIS,6768,217,7225,0,0,,,,|L0,,0,,,X,5440,1;L1,1,0,,,X,5687,1;L2,1,1,,,EU,7225,1|400||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:400
Zufall schritte 2 500006|L0,BER,MUC,4861,75,4966,0,0,,,,;L1,MUC,BER,6224,75,6799,0,0,,,,|L0,,0,,,EU,4966,1;L1,1,1,,,X,6799,1|250||L0:none:0 L1:depends:250|L0:none:0 L1:depends:250
Zufall schritte 2 500007|EL0,LIS,HRG,5480,360,5850,0,0,,,,;L0,LIS,HRG,5525,360,,1,0,,,,|L0,,0,7,1,X,5850,0;EL0,,0,,,X,5850,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall schritte 2 500008|L0,HAM,VIE,5585,99,5884,0,0,,,,;L1,VIE,MUC,5828,67,,0,0,,,NL1,;NL1,VIE,MUC,6083,67,6150,0,0,,,,|L0,,0,,,EU,5884,1;L1,1,0,,,EU,6150,0;NL1,1,0,,,EU,6150,1|250||L0+L1+NL1:booking:0|L0+L1+NL1:depends:250
Zufall schritte 2 500009|L0,IST,MAD,5639,247,5986,0,0,,,,|L0,,0,,,X,5986,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500010|L0,HAM,JFK,4630,510,,1,0,,,,;EL0,HAM,JFK,4930,510,5540,0,0,,,,;L1,JFK,FRA,5268,516,,0,0,,,NL1,;NL1,JFK,FRA,5675,516,6291,0,0,,,,;L2,FRA,LHR,6361,90,6690,0,0,,,,;L3,LHR,HAM,7705,97,7822,0,0,,,,|L0,,0,0,1,X,5540,0;L1,1,0,,,EU,6291,0;L2,0,0,,,EU,6690,1;L3,0,1,,,EU,7822,1;EL0,,0,,,X,5540,1;NL1,1,0,,,EU,6291,1|500||EL0+L0+L1+L2+L3+NL1:stay:0|EL0+L0+L1+NL1:depends:250 L2:depends:250 L3:none:0
Zufall schritte 2 500011|L0,MUC,HAM,5176,86,5562,0,0,,,,;L1,HAM,VIE,5490,99,,1,0,,,EL1,;EL1,HAM,VIE,5607,99,5716,0,0,,,,;L2,VIE,BER,6824,80,6909,0,0,,,,;L3,BER,MUC,7004,75,7079,0,0,,,,|L0,,0,,,X,5562,1;L1,1,0,7,1,EU,5716,0;L2,1,1,,,X,6909,1;L3,1,0,,,EU,7079,1;EL1,1,0,,,EU,5716,1|0||EL1+L0+L1+L2+L3:stay:0|EL1+L0+L1:none:0 L2:none:0 L3:none:0
Zufall schritte 2 500012|L0,LHR,LIS,4560,160,5220,0,0,,,,;L1,LIS,BER,4859,217,,0,0,,,NL1,;NL1,LIS,BER,5531,217,5948,0,0,,,,;L2,BER,LHR,6189,113,,1,0,,,,;EL2,BER,LHR,6339,113,6652,0,0,,,,|L0,,0,,,EU,5220,1;L1,1,0,,,X,5948,0;L2,0,1,7,1,EU,6652,0;NL1,1,0,,,X,5948,1;EL2,0,1,,,EU,6652,1|500||EL2+L0+L1+L2+NL1:stay:0|L0+L1+NL1:depends:250 EL2+L2:depends:250
Zufall schritte 2 500013|EL0,FRA,HRG,5323,295,5718,0,0,,,,;L0,FRA,HRG,5413,295,,1,0,,,,;EL1,HRG,FRA,6944,295,7239,0,0,,,,;L1,HRG,FRA,6989,295,,1,0,,,,|L0,,0,14,1,X,5718,0;L1,1,1,14,1,EU,7239,0;EL0,,0,,,X,5718,1;EL1,1,1,,,EU,7239,1|0||EL0+L0:needsNotice:0 EL1+L1:carrier:0|EL0:none:0 L0:none:0 EL1:none:0 L1:none:0
Zufall schritte 2 500014|L0,ORD,VIE,4999,622,5791,0,0,,,,|L0,,0,,,EU,5791,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500015|L0,ORD,LHR,5037,528,5865,0,0,,,,;L1,LHR,VIE,5800,138,,1,0,,,,;EL1,LHR,VIE,5950,138,6088,0,0,,,,;L2,VIE,MUC,6165,67,6237,0,0,,,,|L0,,0,,,X,5865,1;L1,0,0,7,1,EU,6088,0;L2,1,0,,,EU,6237,1;EL1,0,0,,,EU,6088,1|0||EL1+L0+L1+L2:booking:0|L0:uk:0 EL1+L1+L2:advise:0
Zufall schritte 2 500016|L0,LHR,MUC,5173,112,5290,0,0,,,,;EL1,MUC,DXB,5472,391,5963,0,0,,,,;L1,MUC,DXB,5472,391,,1,0,,,,;L2,DXB,VIE,6083,364,6452,0,0,,,,;L3,VIE,IST,7078,134,7412,0,0,,,,|L0,,0,,,EU,5290,1;L1,1,0,0,1,EU,5963,0;L2,1,0,,,EU,6452,1;L3,1,1,,,EU,7412,1;EL1,1,0,,,EU,5963,1|250||EL1+L0+L1+L2+L3:stay:0|EL1+L0+L1+L2:none:0 L3:depends:250
Zufall schritte 2 500017|L0,LIS,HAM,4940,209,5149,0,0,,,,;L1,HAM,FRA,5302,71,,1,0,,,,;EL1,HAM,FRA,5802,71,5973,0,0,,,,;L2,FRA,LIS,6119,184,6603,0,0,,,,|L0,,0,,,X,5149,1;L1,1,0,0,1,X,5973,0;L2,1,1,,,X,6603,1;EL1,1,0,,,X,5973,1|800||EL1+L0+L1+L2:stay:0|EL1+L0+L1:depends:400 L2:depends:400
Zufall schritte 2 500018|L0,MUC,BER,5701,75,,1,0,,,,;EL0,MUC,BER,5851,75,5926,0,0,,,,;L1,BER,HAM,5966,61,,1,0,,,,;EL1,BER,HAM,5971,61,6042,0,0,,,,;L2,HAM,MUC,7001,86,7107,0,0,,,,|L0,,0,7,1,EU,5926,0;L1,1,0,14,1,X,6042,0;L2,1,1,,,EU,7107,1;EL0,,0,,,EU,5926,1;EL1,1,0,,,X,6042,1|0||EL0+EL1+L0+L1+L2:stay:0|EL0+EL1+L0:advise:0 L1:none:0 L2:none:0
Zufall schritte 2 500019|L0,LHR,MAD,5575,135,5710,0,0,,,,;EL1,MAD,DXB,6216,474,6790,0,0,,,,;L1,MAD,DXB,6216,474,,1,0,,,,;L2,DXB,LHR,6784,462,,1,0,,,,;EL2,DXB,LHR,6844,462,7306,0,0,,,,|L0,,0,,,X,5710,1;L1,1,1,14,1,EU,6790,0;L2,1,0,7,1,EU,7306,0;EL1,1,1,,,EU,6790,1;EL2,1,0,,,EU,7306,1|0||EL1+EL2+L0+L1+L2:stay:0|L0:none:0 EL1+EL2+L2:advise:0 L1:none:0
Zufall schritte 2 500020|L0,MAD,IST,5066,247,5552,0,0,,,,;L1,IST,MAD,5679,247,6166,0,0,,,,|L0,,0,,,X,5552,1;L1,1,1,,,X,6166,1|400||L0:depends:400 L1:carrier:0|L0:depends:400 L1:none:0
Zufall schritte 2 500021|L0,LIS,MAD,4529,79,4638,0,0,,,,;EL1,MAD,FRA,5258,149,5607,0,0,,,,;L1,MAD,FRA,5348,149,,1,0,,,,;L2,FRA,LIS,5722,184,5911,0,0,,,,|L0,,0,,,EU,4638,1;L1,0,1,14,1,EU,5607,0;L2,0,0,,,X,5911,1;EL1,0,1,,,EU,5607,1|250||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:depends:250 L1:none:0 L2:none:0
Zufall schritte 2 500022|L0,VIE,BER,4613,80,,1,0,,,,;EL0,VIE,BER,4673,80,4953,0,0,,,,|L0,,0,14,1,EU,4953,0;EL0,,0,,,EU,4953,1|250||L0:needsNotice:0 EL0:needsReroute:0|L0:none:0 EL0:depends:250
Zufall schritte 2 500023|L0,BKK,FRA,5589,732,6521,0,0,,,,;L1,FRA,HRG,6692,295,,1,0,,,,;EL1,FRA,HRG,6752,295,7047,0,0,,,,|L0,,0,,,EU,6521,1;L1,1,0,7,1,EU,7047,0;EL1,1,0,,,EU,7047,1|0||EL1+L0+L1:stay:0|EL1+L0+L1:unclear:0
Zufall schritte 2 500024|L0,MAD,ORD,4485,558,,1,0,,,,;EL0,MAD,ORD,4635,558,5203,0,0,,,,;EL1,ORD,MAD,5804,558,6362,0,0,,,,;L1,ORD,MAD,5804,558,,1,0,,,,|L0,,0,0,1,X,5203,0;L1,1,1,0,1,EU,6362,0;EL0,,0,,,X,5203,1;EL1,1,1,,,EU,6362,1|300||EL0+L0:needsNotice:0 EL1+L1:carrier:0|EL0+L0:depends:300 EL1+L1:none:0
Zufall schritte 2 500025|L0,VIE,BER,4874,80,5254,0,0,,,,;EL1,BER,MAD,5727,182,6009,0,0,,,,;L1,BER,MAD,5727,182,,1,0,,,,|L0,,0,,,EU,5254,1;L1,1,1,0,1,EU,6009,0;EL1,1,1,,,EU,6009,1|250||EL1+L0+L1:stay:0|L0:depends:250 EL1+L1:none:0
Zufall schritte 2 500026|L0,VIE,BER,5577,80,5896,0,0,,,,;L1,BER,MUC,5796,75,,0,0,,,NL1,;NL1,BER,MUC,6175,75,6450,0,0,,,,|L0,,0,,,EU,5896,1;L1,1,0,,,EU,6450,0;NL1,1,0,,,EU,6450,1|250||L0+L1+NL1:booking:0|L0+L1+NL1:depends:250
Zufall schritte 2 500027|EL0,BER,HAM,4356,61,4417,0,0,,,,;L0,BER,HAM,4356,61,,1,0,,,,|L0,,0,14,1,X,4417,0;EL0,,0,,,X,4417,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall schritte 2 500028|L0,LHR,VIE,5098,138,5241,0,0,,,,;L1,VIE,BKK,5408,690,6278,0,0,,,,;L2,BKK,BER,6171,703,,0,0,,,NL2,;NL2,BKK,BER,6360,703,7073,0,0,,,,;L3,BER,FRA,6990,73,,0,0,,,NL3,;NL3,BER,FRA,7228,73,7501,0,0,,,,|L0,,0,,,X,5241,1;L1,1,0,,,X,6278,1;L2,1,0,,,EU,7073,0;L3,1,0,,,X,7501,0;NL2,1,0,,,EU,7073,1;NL3,1,0,,,X,7501,1|0||L0+L1+L2+L3+NL2+NL3:booking:0|L0+L1+L2+L3+NL2+NL3:uk:0
Zufall schritte 2 500029|L0,LIS,FRA,5259,184,5448,0,0,,,,;L1,FRA,BER,5777,73,,1,0,,,,;EL1,FRA,BER,6077,73,6250,0,0,,,,;L2,BER,LIS,6404,217,,1,0,,,,;EL2,BER,LIS,6464,217,6881,0,0,,,,|L0,,0,,,EU,5448,1;L1,1,0,14,1,EU,6250,0;L2,1,1,0,1,EU,6881,0;EL1,1,0,,,EU,6250,1;EL2,1,1,,,EU,6881,1|400||EL1+EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL1:none:0 EL2+L2:advise:0
Zufall schritte 2 500030|L0,IST,MAD,4751,247,5168,0,0,,,,;L1,MAD,VIE,5504,178,5922,0,0,,,,|L0,,0,,,EU,5168,1;L1,1,1,,,X,5922,1|400||L0+L1:stay:0|L0:none:0 L1:depends:400
Zufall schritte 2 500031|L0,VIE,MUC,5495,67,5762,0,0,,,,;L1,MUC,BER,5795,75,6040,0,0,,,,;L2,BER,HAM,5957,61,,0,0,,,NL2,;NL2,BER,HAM,6329,61,6390,0,0,,,,|L0,,0,,,X,5762,1;L1,1,0,,,EU,6040,1;L2,1,0,,,EU,6390,0;NL2,1,0,,,EU,6390,1|250||L0+L1+L2+NL2:booking:0|L0+L1+L2+NL2:depends:250
Zufall schritte 2 500032|L0,VIE,IST,5092,134,,1,0,,,,;EL0,VIE,IST,5152,134,5486,0,0,,,,;L1,IST,VIE,5682,134,,1,0,,,,;EL1,IST,VIE,6182,134,6416,0,0,,,,|L0,,0,7,1,EU,5486,0;L1,1,1,0,1,EU,6416,0;EL0,,0,,,EU,5486,1;EL1,1,1,,,EU,6416,1|500||EL0+L0:needsNotice:0 EL1+L1:carrier:0|EL0+L0:depends:250 EL1+L1:depends:250
Zufall schritte 2 500033|L0,LIS,HAM,4634,209,4843,0,0,,,,;L1,HAM,VIE,4940,99,5059,0,0,,,,;L2,VIE,MUC,5550,67,5856,0,0,,,,;L3,MUC,MAD,5851,155,,1,0,,,EL3,;EL3,MUC,MAD,5911,155,6076,0,0,,,,|L0,,0,,,EU,4843,1;L1,1,0,,,X,5059,1;L2,1,0,,,EU,5856,1;L3,1,0,14,1,EU,6076,0;EL3,1,0,,,EU,6076,1|0||EL3+L0+L1+L2+L3:stay:0|L0+L1+L2:advise:0 EL3+L3:none:0
Zufall schritte 2 500034|L0,MUC,FRA,5062,63,5225,0,0,,,,|L0,,0,,,EU,5225,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500035|L0,FRA,MAD,4333,149,4722,0,0,,,,;L1,MAD,DXB,5453,474,5947,0,0,,,,;L2,DXB,FRA,6090,412,6702,0,0,,,,|L0,,0,,,X,4722,1;L1,1,1,,,X,5947,1;L2,0,0,,,EU,6702,1|550||L0+L1+L2:stay:0|L0:depends:250 L1:none:0 L2:depends:300
Zufall schritte 2 500036|L0,MAD,HAM,5245,176,5591,0,0,,,,;L1,HAM,LIS,5835,209,6284,0,0,,,,|L0,,0,,,X,5591,1;L1,1,0,,,X,6284,1|250||L0+L1:stay:0|L0+L1:depends:250
Zufall schritte 2 500037|L0,HRG,DXB,4801,206,5012,0,0,,,,;L1,DXB,IST,5404,272,5696,0,0,,,,;L2,IST,BKK,6531,617,7178,0,0,,,,;L3,BKK,HRG,7711,582,8593,0,0,,,,|L0,,0,,,EU,5012,1;L1,0,0,,,EU,5696,1;L2,0,1,,,X,7178,1;L3,0,0,,,X,8593,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 2 500038|EL0,LHR,FRA,5674,90,5964,0,0,,,,;L0,LHR,FRA,5674,90,,1,0,,,,;L1,FRA,JFK,6020,516,6775,0,0,,,,;L2,JFK,DXB,6879,886,7765,0,0,,,,;L3,DXB,MAD,7977,474,8471,0,0,,,,|L0,,0,0,1,X,5964,0;L1,0,0,,,EU,6775,1;L2,0,0,,,EU,7765,1;L3,1,0,,,EU,8471,1;EL0,,0,,,X,5964,1|300||EL0+L0+L1+L2+L3:stay:0|EL0+L0:uk:0 L1:depends:300 L2:none:0 L3:none:0
Zufall schritte 2 500039|L0,VIE,HAM,5295,99,5594,0,0,,,,;L1,HAM,LIS,5546,209,,1,0,,,,;EL1,HAM,LIS,6046,209,6455,0,0,,,,;L2,LIS,VIE,6566,217,6783,0,0,,,,|L0,,0,,,EU,5594,1;L1,1,0,14,1,EU,6455,0;L2,1,1,,,X,6783,1;EL1,1,0,,,EU,6455,1|400||EL1+L0+L1+L2:stay:0|EL1+L0:depends:400 L1:none:0 L2:none:0
Zufall schritte 2 500040|L0,MUC,BER,5061,75,,1,0,,,,;EL0,MUC,BER,5361,75,5536,0,0,,,,;L1,BER,MAD,6015,182,6436,0,0,,,,|L0,,0,14,1,X,5536,0;L1,1,1,,,EU,6436,1;EL0,,0,,,X,5536,1|400||EL0+L0+L1:stay:0|L0:none:0 EL0:none:0 L1:depends:400
Zufall schritte 2 500041|L0,LIS,BKK,5466,863,6629,0,0,,,,|L0,,0,,,X,6629,1|600||L0:depends:600|L0:depends:600
Zufall schritte 2 500042|L0,MAD,BKK,5748,824,6772,0,0,,,,;L1,BKK,FRA,6773,732,,0,0,,,NL1,;NL1,BKK,FRA,7088,732,7820,0,0,,,,;L2,FRA,JFK,8631,516,,1,0,,,,;EL2,FRA,JFK,8691,516,9307,0,0,,,,|L0,,0,,,EU,6772,1;L1,1,0,,,EU,7820,0;L2,0,1,14,1,EU,9307,0;NL1,1,0,,,EU,7820,1;EL2,0,1,,,EU,9307,1|250||EL2+L0+L1+L2+NL1:stay:0|L0+L1+NL1:depends:250 L2:none:0 EL2:none:0
Zufall schritte 2 500043|L0,MUC,LHR,4325,112,,1,0,,,,;EL0,MUC,LHR,4385,112,4597,0,0,,,,;L1,LHR,MUC,4810,112,5162,0,0,,,,|L0,,0,7,1,X,4597,0;L1,0,1,,,EU,5162,1;EL0,,0,,,X,4597,1|250||EL0+L0:needsNotice:0 L1:carrier:0|EL0+L0:none:0 L1:depends:250
Zufall schritte 2 500044|L0,DXB,LHR,5403,462,6104,0,0,,,,;L1,LHR,VIE,6096,138,,1,0,,,,;EL1,LHR,VIE,6596,138,6744,0,0,,,,|L0,,0,,,EU,6104,1;L1,1,0,7,1,EU,6744,0;EL1,1,0,,,EU,6744,1|600||EL1+L0+L1:booking:0|EL1+L0+L1:advise:0
Zufall schritte 2 500045|L0,LIS,IST,5204,287,,1,0,,,,;EL0,LIS,IST,5354,287,5741,0,0,,,,|L0,,0,14,1,X,5741,0;EL0,,0,,,X,5741,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall schritte 2 500046|EL0,LIS,MUC,4949,192,5141,0,0,,,,;L0,LIS,MUC,4994,192,,1,0,,,,;L1,MUC,LIS,5661,192,6353,0,0,,,,|L0,,0,0,1,EU,5141,0;L1,0,1,,,EU,6353,1;EL0,,0,,,EU,5141,1|400||EL0+L0:needsNotice:0 L1:depends:400|EL0+L0:none:0 L1:depends:400
Zufall schritte 2 500047|EL0,BER,FRA,5443,73,5716,0,0,,,,;L0,BER,FRA,5533,73,,1,0,,,,;L1,FRA,IST,5754,181,,1,0,,,,;EL1,FRA,IST,5761,181,6042,0,0,,,,|L0,,0,7,1,EU,5716,0;L1,1,0,14,1,EU,6042,0;EL0,,0,,,EU,5716,1;EL1,1,0,,,EU,6042,1|0||EL0+EL1+L0+L1:booking:0|EL0+EL1+L0:advise:0 L1:none:0
Zufall schritte 2 500048|L0,IST,DXB,5547,272,6319,0,0,,,,|L0,,0,,,EU,6319,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500049|L0,HAM,FRA,4739,71,,1,0,,,,;EL0,HAM,FRA,5239,71,5320,0,0,,,,;L1,FRA,LIS,5463,184,5647,0,0,,,,;L2,LIS,HAM,5799,209,6508,0,0,,,,|L0,,0,14,1,EU,5320,0;L1,0,1,,,EU,5647,1;L2,0,0,,,X,6508,1;EL0,,0,,,EU,5320,1|400||EL0+L0+L1+L2:stay:0|L0:none:0 EL0:none:0 L1:none:0 L2:depends:400
Zufall schritte 2 500050|L0,HAM,MUC,4546,86,4932,0,0,,,,|L0,,0,,,EU,4932,1|250||L0:depends:250|L0:depends:250
Zufall schritte 2 500051|L0,JFK,IST,5679,657,6636,0,0,,,,;L1,IST,MUC,6874,159,7333,0,0,,,,|L0,,0,,,EU,6636,1;L1,1,0,,,EU,7333,1|600||L0+L1:stay:0|L0+L1:depends:600
Zufall schritte 2 500052|L0,JFK,DXB,5340,886,6726,0,0,,,,|L0,,0,,,EU,6726,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500053|L0,MAD,HAM,4639,176,5055,0,0,,,,;L1,HAM,BER,4983,61,,0,0,,,NL1,;NL1,HAM,BER,5204,61,5275,0,0,,,,;L2,BER,LIS,5949,217,6166,0,0,,,,;L3,LIS,MAD,6727,79,6811,0,0,,,,|L0,,0,,,EU,5055,1;L1,0,0,,,EU,5275,0;L2,0,1,,,EU,6166,1;L3,0,0,,,EU,6811,1;NL1,0,0,,,EU,5275,1|400||L0+L1+L2+L3+NL1:stay:0|L0:depends:400 L1:none:0 NL1:none:0 L2:none:0 L3:none:0
Zufall schritte 2 500054|L0,DXB,MAD,4752,474,5726,0,0,,,,;L1,MAD,HAM,5375,176,,0,0,,,NL1,;NL1,MAD,HAM,5962,176,6338,0,0,,,,|L0,,0,,,EU,5726,1;L1,1,0,,,EU,6338,0;NL1,1,0,,,EU,6338,1|600||L0+L1+NL1:booking:0|L0+L1+NL1:depends:600
Zufall schritte 2 500055|L0,MUC,MAD,5594,155,5769,0,0,,,,;L1,MAD,LIS,5971,79,,1,0,,,,;EL1,MAD,LIS,6121,79,6200,0,0,,,,;L2,LIS,MUC,6860,192,,1,0,,,,;EL2,LIS,MUC,7360,192,7552,0,0,,,,|L0,,0,,,EU,5769,1;L1,1,0,0,1,X,6200,0;L2,0,1,0,1,X,7552,0;EL1,1,0,,,X,6200,1;EL2,0,1,,,X,7552,1|600||EL1+EL2+L0+L1+L2:stay:0|EL1+L0+L1:depends:200 EL2+L2:depends:400
Zufall schritte 2 500056|L0,VIE,LHR,4619,138,4937,0,0,,,,;L1,LHR,FRA,5884,90,5974,0,0,,,,;L2,FRA,HRG,6264,295,6589,0,0,,,,;L3,HRG,VIE,6691,252,6943,0,0,,,,|L0,,0,,,EU,4937,1;L1,0,1,,,X,5974,1;L2,0,0,,,X,6589,1;L3,0,0,,,X,6943,1|250||L0+L1+L2+L3:stay:0|L0:depends:250 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 2 500057|L0,BER,MAD,4665,182,5047,0,0,,,,;L1,MAD,BER,5204,182,,1,0,,,,;EL1,MAD,BER,5354,182,5736,0,0,,,,|L0,,0,,,X,5047,1;L1,1,1,14,1,EU,5736,0;EL1,1,1,,,EU,5736,1|800||L0:depends:400 EL1+L1:needsNotice:0|L0:depends:400 L1:none:0 EL1:depends:400
Zufall schritte 2 500058|L0,FRA,IST,4349,181,4630,0,0,,,,|L0,,0,,,X,4630,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500059|L0,LIS,MAD,5047,79,5156,0,0,,,,;EL1,MAD,LIS,5769,79,5858,0,0,,,,;L1,MAD,LIS,5814,79,,1,0,,,,|L0,,0,,,EU,5156,1;L1,0,1,14,1,X,5858,0;EL1,0,1,,,X,5858,1|0||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1:none:0 L1:none:0
Zufall schritte 2 500060|L0,MAD,VIE,5492,178,5870,0,0,,,,|L0,,0,,,X,5870,1|400||L0:depends:400|L0:depends:400
Zufall schritte 2 500061|L0,MAD,BER,5435,182,,1,0,,,,;EL0,MAD,BER,5495,182,5687,0,0,,,,|L0,,0,14,1,X,5687,0;EL0,,0,,,X,5687,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall schritte 2 500062|L0,MUC,MAD,5479,155,,1,0,,,,;L1,MAD,HAM,5857,176,,0,0,,,NL1,;EL0,MUC,MAD,5979,155,6144,0,0,,,,;L2,HAM,BKK,6518,719,,0,0,,,NL2,;NL1,MAD,HAM,6536,176,6722,0,0,,,,;NL2,HAM,BKK,6977,719,7796,0,0,,,,|L0,,0,7,1,EU,6144,0;L1,1,0,,,X,6722,0;L2,1,1,,,X,7796,0;EL0,,0,,,EU,6144,1;NL1,1,0,,,X,6722,1;NL2,0,1,,,X,7796,1|250||EL0+L0+L1+L2+NL1+NL2:stay:0|EL0+L0+L1+NL1:depends:250 L2:none:0 NL2:none:0
Zufall schritte 2 500063|L0,LIS,VIE,5153,217,5610,0,0,,,,|L0,,0,,,EU,5610,1|400||L0:depends:400|L0:depends:400
Zufall schritte 2 500064|L0,FRA,VIE,5247,87,,1,0,,,,;EL0,FRA,VIE,5307,87,5594,0,0,,,,|L0,,0,14,1,EU,5594,0;EL0,,0,,,EU,5594,1|250||L0:needsNotice:0 EL0:needsReroute:0|L0:none:0 EL0:depends:250
Zufall schritte 2 500065|L0,BER,VIE,5351,80,5431,0,0,,,,;L1,VIE,MUC,5648,67,5895,0,0,,,,;L2,MUC,FRA,6391,63,6693,0,0,,,,|L0,,0,,,X,5431,1;L1,0,0,,,EU,5895,1;L2,1,1,,,EU,6693,1|500||L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:depends:250
Zufall schritte 2 500066|L0,MUC,LIS,4581,192,4803,0,0,,,,|L0,,0,,,X,4803,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500067|L0,HAM,LIS,4340,209,,1,0,,,,;EL0,HAM,LIS,4840,209,5049,0,0,,,,|L0,,0,7,1,X,5049,0;EL0,,0,,,X,5049,1|400||L0:needsNotice:0 EL0:none:0|EL0+L0:depends:400
Zufall schritte 2 500068|L0,JFK,MAD,5336,483,,1,0,,,,;EL0,JFK,MAD,5486,483,6069,0,0,,,,;EL1,MAD,LHR,6335,135,6470,0,0,,,,;L1,MAD,LHR,6335,135,,1,0,,,,;L2,LHR,JFK,6700,466,7166,0,0,,,,|L0,,0,14,1,EU,6069,0;L1,1,1,7,1,X,6470,0;L2,1,0,,,EU,7166,1;EL0,,0,,,EU,6069,1;EL1,1,1,,,X,6470,1|0||EL0+EL1+L0+L1+L2:stay:0|L0:none:0 EL0:none:0 EL1+L1+L2:advise:0
Zufall schritte 2 500069|L0,MAD,HAM,4597,176,,1,0,,,,;EL0,MAD,HAM,4897,176,5273,0,0,,,,;L1,HAM,LIS,5376,209,,1,0,,,,;EL1,HAM,LIS,5526,209,5735,0,0,,,,;L2,LIS,BER,5803,217,6020,0,0,,,,;L3,BER,MUC,6134,75,6214,0,0,,,,|L0,,0,14,1,X,5273,0;L1,1,1,14,1,EU,5735,0;L2,1,0,,,EU,6020,1;L3,0,0,,,X,6214,1;EL0,,0,,,X,5273,1;EL1,1,1,,,EU,5735,1|400||EL0+EL1+L0+L1+L2+L3:stay:0|L0:none:0 EL0:depends:400 L1:none:0 EL1+L2:none:0 L3:none:0
Zufall schritte 2 500070|L0,DXB,BER,5410,394,6304,0,0,,,,;L1,BER,HRG,5896,291,,0,0,,,NL1,;NL1,BER,HRG,6625,291,7016,0,0,,,,;L2,HRG,DXB,7389,206,7595,0,0,,,,|L0,,0,,,EU,6304,1;L1,0,0,,,X,7016,0;L2,0,1,,,EU,7595,1;NL1,0,0,,,X,7016,1|600||L0+L1+L2+NL1:stay:0|L0:depends:600 L1:none:0 NL1:none:0 L2:none:0
Zufall schritte 2 500071|L0,BKK,IST,4502,617,5358,0,0,,,,|L0,,0,,,X,5358,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500072|L0,BER,FRA,5557,73,,1,0,,,,;EL0,BER,FRA,5707,73,5790,0,0,,,,;L1,FRA,MUC,6085,63,,1,0,,,,;EL1,FRA,MUC,6385,63,6448,0,0,,,,|L0,,0,7,1,EU,5790,0;L1,0,0,14,1,X,6448,0;EL0,,0,,,EU,5790,1;EL1,0,0,,,X,6448,1|0||EL0+EL1+L0+L1:stay:0|EL0+L0:none:0 L1:none:0 EL1:none:0
Zufall schritte 2 500073|L0,LHR,ORD,4556,528,5323,0,0,,,,;L1,ORD,LHR,5727,528,,1,0,,,,;EL1,ORD,LHR,6227,528,6765,0,0,,,,|L0,,0,,,X,5323,1;L1,1,1,14,1,EU,6765,0;EL1,1,1,,,EU,6765,1|0||L0:uk:0 EL1+L1:uk:0|L0:uk:0 EL1+L1:uk:0
Zufall schritte 2 500074|EL0,ORD,DXB,4762,935,5707,0,0,,,,;L0,ORD,DXB,4852,935,,1,0,,,,|L0,,0,7,1,X,5707,0;EL0,,0,,,X,5707,1|0||EL0:none:0 L0:none:0|EL0:none:0 L0:none:0
Zufall schritte 2 500075|EL0,LHR,HAM,4525,97,4622,0,0,,,,;L0,LHR,HAM,4525,97,,1,0,,,,;L1,HAM,JFK,5158,510,6168,0,0,,,,;L2,JFK,FRA,6800,516,7316,0,0,,,,|L0,,0,14,1,EU,4622,0;L1,1,0,,,EU,6168,1;L2,1,1,,,EU,7316,1;EL0,,0,,,EU,4622,1|0||EL0+L0+L1+L2:stay:0|EL0+L0+L1:uk:0 L2:none:0
Zufall schritte 2 500076|L0,IST,DXB,5044,272,,1,0,,,,;L1,DXB,ORD,5407,935,,0,0,,,NL1,;EL0,IST,DXB,5544,272,5816,0,0,,,,;NL1,DXB,ORD,6007,935,7142,0,0,,,,|L0,,0,14,1,X,5816,0;L1,1,0,,,X,7142,0;EL0,,0,,,X,5816,1;NL1,1,0,,,X,7142,1|0||EL0+L0:none:0 L1:none:0 NL1:none:0|EL0+L0:none:0 L1:none:0 NL1:none:0
Zufall schritte 2 500077|L0,MUC,DXB,4655,391,5076,0,0,,,,;L1,DXB,BER,5221,394,5785,0,0,,,,;L2,BER,BKK,6132,703,6840,0,0,,,,;L3,BKK,MUC,7382,716,8098,0,0,,,,|L0,,0,,,EU,5076,1;L1,0,0,,,X,5785,1;L2,0,1,,,EU,6840,1;L3,1,0,,,EU,8098,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall schritte 2 500078|L0,LHR,VIE,4774,138,,1,0,,,,;EL0,LHR,VIE,4924,138,5262,0,0,,,,;L1,VIE,LHR,5551,138,,1,0,,,,;EL1,VIE,LHR,5611,138,5949,0,0,,,,|L0,,0,14,1,EU,5262,0;L1,1,1,7,1,EU,5949,0;EL0,,0,,,EU,5262,1;EL1,1,1,,,EU,5949,1|500||EL0+L0:carrier:0 EL1+L1:needsNotice:0|L0:none:0 EL0:depends:250 EL1+L1:depends:250
Zufall schritte 2 500079|L0,BER,MAD,4583,182,4865,0,0,,,,;L1,MAD,VIE,6013,178,6221,0,0,,,,|L0,,0,,,X,4865,1;L1,1,1,,,X,6221,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 2 500080|L0,HRG,VIE,5421,252,,1,0,,,,;EL0,HRG,VIE,5721,252,5973,0,0,,,,;L1,VIE,LIS,6752,217,7139,0,0,,,,|L0,,0,7,1,EU,5973,0;L1,1,1,,,EU,7139,1;EL0,,0,,,EU,5973,1|400||EL0+L0+L1:stay:0|EL0+L0:depends:400 L1:none:0
Zufall schritte 2 500081|L0,FRA,MAD,4703,149,4857,0,0,,,,;L1,MAD,MUC,5410,155,5765,0,0,,,,;L2,MUC,HAM,5645,86,,1,0,,,,;EL2,MUC,HAM,5945,86,6031,0,0,,,,;L3,HAM,LIS,6060,209,6269,0,0,,,,|L0,,0,,,EU,4857,1;L1,1,1,,,EU,5765,1;L2,1,0,0,1,EU,6031,0;L3,1,0,,,EU,6269,1;EL2,1,0,,,EU,6031,1|0||EL2+L0+L1+L2+L3:stay:0|L0:none:0 EL2+L1+L2+L3:none:0
Zufall schritte 2 500082|L0,FRA,MAD,4764,149,,1,0,,,,;EL0,FRA,MAD,5064,149,5223,0,0,,,,|L0,,0,14,1,EU,5223,0;EL0,,0,,,EU,5223,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall schritte 2 500083|L0,LIS,VIE,5331,217,,1,0,,,,;EL0,LIS,VIE,5631,217,5848,0,0,,,,;L1,VIE,MUC,6525,67,,1,0,,,,;EL1,VIE,MUC,6675,67,6742,0,0,,,,;L2,MUC,LIS,6739,192,,0,0,,,NL2,;NL2,MUC,LIS,6976,192,7178,0,0,,,,|L0,,0,7,1,EU,5848,0;L1,1,1,7,1,X,6742,0;L2,1,0,,,X,7178,0;EL0,,0,,,EU,5848,1;EL1,1,1,,,X,6742,1;NL2,1,0,,,X,7178,1|800||EL0+EL1+L0+L1+L2+NL2:stay:0|EL0+L0:depends:400 EL1+L1+L2+NL2:depends:400
Zufall schritte 2 500084|L0,HRG,IST,5249,165,5654,0,0,,,,|L0,,0,,,EU,5654,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500085|L0,FRA,HAM,5460,71,,1,0,,,,;EL0,FRA,HAM,5960,71,6231,0,0,,,,;L1,HAM,LIS,6031,209,,0,0,,,NL1,;NL1,HAM,LIS,6367,209,6576,0,0,,,,;L2,LIS,VIE,6407,217,,0,0,,,NL2,;NL2,LIS,VIE,6739,217,6956,0,0,,,,|L0,,0,14,1,X,6231,0;L1,0,0,,,EU,6576,0;L2,0,0,,,X,6956,0;EL0,,0,,,X,6231,1;NL1,0,0,,,EU,6576,1;NL2,0,0,,,X,6956,1|250||EL0+L0+L1+L2+NL1+NL2:stay:0|L0:none:0 EL0:advise:0 L1:none:0 NL1:none:0 L2:none:0 NL2:none:0
Zufall schritte 2 500086|L0,HAM,MUC,4825,86,5151,0,0,,,,;L1,MUC,LIS,5333,192,,1,0,,,,;EL1,MUC,LIS,5483,192,5775,0,0,,,,;L2,LIS,FRA,5936,184,6140,0,0,,,,|L0,,0,,,EU,5151,1;L1,1,0,14,1,EU,5775,0;L2,0,0,,,EU,6140,1;EL1,1,0,,,EU,5775,1|0||EL1+L0+L1+L2:stay:0|EL1+L0:none:0 L1:none:0 L2:none:0
Zufall schritte 2 500087|L0,BKK,JFK,5554,1112,6666,0,0,,,,;L1,JFK,DXB,6757,886,7943,0,0,,,,;L2,DXB,HAM,7910,415,,1,0,,,EL2,;EL2,DXB,HAM,8060,415,8485,0,0,,,,|L0,,0,,,EU,6666,1;L1,0,0,,,EU,7943,1;L2,0,0,14,1,EU,8485,0;EL2,0,0,,,EU,8485,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:advise:0
Zufall schritte 2 500088|L0,ORD,MAD,5312,558,5890,0,0,,,,;L1,MAD,LIS,6415,79,6594,0,0,,,,;L2,LIS,ORD,7017,535,,1,0,,,,;EL2,LIS,ORD,7167,535,7712,0,0,,,,|L0,,0,,,EU,5890,1;L1,1,1,,,X,6594,1;L2,1,0,14,1,X,7712,0;EL2,1,0,,,X,7712,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:none:0 EL2:none:0
Zufall schritte 2 500089|L0,MUC,FRA,5534,63,,1,0,,,,;EL0,MUC,FRA,5594,63,5667,0,0,,,,;EL1,FRA,HAM,6033,71,6104,0,0,,,,;L1,FRA,HAM,6123,71,,1,0,,,,;L2,HAM,MAD,6738,176,6914,0,0,,,,;L3,MAD,MUC,7024,155,7199,0,0,,,,|L0,,0,14,1,X,5667,0;L1,1,0,14,1,EU,6104,0;L2,1,1,,,EU,6914,1;L3,1,0,,,EU,7199,1;EL0,,0,,,X,5667,1;EL1,1,0,,,EU,6104,1|0||EL0+EL1+L0+L1+L2+L3:stay:0|L0:advise:0 EL0:none:0 EL1:none:0 L1:advise:0 L2:none:0 L3:none:0
Zufall schritte 2 500090|L0,BER,MAD,5099,182,5781,0,0,,,,;L1,MAD,BER,6188,182,,1,0,,,,;EL1,MAD,BER,6248,182,6430,0,0,,,,|L0,,0,,,EU,5781,1;L1,1,1,14,1,EU,6430,0;EL1,1,1,,,EU,6430,1|400||L0:depends:400 EL1+L1:needsNotice:0|L0:depends:400 L1:none:0 EL1:none:0
Zufall schritte 2 500091|L0,MAD,FRA,5365,149,5519,0,0,,,,;L1,FRA,MUC,5692,63,,1,0,,,,;EL1,FRA,MUC,5992,63,6255,0,0,,,,;L2,MUC,BER,6140,75,,1,0,,,,;EL2,MUC,BER,6300,75,6575,0,0,,,,|L0,,0,,,EU,5519,1;L1,0,0,0,1,EU,6255,0;L2,0,0,14,1,X,6575,0;EL1,0,0,,,EU,6255,1;EL2,0,0,,,X,6575,1|500||EL1+EL2+L0+L1+L2:stay:0|L0:none:0 EL1+L1:depends:250 EL2+L2:advise:0
Zufall schritte 2 500092|L0,FRA,HAM,5167,71,,1,0,,,,;EL0,FRA,HAM,5317,71,5588,0,0,,,,;L1,HAM,FRA,5903,71,6004,0,0,,,,|L0,,0,14,1,EU,5588,0;L1,1,1,,,EU,6004,1;EL0,,0,,,EU,5588,1|250||EL0+L0:needsNotice:0 L1:none:0|L0:none:0 EL0:depends:250 L1:none:0
Zufall schritte 2 500093|L0,ORD,BER,5153,586,5759,0,0,,,,;L1,BER,VIE,6717,80,,1,0,,,,;L2,VIE,IST,6966,134,,0,0,,,NL2,;L3,IST,ORD,7197,715,,1,0,,,,;EL1,BER,VIE,7217,80,7397,0,0,,,,;NL2,VIE,IST,7652,134,7786,0,0,,,,;EL3,IST,ORD,7831,715,8746,0,0,,,,|L0,,0,,,EU,5759,1;L1,0,1,7,1,X,7397,0;L2,1,0,,,EU,7786,0;L3,1,0,7,1,EU,8746,0;EL1,0,1,,,X,7397,1;NL2,1,0,,,EU,7786,1;EL3,1,0,,,EU,8746,1|600||EL1+EL3+L0+L1+L2+L3+NL2:stay:0|L0:none:0 EL1+EL3+L1+L2+L3+NL2:advise:0
Zufall schritte 2 500094|L0,MUC,VIE,5627,67,5874,0,0,,,,;L1,VIE,LIS,5772,217,,1,0,,,,;EL1,VIE,LIS,5919,217,6236,0,0,,,,;L2,LIS,HAM,6220,209,,0,0,,,NL2,;NL2,LIS,HAM,6474,209,6883,0,0,,,,|L0,,0,,,EU,5874,1;L1,0,0,7,1,EU,6236,0;L2,1,0,,,EU,6883,0;EL1,0,0,,,EU,6236,1;NL2,1,0,,,EU,6883,1|500||EL1+L0+L1+L2+NL2:booking:0|L0:depends:250 EL1+L1+L2+NL2:advise:0
Zufall schritte 2 500095|L0,LIS,BER,5188,217,5410,0,0,,,,;L1,BER,FRA,5572,73,,1,0,,,,;EL1,BER,FRA,6072,73,6155,0,0,,,,;L2,FRA,VIE,6084,87,,0,0,,,NL2,;NL2,FRA,VIE,6495,87,6582,0,0,,,,|L0,,0,,,X,5410,1;L1,0,0,14,1,EU,6155,0;L2,1,0,,,X,6582,0;EL1,0,0,,,EU,6155,1;NL2,1,0,,,X,6582,1|0||EL1+L0+L1+L2+NL2:stay:0|L0:none:0 L1:none:0 EL1:none:0 L2:none:0 NL2:none:0
Zufall schritte 2 500096|L0,LIS,FRA,5259,184,5643,0,0,,,,;L1,FRA,MUC,5975,63,6277,0,0,,,,|L0,,0,,,EU,5643,1;L1,0,0,,,EU,6277,1|650||L0+L1:stay:0|L0:depends:400 L1:depends:250
Zufall schritte 2 500097|L0,MUC,JFK,4730,538,5268,0,0,,,,;L1,JFK,BKK,6329,1112,7611,0,0,,,,;L2,BKK,MAD,7611,824,,1,0,,,,;EL2,BKK,MAD,7656,824,8680,0,0,,,,|L0,,0,,,EU,5268,1;L1,1,1,,,EU,7611,1;L2,1,0,14,1,X,8680,0;EL2,1,0,,,X,8680,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 EL2+L1+L2:unclear:0
Zufall schritte 2 500098|EL0,FRA,BER,5434,73,5607,0,0,,,,;L0,FRA,BER,5434,73,,1,0,,,,;L1,BER,HAM,6131,61,6192,0,0,,,,;EL2,HAM,FRA,6675,71,6756,0,0,,,,;L2,HAM,FRA,6675,71,,1,0,,,,|L0,,0,7,1,EU,5607,0;L1,1,1,,,X,6192,1;L2,1,0,14,1,EU,6756,0;EL0,,0,,,EU,5607,1;EL2,1,0,,,EU,6756,1|0||EL0+EL2+L0+L1+L2:stay:0|EL0+L0:none:0 L1:none:0 EL2:none:0 L2:none:0
Zufall schritte 2 500099|L0,BER,LHR,5269,113,,1,0,,,,;EL0,BER,LHR,5769,113,5882,0,0,,,,|L0,,0,0,1,X,5882,0;EL0,,0,,,X,5882,1|250||L0:needsNotice:0 EL0:none:0|EL0+L0:depends:250
Zufall schritte 2 500100|L0,BKK,LHR,5465,776,6241,0,0,,,,;L1,LHR,MUC,6472,112,6884,0,0,,,,;L2,MUC,JFK,6655,538,,1,0,,,,;EL2,MUC,JFK,6929,538,7467,0,0,,,,|L0,,0,,,EU,6241,1;L1,1,0,,,X,6884,1;L2,0,0,14,1,X,7467,0;EL2,0,0,,,X,7467,1|0||EL2+L0+L1+L2:booking:0|L0+L1:unclear:0 EL2+L2:advise:0
Zufall schritte 2 500101|EL0,FRA,LIS,4748,184,4932,0,0,,,,;L0,FRA,LIS,4748,184,,1,0,,,,|L0,,0,0,1,EU,4932,0;EL0,,0,,,EU,4932,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall schritte 2 500102|L0,HAM,FRA,4562,71,4663,0,0,,,,;L1,FRA,MAD,4763,149,,1,0,,,,;L2,MAD,BER,5254,182,,0,0,,,NL2,;EL1,FRA,MAD,5263,149,5422,0,0,,,,;NL2,MAD,BER,5598,182,5780,0,0,,,,|L0,,0,,,EU,4663,1;L1,0,0,14,1,EU,5422,0;L2,0,0,,,EU,5780,0;EL1,0,0,,,EU,5422,1;NL2,0,0,,,EU,5780,1|0||EL1+L0+L1+L2+NL2:stay:0|L0:none:0 L1:none:0 L2:none:0 EL1:none:0 NL2:none:0
Zufall schritte 2 500103|L0,MAD,FRA,5065,149,5214,0,0,,,,;L1,FRA,VIE,5880,87,6207,0,0,,,,;L2,VIE,MUC,6460,67,,1,0,,,,|L0,,0,,,EU,5214,1;L1,1,1,,,EU,6207,1;L2,1,0,7,0,X,,0|250||L0+L1+L2:stay:0|L0:none:0 L1+L2:depends:250
Zufall schritte 2 500104|L0,BKK,FRA,4407,732,5139,0,0,,,,;L1,FRA,MUC,5315,63,5878,0,0,,,,;L2,MUC,BKK,6352,716,,1,0,,,,;EL2,MUC,BKK,6502,716,7318,0,0,,,,|L0,,0,,,EU,5139,1;L1,0,0,,,X,5878,1;L2,0,1,14,1,EU,7318,0;EL2,0,1,,,EU,7318,1|250||EL2+L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:none:0 EL2:none:0
Zufall schritte 2 500105|L0,MUC,FRA,4718,63,5020,0,0,,,,;L1,FRA,LIS,4953,184,,0,0,,,NL1,;NL1,FRA,LIS,5409,184,5593,0,0,,,,|L0,,0,,,X,5020,1;L1,0,0,,,EU,5593,0;NL1,0,0,,,EU,5593,1|250||L0+L1+NL1:booking:0|L0:depends:250 L1:none:0 NL1:none:0
Zufall schritte 2 500106|L0,MAD,VIE,4427,178,,1,0,,,,;EL0,MAD,VIE,4577,178,4755,0,0,,,,;L1,VIE,JFK,4788,563,5356,0,0,,,,;L2,JFK,MAD,6573,483,7086,0,0,,,,|L0,,0,14,1,EU,4755,0;L1,0,0,,,EU,5356,1;L2,1,1,,,EU,7086,1;EL0,,0,,,EU,4755,1|0||EL0+L0+L1+L2:stay:0|L0:none:0 EL0:none:0 L1:none:0 L2:none:0
Zufall schritte 2 500107|L0,BKK,HRG,4463,582,,1,0,,,,;EL0,BKK,HRG,4963,582,5745,0,0,,,,;EL1,HRG,BKK,5949,582,6531,0,0,,,,;L1,HRG,BKK,5994,582,,1,0,,,,|L0,,0,7,1,X,5745,0;L1,1,1,14,1,EU,6531,0;EL0,,0,,,X,5745,1;EL1,1,1,,,EU,6531,1|0||EL0+L0:none:0 EL1+L1:none:0|EL0+L0:none:0 EL1+L1:none:0
Zufall schritte 2 500108|L0,VIE,HRG,5202,252,5954,0,0,,,,;EL1,HRG,HAM,6074,311,6485,0,0,,,,;L1,HRG,HAM,6074,311,,1,0,,,,|L0,,0,,,EU,5954,1;L1,0,1,14,1,EU,6485,0;EL1,0,1,,,EU,6485,1|400||EL1+L0+L1:stay:0|L0:depends:400 EL1:none:0 L1:none:0
Zufall schritte 2 500109|L0,MAD,FRA,5475,149,,1,0,,,,;L1,FRA,HAM,5712,71,,0,0,,,NL1,;EL0,MAD,FRA,5775,149,6024,0,0,,,,;NL1,FRA,HAM,6405,71,6576,0,0,,,,;L2,HAM,MAD,6984,176,7460,0,0,,,,|L0,,0,7,1,X,6024,0;L1,1,0,,,X,6576,0;L2,0,1,,,EU,7460,1;EL0,,0,,,X,6024,1;NL1,1,0,,,X,6576,1|800||EL0+L0+L1+L2+NL1:stay:0|EL0+L0+L1+NL1:depends:400 L2:depends:400
Zufall schritte 2 500110|L0,BER,JFK,5223,531,5994,0,0,,,,;L1,JFK,LIS,6171,455,6866,0,0,,,,;L2,LIS,BKK,7008,863,7891,0,0,,,,|L0,,0,,,EU,5994,1;L1,1,0,,,X,6866,1;L2,1,0,,,EU,7891,1|0||L0+L1+L2:stay:0|L0+L1+L2:none:0
Zufall schritte 2 500111|L0,BER,MAD,4490,182,4702,0,0,,,,|L0,,0,,,EU,4702,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500112|EL0,LIS,MAD,4680,79,4769,0,0,,,,;L0,LIS,MAD,4725,79,,1,0,,,,;L1,MAD,MUC,4882,155,5217,0,0,,,,;L2,MUC,LIS,5357,192,5549,0,0,,,,|L0,,0,0,1,EU,4769,0;L1,1,0,,,X,5217,1;L2,0,1,,,X,5549,1;EL0,,0,,,EU,4769,1|200||EL0+L0+L1+L2:stay:0|EL0+L0+L1:advise:0 L2:none:0
Zufall schritte 2 500113|L0,LHR,MAD,5096,135,,1,0,,,,;EL0,LHR,MAD,5396,135,5531,0,0,,,,|L0,,0,14,1,X,5531,0;EL0,,0,,,X,5531,1|0||L0:carrier:0 EL0:none:0|L0:uk:0 EL0:none:0
Zufall schritte 2 500114|EL0,ORD,IST,4996,715,5711,0,0,,,,;L0,ORD,IST,5086,715,,1,0,,,,;L1,IST,VIE,6477,134,,1,0,,,,;L2,VIE,ORD,6757,622,,0,0,,,NL2,;EL1,IST,VIE,6977,134,7311,0,0,,,,;NL2,VIE,ORD,7688,622,8310,0,0,,,,|L0,,0,14,1,X,5711,0;L1,1,1,0,1,EU,7311,0;L2,0,0,,,EU,8310,0;EL0,,0,,,X,5711,1;EL1,1,1,,,EU,7311,1;NL2,0,0,,,EU,8310,1|250||EL0+EL1+L0+L1+L2+NL2:stay:0|EL0+L0:none:0 EL1+L1:depends:250 L2:none:0 NL2:none:0
Zufall schritte 2 500115|L0,FRA,LIS,4723,184,5077,0,0,,,,|L0,,0,,,EU,5077,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500116|L0,MUC,LIS,4615,192,,1,0,,,,;EL0,MUC,LIS,4675,192,4867,0,0,,,,;L1,LIS,MUC,5876,192,,1,0,,,,;EL1,LIS,MUC,5936,192,6328,0,0,,,,|L0,,0,14,1,EU,4867,0;L1,0,1,14,1,X,6328,0;EL0,,0,,,EU,4867,1;EL1,0,1,,,X,6328,1|400||EL0+L0:needsNotice:0 EL1+L1:needsNotice:0|L0:none:0 EL0:none:0 L1:none:0 EL1:depends:400
Zufall schritte 2 500117|L0,MUC,HAM,4858,86,4944,0,0,,,,;L1,HAM,MAD,5071,176,,1,0,,,,;EL1,HAM,MAD,5571,176,5757,0,0,,,,;L2,MAD,MUC,6116,155,6511,0,0,,,,|L0,,0,,,EU,4944,1;L1,0,0,14,1,X,5757,0;L2,0,1,,,EU,6511,1;EL1,0,0,,,X,5757,1|250||EL1+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL1:none:0 L2:depends:250
Zufall schritte 2 500118|L0,LIS,BKK,4870,863,5763,0,0,,,,|L0,,0,,,EU,5763,1|0||L0:none:0|L0:none:0
Zufall schritte 2 500119|EL0,ORD,VIE,4599,622,5421,0,0,,,,;L0,ORD,VIE,4599,622,,1,0,,,,;L1,VIE,HAM,5485,99,5684,0,0,,,,|L0,,0,14,1,EU,5421,0;L1,1,0,,,EU,5684,1;EL0,,0,,,EU,5421,1|0||EL0+L0+L1:stay:0|EL0+L1:advise:0 L0:none:0
Zufall schritte 2 500120|L0,FRA,BER,4981,73,5154,0,0,,,,;L1,BER,MUC,5192,75,5767,0,0,,,,;L2,MUC,FRA,5811,63,5874,0,0,,,,|L0,,0,,,EU,5154,1;L1,1,0,,,X,5767,1;L2,1,1,,,EU,5874,1|250||L0+L1+L2:stay:0|L0+L1:depends:250 L2:none:0
Zufall schritte 2 500121|L0,HAM,VIE,5466,99,5565,0,0,,,,;L1,VIE,MAD,5992,178,6410,0,0,,,,;L2,MAD,FRA,6938,149,7117,0,0,,,,;L3,FRA,HAM,7297,71,7388,0,0,,,,|L0,,0,,,X,5565,1;L1,1,0,,,X,6410,1;L2,1,1,,,X,7117,1;L3,1,0,,,X,7388,1|400||L0+L1+L2+L3:stay:0|L0+L1:depends:400 L2:none:0 L3:none:0
Zufall schritte 2 500122|L0,HAM,IST,5322,190,5752,0,0,,,,;L1,IST,MUC,6790,159,,1,0,,,,;EL1,IST,MUC,7290,159,7449,0,0,,,,;L2,MUC,HAM,7330,86,,0,0,,,NL2,;NL2,MUC,HAM,7762,86,7948,0,0,,,,|L0,,0,,,X,5752,1;L1,1,1,7,1,EU,7449,0;L2,1,0,,,EU,7948,0;EL1,1,1,,,EU,7449,1;NL2,1,0,,,EU,7948,1|800||EL1+L0+L1+L2+NL2:stay:0|L0:depends:400 EL1+L1+L2+NL2:depends:400
Zufall schritte 2 500123|L0,HAM,MUC,5131,86,5717,0,0,,,,;L1,MUC,HAM,6395,86,6651,0,0,,,,|L0,,0,,,X,5717,1;L1,1,1,,,EU,6651,1|250||L0:depends:250 L1:none:0|L0:depends:250 L1:none:0
Zufall schritte 2 500124|L0,JFK,ORD,5160,131,5296,0,0,,,,;L1,ORD,MAD,5645,558,6233,0,0,,,,;EL2,MAD,LIS,6676,79,6765,0,0,,,,;L2,MAD,LIS,6721,79,,1,0,,,,;L3,LIS,FRA,7000,184,7184,0,0,,,,|L0,,0,,,EU,5296,1;L1,0,0,,,X,6233,1;L2,0,0,0,1,EU,6765,0;L3,0,0,,,X,7184,1;EL2,0,0,,,EU,6765,1|0||EL2+L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0 L3:none:0
Zufall schritte 2 500125|L0,MAD,MUC,4445,155,4620,0,0,,,,;L1,MUC,VIE,5437,67,5674,0,0,,,,;L2,VIE,MAD,5642,178,,0,0,,,NL2,;NL2,VIE,MAD,5804,178,5982,0,0,,,,|L0,,0,,,EU,4620,1;L1,1,1,,,EU,5674,1;L2,0,0,,,X,5982,0;NL2,0,0,,,X,5982,1|0||L0:none:0 L1:none:0 L2:none:0 NL2:none:0|L0:none:0 L1:none:0 L2:none:0 NL2:none:0
Zufall schritte 2 500126|L0,DXB,BKK,5000,417,5657,0,0,,,,;L1,BKK,VIE,5737,690,6457,0,0,,,,|L0,,0,,,X,5657,1;L1,1,0,,,X,6457,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall schritte 2 500127|L0,HRG,MUC,5523,272,6034,0,0,,,,;L1,MUC,HRG,6582,272,7093,0,0,,,,|L0,,0,,,EU,6034,1;L1,0,1,,,EU,7093,1|800||L0:carrier:0 L1:depends:400|L0:depends:400 L1:depends:400
Zufall schritte 2 500128|L0,VIE,MUC,5284,67,5590,0,0,,,,;L1,MUC,MAD,5702,155,,1,0,,,,;EL1,MUC,MAD,5852,155,6007,0,0,,,,;L2,MAD,BER,5959,182,,0,0,,,NL2,;NL2,MAD,BER,6262,182,6444,0,0,,,,;L3,BER,FRA,6364,73,,0,0,,,NL3,;NL3,BER,FRA,6692,73,6775,0,0,,,,|L0,,0,,,EU,5590,1;L1,0,0,14,1,X,6007,0;L2,0,0,,,EU,6444,0;L3,0,0,,,EU,6775,0;EL1,0,0,,,X,6007,1;NL2,0,0,,,EU,6444,1;NL3,0,0,,,EU,6775,1|250||EL1+L0+L1+L2+L3+NL2+NL3:stay:0|L0:depends:250 L1:none:0 EL1:none:0 L2:none:0 NL2:none:0 L3:none:0 NL3:none:0
Zufall schritte 2 500129|L0,MAD,BER,4411,182,4623,0,0,,,,;L1,BER,HAM,4734,61,4795,0,0,,,,;L2,HAM,MUC,4909,86,,1,0,,,,;EL2,HAM,MUC,5209,86,5305,0,0,,,,|L0,,0,,,X,4623,1;L1,0,0,,,X,4795,1;L2,0,0,14,1,EU,5305,0;EL2,0,0,,,EU,5305,1|0||EL2+L0+L1+L2:booking:0|L0:none:0 L1:none:0 L2:none:0 EL2:none:0
Zufall schritte 2 500130|L0,BKK,FRA,4326,732,5558,0,0,,,,;L1,FRA,BKK,5441,732,,1,0,,,,;EL1,FRA,BKK,5603,732,6345,0,0,,,,|L0,,0,,,EU,5558,1;L1,1,1,0,1,X,6345,0;EL1,1,1,,,X,6345,1|900||L0:carrier:0 EL1+L1:advise:0|L0:depends:600 EL1+L1:advise:0
Zufall weg 2 500001|L0,FRA,BKK,5357,732,6328,0,0,,,,;L1,BKK,HRG,7192,582,,1,0,,,,;EL1,BKK,HRG,7492,582,8274,0,0,,,,|L0,,0,,,EU,6328,1;L1,1,1,0,1,X,8274,0;EL1,1,1,,,X,8274,1|300||EL1+L0+L1:stay:0|L0:depends:300 EL1+L1:none:0
Zufall weg 2 500002|L0,HAM,ORD,4726,565,5791,0,0,,,,;EL1,ORD,LHR,6122,528,6660,0,0,,,,;L1,ORD,LHR,6167,528,,1,0,,,,;L2,LHR,HAM,6998,97,7095,0,0,,,,|L0,,0,,,EU,5791,1;L1,0,1,14,1,EU,6660,0;L2,0,0,,,EU,7095,1;EL1,0,1,,,EU,6660,1|600||EL1+L0+L1+L2:stay:0|L0:depends:600 EL1+L1:uk:0 L2:none:0
Zufall weg 2 500003|L0,LIS,FRA,4514,184,4698,0,0,,,,;L1,FRA,VIE,5979,87,6366,0,0,,,,;L2,VIE,LIS,6655,217,,1,0,,,,;EL2,VIE,LIS,7155,217,7572,0,0,,,,|L0,,0,,,EU,4698,1;L1,1,1,,,EU,6366,1;L2,1,0,0,1,X,7572,0;EL2,1,0,,,X,7572,1|400||EL2+L0+L1+L2:stay:0|L0:none:0 EL2+L1+L2:depends:400
Zufall weg 2 500004|L0,FRA,LIS,5153,184,,1,0,,,,;EL0,FRA,LIS,5213,184,5397,0,0,,,,;L1,LIS,HRG,5417,360,,0,0,,,,;L2,HRG,IST,5850,165,,0,0,,,,|L0,,0,7,1,EU,5397,0;L1,1,0,,,X,6282,0;L2,0,0,,,EU,6734,0;EL0,,0,,,EU,5397,1;NL1,1,0,,,X,6282,1;NL2,0,0,,,EU,6734,1|400||EL0+L0+L1+L2:booking:0|EL0+L0+L1:depends:400 L2:none:0
Zufall weg 2 500005|L0,LIS,VIE,5203,217,5440,0,0,,,,;L1,VIE,BER,5577,80,5687,0,0,,,,;L2,BER,LIS,6768,217,7225,0,0,,,,|L0,,0,,,X,5440,1;L1,1,0,,,X,5687,1;L2,1,1,,,EU,7225,1|400||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:depends:400
Zufall weg 2 500006|L0,BER,MUC,4861,75,4966,0,0,,,,;L1,MUC,BER,6224,75,6799,0,0,,,,|L0,,0,,,EU,4966,1;L1,1,1,,,X,6799,1|250||L0:none:0 L1:depends:250|L0:none:0 L1:depends:250
Zufall weg 2 500007|EL0,LIS,HRG,5480,360,5850,0,0,,,,;L0,LIS,HRG,5525,360,,1,0,,,,|L0,,0,7,1,X,5850,0;EL0,,0,,,X,5850,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall weg 2 500008|L0,HAM,VIE,5585,99,5884,0,0,,,,;L1,VIE,MUC,5828,67,,0,0,,,,|L0,,0,,,EU,5884,1;L1,1,0,,,EU,6150,0;NL1,1,0,,,EU,6150,1|250||L0+L1:booking:0|L0+L1:depends:250
Zufall weg 2 500009|L0,IST,MAD,5639,247,5986,0,0,,,,|L0,,0,,,X,5986,1|0||L0:none:0|L0:none:0
Zufall weg 2 500010|L0,HAM,JFK,4630,510,,1,0,,,,;EL0,HAM,JFK,4930,510,5540,0,0,,,,;L1,JFK,FRA,5268,516,,0,0,,,,;L2,FRA,LHR,6361,90,6690,0,0,,,,;L3,LHR,HAM,7705,97,7822,0,0,,,,|L0,,0,0,1,X,5540,0;L1,1,0,,,EU,6291,0;L2,0,0,,,EU,6690,1;L3,0,1,,,EU,7822,1;EL0,,0,,,X,5540,1;NL1,1,0,,,EU,6291,1|500||L0+L1+L2+L3:stay:0 EL0:none:0|EL0+L0+L1:depends:250 L2:depends:250 L3:none:0
Zufall weg 2 500011|L0,MUC,HAM,5176,86,5562,0,0,,,,;L1,HAM,VIE,5490,99,,1,0,,,EL1,;EL1,HAM,VIE,5607,99,5716,0,0,,,,;L2,VIE,BER,6824,80,6909,0,0,,,,;L3,BER,MUC,7004,75,7079,0,0,,,,|L0,,0,,,X,5562,1;L1,1,0,7,1,EU,5716,0;L2,1,1,,,X,6909,1;L3,1,0,,,EU,7079,1;EL1,1,0,,,EU,5716,1|0||EL1+L0+L1+L2+L3:stay:0|EL1+L0+L1:none:0 L2:none:0 L3:none:0
Zufall weg 2 500012|L0,LHR,LIS,4560,160,5220,0,0,,,,;L1,LIS,BER,4859,217,,0,0,,,,;L2,BER,LHR,6189,113,,1,0,,,,;EL2,BER,LHR,6339,113,6652,0,0,,,,|L0,,0,,,EU,5220,1;L1,1,0,,,X,5948,0;L2,0,1,7,1,EU,6652,0;NL1,1,0,,,X,5948,1;EL2,0,1,,,EU,6652,1|500||EL2+L0+L1+L2:stay:0|L0+L1:depends:250 EL2+L2:depends:250
Zufall weg 2 500013|EL0,FRA,HRG,5323,295,5718,0,0,,,,;L0,FRA,HRG,5413,295,,1,0,,,,;EL1,HRG,FRA,6944,295,7239,0,0,,,,;L1,HRG,FRA,6989,295,,1,0,,,,|L0,,0,14,1,X,5718,0;L1,1,1,14,1,EU,7239,0;EL0,,0,,,X,5718,1;EL1,1,1,,,EU,7239,1|0||EL0+L0:needsNotice:0 EL1+L1:carrier:0|EL0:none:0 L0:none:0 EL1:none:0 L1:none:0
Zufall weg 2 500014|L0,ORD,VIE,4999,622,5791,0,0,,,,|L0,,0,,,EU,5791,1|0||L0:none:0|L0:none:0
Zufall weg 2 500015|L0,ORD,LHR,5037,528,5865,0,0,,,,;L1,LHR,VIE,5800,138,,1,0,,,,;EL1,LHR,VIE,5950,138,6088,0,0,,,,;L2,VIE,MUC,6165,67,6237,0,0,,,,|L0,,0,,,X,5865,1;L1,0,0,7,1,EU,6088,0;L2,1,0,,,EU,6237,1;EL1,0,0,,,EU,6088,1|0||EL1+L0+L1+L2:booking:0|L0:uk:0 EL1+L1+L2:advise:0
Zufall weg 2 500016|L0,LHR,MUC,5173,112,5290,0,0,,,,;EL1,MUC,DXB,5472,391,5963,0,0,,,,;L1,MUC,DXB,5472,391,,1,0,,,,;L2,DXB,VIE,6083,364,6452,0,0,,,,;L3,VIE,IST,7078,134,7412,0,0,,,,|L0,,0,,,EU,5290,1;L1,1,0,0,1,EU,5963,0;L2,1,0,,,EU,6452,1;L3,1,1,,,EU,7412,1;EL1,1,0,,,EU,5963,1|250||EL1+L0+L1+L2+L3:stay:0|EL1+L0+L1+L2:none:0 L3:depends:250
Zufall weg 2 500017|L0,LIS,HAM,4940,209,5149,0,0,,,,;L1,HAM,FRA,5302,71,,1,0,,,,;EL1,HAM,FRA,5802,71,5973,0,0,,,,;L2,FRA,LIS,6119,184,6603,0,0,,,,|L0,,0,,,X,5149,1;L1,1,0,0,1,X,5973,0;L2,1,1,,,X,6603,1;EL1,1,0,,,X,5973,1|800||EL1+L0+L1+L2:stay:0|EL1+L0+L1:depends:400 L2:depends:400
Zufall weg 2 500018|L0,MUC,BER,5701,75,,1,0,,,,;EL0,MUC,BER,5851,75,5926,0,0,,,,;L1,BER,HAM,5966,61,,1,0,,,,;EL1,BER,HAM,5971,61,6042,0,0,,,,;L2,HAM,MUC,7001,86,7107,0,0,,,,|L0,,0,7,1,EU,5926,0;L1,1,0,14,1,X,6042,0;L2,1,1,,,EU,7107,1;EL0,,0,,,EU,5926,1;EL1,1,0,,,X,6042,1|0||EL0+EL1+L0+L1+L2:stay:0|EL0+EL1+L0:advise:0 L1:none:0 L2:none:0
Zufall weg 2 500019|L0,LHR,MAD,5575,135,5710,0,0,,,,;EL1,MAD,DXB,6216,474,6790,0,0,,,,;L1,MAD,DXB,6216,474,,1,0,,,,;L2,DXB,LHR,6784,462,,1,0,,,,;EL2,DXB,LHR,6844,462,7306,0,0,,,,|L0,,0,,,X,5710,1;L1,1,1,14,1,EU,6790,0;L2,1,0,7,1,EU,7306,0;EL1,1,1,,,EU,6790,1;EL2,1,0,,,EU,7306,1|0||EL1+EL2+L0+L1+L2:stay:0|L0:none:0 EL1+EL2+L2:advise:0 L1:none:0
Zufall weg 2 500020|L0,MAD,IST,5066,247,5552,0,0,,,,;L1,IST,MAD,5679,247,6166,0,0,,,,|L0,,0,,,X,5552,1;L1,1,1,,,X,6166,1|400||L0:depends:400 L1:carrier:0|L0:depends:400 L1:none:0
Zufall weg 2 500021|L0,LIS,MAD,4529,79,4638,0,0,,,,;EL1,MAD,FRA,5258,149,5607,0,0,,,,;L1,MAD,FRA,5348,149,,1,0,,,,;L2,FRA,LIS,5722,184,5911,0,0,,,,|L0,,0,,,EU,4638,1;L1,0,1,14,1,EU,5607,0;L2,0,0,,,X,5911,1;EL1,0,1,,,EU,5607,1|250||EL1+L0+L1+L2:stay:0|L0:none:0 EL1:depends:250 L1:none:0 L2:none:0
Zufall weg 2 500022|L0,VIE,BER,4613,80,,1,0,,,,;EL0,VIE,BER,4673,80,4953,0,0,,,,|L0,,0,14,1,EU,4953,0;EL0,,0,,,EU,4953,1|250||L0:needsNotice:0 EL0:needsReroute:0|L0:none:0 EL0:depends:250
Zufall weg 2 500023|L0,BKK,FRA,5589,732,6521,0,0,,,,;L1,FRA,HRG,6692,295,,1,0,,,,;EL1,FRA,HRG,6752,295,7047,0,0,,,,|L0,,0,,,EU,6521,1;L1,1,0,7,1,EU,7047,0;EL1,1,0,,,EU,7047,1|0||EL1+L0+L1:stay:0|EL1+L0+L1:unclear:0
Zufall weg 2 500024|L0,MAD,ORD,4485,558,,1,0,,,,;EL0,MAD,ORD,4635,558,5203,0,0,,,,;EL1,ORD,MAD,5804,558,6362,0,0,,,,;L1,ORD,MAD,5804,558,,1,0,,,,|L0,,0,0,1,X,5203,0;L1,1,1,0,1,EU,6362,0;EL0,,0,,,X,5203,1;EL1,1,1,,,EU,6362,1|300||EL0+L0:needsNotice:0 EL1+L1:carrier:0|EL0+L0:depends:300 EL1+L1:none:0
Zufall weg 2 500025|L0,VIE,BER,4874,80,5254,0,0,,,,;EL1,BER,MAD,5727,182,6009,0,0,,,,;L1,BER,MAD,5727,182,,1,0,,,,|L0,,0,,,EU,5254,1;L1,1,1,0,1,EU,6009,0;EL1,1,1,,,EU,6009,1|250||EL1+L0+L1:stay:0|L0:depends:250 EL1+L1:none:0
Zufall weg 2 500026|L0,VIE,BER,5577,80,5896,0,0,,,,;L1,BER,MUC,5796,75,,0,0,,,,|L0,,0,,,EU,5896,1;L1,1,0,,,EU,6450,0;NL1,1,0,,,EU,6450,1|250||L0+L1:booking:0|L0+L1:depends:250
Zufall weg 2 500027|EL0,BER,HAM,4356,61,4417,0,0,,,,;L0,BER,HAM,4356,61,,1,0,,,,|L0,,0,14,1,X,4417,0;EL0,,0,,,X,4417,1|0||EL0:none:0 L0:needsNotice:0|EL0:none:0 L0:none:0
Zufall weg 2 500028|L0,LHR,VIE,5098,138,5241,0,0,,,,;L1,VIE,BKK,5408,690,6278,0,0,,,,;L2,BKK,BER,6171,703,,0,0,,,,;L3,BER,FRA,6990,73,,0,0,,,,|L0,,0,,,X,5241,1;L1,1,0,,,X,6278,1;L2,1,0,,,EU,7073,0;L3,1,0,,,X,7501,0;NL2,1,0,,,EU,7073,1;NL3,1,0,,,X,7501,1|0||L0+L1+L2+L3:booking:0|L0+L1+L2+L3:uk:0
Zufall weg 2 500029|L0,LIS,FRA,5259,184,5448,0,0,,,,;L1,FRA,BER,5777,73,,1,0,,,,;EL1,FRA,BER,6077,73,6250,0,0,,,,;L2,BER,LIS,6404,217,,1,0,,,,;EL2,BER,LIS,6464,217,6881,0,0,,,,|L0,,0,,,EU,5448,1;L1,1,0,14,1,EU,6250,0;L2,1,1,0,1,EU,6881,0;EL1,1,0,,,EU,6250,1;EL2,1,1,,,EU,6881,1|400||EL1+EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL1:none:0 EL2+L2:advise:0
Zufall weg 2 500030|L0,IST,MAD,4751,247,5168,0,0,,,,;L1,MAD,VIE,5504,178,5922,0,0,,,,|L0,,0,,,EU,5168,1;L1,1,1,,,X,5922,1|400||L0+L1:stay:0|L0:none:0 L1:depends:400
Zufall weg 2 500031|L0,VIE,MUC,5495,67,5762,0,0,,,,;L1,MUC,BER,5795,75,6040,0,0,,,,;L2,BER,HAM,5957,61,,0,0,,,,|L0,,0,,,X,5762,1;L1,1,0,,,EU,6040,1;L2,1,0,,,EU,6390,0;NL2,1,0,,,EU,6390,1|250||L0+L1+L2:booking:0|L0+L1+L2:depends:250
Zufall weg 2 500032|L0,VIE,IST,5092,134,,1,0,,,,;EL0,VIE,IST,5152,134,5486,0,0,,,,;L1,IST,VIE,5682,134,,1,0,,,,;EL1,IST,VIE,6182,134,6416,0,0,,,,|L0,,0,7,1,EU,5486,0;L1,1,1,0,1,EU,6416,0;EL0,,0,,,EU,5486,1;EL1,1,1,,,EU,6416,1|500||EL0+L0:needsNotice:0 EL1+L1:carrier:0|EL0+L0:depends:250 EL1+L1:depends:250
Zufall weg 2 500033|L0,LIS,HAM,4634,209,4843,0,0,,,,;L1,HAM,VIE,4940,99,5059,0,0,,,,;L2,VIE,MUC,5550,67,5856,0,0,,,,;L3,MUC,MAD,5851,155,,1,0,,,EL3,;EL3,MUC,MAD,5911,155,6076,0,0,,,,|L0,,0,,,EU,4843,1;L1,1,0,,,X,5059,1;L2,1,0,,,EU,5856,1;L3,1,0,14,1,EU,6076,0;EL3,1,0,,,EU,6076,1|0||EL3+L0+L1+L2+L3:stay:0|L0+L1+L2:advise:0 EL3+L3:none:0
Zufall weg 2 500034|L0,MUC,FRA,5062,63,5225,0,0,,,,|L0,,0,,,EU,5225,1|0||L0:none:0|L0:none:0
Zufall weg 2 500035|L0,FRA,MAD,4333,149,4722,0,0,,,,;L1,MAD,DXB,5453,474,5947,0,0,,,,;L2,DXB,FRA,6090,412,6702,0,0,,,,|L0,,0,,,X,4722,1;L1,1,1,,,X,5947,1;L2,0,0,,,EU,6702,1|550||L0+L1+L2:stay:0|L0:depends:250 L1:none:0 L2:depends:300
Zufall weg 2 500036|L0,MAD,HAM,5245,176,5591,0,0,,,,;L1,HAM,LIS,5835,209,6284,0,0,,,,|L0,,0,,,X,5591,1;L1,1,0,,,X,6284,1|250||L0+L1:stay:0|L0+L1:depends:250
Zufall weg 2 500037|L0,HRG,DXB,4801,206,5012,0,0,,,,;L1,DXB,IST,5404,272,5696,0,0,,,,;L2,IST,BKK,6531,617,7178,0,0,,,,;L3,BKK,HRG,7711,582,8593,0,0,,,,|L0,,0,,,EU,5012,1;L1,0,0,,,EU,5696,1;L2,0,1,,,X,7178,1;L3,0,0,,,X,8593,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall weg 2 500038|EL0,LHR,FRA,5674,90,5964,0,0,,,,;L0,LHR,FRA,5674,90,,1,0,,,,;L1,FRA,JFK,6020,516,6775,0,0,,,,;L2,JFK,DXB,6879,886,7765,0,0,,,,;L3,DXB,MAD,7977,474,8471,0,0,,,,|L0,,0,0,1,X,5964,0;L1,0,0,,,EU,6775,1;L2,0,0,,,EU,7765,1;L3,1,0,,,EU,8471,1;EL0,,0,,,X,5964,1|300||EL0+L0+L1+L2+L3:stay:0|EL0+L0:uk:0 L1:depends:300 L2:none:0 L3:none:0
Zufall weg 2 500039|L0,VIE,HAM,5295,99,5594,0,0,,,,;L1,HAM,LIS,5546,209,,1,0,,,,;EL1,HAM,LIS,6046,209,6455,0,0,,,,;L2,LIS,VIE,6566,217,6783,0,0,,,,|L0,,0,,,EU,5594,1;L1,1,0,14,1,EU,6455,0;L2,1,1,,,X,6783,1;EL1,1,0,,,EU,6455,1|400||EL1+L0+L1+L2:stay:0|EL1+L0:depends:400 L1:none:0 L2:none:0
Zufall weg 2 500040|L0,MUC,BER,5061,75,,1,0,,,,;EL0,MUC,BER,5361,75,5536,0,0,,,,;L1,BER,MAD,6015,182,6436,0,0,,,,|L0,,0,14,1,X,5536,0;L1,1,1,,,EU,6436,1;EL0,,0,,,X,5536,1|400||EL0+L0+L1:stay:0|L0:none:0 EL0:none:0 L1:depends:400
Zufall weg 2 500041|L0,LIS,BKK,5466,863,6629,0,0,,,,|L0,,0,,,X,6629,1|600||L0:depends:600|L0:depends:600
Zufall weg 2 500042|L0,MAD,BKK,5748,824,6772,0,0,,,,;L1,BKK,FRA,6773,732,,0,0,,,,;L2,FRA,JFK,8631,516,,1,0,,,,;EL2,FRA,JFK,8691,516,9307,0,0,,,,|L0,,0,,,EU,6772,1;L1,1,0,,,EU,7820,0;L2,0,1,14,1,EU,9307,0;NL1,1,0,,,EU,7820,1;EL2,0,1,,,EU,9307,1|250||EL2+L0+L1+L2:stay:0|L0+L1:depends:250 L2:none:0 EL2:none:0
Zufall weg 2 500043|L0,MUC,LHR,4325,112,,1,0,,,,;EL0,MUC,LHR,4385,112,4597,0,0,,,,;L1,LHR,MUC,4810,112,5162,0,0,,,,|L0,,0,7,1,X,4597,0;L1,0,1,,,EU,5162,1;EL0,,0,,,X,4597,1|250||EL0+L0:needsNotice:0 L1:carrier:0|EL0+L0:none:0 L1:depends:250
Zufall weg 2 500044|L0,DXB,LHR,5403,462,6104,0,0,,,,;L1,LHR,VIE,6096,138,,1,0,,,,;EL1,LHR,VIE,6596,138,6744,0,0,,,,|L0,,0,,,EU,6104,1;L1,1,0,7,1,EU,6744,0;EL1,1,0,,,EU,6744,1|600||EL1+L0+L1:booking:0|EL1+L0+L1:advise:0
Zufall weg 2 500045|L0,LIS,IST,5204,287,,1,0,,,,;EL0,LIS,IST,5354,287,5741,0,0,,,,|L0,,0,14,1,X,5741,0;EL0,,0,,,X,5741,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall weg 2 500046|EL0,LIS,MUC,4949,192,5141,0,0,,,,;L0,LIS,MUC,4994,192,,1,0,,,,;L1,MUC,LIS,5661,192,6353,0,0,,,,|L0,,0,0,1,EU,5141,0;L1,0,1,,,EU,6353,1;EL0,,0,,,EU,5141,1|400||EL0+L0:needsNotice:0 L1:depends:400|EL0+L0:none:0 L1:depends:400
Zufall weg 2 500047|EL0,BER,FRA,5443,73,5716,0,0,,,,;L0,BER,FRA,5533,73,,1,0,,,,;L1,FRA,IST,5754,181,,1,0,,,,;EL1,FRA,IST,5761,181,6042,0,0,,,,|L0,,0,7,1,EU,5716,0;L1,1,0,14,1,EU,6042,0;EL0,,0,,,EU,5716,1;EL1,1,0,,,EU,6042,1|0||EL0+EL1+L0+L1:booking:0|EL0+EL1+L0:advise:0 L1:none:0
Zufall weg 2 500048|L0,IST,DXB,5547,272,6319,0,0,,,,|L0,,0,,,EU,6319,1|0||L0:none:0|L0:none:0
Zufall weg 2 500049|L0,HAM,FRA,4739,71,,1,0,,,,;EL0,HAM,FRA,5239,71,5320,0,0,,,,;L1,FRA,LIS,5463,184,5647,0,0,,,,;L2,LIS,HAM,5799,209,6508,0,0,,,,|L0,,0,14,1,EU,5320,0;L1,0,1,,,EU,5647,1;L2,0,0,,,X,6508,1;EL0,,0,,,EU,5320,1|400||EL0+L0+L1+L2:stay:0|L0:none:0 EL0:none:0 L1:none:0 L2:depends:400
Zufall weg 2 500050|L0,HAM,MUC,4546,86,4932,0,0,,,,|L0,,0,,,EU,4932,1|250||L0:depends:250|L0:depends:250
Zufall weg 2 500051|L0,JFK,IST,5679,657,6636,0,0,,,,;L1,IST,MUC,6874,159,7333,0,0,,,,|L0,,0,,,EU,6636,1;L1,1,0,,,EU,7333,1|600||L0+L1:stay:0|L0+L1:depends:600
Zufall weg 2 500052|L0,JFK,DXB,5340,886,6726,0,0,,,,|L0,,0,,,EU,6726,1|0||L0:none:0|L0:none:0
Zufall weg 2 500053|L0,MAD,HAM,4639,176,5055,0,0,,,,;L1,HAM,BER,4983,61,,0,0,,,,;L2,BER,LIS,5949,217,6166,0,0,,,,;L3,LIS,MAD,6727,79,6811,0,0,,,,|L0,,0,,,EU,5055,1;L1,0,0,,,EU,5275,0;L2,0,1,,,EU,6166,1;L3,0,0,,,EU,6811,1;NL1,0,0,,,EU,5275,1|400||L0+L1+L2+L3:stay:0|L0:depends:400 L1:none:0 L2:none:0 L3:none:0
Zufall weg 2 500054|L0,DXB,MAD,4752,474,5726,0,0,,,,;L1,MAD,HAM,5375,176,,0,0,,,,|L0,,0,,,EU,5726,1;L1,1,0,,,EU,6338,0;NL1,1,0,,,EU,6338,1|600||L0+L1:booking:0|L0+L1:depends:600
Zufall weg 2 500055|L0,MUC,MAD,5594,155,5769,0,0,,,,;L1,MAD,LIS,5971,79,,1,0,,,,;EL1,MAD,LIS,6121,79,6200,0,0,,,,;L2,LIS,MUC,6860,192,,1,0,,,,;EL2,LIS,MUC,7360,192,7552,0,0,,,,|L0,,0,,,EU,5769,1;L1,1,0,0,1,X,6200,0;L2,0,1,0,1,X,7552,0;EL1,1,0,,,X,6200,1;EL2,0,1,,,X,7552,1|600||EL1+EL2+L0+L1+L2:stay:0|EL1+L0+L1:depends:200 EL2+L2:depends:400
Zufall weg 2 500056|L0,VIE,LHR,4619,138,4937,0,0,,,,;L1,LHR,FRA,5884,90,5974,0,0,,,,;L2,FRA,HRG,6264,295,6589,0,0,,,,;L3,HRG,VIE,6691,252,6943,0,0,,,,|L0,,0,,,EU,4937,1;L1,0,1,,,X,5974,1;L2,0,0,,,X,6589,1;L3,0,0,,,X,6943,1|250||L0+L1+L2+L3:stay:0|L0:depends:250 L1:none:0 L2:none:0 L3:none:0
Zufall weg 2 500057|L0,BER,MAD,4665,182,5047,0,0,,,,;L1,MAD,BER,5204,182,,1,0,,,,;EL1,MAD,BER,5354,182,5736,0,0,,,,|L0,,0,,,X,5047,1;L1,1,1,14,1,EU,5736,0;EL1,1,1,,,EU,5736,1|800||L0:depends:400 EL1+L1:needsNotice:0|L0:depends:400 L1:none:0 EL1:depends:400
Zufall weg 2 500058|L0,FRA,IST,4349,181,4630,0,0,,,,|L0,,0,,,X,4630,1|0||L0:none:0|L0:none:0
Zufall weg 2 500059|L0,LIS,MAD,5047,79,5156,0,0,,,,;EL1,MAD,LIS,5769,79,5858,0,0,,,,;L1,MAD,LIS,5814,79,,1,0,,,,|L0,,0,,,EU,5156,1;L1,0,1,14,1,X,5858,0;EL1,0,1,,,X,5858,1|0||L0:none:0 EL1+L1:needsNotice:0|L0:none:0 EL1:none:0 L1:none:0
Zufall weg 2 500060|L0,MAD,VIE,5492,178,5870,0,0,,,,|L0,,0,,,X,5870,1|400||L0:depends:400|L0:depends:400
Zufall weg 2 500061|L0,MAD,BER,5435,182,,1,0,,,,;EL0,MAD,BER,5495,182,5687,0,0,,,,|L0,,0,14,1,X,5687,0;EL0,,0,,,X,5687,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall weg 2 500062|L0,MUC,MAD,5479,155,,1,0,,,,;L1,MAD,HAM,5857,176,,0,0,,,,;EL0,MUC,MAD,5979,155,6144,0,0,,,,;L2,HAM,BKK,6518,719,,0,0,,,,|L0,,0,7,1,EU,6144,0;L1,1,0,,,X,6722,0;L2,1,1,,,X,7796,0;EL0,,0,,,EU,6144,1;NL1,1,0,,,X,6722,1;NL2,0,1,,,X,7796,1|250||L0+L1+L2:stay:0 EL0:none:0|EL0+L0+L1:depends:250 L2:none:0
Zufall weg 2 500063|L0,LIS,VIE,5153,217,5610,0,0,,,,|L0,,0,,,EU,5610,1|400||L0:depends:400|L0:depends:400
Zufall weg 2 500064|L0,FRA,VIE,5247,87,,1,0,,,,;EL0,FRA,VIE,5307,87,5594,0,0,,,,|L0,,0,14,1,EU,5594,0;EL0,,0,,,EU,5594,1|250||L0:needsNotice:0 EL0:needsReroute:0|L0:none:0 EL0:depends:250
Zufall weg 2 500065|L0,BER,VIE,5351,80,5431,0,0,,,,;L1,VIE,MUC,5648,67,5895,0,0,,,,;L2,MUC,FRA,6391,63,6693,0,0,,,,|L0,,0,,,X,5431,1;L1,0,0,,,EU,5895,1;L2,1,1,,,EU,6693,1|500||L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:depends:250
Zufall weg 2 500066|L0,MUC,LIS,4581,192,4803,0,0,,,,|L0,,0,,,X,4803,1|0||L0:none:0|L0:none:0
Zufall weg 2 500067|L0,HAM,LIS,4340,209,,1,0,,,,;EL0,HAM,LIS,4840,209,5049,0,0,,,,|L0,,0,7,1,X,5049,0;EL0,,0,,,X,5049,1|400||L0:needsNotice:0 EL0:none:0|EL0+L0:depends:400
Zufall weg 2 500068|L0,JFK,MAD,5336,483,,1,0,,,,;EL0,JFK,MAD,5486,483,6069,0,0,,,,;EL1,MAD,LHR,6335,135,6470,0,0,,,,;L1,MAD,LHR,6335,135,,1,0,,,,;L2,LHR,JFK,6700,466,7166,0,0,,,,|L0,,0,14,1,EU,6069,0;L1,1,1,7,1,X,6470,0;L2,1,0,,,EU,7166,1;EL0,,0,,,EU,6069,1;EL1,1,1,,,X,6470,1|0||EL0+EL1+L0+L1+L2:stay:0|L0:none:0 EL0:none:0 EL1+L1+L2:advise:0
Zufall weg 2 500069|L0,MAD,HAM,4597,176,,1,0,,,,;EL0,MAD,HAM,4897,176,5273,0,0,,,,;L1,HAM,LIS,5376,209,,1,0,,,,;EL1,HAM,LIS,5526,209,5735,0,0,,,,;L2,LIS,BER,5803,217,6020,0,0,,,,;L3,BER,MUC,6134,75,6214,0,0,,,,|L0,,0,14,1,X,5273,0;L1,1,1,14,1,EU,5735,0;L2,1,0,,,EU,6020,1;L3,0,0,,,X,6214,1;EL0,,0,,,X,5273,1;EL1,1,1,,,EU,5735,1|400||EL0+EL1+L0+L1+L2+L3:stay:0|L0:none:0 EL0:depends:400 L1:none:0 EL1+L2:none:0 L3:none:0
Zufall weg 2 500070|L0,DXB,BER,5410,394,6304,0,0,,,,;L1,BER,HRG,5896,291,,0,0,,,,;L2,HRG,DXB,7389,206,7595,0,0,,,,|L0,,0,,,EU,6304,1;L1,0,0,,,X,7016,0;L2,0,1,,,EU,7595,1;NL1,0,0,,,X,7016,1|600||L0+L1+L2:stay:0|L0:depends:600 L1:none:0 L2:none:0
Zufall weg 2 500071|L0,BKK,IST,4502,617,5358,0,0,,,,|L0,,0,,,X,5358,1|0||L0:none:0|L0:none:0
Zufall weg 2 500072|L0,BER,FRA,5557,73,,1,0,,,,;EL0,BER,FRA,5707,73,5790,0,0,,,,;L1,FRA,MUC,6085,63,,1,0,,,,;EL1,FRA,MUC,6385,63,6448,0,0,,,,|L0,,0,7,1,EU,5790,0;L1,0,0,14,1,X,6448,0;EL0,,0,,,EU,5790,1;EL1,0,0,,,X,6448,1|0||EL0+EL1+L0+L1:stay:0|EL0+L0:none:0 L1:none:0 EL1:none:0
Zufall weg 2 500073|L0,LHR,ORD,4556,528,5323,0,0,,,,;L1,ORD,LHR,5727,528,,1,0,,,,;EL1,ORD,LHR,6227,528,6765,0,0,,,,|L0,,0,,,X,5323,1;L1,1,1,14,1,EU,6765,0;EL1,1,1,,,EU,6765,1|0||L0:uk:0 EL1+L1:uk:0|L0:uk:0 EL1+L1:uk:0
Zufall weg 2 500074|EL0,ORD,DXB,4762,935,5707,0,0,,,,;L0,ORD,DXB,4852,935,,1,0,,,,|L0,,0,7,1,X,5707,0;EL0,,0,,,X,5707,1|0||EL0:none:0 L0:none:0|EL0:none:0 L0:none:0
Zufall weg 2 500075|EL0,LHR,HAM,4525,97,4622,0,0,,,,;L0,LHR,HAM,4525,97,,1,0,,,,;L1,HAM,JFK,5158,510,6168,0,0,,,,;L2,JFK,FRA,6800,516,7316,0,0,,,,|L0,,0,14,1,EU,4622,0;L1,1,0,,,EU,6168,1;L2,1,1,,,EU,7316,1;EL0,,0,,,EU,4622,1|0||EL0+L0+L1+L2:stay:0|EL0+L0+L1:uk:0 L2:none:0
Zufall weg 2 500076|L0,IST,DXB,5044,272,,1,0,,,,;L1,DXB,ORD,5407,935,,0,0,,,,;EL0,IST,DXB,5544,272,5816,0,0,,,,|L0,,0,14,1,X,5816,0;L1,1,0,,,X,7142,0;EL0,,0,,,X,5816,1;NL1,1,0,,,X,7142,1|0||L0:none:0 L1:none:0 EL0:none:0|L0:none:0 L1:none:0 EL0:none:0
Zufall weg 2 500077|L0,MUC,DXB,4655,391,5076,0,0,,,,;L1,DXB,BER,5221,394,5785,0,0,,,,;L2,BER,BKK,6132,703,6840,0,0,,,,;L3,BKK,MUC,7382,716,8098,0,0,,,,|L0,,0,,,EU,5076,1;L1,0,0,,,X,5785,1;L2,0,1,,,EU,6840,1;L3,1,0,,,EU,8098,1|0||L0:none:0 L1:none:0 L2:none:0 L3:none:0|L0:none:0 L1:none:0 L2:none:0 L3:none:0
Zufall weg 2 500078|L0,LHR,VIE,4774,138,,1,0,,,,;EL0,LHR,VIE,4924,138,5262,0,0,,,,;L1,VIE,LHR,5551,138,,1,0,,,,;EL1,VIE,LHR,5611,138,5949,0,0,,,,|L0,,0,14,1,EU,5262,0;L1,1,1,7,1,EU,5949,0;EL0,,0,,,EU,5262,1;EL1,1,1,,,EU,5949,1|500||EL0+L0:carrier:0 EL1+L1:needsNotice:0|L0:none:0 EL0:depends:250 EL1+L1:depends:250
Zufall weg 2 500079|L0,BER,MAD,4583,182,4865,0,0,,,,;L1,MAD,VIE,6013,178,6221,0,0,,,,|L0,,0,,,X,4865,1;L1,1,1,,,X,6221,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 2 500080|L0,HRG,VIE,5421,252,,1,0,,,,;EL0,HRG,VIE,5721,252,5973,0,0,,,,;L1,VIE,LIS,6752,217,7139,0,0,,,,|L0,,0,7,1,EU,5973,0;L1,1,1,,,EU,7139,1;EL0,,0,,,EU,5973,1|400||EL0+L0+L1:stay:0|EL0+L0:depends:400 L1:none:0
Zufall weg 2 500081|L0,FRA,MAD,4703,149,4857,0,0,,,,;L1,MAD,MUC,5410,155,5765,0,0,,,,;L2,MUC,HAM,5645,86,,1,0,,,,;EL2,MUC,HAM,5945,86,6031,0,0,,,,;L3,HAM,LIS,6060,209,6269,0,0,,,,|L0,,0,,,EU,4857,1;L1,1,1,,,EU,5765,1;L2,1,0,0,1,EU,6031,0;L3,1,0,,,EU,6269,1;EL2,1,0,,,EU,6031,1|0||EL2+L0+L1+L2+L3:stay:0|L0:none:0 EL2+L1+L2+L3:none:0
Zufall weg 2 500082|L0,FRA,MAD,4764,149,,1,0,,,,;EL0,FRA,MAD,5064,149,5223,0,0,,,,|L0,,0,14,1,EU,5223,0;EL0,,0,,,EU,5223,1|0||L0:needsNotice:0 EL0:none:0|L0:none:0 EL0:none:0
Zufall weg 2 500083|L0,LIS,VIE,5331,217,,1,0,,,,;EL0,LIS,VIE,5631,217,5848,0,0,,,,;L1,VIE,MUC,6525,67,,1,0,,,,;EL1,VIE,MUC,6675,67,6742,0,0,,,,;L2,MUC,LIS,6739,192,,0,0,,,,|L0,,0,7,1,EU,5848,0;L1,1,1,7,1,X,6742,0;L2,1,0,,,X,7178,0;EL0,,0,,,EU,5848,1;EL1,1,1,,,X,6742,1;NL2,1,0,,,X,7178,1|800||EL0+EL1+L0+L1+L2:stay:0|EL0+L0:depends:400 EL1+L1+L2:depends:400
Zufall weg 2 500084|L0,HRG,IST,5249,165,5654,0,0,,,,|L0,,0,,,EU,5654,1|0||L0:none:0|L0:none:0
Zufall weg 2 500085|L0,FRA,HAM,5460,71,,1,0,,,,;EL0,FRA,HAM,5960,71,6231,0,0,,,,;L1,HAM,LIS,6031,209,,0,0,,,,;L2,LIS,VIE,6407,217,,0,0,,,,|L0,,0,14,1,X,6231,0;L1,0,0,,,EU,6576,0;L2,0,0,,,X,6956,0;EL0,,0,,,X,6231,1;NL1,0,0,,,EU,6576,1;NL2,0,0,,,X,6956,1|250||EL0+L0+L1+L2:stay:0|L0:none:0 EL0:depends:250 L1:none:0 L2:none:0
Zufall weg 2 500086|L0,HAM,MUC,4825,86,5151,0,0,,,,;L1,MUC,LIS,5333,192,,1,0,,,,;EL1,MUC,LIS,5483,192,5775,0,0,,,,;L2,LIS,FRA,5936,184,6140,0,0,,,,|L0,,0,,,EU,5151,1;L1,1,0,14,1,EU,5775,0;L2,0,0,,,EU,6140,1;EL1,1,0,,,EU,5775,1|0||EL1+L0+L1+L2:stay:0|EL1+L0:none:0 L1:none:0 L2:none:0
Zufall weg 2 500087|L0,BKK,JFK,5554,1112,6666,0,0,,,,;L1,JFK,DXB,6757,886,7943,0,0,,,,;L2,DXB,HAM,7910,415,,1,0,,,EL2,;EL2,DXB,HAM,8060,415,8485,0,0,,,,|L0,,0,,,EU,6666,1;L1,0,0,,,EU,7943,1;L2,0,0,14,1,EU,8485,0;EL2,0,0,,,EU,8485,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL2+L2:advise:0
Zufall weg 2 500088|L0,ORD,MAD,5312,558,5890,0,0,,,,;L1,MAD,LIS,6415,79,6594,0,0,,,,;L2,LIS,ORD,7017,535,,1,0,,,,;EL2,LIS,ORD,7167,535,7712,0,0,,,,|L0,,0,,,EU,5890,1;L1,1,1,,,X,6594,1;L2,1,0,14,1,X,7712,0;EL2,1,0,,,X,7712,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:none:0 EL2:none:0
Zufall weg 2 500089|L0,MUC,FRA,5534,63,,1,0,,,,;EL0,MUC,FRA,5594,63,5667,0,0,,,,;EL1,FRA,HAM,6033,71,6104,0,0,,,,;L1,FRA,HAM,6123,71,,1,0,,,,;L2,HAM,MAD,6738,176,6914,0,0,,,,;L3,MAD,MUC,7024,155,7199,0,0,,,,|L0,,0,14,1,X,5667,0;L1,1,0,14,1,EU,6104,0;L2,1,1,,,EU,6914,1;L3,1,0,,,EU,7199,1;EL0,,0,,,X,5667,1;EL1,1,0,,,EU,6104,1|0||EL0+EL1+L0+L1+L2+L3:stay:0|L0:advise:0 EL0:none:0 EL1:none:0 L1:advise:0 L2:none:0 L3:none:0
Zufall weg 2 500090|L0,BER,MAD,5099,182,5781,0,0,,,,;L1,MAD,BER,6188,182,,1,0,,,,;EL1,MAD,BER,6248,182,6430,0,0,,,,|L0,,0,,,EU,5781,1;L1,1,1,14,1,EU,6430,0;EL1,1,1,,,EU,6430,1|400||L0:depends:400 EL1+L1:needsNotice:0|L0:depends:400 L1:none:0 EL1:none:0
Zufall weg 2 500091|L0,MAD,FRA,5365,149,5519,0,0,,,,;L1,FRA,MUC,5692,63,,1,0,,,,;EL1,FRA,MUC,5992,63,6255,0,0,,,,;L2,MUC,BER,6140,75,,1,0,,,,;EL2,MUC,BER,6300,75,6575,0,0,,,,|L0,,0,,,EU,5519,1;L1,0,0,0,1,EU,6255,0;L2,0,0,14,1,X,6575,0;EL1,0,0,,,EU,6255,1;EL2,0,0,,,X,6575,1|500||EL1+EL2+L0+L1+L2:stay:0|L0:none:0 EL1+L1:depends:250 EL2+L2:advise:0
Zufall weg 2 500092|L0,FRA,HAM,5167,71,,1,0,,,,;EL0,FRA,HAM,5317,71,5588,0,0,,,,;L1,HAM,FRA,5903,71,6004,0,0,,,,|L0,,0,14,1,EU,5588,0;L1,1,1,,,EU,6004,1;EL0,,0,,,EU,5588,1|250||EL0+L0:needsNotice:0 L1:none:0|L0:none:0 EL0:depends:250 L1:none:0
Zufall weg 2 500093|L0,ORD,BER,5153,586,5759,0,0,,,,;L1,BER,VIE,6717,80,,1,0,,,,;L2,VIE,IST,6966,134,,0,0,,,,;L3,IST,ORD,7197,715,,1,0,,,,;EL1,BER,VIE,7217,80,7397,0,0,,,,;EL3,IST,ORD,7831,715,8746,0,0,,,,|L0,,0,,,EU,5759,1;L1,0,1,7,1,X,7397,0;L2,1,0,,,EU,7786,0;L3,1,0,7,1,EU,8746,0;EL1,0,1,,,X,7397,1;NL2,1,0,,,EU,7786,1;EL3,1,0,,,EU,8746,1|600||EL3+L0+L1+L2+L3:stay:0 EL1:none:0|L0:none:0 EL3+L1+L2+L3:advise:0 EL1:none:0
Zufall weg 2 500094|L0,MUC,VIE,5627,67,5874,0,0,,,,;L1,VIE,LIS,5772,217,,1,0,,,,;EL1,VIE,LIS,5919,217,6236,0,0,,,,;L2,LIS,HAM,6220,209,,0,0,,,,|L0,,0,,,EU,5874,1;L1,0,0,7,1,EU,6236,0;L2,1,0,,,EU,6883,0;EL1,0,0,,,EU,6236,1;NL2,1,0,,,EU,6883,1|500||EL1+L0+L1+L2:booking:0|L0:depends:250 EL1+L1+L2:advise:0
Zufall weg 2 500095|L0,LIS,BER,5188,217,5410,0,0,,,,;L1,BER,FRA,5572,73,,1,0,,,,;EL1,BER,FRA,6072,73,6155,0,0,,,,;L2,FRA,VIE,6084,87,,0,0,,,,|L0,,0,,,X,5410,1;L1,0,0,14,1,EU,6155,0;L2,1,0,,,X,6582,0;EL1,0,0,,,EU,6155,1;NL2,1,0,,,X,6582,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL1:none:0 L2:none:0
Zufall weg 2 500096|L0,LIS,FRA,5259,184,5643,0,0,,,,;L1,FRA,MUC,5975,63,6277,0,0,,,,|L0,,0,,,EU,5643,1;L1,0,0,,,EU,6277,1|650||L0+L1:stay:0|L0:depends:400 L1:depends:250
Zufall weg 2 500097|L0,MUC,JFK,4730,538,5268,0,0,,,,;L1,JFK,BKK,6329,1112,7611,0,0,,,,;L2,BKK,MAD,7611,824,,1,0,,,,;EL2,BKK,MAD,7656,824,8680,0,0,,,,|L0,,0,,,EU,5268,1;L1,1,1,,,EU,7611,1;L2,1,0,14,1,X,8680,0;EL2,1,0,,,X,8680,1|0||EL2+L0+L1+L2:stay:0|L0:none:0 EL2+L1+L2:unclear:0
Zufall weg 2 500098|EL0,FRA,BER,5434,73,5607,0,0,,,,;L0,FRA,BER,5434,73,,1,0,,,,;L1,BER,HAM,6131,61,6192,0,0,,,,;EL2,HAM,FRA,6675,71,6756,0,0,,,,;L2,HAM,FRA,6675,71,,1,0,,,,|L0,,0,7,1,EU,5607,0;L1,1,1,,,X,6192,1;L2,1,0,14,1,EU,6756,0;EL0,,0,,,EU,5607,1;EL2,1,0,,,EU,6756,1|0||EL0+EL2+L0+L1+L2:stay:0|EL0+L0:none:0 L1:none:0 EL2:none:0 L2:none:0
Zufall weg 2 500099|L0,BER,LHR,5269,113,,1,0,,,,;EL0,BER,LHR,5769,113,5882,0,0,,,,|L0,,0,0,1,X,5882,0;EL0,,0,,,X,5882,1|250||L0:needsNotice:0 EL0:none:0|EL0+L0:depends:250
Zufall weg 2 500100|L0,BKK,LHR,5465,776,6241,0,0,,,,;L1,LHR,MUC,6472,112,6884,0,0,,,,;L2,MUC,JFK,6655,538,,1,0,,,,;EL2,MUC,JFK,6929,538,7467,0,0,,,,|L0,,0,,,EU,6241,1;L1,1,0,,,X,6884,1;L2,0,0,14,1,X,7467,0;EL2,0,0,,,X,7467,1|0||EL2+L0+L1+L2:booking:0|L0+L1:unclear:0 EL2+L2:advise:0
Zufall weg 2 500101|EL0,FRA,LIS,4748,184,4932,0,0,,,,;L0,FRA,LIS,4748,184,,1,0,,,,|L0,,0,0,1,EU,4932,0;EL0,,0,,,EU,4932,1|0||EL0:none:0 L0:needsNotice:0|EL0+L0:none:0
Zufall weg 2 500102|L0,HAM,FRA,4562,71,4663,0,0,,,,;L1,FRA,MAD,4763,149,,1,0,,,,;L2,MAD,BER,5254,182,,0,0,,,,;EL1,FRA,MAD,5263,149,5422,0,0,,,,|L0,,0,,,EU,4663,1;L1,0,0,14,1,EU,5422,0;L2,0,0,,,EU,5780,0;EL1,0,0,,,EU,5422,1;NL2,0,0,,,EU,5780,1|0||EL1+L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:none:0 EL1:none:0
Zufall weg 2 500103|L0,MAD,FRA,5065,149,5214,0,0,,,,;L1,FRA,VIE,5880,87,6207,0,0,,,,;L2,VIE,MUC,6460,67,,1,0,,,,|L0,,0,,,EU,5214,1;L1,1,1,,,EU,6207,1;L2,1,0,7,0,X,,0|250||L0+L1+L2:stay:0|L0:none:0 L1+L2:depends:250
Zufall weg 2 500104|L0,BKK,FRA,4407,732,5139,0,0,,,,;L1,FRA,MUC,5315,63,5878,0,0,,,,;L2,MUC,BKK,6352,716,,1,0,,,,;EL2,MUC,BKK,6502,716,7318,0,0,,,,|L0,,0,,,EU,5139,1;L1,0,0,,,X,5878,1;L2,0,1,14,1,EU,7318,0;EL2,0,1,,,EU,7318,1|250||EL2+L0+L1+L2:stay:0|L0:none:0 L1:depends:250 L2:none:0 EL2:none:0
Zufall weg 2 500105|L0,MUC,FRA,4718,63,5020,0,0,,,,;L1,FRA,LIS,4953,184,,0,0,,,,|L0,,0,,,X,5020,1;L1,0,0,,,EU,5593,0;NL1,0,0,,,EU,5593,1|250||L0+L1:booking:0|L0:depends:250 L1:none:0
Zufall weg 2 500106|L0,MAD,VIE,4427,178,,1,0,,,,;EL0,MAD,VIE,4577,178,4755,0,0,,,,;L1,VIE,JFK,4788,563,5356,0,0,,,,;L2,JFK,MAD,6573,483,7086,0,0,,,,|L0,,0,14,1,EU,4755,0;L1,0,0,,,EU,5356,1;L2,1,1,,,EU,7086,1;EL0,,0,,,EU,4755,1|0||EL0+L0+L1+L2:stay:0|L0:none:0 EL0:none:0 L1:none:0 L2:none:0
Zufall weg 2 500107|L0,BKK,HRG,4463,582,,1,0,,,,;EL0,BKK,HRG,4963,582,5745,0,0,,,,;EL1,HRG,BKK,5949,582,6531,0,0,,,,;L1,HRG,BKK,5994,582,,1,0,,,,|L0,,0,7,1,X,5745,0;L1,1,1,14,1,EU,6531,0;EL0,,0,,,X,5745,1;EL1,1,1,,,EU,6531,1|0||EL0+L0:none:0 EL1+L1:none:0|EL0+L0:none:0 EL1+L1:none:0
Zufall weg 2 500108|L0,VIE,HRG,5202,252,5954,0,0,,,,;EL1,HRG,HAM,6074,311,6485,0,0,,,,;L1,HRG,HAM,6074,311,,1,0,,,,|L0,,0,,,EU,5954,1;L1,0,1,14,1,EU,6485,0;EL1,0,1,,,EU,6485,1|400||EL1+L0+L1:stay:0|L0:depends:400 EL1:none:0 L1:none:0
Zufall weg 2 500109|L0,MAD,FRA,5475,149,,1,0,,,,;L1,FRA,HAM,5712,71,,0,0,,,,;EL0,MAD,FRA,5775,149,6024,0,0,,,,;L2,HAM,MAD,6984,176,7460,0,0,,,,|L0,,0,7,1,X,6024,0;L1,1,0,,,X,6576,0;L2,0,1,,,EU,7460,1;EL0,,0,,,X,6024,1;NL1,1,0,,,X,6576,1|800||L0+L1+L2:stay:0 EL0:none:0|EL0+L0+L1:depends:400 L2:depends:400
Zufall weg 2 500110|L0,BER,JFK,5223,531,5994,0,0,,,,;L1,JFK,LIS,6171,455,6866,0,0,,,,;L2,LIS,BKK,7008,863,7891,0,0,,,,|L0,,0,,,EU,5994,1;L1,1,0,,,X,6866,1;L2,1,0,,,EU,7891,1|0||L0+L1+L2:stay:0|L0+L1+L2:none:0
Zufall weg 2 500111|L0,BER,MAD,4490,182,4702,0,0,,,,|L0,,0,,,EU,4702,1|0||L0:none:0|L0:none:0
Zufall weg 2 500112|EL0,LIS,MAD,4680,79,4769,0,0,,,,;L0,LIS,MAD,4725,79,,1,0,,,,;L1,MAD,MUC,4882,155,5217,0,0,,,,;L2,MUC,LIS,5357,192,5549,0,0,,,,|L0,,0,0,1,EU,4769,0;L1,1,0,,,X,5217,1;L2,0,1,,,X,5549,1;EL0,,0,,,EU,4769,1|200||EL0+L0+L1+L2:stay:0|EL0+L0+L1:advise:0 L2:none:0
Zufall weg 2 500113|L0,LHR,MAD,5096,135,,1,0,,,,;EL0,LHR,MAD,5396,135,5531,0,0,,,,|L0,,0,14,1,X,5531,0;EL0,,0,,,X,5531,1|0||L0:carrier:0 EL0:none:0|L0:uk:0 EL0:none:0
Zufall weg 2 500114|EL0,ORD,IST,4996,715,5711,0,0,,,,;L0,ORD,IST,5086,715,,1,0,,,,;L1,IST,VIE,6477,134,,1,0,,,,;L2,VIE,ORD,6757,622,,0,0,,,,;EL1,IST,VIE,6977,134,7311,0,0,,,,|L0,,0,14,1,X,5711,0;L1,1,1,0,1,EU,7311,0;L2,0,0,,,EU,8310,0;EL0,,0,,,X,5711,1;EL1,1,1,,,EU,7311,1;NL2,0,0,,,EU,8310,1|250||EL0+EL1+L0+L1+L2:stay:0|EL0+L0:none:0 EL1+L1:depends:250 L2:none:0
Zufall weg 2 500115|L0,FRA,LIS,4723,184,5077,0,0,,,,|L0,,0,,,EU,5077,1|0||L0:none:0|L0:none:0
Zufall weg 2 500116|L0,MUC,LIS,4615,192,,1,0,,,,;EL0,MUC,LIS,4675,192,4867,0,0,,,,;L1,LIS,MUC,5876,192,,1,0,,,,;EL1,LIS,MUC,5936,192,6328,0,0,,,,|L0,,0,14,1,EU,4867,0;L1,0,1,14,1,X,6328,0;EL0,,0,,,EU,4867,1;EL1,0,1,,,X,6328,1|400||EL0+L0:needsNotice:0 EL1+L1:needsNotice:0|L0:none:0 EL0:none:0 L1:none:0 EL1:depends:400
Zufall weg 2 500117|L0,MUC,HAM,4858,86,4944,0,0,,,,;L1,HAM,MAD,5071,176,,1,0,,,,;EL1,HAM,MAD,5571,176,5757,0,0,,,,;L2,MAD,MUC,6116,155,6511,0,0,,,,|L0,,0,,,EU,4944,1;L1,0,0,14,1,X,5757,0;L2,0,1,,,EU,6511,1;EL1,0,0,,,X,5757,1|250||EL1+L0+L1+L2:stay:0|L0:none:0 L1:none:0 EL1:none:0 L2:depends:250
Zufall weg 2 500118|L0,LIS,BKK,4870,863,5763,0,0,,,,|L0,,0,,,EU,5763,1|0||L0:none:0|L0:none:0
Zufall weg 2 500119|EL0,ORD,VIE,4599,622,5421,0,0,,,,;L0,ORD,VIE,4599,622,,1,0,,,,;L1,VIE,HAM,5485,99,5684,0,0,,,,|L0,,0,14,1,EU,5421,0;L1,1,0,,,EU,5684,1;EL0,,0,,,EU,5421,1|0||EL0+L0+L1:stay:0|EL0+L1:advise:0 L0:none:0
Zufall weg 2 500120|L0,FRA,BER,4981,73,5154,0,0,,,,;L1,BER,MUC,5192,75,5767,0,0,,,,;L2,MUC,FRA,5811,63,5874,0,0,,,,|L0,,0,,,EU,5154,1;L1,1,0,,,X,5767,1;L2,1,1,,,EU,5874,1|250||L0+L1+L2:stay:0|L0+L1:depends:250 L2:none:0
Zufall weg 2 500121|L0,HAM,VIE,5466,99,5565,0,0,,,,;L1,VIE,MAD,5992,178,6410,0,0,,,,;L2,MAD,FRA,6938,149,7117,0,0,,,,;L3,FRA,HAM,7297,71,7388,0,0,,,,|L0,,0,,,X,5565,1;L1,1,0,,,X,6410,1;L2,1,1,,,X,7117,1;L3,1,0,,,X,7388,1|400||L0+L1+L2+L3:stay:0|L0+L1:depends:400 L2:none:0 L3:none:0
Zufall weg 2 500122|L0,HAM,IST,5322,190,5752,0,0,,,,;L1,IST,MUC,6790,159,,1,0,,,,;EL1,IST,MUC,7290,159,7449,0,0,,,,;L2,MUC,HAM,7330,86,,0,0,,,,|L0,,0,,,X,5752,1;L1,1,1,7,1,EU,7449,0;L2,1,0,,,EU,7948,0;EL1,1,1,,,EU,7449,1;NL2,1,0,,,EU,7948,1|800||L0+L1+L2:stay:0 EL1:none:0|L0:depends:400 EL1+L1+L2:depends:400
Zufall weg 2 500123|L0,HAM,MUC,5131,86,5717,0,0,,,,;L1,MUC,HAM,6395,86,6651,0,0,,,,|L0,,0,,,X,5717,1;L1,1,1,,,EU,6651,1|250||L0:depends:250 L1:none:0|L0:depends:250 L1:none:0
Zufall weg 2 500124|L0,JFK,ORD,5160,131,5296,0,0,,,,;L1,ORD,MAD,5645,558,6233,0,0,,,,;EL2,MAD,LIS,6676,79,6765,0,0,,,,;L2,MAD,LIS,6721,79,,1,0,,,,;L3,LIS,FRA,7000,184,7184,0,0,,,,|L0,,0,,,EU,5296,1;L1,0,0,,,X,6233,1;L2,0,0,0,1,EU,6765,0;L3,0,0,,,X,7184,1;EL2,0,0,,,EU,6765,1|0||EL2+L0+L1+L2+L3:stay:0|L0:none:0 L1:none:0 EL2+L2:none:0 L3:none:0
Zufall weg 2 500125|L0,MAD,MUC,4445,155,4620,0,0,,,,;L1,MUC,VIE,5437,67,5674,0,0,,,,;L2,VIE,MAD,5642,178,,0,0,,,,|L0,,0,,,EU,4620,1;L1,1,1,,,EU,5674,1;L2,0,0,,,X,5982,0;NL2,0,0,,,X,5982,1|0||L0+L1+L2:stay:0|L0:none:0 L1:none:0 L2:none:0
Zufall weg 2 500126|L0,DXB,BKK,5000,417,5657,0,0,,,,;L1,BKK,VIE,5737,690,6457,0,0,,,,|L0,,0,,,X,5657,1;L1,1,0,,,X,6457,1|0||L0:none:0 L1:none:0|L0:none:0 L1:none:0
Zufall weg 2 500127|L0,HRG,MUC,5523,272,6034,0,0,,,,;L1,MUC,HRG,6582,272,7093,0,0,,,,|L0,,0,,,EU,6034,1;L1,0,1,,,EU,7093,1|800||L0:carrier:0 L1:depends:400|L0:depends:400 L1:depends:400
Zufall weg 2 500128|L0,VIE,MUC,5284,67,5590,0,0,,,,;L1,MUC,MAD,5702,155,,1,0,,,,;EL1,MUC,MAD,5852,155,6007,0,0,,,,;L2,MAD,BER,5959,182,,0,0,,,,;L3,BER,FRA,6364,73,,0,0,,,,|L0,,0,,,EU,5590,1;L1,0,0,14,1,X,6007,0;L2,0,0,,,EU,6444,0;L3,0,0,,,EU,6775,0;EL1,0,0,,,X,6007,1;NL2,0,0,,,EU,6444,1;NL3,0,0,,,EU,6775,1|250||EL1+L0+L1+L2+L3:stay:0|L0:depends:250 L1:none:0 EL1:none:0 L2:none:0 L3:none:0
Zufall weg 2 500129|L0,MAD,BER,4411,182,4623,0,0,,,,;L1,BER,HAM,4734,61,4795,0,0,,,,;L2,HAM,MUC,4909,86,,1,0,,,,;EL2,HAM,MUC,5209,86,5305,0,0,,,,|L0,,0,,,X,4623,1;L1,0,0,,,X,4795,1;L2,0,0,14,1,EU,5305,0;EL2,0,0,,,EU,5305,1|0||EL2+L0+L1+L2:booking:0|L0:none:0 L1:none:0 L2:none:0 EL2:none:0
Zufall weg 2 500130|L0,BKK,FRA,4326,732,5558,0,0,,,,;L1,FRA,BKK,5441,732,,1,0,,,,;EL1,FRA,BKK,5603,732,6345,0,0,,,,|L0,,0,,,EU,5558,1;L1,1,1,0,1,X,6345,0;EL1,1,1,,,X,6345,1|900||L0:carrier:0 EL1+L1:advise:0|L0:depends:600 EL1+L1:advise:0
"""

    static let berichtigungen = """
7620,10,7680,7765,7715
7620,10,7680,7705,7715
7620,10,7620,7765,7715
7620,10,7560,7645,7715
7620,10,7560,7705,7715
7620,10,7620,7645,7715
7620,10,7740,7825,
7620,10,7740,9145,
7620,10,7620,7825,7715
7620,10,7500,7585,7715
7620,10,7500,7705,7715
7620,10,7620,9025,
7620,10,7800,7885,
7620,10,7800,9145,
7620,10,7620,7885,7715
7620,10,7440,7525,
7620,10,7440,7705,7715
7620,10,7620,8965,
7620,10,7920,8005,
7620,10,7920,9145,
7620,10,7620,8005,
7620,10,7320,7405,
7620,10,7320,7705,7715
7620,10,7620,8845,
7620,10,8280,8365,
7620,10,8280,9145,
7620,10,7620,8365,
7620,10,6960,7045,
7620,10,6960,7705,7715
7620,10,7620,8485,
7620,10,8340,8425,
7620,10,8340,9145,
7620,10,7620,8425,
7620,10,6900,6985,
7620,10,6900,7705,
7620,10,7620,8425,
7620,10,8400,8485,
7620,10,8400,9145,
7620,10,7620,8485,
7620,10,6840,6925,
7620,10,6840,7705,
7620,10,7620,8365,
7620,10,8700,8785,
7620,10,8700,9145,9155
7620,10,7620,8785,
7620,10,6540,6625,
7620,10,6540,7705,
7620,10,7620,8065,
7620,10,8940,9025,9155
7620,10,8940,9145,9155
7620,10,7620,9025,
7620,10,6300,6385,
7620,10,6300,7705,
7620,10,7620,7825,7715
7620,10,9000,9085,9155
7620,10,9000,9145,9155
7620,10,7620,7645,7715
7620,10,6240,6325,6275
7620,10,6240,6265,6275
7620,10,7620,7765,7715
7620,10,9060,9145,9155
7620,10,9060,9145,9155
7620,10,7620,7705,7715
7620,10,6180,6265,6275
7620,10,6180,6265,6275
7620,10,7620,7705,7715
7620,10,10500,10585,10595
7620,10,10500,10585,10595
7620,10,7620,7705,7715
7620,10,4740,4825,4835
7620,10,4740,4825,4835
7620,10,7620,7705,7715
7620,170,7680,7765,7875
7620,170,7680,7705,7875
7620,170,7620,7765,7875
7620,170,7560,7645,7875
7620,170,7560,7705,7875
7620,170,7620,7645,7875
7620,170,7740,7825,7875
7620,170,7740,9145,
7620,170,7620,7825,7875
7620,170,7500,7585,7875
7620,170,7500,7705,7875
7620,170,7620,9025,
7620,170,7800,7885,7875
7620,170,7800,9145,
7620,170,7620,7885,7875
7620,170,7440,7525,
7620,170,7440,7705,7875
7620,170,7620,8965,
7620,170,7920,8005,
7620,170,7920,9145,
7620,170,7620,8005,7875
7620,170,7320,7405,
7620,170,7320,7705,7875
7620,170,7620,8845,
7620,170,8280,8365,
7620,170,8280,9145,
7620,170,7620,8365,
7620,170,6960,7045,
7620,170,6960,7705,7875
7620,170,7620,8485,
7620,170,8340,8425,
7620,170,8340,9145,
7620,170,7620,8425,
7620,170,6900,6985,
7620,170,6900,7705,
7620,170,7620,8425,
7620,170,8400,8485,
7620,170,8400,9145,
7620,170,7620,8485,
7620,170,6840,6925,
7620,170,6840,7705,
7620,170,7620,8365,
7620,170,8700,8785,
7620,170,8700,9145,9315
7620,170,7620,8785,
7620,170,6540,6625,
7620,170,6540,7705,
7620,170,7620,8065,
7620,170,8940,9025,9315
7620,170,8940,9145,9315
7620,170,7620,9025,
7620,170,6300,6385,6435
7620,170,6300,7705,
7620,170,7620,7825,7875
7620,170,9000,9085,9315
7620,170,9000,9145,9315
7620,170,7620,7645,7875
7620,170,6240,6325,6435
7620,170,6240,6265,6435
7620,170,7620,7765,7875
7620,170,9060,9145,9315
7620,170,9060,9145,9315
7620,170,7620,7705,7875
7620,170,6180,6265,6435
7620,170,6180,6265,6435
7620,170,7620,7705,7875
7620,170,10500,10585,10755
7620,170,10500,10585,10755
7620,170,7620,7705,7875
7620,170,4740,4825,4995
7620,170,4740,4825,4995
7620,170,7620,7705,7875
7620,200,7680,7765,7905
7620,200,7680,7705,7905
7620,200,7620,7765,7905
7620,200,7560,7645,7905
7620,200,7560,7705,7905
7620,200,7620,7645,7905
7620,200,7740,7825,7905
7620,200,7740,9145,
7620,200,7620,7825,7905
7620,200,7500,7585,7905
7620,200,7500,7705,7905
7620,200,7620,9025,
7620,200,7800,7885,7905
7620,200,7800,9145,
7620,200,7620,7885,7905
7620,200,7440,7525,7905
7620,200,7440,7705,7905
7620,200,7620,8965,
7620,200,7920,8005,
7620,200,7920,9145,
7620,200,7620,8005,7905
7620,200,7320,7405,7905
7620,200,7320,7705,7905
7620,200,7620,8845,
7620,200,8280,8365,
7620,200,8280,9145,
7620,200,7620,8365,
7620,200,6960,7045,7905
7620,200,6960,7705,7905
7620,200,7620,8485,
7620,200,8340,8425,
7620,200,8340,9145,
7620,200,7620,8425,
7620,200,6900,6985,
7620,200,6900,7705,
7620,200,7620,8425,
7620,200,8400,8485,
7620,200,8400,9145,
7620,200,7620,8485,
7620,200,6840,6925,
7620,200,6840,7705,
7620,200,7620,8365,
7620,200,8700,8785,9345
7620,200,8700,9145,9345
7620,200,7620,8785,
7620,200,6540,6625,
7620,200,6540,7705,
7620,200,7620,8065,7905
7620,200,8940,9025,9345
7620,200,8940,9145,9345
7620,200,7620,9025,
7620,200,6300,6385,6465
7620,200,6300,7705,
7620,200,7620,7825,7905
7620,200,9000,9085,9345
7620,200,9000,9145,9345
7620,200,7620,7645,7905
7620,200,6240,6325,6465
7620,200,6240,6265,6465
7620,200,7620,7765,7905
7620,200,9060,9145,9345
7620,200,9060,9145,9345
7620,200,7620,7705,7905
7620,200,6180,6265,6465
7620,200,6180,6265,6465
7620,200,7620,7705,7905
7620,200,10500,10585,10785
7620,200,10500,10585,10785
7620,200,7620,7705,7905
7620,200,4740,4825,5025
7620,200,4740,4825,5025
7620,200,7620,7705,7905
7620,775,7680,7765,8480
7620,775,7680,7705,8480
7620,775,7620,7765,8480
7620,775,7560,7645,8480
7620,775,7560,7705,8480
7620,775,7620,7645,8480
7620,775,7740,7825,8480
7620,775,7740,9145,
7620,775,7620,7825,8480
7620,775,7500,7585,8480
7620,775,7500,7705,8480
7620,775,7620,9025,
7620,775,7800,7885,8480
7620,775,7800,9145,
7620,775,7620,7885,8480
7620,775,7440,7525,8480
7620,775,7440,7705,8480
7620,775,7620,8965,
7620,775,7920,8005,8480
7620,775,7920,9145,
7620,775,7620,8005,8480
7620,775,7320,7405,8480
7620,775,7320,7705,8480
7620,775,7620,8845,
7620,775,8280,8365,8480
7620,775,8280,9145,
7620,775,7620,8365,8480
7620,775,6960,7045,8480
7620,775,6960,7705,8480
7620,775,7620,8485,
7620,775,8340,8425,8480
7620,775,8340,9145,
7620,775,7620,8425,
7620,775,6900,6985,7040
7620,775,6900,7705,
7620,775,7620,8425,
7620,775,8400,8485,8480
7620,775,8400,9145,
7620,775,7620,8485,
7620,775,6840,6925,7040
7620,775,6840,7705,
7620,775,7620,8365,8480
7620,775,8700,8785,
7620,775,8700,9145,
7620,775,7620,8785,
7620,775,6540,6625,7040
7620,775,6540,7705,
7620,775,7620,8065,8480
7620,775,8940,9025,
7620,775,8940,9145,
7620,775,7620,9025,
7620,775,6300,6385,7040
7620,775,6300,7705,
7620,775,7620,7825,8480
7620,775,9000,9085,
7620,775,9000,9145,
7620,775,7620,7645,8480
7620,775,6240,6325,7040
7620,775,6240,6265,
7620,775,7620,7765,8480
7620,775,9060,9145,
7620,775,9060,9145,
7620,775,7620,7705,8480
7620,775,6180,6265,
7620,775,6180,6265,
7620,775,7620,7705,8480
7620,775,10500,10585,
7620,775,10500,10585,
7620,775,7620,7705,8480
7620,775,4740,4825,
7620,775,4740,4825,
7620,775,7620,7705,8480
7620,1450,7680,7765,9155
7620,1450,7680,7705,9155
7620,1450,7620,7765,9155
7620,1450,7560,7645,9155
7620,1450,7560,7705,9155
7620,1450,7620,7645,9155
7620,1450,7740,7825,9155
7620,1450,7740,9145,
7620,1450,7620,7825,9155
7620,1450,7500,7585,9155
7620,1450,7500,7705,9155
7620,1450,7620,9025,
7620,1450,7800,7885,9155
7620,1450,7800,9145,
7620,1450,7620,7885,9155
7620,1450,7440,7525,9155
7620,1450,7440,7705,9155
7620,1450,7620,8965,
7620,1450,7920,8005,9155
7620,1450,7920,9145,
7620,1450,7620,8005,9155
7620,1450,7320,7405,9155
7620,1450,7320,7705,9155
7620,1450,7620,8845,
7620,1450,8280,8365,9155
7620,1450,8280,9145,
7620,1450,7620,8365,9155
7620,1450,6960,7045,9155
7620,1450,6960,7705,9155
7620,1450,7620,8485,
7620,1450,8340,8425,9155
7620,1450,8340,9145,
7620,1450,7620,8425,
7620,1450,6900,6985,
7620,1450,6900,7705,
7620,1450,7620,8425,
7620,1450,8400,8485,9155
7620,1450,8400,9145,9155
7620,1450,7620,8485,
7620,1450,6840,6925,
7620,1450,6840,7705,
7620,1450,7620,8365,9155
7620,1450,8700,8785,9155
7620,1450,8700,9145,9155
7620,1450,7620,8785,
7620,1450,6540,6625,
7620,1450,6540,7705,
7620,1450,7620,8065,9155
7620,1450,8940,9025,9155
7620,1450,8940,9145,9155
7620,1450,7620,9025,
7620,1450,6300,6385,
7620,1450,6300,7705,
7620,1450,7620,7825,9155
7620,1450,9000,9085,9155
7620,1450,9000,9145,9155
7620,1450,7620,7645,9155
7620,1450,6240,6325,
7620,1450,6240,6265,
7620,1450,7620,7765,9155
7620,1450,9060,9145,9155
7620,1450,9060,9145,9155
7620,1450,7620,7705,9155
7620,1450,6180,6265,
7620,1450,6180,6265,
7620,1450,7620,7705,9155
7620,1450,10500,10585,
7620,1450,10500,10585,
7620,1450,7620,7705,9155
7620,1450,4740,4825,
7620,1450,4740,4825,
7620,1450,7620,7705,9155
8340,10,8400,8485,8435
8340,10,8400,8425,8435
8340,10,8340,8485,8435
8340,10,8280,8365,8435
8340,10,8280,8425,8435
8340,10,8340,8365,8435
8340,10,8460,8545,
8340,10,8460,9865,
8340,10,8340,8545,8435
8340,10,8220,8305,8435
8340,10,8220,8425,8435
8340,10,8340,9745,
8340,10,8520,8605,
8340,10,8520,9865,
8340,10,8340,8605,8435
8340,10,8160,8245,
8340,10,8160,8425,8435
8340,10,8340,9685,
8340,10,8640,8725,
8340,10,8640,9865,
8340,10,8340,8725,
8340,10,8040,8125,
8340,10,8040,8425,8435
8340,10,8340,9565,
8340,10,9000,9085,
8340,10,9000,9865,
8340,10,8340,9085,
8340,10,7680,7765,
8340,10,7680,8425,8435
8340,10,8340,9205,
8340,10,9060,9145,
8340,10,9060,9865,
8340,10,8340,9145,
8340,10,7620,7705,
8340,10,7620,8425,
8340,10,8340,9145,
8340,10,9120,9205,
8340,10,9120,9865,9875
8340,10,8340,9205,
8340,10,7560,7645,
8340,10,7560,8425,
8340,10,8340,9085,
8340,10,9420,9505,
8340,10,9420,9865,9875
8340,10,8340,9505,
8340,10,7260,7345,
8340,10,7260,8425,
8340,10,8340,8785,
8340,10,9660,9745,9875
8340,10,9660,9865,9875
8340,10,8340,9745,
8340,10,7020,7105,
8340,10,7020,8425,
8340,10,8340,8545,8435
8340,10,9720,9805,9875
8340,10,9720,9865,9875
8340,10,8340,8365,8435
8340,10,6960,7045,6995
8340,10,6960,6985,6995
8340,10,8340,8485,8435
8340,10,9780,9865,9875
8340,10,9780,9865,9875
8340,10,8340,8425,8435
8340,10,6900,6985,6995
8340,10,6900,6985,6995
8340,10,8340,8425,8435
8340,10,11220,11305,11315
8340,10,11220,11305,11315
8340,10,8340,8425,8435
8340,10,5460,5545,5555
8340,10,5460,5545,5555
8340,10,8340,8425,8435
8340,170,8400,8485,8595
8340,170,8400,8425,8595
8340,170,8340,8485,8595
8340,170,8280,8365,8595
8340,170,8280,8425,8595
8340,170,8340,8365,8595
8340,170,8460,8545,8595
8340,170,8460,9865,
8340,170,8340,8545,8595
8340,170,8220,8305,8595
8340,170,8220,8425,8595
8340,170,8340,9745,
8340,170,8520,8605,8595
8340,170,8520,9865,
8340,170,8340,8605,8595
8340,170,8160,8245,
8340,170,8160,8425,8595
8340,170,8340,9685,
8340,170,8640,8725,
8340,170,8640,9865,
8340,170,8340,8725,8595
8340,170,8040,8125,
8340,170,8040,8425,8595
8340,170,8340,9565,
8340,170,9000,9085,
8340,170,9000,9865,
8340,170,8340,9085,
8340,170,7680,7765,
8340,170,7680,8425,8595
8340,170,8340,9205,
8340,170,9060,9145,
8340,170,9060,9865,
8340,170,8340,9145,
8340,170,7620,7705,
8340,170,7620,8425,
8340,170,8340,9145,
8340,170,9120,9205,
8340,170,9120,9865,10035
8340,170,8340,9205,
8340,170,7560,7645,
8340,170,7560,8425,
8340,170,8340,9085,
8340,170,9420,9505,
8340,170,9420,9865,10035
8340,170,8340,9505,
8340,170,7260,7345,
8340,170,7260,8425,
8340,170,8340,8785,
8340,170,9660,9745,10035
8340,170,9660,9865,10035
8340,170,8340,9745,
8340,170,7020,7105,7155
8340,170,7020,8425,
8340,170,8340,8545,8595
8340,170,9720,9805,10035
8340,170,9720,9865,10035
8340,170,8340,8365,8595
8340,170,6960,7045,7155
8340,170,6960,6985,7155
8340,170,8340,8485,8595
8340,170,9780,9865,10035
8340,170,9780,9865,10035
8340,170,8340,8425,8595
8340,170,6900,6985,7155
8340,170,6900,6985,7155
8340,170,8340,8425,8595
8340,170,11220,11305,11475
8340,170,11220,11305,11475
8340,170,8340,8425,8595
8340,170,5460,5545,5715
8340,170,5460,5545,5715
8340,170,8340,8425,8595
8340,200,8400,8485,8625
8340,200,8400,8425,8625
8340,200,8340,8485,8625
8340,200,8280,8365,8625
8340,200,8280,8425,8625
8340,200,8340,8365,8625
8340,200,8460,8545,8625
8340,200,8460,9865,
8340,200,8340,8545,8625
8340,200,8220,8305,8625
8340,200,8220,8425,8625
8340,200,8340,9745,
8340,200,8520,8605,8625
8340,200,8520,9865,
8340,200,8340,8605,8625
8340,200,8160,8245,8625
8340,200,8160,8425,8625
8340,200,8340,9685,
8340,200,8640,8725,
8340,200,8640,9865,
8340,200,8340,8725,8625
8340,200,8040,8125,8625
8340,200,8040,8425,8625
8340,200,8340,9565,
8340,200,9000,9085,
8340,200,9000,9865,
8340,200,8340,9085,
8340,200,7680,7765,8625
8340,200,7680,8425,8625
8340,200,8340,9205,
8340,200,9060,9145,
8340,200,9060,9865,
8340,200,8340,9145,
8340,200,7620,7705,8625
8340,200,7620,8425,
8340,200,8340,9145,
8340,200,9120,9205,
8340,200,9120,9865,10065
8340,200,8340,9205,
8340,200,7560,7645,8625
8340,200,7560,8425,
8340,200,8340,9085,
8340,200,9420,9505,10065
8340,200,9420,9865,10065
8340,200,8340,9505,
8340,200,7260,7345,8625
8340,200,7260,8425,
8340,200,8340,8785,8625
8340,200,9660,9745,10065
8340,200,9660,9865,10065
8340,200,8340,9745,
8340,200,7020,7105,7185
8340,200,7020,8425,
8340,200,8340,8545,8625
8340,200,9720,9805,10065
8340,200,9720,9865,10065
8340,200,8340,8365,8625
8340,200,6960,7045,7185
8340,200,6960,6985,7185
8340,200,8340,8485,8625
8340,200,9780,9865,10065
8340,200,9780,9865,10065
8340,200,8340,8425,8625
8340,200,6900,6985,7185
8340,200,6900,6985,7185
8340,200,8340,8425,8625
8340,200,11220,11305,11505
8340,200,11220,11305,11505
8340,200,8340,8425,8625
8340,200,5460,5545,5745
8340,200,5460,5545,5745
8340,200,8340,8425,8625
8340,775,8400,8485,9200
8340,775,8400,8425,9200
8340,775,8340,8485,9200
8340,775,8280,8365,9200
8340,775,8280,8425,9200
8340,775,8340,8365,9200
8340,775,8460,8545,9200
8340,775,8460,9865,
8340,775,8340,8545,9200
8340,775,8220,8305,9200
8340,775,8220,8425,9200
8340,775,8340,9745,
8340,775,8520,8605,9200
8340,775,8520,9865,
8340,775,8340,8605,9200
8340,775,8160,8245,9200
8340,775,8160,8425,9200
8340,775,8340,9685,
8340,775,8640,8725,9200
8340,775,8640,9865,
8340,775,8340,8725,9200
8340,775,8040,8125,9200
8340,775,8040,8425,9200
8340,775,8340,9565,
8340,775,9000,9085,9200
8340,775,9000,9865,
8340,775,8340,9085,9200
8340,775,7680,7765,9200
8340,775,7680,8425,9200
8340,775,8340,9205,
8340,775,9060,9145,9200
8340,775,9060,9865,
8340,775,8340,9145,
8340,775,7620,7705,9200
8340,775,7620,8425,
8340,775,8340,9145,
8340,775,9120,9205,9200
8340,775,9120,9865,
8340,775,8340,9205,
8340,775,7560,7645,9200
8340,775,7560,8425,
8340,775,8340,9085,9200
8340,775,9420,9505,
8340,775,9420,9865,
8340,775,8340,9505,
8340,775,7260,7345,9200
8340,775,7260,8425,
8340,775,8340,8785,9200
8340,775,9660,9745,
8340,775,9660,9865,
8340,775,8340,9745,
8340,775,7020,7105,7760
8340,775,7020,8425,
8340,775,8340,8545,9200
8340,775,9720,9805,
8340,775,9720,9865,
8340,775,8340,8365,9200
8340,775,6960,7045,7760
8340,775,6960,6985,
8340,775,8340,8485,9200
8340,775,9780,9865,
8340,775,9780,9865,
8340,775,8340,8425,9200
8340,775,6900,6985,
8340,775,6900,6985,
8340,775,8340,8425,9200
8340,775,11220,11305,
8340,775,11220,11305,
8340,775,8340,8425,9200
8340,775,5460,5545,
8340,775,5460,5545,
8340,775,8340,8425,9200
8340,1450,8400,8485,9875
8340,1450,8400,8425,9875
8340,1450,8340,8485,9875
8340,1450,8280,8365,9875
8340,1450,8280,8425,9875
8340,1450,8340,8365,9875
8340,1450,8460,8545,9875
8340,1450,8460,9865,
8340,1450,8340,8545,9875
8340,1450,8220,8305,9875
8340,1450,8220,8425,9875
8340,1450,8340,9745,
8340,1450,8520,8605,9875
8340,1450,8520,9865,
8340,1450,8340,8605,9875
8340,1450,8160,8245,9875
8340,1450,8160,8425,9875
8340,1450,8340,9685,
8340,1450,8640,8725,9875
8340,1450,8640,9865,
8340,1450,8340,8725,9875
8340,1450,8040,8125,9875
8340,1450,8040,8425,9875
8340,1450,8340,9565,
8340,1450,9000,9085,9875
8340,1450,9000,9865,
8340,1450,8340,9085,9875
8340,1450,7680,7765,9875
8340,1450,7680,8425,9875
8340,1450,8340,9205,
8340,1450,9060,9145,
8340,1450,9060,9865,
8340,1450,8340,9145,
8340,1450,7620,7705,9875
8340,1450,7620,8425,
8340,1450,8340,9145,
8340,1450,9120,9205,9875
8340,1450,9120,9865,9875
8340,1450,8340,9205,
8340,1450,7560,7645,9875
8340,1450,7560,8425,
8340,1450,8340,9085,9875
8340,1450,9420,9505,9875
8340,1450,9420,9865,9875
8340,1450,8340,9505,
8340,1450,7260,7345,9875
8340,1450,7260,8425,
8340,1450,8340,8785,9875
8340,1450,9660,9745,9875
8340,1450,9660,9865,9875
8340,1450,8340,9745,
8340,1450,7020,7105,
8340,1450,7020,8425,
8340,1450,8340,8545,9875
8340,1450,9720,9805,9875
8340,1450,9720,9865,9875
8340,1450,8340,8365,9875
8340,1450,6960,7045,
8340,1450,6960,6985,
8340,1450,8340,8485,9875
8340,1450,9780,9865,9875
8340,1450,9780,9865,9875
8340,1450,8340,8425,9875
8340,1450,6900,6985,
8340,1450,6900,6985,
8340,1450,8340,8425,9875
8340,1450,11220,11305,
8340,1450,11220,11305,
8340,1450,8340,8425,9875
8340,1450,5460,5545,
8340,1450,5460,5545,
8340,1450,8340,8425,9875
8610,10,8670,8755,8705
8610,10,8670,8695,8705
8610,10,8610,8755,8705
8610,10,8550,8635,8705
8610,10,8550,8695,8705
8610,10,8610,8635,8705
8610,10,8730,8815,
8610,10,8730,10135,
8610,10,8610,8815,8705
8610,10,8490,8575,8705
8610,10,8490,8695,8705
8610,10,8610,10015,
8610,10,8790,8875,
8610,10,8790,10135,
8610,10,8610,8875,8705
8610,10,8430,8515,
8610,10,8430,8695,8705
8610,10,8610,9955,
8610,10,8910,8995,
8610,10,8910,10135,
8610,10,8610,8995,
8610,10,8310,8395,
8610,10,8310,8695,8705
8610,10,8610,9835,
8610,10,9270,9355,
8610,10,9270,10135,
8610,10,8610,9355,
8610,10,7950,8035,
8610,10,7950,8695,8705
8610,10,8610,9475,
8610,10,9330,9415,
8610,10,9330,10135,
8610,10,8610,9415,
8610,10,7890,7975,
8610,10,7890,8695,
8610,10,8610,9415,
8610,10,9390,9475,
8610,10,9390,10135,10145
8610,10,8610,9475,
8610,10,7830,7915,
8610,10,7830,8695,
8610,10,8610,9355,
8610,10,9690,9775,
8610,10,9690,10135,10145
8610,10,8610,9775,
8610,10,7530,7615,
8610,10,7530,8695,
8610,10,8610,9055,
8610,10,9930,10015,10145
8610,10,9930,10135,10145
8610,10,8610,10015,
8610,10,7290,7375,
8610,10,7290,8695,
8610,10,8610,8815,8705
8610,10,9990,10075,10145
8610,10,9990,10135,10145
8610,10,8610,8635,8705
8610,10,7230,7315,
8610,10,7230,7255,
8610,10,8610,8755,8705
8610,10,10050,10135,10145
8610,10,10050,10135,10145
8610,10,8610,8695,8705
8610,10,7170,7255,7265
8610,10,7170,7255,7265
8610,10,8610,8695,8705
8610,10,11490,11575,11585
8610,10,11490,11575,11585
8610,10,8610,8695,8705
8610,10,5730,5815,5825
8610,10,5730,5815,5825
8610,10,8610,8695,8705
8610,170,8670,8755,8865
8610,170,8670,8695,8865
8610,170,8610,8755,8865
8610,170,8550,8635,8865
8610,170,8550,8695,8865
8610,170,8610,8635,8865
8610,170,8730,8815,8865
8610,170,8730,10135,
8610,170,8610,8815,8865
8610,170,8490,8575,8865
8610,170,8490,8695,8865
8610,170,8610,10015,
8610,170,8790,8875,8865
8610,170,8790,10135,
8610,170,8610,8875,8865
8610,170,8430,8515,
8610,170,8430,8695,8865
8610,170,8610,9955,
8610,170,8910,8995,
8610,170,8910,10135,
8610,170,8610,8995,8865
8610,170,8310,8395,
8610,170,8310,8695,8865
8610,170,8610,9835,
8610,170,9270,9355,
8610,170,9270,10135,
8610,170,8610,9355,
8610,170,7950,8035,
8610,170,7950,8695,8865
8610,170,8610,9475,
8610,170,9330,9415,
8610,170,9330,10135,
8610,170,8610,9415,
8610,170,7890,7975,
8610,170,7890,8695,
8610,170,8610,9415,
8610,170,9390,9475,
8610,170,9390,10135,10305
8610,170,8610,9475,
8610,170,7830,7915,
8610,170,7830,8695,
8610,170,8610,9355,
8610,170,9690,9775,
8610,170,9690,10135,10305
8610,170,8610,9775,
8610,170,7530,7615,
8610,170,7530,8695,
8610,170,8610,9055,
8610,170,9930,10015,10305
8610,170,9930,10135,10305
8610,170,8610,10015,
8610,170,7290,7375,
8610,170,7290,8695,
8610,170,8610,8815,8865
8610,170,9990,10075,10305
8610,170,9990,10135,10305
8610,170,8610,8635,8865
8610,170,7230,7315,
8610,170,7230,7255,
8610,170,8610,8755,8865
8610,170,10050,10135,10305
8610,170,10050,10135,10305
8610,170,8610,8695,8865
8610,170,7170,7255,7425
8610,170,7170,7255,7425
8610,170,8610,8695,8865
8610,170,11490,11575,11745
8610,170,11490,11575,11745
8610,170,8610,8695,8865
8610,170,5730,5815,5985
8610,170,5730,5815,5985
8610,170,8610,8695,8865
8610,200,8670,8755,8895
8610,200,8670,8695,8895
8610,200,8610,8755,8895
8610,200,8550,8635,8895
8610,200,8550,8695,8895
8610,200,8610,8635,8895
8610,200,8730,8815,8895
8610,200,8730,10135,
8610,200,8610,8815,8895
8610,200,8490,8575,8895
8610,200,8490,8695,8895
8610,200,8610,10015,
8610,200,8790,8875,8895
8610,200,8790,10135,
8610,200,8610,8875,8895
8610,200,8430,8515,8895
8610,200,8430,8695,8895
8610,200,8610,9955,
8610,200,8910,8995,
8610,200,8910,10135,
8610,200,8610,8995,8895
8610,200,8310,8395,8895
8610,200,8310,8695,8895
8610,200,8610,9835,
8610,200,9270,9355,
8610,200,9270,10135,
8610,200,8610,9355,
8610,200,7950,8035,8895
8610,200,7950,8695,8895
8610,200,8610,9475,
8610,200,9330,9415,
8610,200,9330,10135,
8610,200,8610,9415,
8610,200,7890,7975,8895
8610,200,7890,8695,
8610,200,8610,9415,
8610,200,9390,9475,
8610,200,9390,10135,10335
8610,200,8610,9475,
8610,200,7830,7915,8895
8610,200,7830,8695,
8610,200,8610,9355,
8610,200,9690,9775,10335
8610,200,9690,10135,10335
8610,200,8610,9775,
8610,200,7530,7615,8895
8610,200,7530,8695,
8610,200,8610,9055,8895
8610,200,9930,10015,10335
8610,200,9930,10135,10335
8610,200,8610,10015,
8610,200,7290,7375,8895
8610,200,7290,8695,
8610,200,8610,8815,8895
8610,200,9990,10075,10335
8610,200,9990,10135,10335
8610,200,8610,8635,8895
8610,200,7230,7315,8895
8610,200,7230,7255,8895
8610,200,8610,8755,8895
8610,200,10050,10135,10335
8610,200,10050,10135,10335
8610,200,8610,8695,8895
8610,200,7170,7255,7455
8610,200,7170,7255,7455
8610,200,8610,8695,8895
8610,200,11490,11575,11775
8610,200,11490,11575,11775
8610,200,8610,8695,8895
8610,200,5730,5815,6015
8610,200,5730,5815,6015
8610,200,8610,8695,8895
8610,775,8670,8755,9470
8610,775,8670,8695,9470
8610,775,8610,8755,9470
8610,775,8550,8635,9470
8610,775,8550,8695,9470
8610,775,8610,8635,9470
8610,775,8730,8815,9470
8610,775,8730,10135,
8610,775,8610,8815,9470
8610,775,8490,8575,9470
8610,775,8490,8695,9470
8610,775,8610,10015,
8610,775,8790,8875,9470
8610,775,8790,10135,
8610,775,8610,8875,9470
8610,775,8430,8515,9470
8610,775,8430,8695,9470
8610,775,8610,9955,
8610,775,8910,8995,9470
8610,775,8910,10135,
8610,775,8610,8995,9470
8610,775,8310,8395,9470
8610,775,8310,8695,9470
8610,775,8610,9835,
8610,775,9270,9355,9470
8610,775,9270,10135,
8610,775,8610,9355,9470
8610,775,7950,8035,9470
8610,775,7950,8695,9470
8610,775,8610,9475,
8610,775,9330,9415,9470
8610,775,9330,10135,
8610,775,8610,9415,
8610,775,7890,7975,9470
8610,775,7890,8695,
8610,775,8610,9415,
8610,775,9390,9475,9470
8610,775,9390,10135,
8610,775,8610,9475,
8610,775,7830,7915,9470
8610,775,7830,8695,
8610,775,8610,9355,9470
8610,775,9690,9775,
8610,775,9690,10135,
8610,775,8610,9775,
8610,775,7530,7615,9470
8610,775,7530,8695,
8610,775,8610,9055,9470
8610,775,9930,10015,
8610,775,9930,10135,
8610,775,8610,10015,
8610,775,7290,7375,9470
8610,775,7290,8695,
8610,775,8610,8815,9470
8610,775,9990,10075,
8610,775,9990,10135,
8610,775,8610,8635,9470
8610,775,7230,7315,9470
8610,775,7230,7255,9470
8610,775,8610,8755,9470
8610,775,10050,10135,
8610,775,10050,10135,
8610,775,8610,8695,9470
8610,775,7170,7255,
8610,775,7170,7255,
8610,775,8610,8695,9470
8610,775,11490,11575,
8610,775,11490,11575,
8610,775,8610,8695,9470
8610,775,5730,5815,
8610,775,5730,5815,
8610,775,8610,8695,9470
8610,1450,8670,8755,10145
8610,1450,8670,8695,10145
8610,1450,8610,8755,10145
8610,1450,8550,8635,10145
8610,1450,8550,8695,10145
8610,1450,8610,8635,10145
8610,1450,8730,8815,10145
8610,1450,8730,10135,
8610,1450,8610,8815,10145
8610,1450,8490,8575,10145
8610,1450,8490,8695,10145
8610,1450,8610,10015,
8610,1450,8790,8875,10145
8610,1450,8790,10135,
8610,1450,8610,8875,10145
8610,1450,8430,8515,10145
8610,1450,8430,8695,10145
8610,1450,8610,9955,
8610,1450,8910,8995,10145
8610,1450,8910,10135,
8610,1450,8610,8995,10145
8610,1450,8310,8395,10145
8610,1450,8310,8695,10145
8610,1450,8610,9835,
8610,1450,9270,9355,10145
8610,1450,9270,10135,
8610,1450,8610,9355,10145
8610,1450,7950,8035,10145
8610,1450,7950,8695,10145
8610,1450,8610,9475,
8610,1450,9330,9415,
8610,1450,9330,10135,
8610,1450,8610,9415,
8610,1450,7890,7975,10145
8610,1450,7890,8695,
8610,1450,8610,9415,
8610,1450,9390,9475,10145
8610,1450,9390,10135,10145
8610,1450,8610,9475,
8610,1450,7830,7915,10145
8610,1450,7830,8695,
8610,1450,8610,9355,10145
8610,1450,9690,9775,10145
8610,1450,9690,10135,10145
8610,1450,8610,9775,
8610,1450,7530,7615,10145
8610,1450,7530,8695,
8610,1450,8610,9055,10145
8610,1450,9930,10015,10145
8610,1450,9930,10135,10145
8610,1450,8610,10015,
8610,1450,7290,7375,10145
8610,1450,7290,8695,
8610,1450,8610,8815,10145
8610,1450,9990,10075,10145
8610,1450,9990,10135,10145
8610,1450,8610,8635,10145
8610,1450,7230,7315,10145
8610,1450,7230,7255,10145
8610,1450,8610,8755,10145
8610,1450,10050,10135,10145
8610,1450,10050,10135,10145
8610,1450,8610,8695,10145
8610,1450,7170,7255,
8610,1450,7170,7255,
8610,1450,8610,8695,10145
8610,1450,11490,11575,
8610,1450,11490,11575,
8610,1450,8610,8695,10145
8610,1450,5730,5815,
8610,1450,5730,5815,
8610,1450,8610,8695,10145
7220,10,7280,7365,7315
7220,10,7280,7305,7315
7220,10,7220,7365,7315
7220,10,7160,7245,7315
7220,10,7160,7305,7315
7220,10,7220,7245,7315
7220,10,7340,7425,
7220,10,7340,8745,
7220,10,7220,7425,7315
7220,10,7100,7185,7315
7220,10,7100,7305,7315
7220,10,7220,8625,
7220,10,7400,7485,
7220,10,7400,8745,
7220,10,7220,7485,7315
7220,10,7040,7125,
7220,10,7040,7305,7315
7220,10,7220,8565,
7220,10,7520,7605,
7220,10,7520,8745,
7220,10,7220,7605,
7220,10,6920,7005,
7220,10,6920,7305,7315
7220,10,7220,8445,
7220,10,7880,7965,
7220,10,7880,8745,
7220,10,7220,7965,
7220,10,6560,6645,
7220,10,6560,7305,7315
7220,10,7220,8085,
7220,10,7940,8025,
7220,10,7940,8745,
7220,10,7220,8025,
7220,10,6500,6585,
7220,10,6500,7305,
7220,10,7220,8025,
7220,10,8000,8085,
7220,10,8000,8745,
7220,10,7220,8085,
7220,10,6440,6525,
7220,10,6440,7305,
7220,10,7220,7965,
7220,10,8300,8385,
7220,10,8300,8745,
7220,10,7220,8385,
7220,10,6140,6225,
7220,10,6140,7305,
7220,10,7220,7665,
7220,10,8540,8625,
7220,10,8540,8745,
7220,10,7220,8625,
7220,10,5900,5985,
7220,10,5900,7305,
7220,10,7220,7425,7315
7220,10,8600,8685,
7220,10,8600,8745,
7220,10,7220,7245,7315
7220,10,5840,5925,5875
7220,10,5840,5865,5875
7220,10,7220,7365,7315
7220,10,8660,8745,8755
7220,10,8660,8745,8755
7220,10,7220,7305,7315
7220,10,5780,5865,5875
7220,10,5780,5865,5875
7220,10,7220,7305,7315
7220,10,10100,10185,10195
7220,10,10100,10185,10195
7220,10,7220,7305,7315
7220,10,4340,4425,4435
7220,10,4340,4425,4435
7220,10,7220,7305,7315
7220,170,7280,7365,7475
7220,170,7280,7305,7475
7220,170,7220,7365,7475
7220,170,7160,7245,7475
7220,170,7160,7305,7475
7220,170,7220,7245,7475
7220,170,7340,7425,7475
7220,170,7340,8745,
7220,170,7220,7425,7475
7220,170,7100,7185,7475
7220,170,7100,7305,7475
7220,170,7220,8625,
7220,170,7400,7485,7475
7220,170,7400,8745,
7220,170,7220,7485,7475
7220,170,7040,7125,
7220,170,7040,7305,7475
7220,170,7220,8565,
7220,170,7520,7605,
7220,170,7520,8745,
7220,170,7220,7605,7475
7220,170,6920,7005,
7220,170,6920,7305,7475
7220,170,7220,8445,
7220,170,7880,7965,
7220,170,7880,8745,
7220,170,7220,7965,
7220,170,6560,6645,
7220,170,6560,7305,7475
7220,170,7220,8085,
7220,170,7940,8025,
7220,170,7940,8745,
7220,170,7220,8025,
7220,170,6500,6585,
7220,170,6500,7305,
7220,170,7220,8025,
7220,170,8000,8085,
7220,170,8000,8745,
7220,170,7220,8085,
7220,170,6440,6525,
7220,170,6440,7305,
7220,170,7220,7965,
7220,170,8300,8385,
7220,170,8300,8745,
7220,170,7220,8385,
7220,170,6140,6225,
7220,170,6140,7305,
7220,170,7220,7665,
7220,170,8540,8625,
7220,170,8540,8745,
7220,170,7220,8625,
7220,170,5900,5985,6035
7220,170,5900,7305,
7220,170,7220,7425,7475
7220,170,8600,8685,
7220,170,8600,8745,
7220,170,7220,7245,7475
7220,170,5840,5925,6035
7220,170,5840,5865,6035
7220,170,7220,7365,7475
7220,170,8660,8745,8915
7220,170,8660,8745,8915
7220,170,7220,7305,7475
7220,170,5780,5865,6035
7220,170,5780,5865,6035
7220,170,7220,7305,7475
7220,170,10100,10185,10355
7220,170,10100,10185,10355
7220,170,7220,7305,7475
7220,170,4340,4425,4595
7220,170,4340,4425,4595
7220,170,7220,7305,7475
7220,200,7280,7365,7505
7220,200,7280,7305,7505
7220,200,7220,7365,7505
7220,200,7160,7245,7505
7220,200,7160,7305,7505
7220,200,7220,7245,7505
7220,200,7340,7425,7505
7220,200,7340,8745,
7220,200,7220,7425,7505
7220,200,7100,7185,7505
7220,200,7100,7305,7505
7220,200,7220,8625,
7220,200,7400,7485,7505
7220,200,7400,8745,
7220,200,7220,7485,7505
7220,200,7040,7125,7505
7220,200,7040,7305,7505
7220,200,7220,8565,
7220,200,7520,7605,
7220,200,7520,8745,
7220,200,7220,7605,7505
7220,200,6920,7005,7505
7220,200,6920,7305,7505
7220,200,7220,8445,
7220,200,7880,7965,
7220,200,7880,8745,
7220,200,7220,7965,
7220,200,6560,6645,7505
7220,200,6560,7305,7505
7220,200,7220,8085,
7220,200,7940,8025,
7220,200,7940,8745,
7220,200,7220,8025,
7220,200,6500,6585,
7220,200,6500,7305,
7220,200,7220,8025,
7220,200,8000,8085,
7220,200,8000,8745,
7220,200,7220,8085,
7220,200,6440,6525,
7220,200,6440,7305,
7220,200,7220,7965,
7220,200,8300,8385,
7220,200,8300,8745,
7220,200,7220,8385,
7220,200,6140,6225,
7220,200,6140,7305,
7220,200,7220,7665,7505
7220,200,8540,8625,
7220,200,8540,8745,
7220,200,7220,8625,
7220,200,5900,5985,6065
7220,200,5900,7305,
7220,200,7220,7425,7505
7220,200,8600,8685,
7220,200,8600,8745,
7220,200,7220,7245,7505
7220,200,5840,5925,6065
7220,200,5840,5865,6065
7220,200,7220,7365,7505
7220,200,8660,8745,8945
7220,200,8660,8745,8945
7220,200,7220,7305,7505
7220,200,5780,5865,6065
7220,200,5780,5865,6065
7220,200,7220,7305,7505
7220,200,10100,10185,10385
7220,200,10100,10185,10385
7220,200,7220,7305,7505
7220,200,4340,4425,4625
7220,200,4340,4425,4625
7220,200,7220,7305,7505
7220,775,7280,7365,8080
7220,775,7280,7305,8080
7220,775,7220,7365,8080
7220,775,7160,7245,8080
7220,775,7160,7305,8080
7220,775,7220,7245,8080
7220,775,7340,7425,8080
7220,775,7340,8745,
7220,775,7220,7425,8080
7220,775,7100,7185,8080
7220,775,7100,7305,8080
7220,775,7220,8625,
7220,775,7400,7485,8080
7220,775,7400,8745,
7220,775,7220,7485,8080
7220,775,7040,7125,8080
7220,775,7040,7305,8080
7220,775,7220,8565,
7220,775,7520,7605,8080
7220,775,7520,8745,
7220,775,7220,7605,8080
7220,775,6920,7005,8080
7220,775,6920,7305,8080
7220,775,7220,8445,
7220,775,7880,7965,8080
7220,775,7880,8745,
7220,775,7220,7965,8080
7220,775,6560,6645,8080
7220,775,6560,7305,8080
7220,775,7220,8085,
7220,775,7940,8025,8080
7220,775,7940,8745,
7220,775,7220,8025,
7220,775,6500,6585,6640
7220,775,6500,7305,
7220,775,7220,8025,
7220,775,8000,8085,8080
7220,775,8000,8745,
7220,775,7220,8085,
7220,775,6440,6525,6640
7220,775,6440,7305,
7220,775,7220,7965,8080
7220,775,8300,8385,
7220,775,8300,8745,
7220,775,7220,8385,
7220,775,6140,6225,6640
7220,775,6140,7305,
7220,775,7220,7665,8080
7220,775,8540,8625,
7220,775,8540,8745,
7220,775,7220,8625,
7220,775,5900,5985,6640
7220,775,5900,7305,
7220,775,7220,7425,8080
7220,775,8600,8685,
7220,775,8600,8745,
7220,775,7220,7245,8080
7220,775,5840,5925,6640
7220,775,5840,5865,
7220,775,7220,7365,8080
7220,775,8660,8745,
7220,775,8660,8745,
7220,775,7220,7305,8080
7220,775,5780,5865,
7220,775,5780,5865,
7220,775,7220,7305,8080
7220,775,10100,10185,
7220,775,10100,10185,
7220,775,7220,7305,8080
7220,775,4340,4425,
7220,775,4340,4425,
7220,775,7220,7305,8080
7220,1450,7280,7365,8755
7220,1450,7280,7305,8755
7220,1450,7220,7365,8755
7220,1450,7160,7245,8755
7220,1450,7160,7305,8755
7220,1450,7220,7245,8755
7220,1450,7340,7425,8755
7220,1450,7340,8745,
7220,1450,7220,7425,8755
7220,1450,7100,7185,8755
7220,1450,7100,7305,8755
7220,1450,7220,8625,
7220,1450,7400,7485,8755
7220,1450,7400,8745,
7220,1450,7220,7485,8755
7220,1450,7040,7125,8755
7220,1450,7040,7305,8755
7220,1450,7220,8565,
7220,1450,7520,7605,8755
7220,1450,7520,8745,
7220,1450,7220,7605,8755
7220,1450,6920,7005,8755
7220,1450,6920,7305,8755
7220,1450,7220,8445,
7220,1450,7880,7965,8755
7220,1450,7880,8745,
7220,1450,7220,7965,8755
7220,1450,6560,6645,8755
7220,1450,6560,7305,8755
7220,1450,7220,8085,
7220,1450,7940,8025,8755
7220,1450,7940,8745,
7220,1450,7220,8025,
7220,1450,6500,6585,
7220,1450,6500,7305,
7220,1450,7220,8025,
7220,1450,8000,8085,8755
7220,1450,8000,8745,8755
7220,1450,7220,8085,
7220,1450,6440,6525,
7220,1450,6440,7305,
7220,1450,7220,7965,8755
7220,1450,8300,8385,8755
7220,1450,8300,8745,8755
7220,1450,7220,8385,
7220,1450,6140,6225,
7220,1450,6140,7305,
7220,1450,7220,7665,8755
7220,1450,8540,8625,8755
7220,1450,8540,8745,8755
7220,1450,7220,8625,
7220,1450,5900,5985,
7220,1450,5900,7305,
7220,1450,7220,7425,8755
7220,1450,8600,8685,8755
7220,1450,8600,8745,8755
7220,1450,7220,7245,8755
7220,1450,5840,5925,
7220,1450,5840,5865,
7220,1450,7220,7365,8755
7220,1450,8660,8745,8755
7220,1450,8660,8745,8755
7220,1450,7220,7305,8755
7220,1450,5780,5865,
7220,1450,5780,5865,
7220,1450,7220,7305,8755
7220,1450,10100,10185,
7220,1450,10100,10185,
7220,1450,7220,7305,8755
7220,1450,4340,4425,
7220,1450,4340,4425,
7220,1450,7220,7305,8755
"""

    /// Runde 13: nicht mitgenommen und annulliert, je mit Ersatz auf derselben Strecke, über einen anderen Ort, gleich bis zu einem späteren
    /// Ziel oder ohne Ersatz. Format wie `reisen`; der Betrag kommt aus der wirklichen Reise, nicht aus der App.
    static let runde13 = """
Runde 13 umweg-stehen schritte #0|AA100,FRA,HAM,4983,71,,0,1,,,,;AA101,HAM,FRA,7159,71,7230,0,0,,,,;BB100,FRA,BRU,5043,60,5103,0,0,,,,;CC100,BRU,HAM,5183,77,5460,0,0,,,,|AA100,,,,1,EU,5460,0;AA101,1,1,,,EU,7230,1;BB100,,,,,EU,5103,1;CC100,1,0,,,EU,5460,1|250||AA100:needsReroute:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:likely:250 AA101:none:0
Runde 13 direkt-annull schritte #1|AA100,FRA,MAD,4384,149,4533,0,0,,,,;AA101,MAD,MUC,4756,155,,1,0,,ext,,;BB101,MAD,MUC,5256,155,5411,0,0,,,,|AA100,,,,,X,4533,1;AA101,1,0,0,1,EU,5411,0;BB101,1,0,,,EU,5411,1|0||AA100:none:0 AA101+BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 umweg-stehen schritte #2|AA101,MAD,LHR,10033,135,,0,1,,,,;AA100,LHR,MAD,5050,135,5185,0,0,,,,;BB101,MAD,BRU,10093,60,10153,0,0,,,,;CC101,BRU,LHR,10233,66,10299,0,0,,,,|AA101,1,1,,1,X,10299,0;AA100,,,,,EU,5185,1;BB101,1,1,,,X,10153,1;CC101,1,0,,,X,10299,1|250||AA100:none:0 AA101:needsReroute:0 BB101:none:0 CC101:none:0|AA100:none:0 AA101+BB101+CC101:likely:250
Runde 13 umweg-annull schritte #3|AA101,LHR,JFK,9265,466,,1,0,,,,;AA100,IST,LHR,4679,231,4910,0,0,,,,;AA102,JFK,IST,9880,657,,0,0,,,BB102,;BB101,LHR,BRU,9565,60,9625,0,0,,,,;CC101,BRU,JFK,9705,492,10207,0,0,,,,;BB102,JFK,IST,10479,657,11146,0,0,,,,|AA101,1,1,7,1,EU,10207,0;AA100,,,,,EU,4910,1;AA102,1,0,,,EU,11146,0;BB101,1,1,,,EU,9625,1;CC101,1,0,,,EU,10207,1;BB102,1,0,,,EU,11146,1|0||AA100:none:0 AA101+AA102+BB101+BB102+CC101:booking:0|AA100:none:0 AA101+AA102+BB101+BB102+CC101:uk:0
Runde 13 direkt-stehen schritte #4|AA101,LHR,ORD,4934,528,,0,0,,,,;AA100,HRG,LHR,4381,342,,0,1,,,,;AA103,FRA,HRG,10470,295,10765,0,0,,,,;AA102,ORD,FRA,5587,576,,0,0,,,,;BB100,HRG,FRA,4881,295,5186,0,0,,,,|AA101,1,0,,,EU,,0;AA100,,,,1,X,,0;AA103,1,1,,,EU,10765,1;AA102,1,0,,,X,5186,0;BB100,,,,,X,5186,1|0|unclear|AA100+AA101+AA102:booking:0 BB100:none:0 AA103:none:0|AA100+AA101+AA102:unclear:0 BB100:none:0 AA103:none:0
Runde 13 stehen schritte #5|AA100,ORD,HAM,4605,565,,0,1,,,,;BB100,ORD,HAM,4905,565,5480,0,0,,,,|AA100,,,,1,EU,5480,0;BB100,,,,,EU,5480,1|600||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:600
Runde 13 abbruch-annull schritte #6|AA100,MAD,MUC,4780,155,,1,0,,,,|AA100,,,0,0,EU,,0|250||AA100:needsNotice:0|AA100:depends:250
Runde 13 umweg-annull schritte #7|AA101,HRG,IST,8332,165,8497,0,0,,,,;AA100,IST,HRG,4452,165,,1,0,,,,;BB100,IST,BRU,4602,60,4662,0,0,,,,;CC100,BRU,HRG,4742,317,5259,0,0,,,,|AA101,1,1,,,X,8497,1;AA100,,,0,1,EU,5259,0;BB100,,,,,EU,4662,1;CC100,1,0,,,EU,5259,1|0||AA100:none:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:none:0 AA101:none:0
Runde 13 direkt-stehen schritte #8|AA101,BER,LHR,8036,113,,0,1,,,,;AA100,LHR,BER,4326,113,4444,0,0,,,,;BB101,BER,LHR,8536,113,8649,0,0,,,,|AA101,1,1,,1,X,8649,0;AA100,,,,,X,4444,1;BB101,1,1,,,X,8649,1|250||AA100:none:0 AA101:needsReroute:0 BB101:none:0|AA100:none:0 AA101+BB101:likely:250
Runde 13 direkt-annull schritte #9|AA100,ORD,HRG,4707,830,,1,0,,,,;AA101,HRG,BKK,5633,582,,0,0,,,BB101,;BB100,ORD,HRG,4857,830,5887,0,0,,,,;BB101,HRG,BKK,6070,582,6652,0,0,,,,|AA100,,,7,1,EU,5887,0;AA101,0,0,,,X,6652,0;BB100,,,,,EU,5887,1;BB101,0,0,,,X,6652,1|0||AA100+BB100:none:0 AA101:none:0 BB101:none:0|AA100+BB100:none:0 AA101:none:0 BB101:none:0
Runde 13 abbruch-stehen schritte #10|AA103,BER,BKK,9222,703,,0,0,,,,;AA100,BKK,LHR,5068,776,,0,1,,ext,,;AA102,MAD,BER,8841,182,,0,0,,,,;AA101,LHR,MAD,8590,135,,0,0,,,,|AA103,1,0,,,EU,,0;AA100,,,,0,EU,,0;AA102,1,0,,,EU,,0;AA101,1,1,,,X,,0|0||AA100:uk:0 AA101:flew:0 AA102:flew:0 AA103:flew:0|AA100:uk:0 AA101+AA102+AA103:none:0
Runde 13 abbruch-annull schritte #11|AA101,MAD,IST,6372,247,,1,0,,,,;AA100,IST,MAD,5365,247,5612,0,0,,,,|AA101,1,1,0,0,X,,0;AA100,,,,,EU,5612,1|400||AA100:none:0 AA101:needsNotice:0|AA100:none:0 AA101:depends:400
Runde 13 stehen schritte #12|AA100,FRA,JFK,5053,516,5569,0,0,,,,;AA102,MAD,FRA,7566,149,,0,1,,,,;AA101,JFK,MAD,5925,483,6408,0,0,,,,;BB102,MAD,FRA,8066,149,8215,0,0,,,,|AA100,,,,,EU,5569,1;AA102,1,1,,1,X,8215,0;AA101,0,0,,,X,6408,1;BB102,1,1,,,X,8215,1|250||AA100+AA101+AA102:stay:0 BB102:none:0|AA100:none:0 AA101:none:0 AA102+BB102:likely:250
Runde 13 abbruch-stehen schritte #14|AA100,JFK,MAD,4839,483,,0,1,,,,|AA100,,,,0,EU,,0|600||AA100:carrier:0|AA100:likely:600
Runde 13 umweg-annull schritte #15|AA100,BKK,HAM,4501,719,,1,0,,,,;BB100,BKK,BRU,4651,60,4711,0,0,,,,;CC100,BRU,HAM,4791,77,5068,0,0,,,,|AA100,,,0,1,EU,5068,0;BB100,,,,,EU,4711,1;CC100,1,0,,,EU,5068,1|300||AA100:carrier:0 BB100+CC100:booking:0|AA100+BB100+CC100:depends:300
Runde 13 direkt-annull schritte #16|AA101,VIE,LHR,6387,138,,1,0,,,,;AA100,LHR,VIE,5508,138,5646,0,0,,,,;BB101,VIE,LHR,6342,138,6490,0,0,,,,|AA101,1,1,0,1,X,6490,0;AA100,,,,,X,5646,1;BB101,1,1,,,X,6490,1|0||AA100:none:0 AA101+BB101:needsNotice:0|AA100:none:0 AA101+BB101:none:0
Runde 13 abbruch-annull schritte #17|AA100,MUC,HAM,5048,86,,1,0,,,,;AA101,HAM,MUC,6393,86,,0,0,,,,|AA100,,,0,0,EU,,0;AA101,1,1,,,X,,0|250||AA100:needsNotice:0 AA101:flew:0|AA100:depends:250 AA101:none:0
Runde 13 umweg-stehen schritte #18|AA100,JFK,BKK,5440,1112,,0,1,,,,;BB100,JFK,BRU,5500,60,5560,0,0,,,,;CC100,BRU,BKK,5640,752,6392,0,0,,,,|AA100,,,,1,EU,6392,0;BB100,,,,,EU,5560,1;CC100,1,0,,,EU,6392,1|0||AA100:none:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-annull schritte #19|AA103,MAD,BER,7936,182,8118,0,0,,,,;AA102,HAM,MAD,5718,176,,0,0,,,,;AA101,VIE,HAM,5458,99,,1,0,,ext,,;AA100,BER,VIE,4920,80,5000,0,0,,,,;BB101,VIE,MAD,5608,178,5986,0,0,,,,|AA103,1,1,,,EU,8118,1;AA102,1,0,,,EU,5986,0;AA101,1,0,0,1,EU,,0;AA100,,,,,X,5000,1;BB101,1,0,,,EU,5986,1|400||AA100+AA101+AA102+BB101:stay:0 AA103:none:0|AA100+AA101+AA102+BB101:depends:400 AA103:none:0
Runde 13 annull schritte #20|AA101,HAM,MUC,5341,86,,1,0,,,,;AA102,MUC,VIE,9194,67,9261,0,0,,,,;AA100,VIE,HAM,5106,99,5210,0,0,,,,;BB101,HAM,MUC,5255,86,5341,0,0,,,,|AA101,1,0,0,1,EU,5341,0;AA102,1,1,,,X,9261,1;AA100,,,,,EU,5210,1;BB101,1,0,,,EU,5341,1|125||AA100+AA101+BB101:booking:0 AA102:none:0|AA100+AA101+BB101:depends:125 AA102:none:0
Runde 13 direkt-stehen schritte #21|AA101,IST,MAD,6342,247,6594,0,0,,,,;AA100,MAD,IST,5165,247,,0,1,,,,;BB100,MAD,IST,5225,247,5482,0,0,,,,|AA101,1,1,,,X,6594,1;AA100,,,,1,EU,5482,0;BB100,,,,,EU,5482,1|200||AA100+BB100:likely:200 AA101:none:0|AA100+BB100:likely:200 AA101:none:0
Runde 13 direkt-stehen schritte #22|AA100,MUC,BER,5019,75,,0,1,,ext,,;AA101,BER,HAM,5409,61,,0,0,,,,;BB100,MUC,HAM,5079,86,5175,0,0,,,,|AA100,,,,1,X,,0;AA101,1,0,,,EU,5175,0;BB100,,,,,X,5175,1|125||AA100+AA101:stay:0 BB100:none:0|AA100+AA101+BB100:likely:125
Runde 13 annull schritte #23|AA100,JFK,BER,5467,531,,1,0,,ext,,;AA101,BER,JFK,6599,531,7135,0,0,,,,;BB100,JFK,BER,5467,531,6008,0,0,,,,|AA100,,,7,1,X,6008,0;AA101,1,1,,,EU,7135,1;BB100,,,,,X,6008,1|0||AA100+BB100:none:0 AA101:none:0|AA100+BB100:none:0 AA101:none:0
Runde 13 abbruch-stehen schritte #24|AA102,BER,MAD,6757,182,,0,0,,,,;AA101,FRA,BER,6278,73,,0,0,,,,;AA100,MUC,FRA,4943,63,,0,1,,,,;AA103,MAD,MUC,7062,155,,0,0,,,,|AA102,1,0,,,EU,,0;AA101,0,1,,,X,,0;AA100,,,,0,X,,0;AA103,1,0,,,EU,,0|250||AA100+AA101+AA102+AA103:stay:0|AA100:likely:250 AA101+AA102+AA103:none:0
Runde 13 annull schritte #25|AA100,MAD,DXB,4917,474,,1,0,,ext,,;AA101,DXB,MAD,6438,474,6917,0,0,,,,;BB100,MAD,DXB,5417,474,6091,0,0,,,,|AA100,,,7,1,EU,6091,0;AA101,1,1,,,X,6917,1;BB100,,,,,EU,6091,1|300||AA100+BB100:depends:300 AA101:none:0|AA100+BB100:depends:300 AA101:none:0
Runde 13 direkt-annull schritte #26|AA101,HRG,ORD,5316,830,,0,0,,,,;AA100,DXB,HRG,4657,206,,1,0,,ext,,;BB100,DXB,ORD,5157,935,6092,0,0,,,,|AA101,1,0,,,EU,6092,0;AA100,,,0,1,EU,,0;BB100,,,,,EU,6092,1|0||AA100:none:0 BB100:none:0 AA101:none:0|AA100:none:0 BB100:none:0 AA101:none:0
Runde 13 umweg-stehen schritte #27|AA100,DXB,MAD,5721,474,,0,1,,ext,,;AA101,MAD,DXB,6921,474,7395,0,0,,,,;BB100,DXB,BRU,6221,60,6281,0,0,,,,;CC100,BRU,MAD,6361,141,6502,0,0,,,,|AA100,,,,1,EU,6502,0;AA101,1,1,,,EU,7395,1;BB100,,,,,EU,6281,1;CC100,1,0,,,EU,6502,1|600||AA100+BB100+CC100:carrier:0 AA101:none:0|AA100+BB100+CC100:likely:600 AA101:none:0
Runde 13 direkt-stehen schritte #28|AA100,FRA,LIS,5422,184,,0,1,,,,;BB100,FRA,LIS,5722,184,6106,0,0,,,,|AA100,,,,1,EU,6106,0;BB100,,,,,EU,6106,1|400||AA100:needsReroute:0 BB100:needsReroute:0|AA100+BB100:likely:400
Runde 13 umweg-stehen schritte #29|AA101,MAD,ORD,6031,558,6589,0,0,,,,;AA100,BKK,MAD,5009,824,,0,1,,,,;BB100,BKK,BRU,5309,60,5369,0,0,,,,;CC100,BRU,MAD,5449,141,5590,0,0,,,,|AA101,1,0,,,EU,6589,1;AA100,,,,1,EU,5590,0;BB100,,,,,EU,5369,1;CC100,1,0,,,EU,5590,1|0|unclear|AA100+AA101+BB100+CC100:booking:0|AA100+AA101+BB100+CC100:unclear:0
Runde 13 abbruch-stehen schritte #30|AA100,HAM,BER,5407,61,,0,1,,,,;AA101,BER,HAM,11207,61,,0,0,,,,|AA100,,,,0,EU,,0;AA101,0,1,,,X,,0|250||AA100:needsReroute:0 AA101:flew:0|AA100:likely:250 AA101:none:0
Runde 13 umweg-annull schritte #31|AA101,FRA,BER,6148,73,,0,0,,,BB101,;AA100,BER,FRA,5630,73,,1,0,,ext,,;BB100,BER,BRU,6130,60,6190,0,0,,,,;CC100,BRU,FRA,6270,63,6343,0,0,,,,;BB101,FRA,BER,6663,73,6736,0,0,,,,|AA101,1,1,,,EU,6736,0;AA100,,,0,1,EU,6343,0;BB100,,,,,EU,6190,1;CC100,1,0,,,EU,6343,1;BB101,1,1,,,EU,6736,1|0||AA100+BB100+CC100:none:0 AA101:none:0 BB101:none:0|AA100+BB100+CC100:none:0 AA101:none:0 BB101:none:0
Runde 13 stehen schritte #32|AA100,MAD,IST,5726,247,,0,1,,,,;AA102,MUC,MAD,8371,155,8526,0,0,,,,;AA101,IST,MUC,8007,159,8166,0,0,,,,;BB100,MAD,IST,6226,247,6473,0,0,,,,|AA100,,,,1,EU,6473,0;AA102,1,0,,,EU,8526,1;AA101,1,1,,,X,8166,1;BB100,,,,,EU,6473,1|400||AA100:needsReroute:0 BB100:none:0 AA101:none:0 AA102:none:0|AA100+BB100:likely:400 AA101:none:0 AA102:none:0
Runde 13 annull schritte #33|AA100,LIS,ORD,4841,535,5376,0,0,,,,;AA101,ORD,LIS,7239,535,,1,0,,,,;BB101,ORD,LIS,7239,535,7784,0,0,,,,|AA100,,,,,X,5376,1;AA101,0,1,7,1,EU,7784,0;BB101,0,1,,,EU,7784,1|0||AA100:none:0 AA101:carrier:0 BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 umweg-annull schritte #35|AA101,LIS,HAM,10347,209,10576,0,0,,,,;AA100,HAM,LIS,5090,209,,1,0,,,,;BB100,HAM,BRU,5150,60,5210,0,0,,,,;CC100,BRU,LIS,5290,172,5662,0,0,,,,|AA101,1,1,,,EU,10576,1;AA100,,,7,1,EU,5662,0;BB100,,,,,EU,5210,1;CC100,1,0,,,EU,5662,1|400||AA100:needsNotice:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:depends:400 AA101:none:0
Runde 13 annull schritte #36|AA102,MAD,BER,9105,182,9292,0,0,,,,;AA101,HRG,MAD,8601,326,8927,0,0,,,,;AA100,BER,HRG,5648,291,,1,0,,,,;BB100,BER,HRG,5948,291,6239,0,0,,,,|AA102,1,0,,,EU,9292,1;AA101,1,1,,,EU,8927,1;AA100,,,0,1,X,6239,0;BB100,,,,,X,6239,1|400||AA100:needsNotice:0 BB100:none:0 AA101:none:0 AA102:none:0|AA100+BB100:depends:400 AA101:none:0 AA102:none:0
Runde 13 abbruch-stehen schritte #37|AA100,HRG,BER,5739,291,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:carrier:0|AA100:likely:400
Runde 13 stehen schritte #38|AA100,MAD,HAM,4336,176,,0,1,,,,;BB100,MAD,HAM,4396,176,4572,0,0,,,,|AA100,,,,1,X,4572,0;BB100,,,,,X,4572,1|200||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:200
Runde 13 abbruch-stehen schritte #39|AA100,BER,VIE,4809,80,,0,1,,ext,,;AA101,VIE,BER,5634,80,,0,0,,,,|AA100,,,,0,EU,,0;AA101,1,1,,,EU,,0|250||AA100:needsReroute:0 AA101:flew:0|AA100:likely:250 AA101:none:0
Runde 13 stehen schritte #41|AA101,MAD,HAM,5994,176,,0,1,,ext,,;AA100,HAM,MAD,5271,176,5452,0,0,,,,;BB101,MAD,HAM,6054,176,6230,0,0,,,,|AA101,1,1,,1,EU,6230,0;AA100,,,,,EU,5452,1;BB101,1,1,,,EU,6230,1|200||AA100:none:0 AA101+BB101:likely:200|AA100:none:0 AA101+BB101:likely:200
Runde 13 stehen schritte #42|AA101,LIS,VIE,5861,217,,0,1,,,,;AA100,FRA,LIS,5482,184,5666,0,0,,,,;BB101,LIS,VIE,6161,217,6378,0,0,,,,|AA101,0,0,,1,EU,6378,0;AA100,,,,,X,5666,1;BB101,0,0,,,EU,6378,1|400||AA100+AA101+BB101:booking:0|AA100:none:0 AA101+BB101:likely:400
Runde 13 umweg-stehen schritte #43|AA100,FRA,HAM,5037,71,,0,1,,,,;BB100,FRA,BRU,5537,60,5597,0,0,,,,;CC100,BRU,HAM,5677,77,5954,0,0,,,,|AA100,,,,1,X,5954,0;BB100,,,,,X,5597,1;CC100,1,0,,,X,5954,1|250||AA100:needsReroute:0 BB100+CC100:booking:0|AA100+BB100+CC100:likely:250
Runde 13 umweg-annull schritte #44|AA103,HAM,LIS,6811,209,,0,0,,,BB103,;AA100,LIS,VIE,5584,217,5801,0,0,,,,;AA101,VIE,BER,5954,80,6039,0,0,,,,;AA102,BER,HAM,6559,61,,1,0,,,,;BB102,BER,BRU,6619,60,6679,0,0,,,,;CC102,BRU,HAM,6759,77,6846,0,0,,,,;BB103,HAM,LIS,7180,209,7389,0,0,,,,|AA103,1,0,,,EU,7389,0;AA100,,,,,X,5801,1;AA101,1,0,,,EU,6039,1;AA102,1,1,0,1,EU,6846,0;BB102,1,1,,,EU,6679,1;CC102,1,0,,,EU,6846,1;BB103,1,0,,,EU,7389,1|400||AA100+AA101+AA102+AA103+BB102+BB103+CC102:stay:0|AA100:none:0 AA101:none:0 AA102+AA103+BB102+BB103+CC102:depends:400
Runde 13 abbruch-stehen schritte #45|AA101,BER,IST,5636,169,,0,0,,,,;AA100,IST,BER,4506,169,,0,1,,,,|AA101,0,1,,,EU,,0;AA100,,,,0,X,,0|0||AA100:carrier:0 AA101:flew:0|AA100:none:0 AA101:none:0
Runde 13 direkt-annull schritte #46|AA101,FRA,HAM,5151,71,,1,0,,,,;AA100,LIS,FRA,4799,184,5003,0,0,,,,;BB101,FRA,HAM,5651,71,5722,0,0,,,,|AA101,1,0,0,1,X,5722,0;AA100,,,,,X,5003,1;BB101,1,0,,,X,5722,1|400||AA100+AA101+BB101:booking:0|AA100+AA101+BB101:depends:400
Runde 13 direkt-stehen schritte #47|AA102,VIE,MUC,6104,67,,0,0,,,,;AA101,MAD,VIE,5768,178,,0,0,,,,;AA100,BER,MAD,5449,182,,0,1,,ext,,;BB100,BER,MUC,5599,75,5874,0,0,,,,|AA102,1,0,,,X,5874,0;AA101,1,0,,,X,,0;AA100,,,,1,EU,,0;BB100,,,,,EU,5874,1|250||AA100+AA101+AA102:booking:0 BB100:needsReroute:0|AA100+AA101+AA102+BB100:depends:250
Runde 13 stehen schritte #48|AA100,HRG,LIS,4495,360,4855,0,0,,,,;AA101,LIS,HRG,5627,360,,0,1,,ext,,;BB101,LIS,HRG,5777,360,6137,0,0,,,,|AA100,,,,,X,4855,1;AA101,1,1,,1,EU,6137,0;BB101,1,1,,,EU,6137,1|300||AA100:none:0 AA101+BB101:likely:300|AA100:none:0 AA101+BB101:likely:300
Runde 13 direkt-annull schritte #50|AA101,HAM,JFK,5990,510,,1,0,,,,;AA100,MAD,HAM,5732,176,5908,0,0,,,,;BB101,HAM,JFK,6140,510,6650,0,0,,,,|AA101,1,0,0,1,EU,6650,0;AA100,,,,,EU,5908,1;BB101,1,0,,,EU,6650,1|300||AA100+AA101+BB101:booking:0|AA100+AA101+BB101:depends:300
Runde 13 stehen schritte #52|AA101,LIS,BKK,5051,863,,0,1,,ext,,;AA100,LHR,LIS,4575,160,4740,0,0,,,,;BB101,LIS,BKK,5351,863,6224,0,0,,,,|AA101,1,0,,1,EU,6224,0;AA100,,,,,EU,4740,1;BB101,1,0,,,EU,6224,1|0||AA100+AA101+BB101:stay:0|AA100+AA101+BB101:uk:0
Runde 13 abbruch-annull schritte #53|AA100,BER,LIS,4721,217,,1,0,,ext,,|AA100,,,7,0,EU,,0|0||AA100:none:0|AA100:none:0
Runde 13 stehen schritte #54|AA100,IST,HAM,5433,190,,0,1,,,,;BB100,IST,HAM,5933,190,6123,0,0,,,,|AA100,,,,1,EU,6123,0;BB100,,,,,EU,6123,1|400||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:400
Runde 13 stehen schritte #55|AA102,VIE,LIS,8383,217,8600,0,0,,,,;AA103,LIS,FRA,9051,184,9240,0,0,,,,;AA101,HAM,VIE,8071,99,8175,0,0,,,,;AA100,FRA,HAM,4457,71,,0,1,,,,;BB100,FRA,HAM,4517,71,4588,0,0,,,,|AA102,1,0,,,X,8600,1;AA103,1,0,,,X,9240,1;AA101,1,1,,,EU,8175,1;AA100,,,,1,EU,4588,0;BB100,,,,,EU,4588,1|125||AA100:needsReroute:0 BB100:none:0 AA101:none:0 AA102:none:0 AA103:none:0|AA100+BB100:likely:125 AA101:none:0 AA102:none:0 AA103:none:0
Runde 13 stehen schritte #56|AA100,FRA,BKK,4944,732,,0,1,,,,;BB100,FRA,BKK,5244,732,5976,0,0,,,,|AA100,,,,1,EU,5976,0;BB100,,,,,EU,5976,1|600||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:600
Runde 13 umweg-stehen schritte #57|AA100,BER,VIE,4519,80,,0,1,,,,;BB100,BER,BRU,4669,60,4729,0,0,,,,;CC100,BRU,VIE,4809,111,4920,0,0,,,,|AA100,,,,1,EU,4920,0;BB100,,,,,EU,4729,1;CC100,1,0,,,EU,4920,1|250||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:250
Runde 13 umweg-stehen schritte #58|AA100,MUC,FRA,4767,63,,0,1,,ext,,;BB100,MUC,BRU,5267,60,5327,0,0,,,,;CC100,BRU,FRA,5407,63,5470,0,0,,,,|AA100,,,,1,X,5470,0;BB100,,,,,X,5327,1;CC100,1,0,,,X,5470,1|250||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:250
Runde 13 annull schritte #59|AA101,MUC,JFK,6099,538,6637,0,0,,,,;AA102,JFK,LHR,6892,466,,1,0,,,,;AA100,LHR,MUC,5457,112,5574,0,0,,,,;BB102,JFK,LHR,7042,466,7708,0,0,,,,|AA101,1,1,,,X,6637,1;AA102,1,0,7,1,EU,7708,0;AA100,,,,,X,5574,1;BB102,1,0,,,EU,7708,1|250||AA100+AA101+AA102+BB102:stay:0|AA100:none:0 AA101+AA102+BB102:depends:250
Runde 13 umweg-annull schritte #60|AA100,FRA,BER,5351,73,,1,0,,,,;AA101,BER,VIE,5686,80,,0,0,,,BB101,;BB100,FRA,BRU,5651,60,5711,0,0,,,,;CC100,BRU,BER,5791,89,5880,0,0,,,,;BB101,BER,VIE,6217,80,6297,0,0,,,,|AA100,,,7,1,EU,5880,0;AA101,1,0,,,X,6297,0;BB100,,,,,EU,5711,1;CC100,1,0,,,EU,5880,1;BB101,1,0,,,X,6297,1|250||AA100+AA101+BB100+BB101+CC100:stay:0|AA100+AA101+BB100+BB101+CC100:depends:250
Runde 13 annull schritte #61|AA100,IST,LIS,5122,287,,1,0,,,,;BB100,IST,LIS,5272,287,5569,0,0,,,,|AA100,,,7,1,EU,5569,0;BB100,,,,,EU,5569,1|0||AA100:carrier:0 BB100:none:0|AA100+BB100:none:0
Runde 13 stehen schritte #63|AA100,MAD,MUC,5490,155,,0,1,,,,;BB100,MAD,MUC,5550,155,5705,0,0,,,,|AA100,,,,1,EU,5705,0;BB100,,,,,EU,5705,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 direkt-stehen schritte #64|AA101,JFK,IST,10596,657,11253,0,0,,,,;AA100,IST,JFK,4462,657,,0,1,,,,;BB100,IST,JFK,4522,657,5179,0,0,,,,|AA101,1,1,,,X,11253,1;AA100,,,,1,EU,5179,0;BB100,,,,,EU,5179,1|0||AA100:none:0 BB100:none:0 AA101:none:0|AA100:none:0 BB100:none:0 AA101:none:0
Runde 13 direkt-stehen schritte #65|AA100,MAD,VIE,5192,178,,0,1,,,,;AA101,VIE,LIS,5462,217,,0,0,,,,;BB100,MAD,LIS,5342,79,5421,0,0,,,,|AA100,,,,1,EU,,0;AA101,1,0,,,EU,5421,0;BB100,,,,,EU,5421,1|125||AA100+AA101:booking:0 BB100:none:0|AA100+AA101+BB100:likely:125
Runde 13 direkt-stehen schritte #67|AA100,FRA,MUC,4405,63,,0,1,,,,;BB100,FRA,MUC,4465,63,4538,0,0,,,,|AA100,,,,1,EU,4538,0;BB100,,,,,EU,4538,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 umweg-stehen schritte #68|AA100,IST,BER,5439,169,,0,1,,,,;BB100,IST,BRU,5739,60,5799,0,0,,,,;CC100,BRU,BER,5879,89,6168,0,0,,,,|AA100,,,,1,EU,6168,0;BB100,,,,,EU,5799,1;CC100,1,0,,,EU,6168,1|400||AA100:carrier:0 BB100+CC100:booking:0|AA100+BB100+CC100:likely:400
Runde 13 umweg-stehen schritte #70|AA100,HRG,MAD,5602,326,,0,1,,,,;BB100,HRG,BRU,5662,60,5722,0,0,,,,;CC100,BRU,MAD,5802,141,5953,0,0,,,,|AA100,,,,1,X,5953,0;BB100,,,,,X,5722,1;CC100,1,0,,,X,5953,1|0||AA100:carrier:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-stehen schritte #71|AA100,MUC,HAM,5331,86,,0,1,,ext,,;BB100,MUC,HAM,5391,86,5477,0,0,,,,|AA100,,,,1,EU,5477,0;BB100,,,,,EU,5477,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 abbruch-stehen schritte #72|AA100,MUC,BER,5641,75,,0,1,,,,;AA101,BER,MAD,5938,182,,0,0,,,,|AA100,,,,0,EU,,0;AA101,1,0,,,EU,,0|250||AA100+AA101:booking:0|AA100+AA101:likely:250
Runde 13 abbruch-stehen schritte #73|AA101,MUC,MAD,5434,155,,0,1,,ext,,;AA100,MAD,MUC,4542,155,4717,0,0,,,,|AA101,1,1,,0,X,,0;AA100,,,,,X,4717,1|250||AA100:none:0 AA101:needsReroute:0|AA100:none:0 AA101:likely:250
Runde 13 umweg-stehen schritte #77|AA101,BER,MUC,6108,75,,0,1,,,,;AA100,HRG,BER,5665,291,5956,0,0,,,,;BB101,BER,BRU,6168,60,6228,0,0,,,,;CC101,BRU,MUC,6308,85,6393,0,0,,,,|AA101,1,0,,1,X,6393,0;AA100,,,,,EU,5956,1;BB101,1,0,,,X,6228,1;CC101,1,0,,,X,6393,1|400||AA100+AA101+BB101+CC101:booking:0|AA100+AA101+BB101+CC101:likely:400
Runde 13 stehen schritte #79|AA100,HRG,ORD,5100,830,,0,1,,,,;BB100,HRG,ORD,5400,830,6230,0,0,,,,|AA100,,,,1,EU,6230,0;BB100,,,,,EU,6230,1|0||AA100:none:0 BB100:none:0|AA100:none:0 BB100:none:0
Runde 13 umweg-annull schritte #80|AA102,HAM,DXB,6020,415,6435,0,0,,,,;AA100,JFK,IST,4742,657,5404,0,0,,,,;AA103,DXB,VIE,6545,364,6914,0,0,,,,;AA101,IST,HAM,5550,190,,1,0,,,,;BB101,IST,BRU,5505,60,5565,0,0,,,,;CC101,BRU,HAM,5645,77,5722,0,0,,,,|AA102,1,0,,,EU,6435,1;AA100,,,,,X,5404,1;AA103,1,0,,,X,6914,1;AA101,1,0,7,1,EU,5722,0;BB101,1,0,,,EU,5565,1;CC101,1,0,,,EU,5722,1|0|unclear|AA100+AA101+AA102+AA103+BB101+CC101:stay:0|AA100+AA101+AA102+AA103+BB101+CC101:unclear:0
Runde 13 annull schritte #81|AA101,HRG,MUC,5984,272,,1,0,,ext,,;AA100,JFK,HRG,5034,763,5802,0,0,,,,;BB101,HRG,MUC,6134,272,6406,0,0,,,,|AA101,1,0,0,1,EU,6406,0;AA100,,,,,X,5802,1;BB101,1,0,,,EU,6406,1|0||AA100:none:0 AA101+BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 abbruch-annull schritte #82|AA100,FRA,IST,5699,181,5885,0,0,,,,;AA101,IST,FRA,7101,181,,1,0,,,,|AA100,,,,,X,5885,1;AA101,1,1,7,0,X,,0|0||AA100:none:0 AA101:carrier:0|AA100:none:0 AA101:none:0
Runde 13 umweg-stehen schritte #87|AA100,LIS,BER,4704,217,4926,0,0,,,,;AA101,BER,VIE,5278,80,,0,1,,,,;BB101,BER,BRU,5428,60,5488,0,0,,,,;CC101,BRU,VIE,5568,111,5879,0,0,,,,|AA100,,,,,EU,4926,1;AA101,1,0,,1,EU,5879,0;BB101,1,0,,,EU,5488,1;CC101,1,0,,,EU,5879,1|400||AA100+AA101+BB101+CC101:stay:0|AA100+AA101+BB101+CC101:likely:400
Runde 13 stehen schritte #88|AA100,VIE,MUC,4916,67,,0,1,,,,;BB100,VIE,MUC,5416,67,5483,0,0,,,,|AA100,,,,1,EU,5483,0;BB100,,,,,EU,5483,1|250||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:250
Runde 13 umweg-stehen schritte #93|AA103,VIE,ORD,12909,622,13536,0,0,,,,;AA100,ORD,FRA,5536,576,6112,0,0,,,,;AA101,FRA,MAD,11817,149,11966,0,0,,,,;AA102,MAD,VIE,12337,178,,0,1,,,,;BB102,MAD,BRU,12487,60,12547,0,0,,,,;CC102,BRU,VIE,12627,111,12738,0,0,,,,|AA103,0,0,,,EU,13536,1;AA100,,,,,X,6112,1;AA101,1,1,,,X,11966,1;AA102,0,0,,1,EU,12738,0;BB102,0,0,,,EU,12547,1;CC102,1,0,,,EU,12738,1|400||AA100:none:0 AA101+AA102+AA103+BB102+CC102:stay:0|AA100:none:0 AA101:none:0 AA102+BB102+CC102:likely:400 AA103:none:0
Runde 13 abbruch-annull schritte #95|AA102,IST,JFK,10965,657,,0,0,,,,;AA101,LIS,IST,6467,287,,1,0,,ext,,;AA100,JFK,LIS,5711,455,6166,0,0,,,,|AA102,1,1,,,EU,,0;AA101,1,0,0,0,EU,,0;AA100,,,,,X,6166,1|0||AA100:none:0 AA101:none:0 AA102:none:0|AA100:none:0 AA101:none:0 AA102:none:0
Runde 13 abbruch-stehen schritte #96|AA100,VIE,MAD,5154,178,,0,1,,,,|AA100,,,,0,X,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 direkt-annull schritte #97|AA100,HAM,MAD,5656,176,,1,0,,,,;BB100,HAM,MAD,5956,176,6142,0,0,,,,|AA100,,,7,1,EU,6142,0;BB100,,,,,EU,6142,1|400||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:400
Runde 13 annull schritte #98|AA100,VIE,MAD,5124,178,,1,0,,,,;BB100,VIE,MAD,5274,178,5652,0,0,,,,|AA100,,,7,1,EU,5652,0;BB100,,,,,EU,5652,1|400||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:400
Runde 13 direkt-stehen schritte #99|AA100,ORD,MAD,5131,558,,0,1,,,,;BB100,ORD,MAD,5281,558,5849,0,0,,,,|AA100,,,,1,EU,5849,0;BB100,,,,,EU,5849,1|300||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:300
Runde 13 abbruch-stehen schritte #100|AA100,MAD,VIE,5497,178,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 abbruch-annull schritte #101|AA101,MUC,ORD,4633,599,,1,0,,,,;AA100,IST,MUC,4361,159,4520,0,0,,,,|AA101,1,0,0,0,X,,0;AA100,,,,,EU,4520,1|0|unclear|AA100+AA101:booking:0|AA100+AA101:unclear:0
Runde 13 direkt-annull schritte #104|AA100,HAM,VIE,5476,99,,1,0,,,,;BB100,HAM,VIE,5536,99,5835,0,0,,,,|AA100,,,0,1,EU,5835,0;BB100,,,,,EU,5835,1|250||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:250
Runde 13 annull schritte #106|AA100,LIS,HAM,4738,209,,1,0,,,,;BB100,LIS,HAM,4738,209,5147,0,0,,,,|AA100,,,0,1,X,5147,0;BB100,,,,,X,5147,1|400||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:400
Runde 13 umweg-annull schritte #110|AA100,HRG,JFK,5182,763,,1,0,,,,;BB100,HRG,BRU,5137,60,5197,0,0,,,,;CC100,BRU,JFK,5277,492,5769,0,0,,,,|AA100,,,7,1,EU,5769,0;BB100,,,,,EU,5197,1;CC100,1,0,,,EU,5769,1|0||BB100:none:0 AA100:none:0 CC100:none:0|BB100:none:0 AA100:none:0 CC100:none:0
Runde 13 umweg-stehen schritte #112|AA100,VIE,MAD,5706,178,,0,1,,,,;BB100,VIE,BRU,5766,60,5826,0,0,,,,;CC100,BRU,MAD,5906,141,6047,0,0,,,,|AA100,,,,1,EU,6047,0;BB100,,,,,EU,5826,1;CC100,1,0,,,EU,6047,1|200||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:200
Runde 13 abbruch-annull schritte #113|AA100,BKK,MUC,4760,716,,1,0,,,,;AA101,MUC,BKK,6234,716,,0,0,,,,|AA100,,,7,0,EU,,0;AA101,1,1,,,EU,,0|600||AA100:carrier:0 AA101:flew:0|AA100:depends:600 AA101:none:0
Runde 13 direkt-annull schritte #118|AA100,LIS,DXB,5424,512,,1,0,,,,;BB100,LIS,DXB,5924,512,6436,0,0,,,,|AA100,,,7,1,EU,6436,0;BB100,,,,,EU,6436,1|600||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:600
Runde 13 direkt-annull schritte #120|AA100,BER,LHR,4409,113,,1,0,,,,;BB100,BER,LHR,4364,113,4477,0,0,,,,|AA100,,,7,1,X,4477,0;BB100,,,,,X,4477,1|0||BB100:none:0 AA100:needsNotice:0|AA100+BB100:none:0
Runde 13 abbruch-stehen schritte #121|AA100,LIS,FRA,4449,184,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 annull schritte #123|AA100,MAD,ORD,5618,558,,1,0,,,,;BB100,MAD,ORD,5618,558,6376,0,0,,,,|AA100,,,7,1,EU,6376,0;BB100,,,,,EU,6376,1|300||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:300
Runde 13 direkt-annull schritte #127|AA100,LIS,VIE,4615,217,,1,0,,,,;BB100,LIS,VIE,4915,217,5132,0,0,,,,|AA100,,,7,1,X,5132,0;BB100,,,,,X,5132,1|400||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:400
Runde 13 abbruch-annull schritte #128|AA101,BKK,MUC,5591,716,,1,0,,,,;AA100,LIS,BKK,4363,863,5226,0,0,,,,|AA101,1,0,7,0,X,,0;AA100,,,,,EU,5226,1|400||AA100+AA101:stay:0|AA100+AA101:depends:400
Runde 13 abbruch-annull schritte #131|AA100,BER,HAM,5328,61,,1,0,,ext,,|AA100,,,7,0,X,,0|0||AA100:none:0|AA100:none:0
Runde 13 abbruch-annull schritte #133|AA100,MUC,BER,5605,75,,1,0,,,,|AA100,,,7,0,X,,0|250||AA100:needsNotice:0|AA100:depends:250
Runde 13 abbruch-annull schritte #137|AA100,MUC,HRG,5570,272,,1,0,,,,|AA100,,,0,0,EU,,0|400||AA100:needsNotice:0|AA100:depends:400
Runde 13 direkt-annull schritte #140|AA100,DXB,BER,5509,394,,1,0,,,,;BB100,DXB,BER,5464,394,5868,0,0,,,,|AA100,,,0,1,EU,5868,0;BB100,,,,,EU,5868,1|0||BB100:none:0 AA100:carrier:0|AA100+BB100:none:0
Runde 13 abbruch-annull schritte #141|AA100,MAD,HRG,4882,326,,1,0,,,,|AA100,,,7,0,EU,,0|600||AA100:needsNotice:0|AA100:depends:600
Runde 13 direkt-annull schritte #143|AA100,BER,FRA,5078,73,,1,0,,ext,,;BB100,BER,FRA,5228,73,5301,0,0,,,,|AA100,,,0,1,EU,5301,0;BB100,,,,,EU,5301,1|0||AA100:none:0 BB100:none:0|AA100:none:0 BB100:none:0
Runde 13 abbruch-annull schritte #149|AA100,VIE,LIS,4607,217,,1,0,,,,|AA100,,,7,0,EU,,0|400||AA100:needsNotice:0|AA100:depends:400
Runde 13 umweg-annull schritte #155|AA100,HAM,LIS,4411,209,,1,0,,,,;BB100,HAM,BRU,4366,60,4426,0,0,,,,;CC100,BRU,LIS,4506,172,4678,0,0,,,,|AA100,,,0,1,EU,4678,0;BB100,,,,,EU,4426,1;CC100,1,0,,,EU,4678,1|0||BB100:none:0 AA100:needsNotice:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 direkt-stehen schritte #163|AA100,LIS,BER,4728,217,,0,1,,,,;BB100,LIS,BER,4788,217,5005,0,0,,,,|AA100,,,,1,X,5005,0;BB100,,,,,X,5005,1|200||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:200
Runde 13 umweg-annull schritte #166|AA100,MAD,MUC,5322,155,,1,0,,ext,,;BB100,MAD,BRU,5822,60,5882,0,0,,,,;CC100,BRU,MUC,5962,85,6047,0,0,,,,|AA100,,,7,1,EU,6047,0;BB100,,,,,EU,5882,1;CC100,1,0,,,EU,6047,1|0||AA100:none:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-stehen schritte #180|AA100,MAD,BER,5054,182,,0,1,,,,;BB100,MAD,BER,5114,182,5496,0,0,,,,|AA100,,,,1,EU,5496,0;BB100,,,,,EU,5496,1|400||AA100:needsReroute:0 BB100:needsReroute:0|AA100+BB100:likely:400
Runde 13 umweg-annull schritte #185|AA100,JFK,BER,5331,531,,1,0,,,,;BB100,JFK,BRU,5286,60,5346,0,0,,,,;CC100,BRU,BER,5426,89,5515,0,0,,,,|AA100,,,0,1,EU,5515,0;BB100,,,,,EU,5346,1;CC100,1,0,,,EU,5515,1|0||BB100:none:0 AA100:carrier:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 umweg-annull schritte #202|AA100,FRA,VIE,5580,87,,1,0,,,,;BB100,FRA,BRU,5880,60,5940,0,0,,,,;CC100,BRU,VIE,6020,111,6131,0,0,,,,|AA100,,,0,1,X,6131,0;BB100,,,,,X,5940,1;CC100,1,0,,,X,6131,1|250||AA100:needsNotice:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:depends:250
Runde 13 annull schritte #209|AA100,FRA,IST,5187,181,,1,0,,,,;BB100,FRA,IST,5097,181,5478,0,0,,,,|AA100,,,7,1,X,5478,0;BB100,,,,,X,5478,1|400||BB100:needsReroute:0 AA100:needsNotice:0|AA100+BB100:depends:400
Runde 13 abbruch-stehen schritte #222|AA100,HAM,JFK,4410,510,,0,1,,,,|AA100,,,,0,EU,,0|600||AA100:needsReroute:0|AA100:likely:600
Runde 13 umweg-annull schritte #225|AA100,MAD,BER,4729,182,,1,0,,,,;BB100,MAD,BRU,4789,60,4849,0,0,,,,;CC100,BRU,BER,4929,89,5028,0,0,,,,|AA100,,,7,1,X,5028,0;BB100,,,,,X,4849,1;CC100,1,0,,,X,5028,1|0||AA100:needsNotice:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 annull schritte #237|AA100,HAM,VIE,4459,99,,1,0,,,,;BB100,HAM,VIE,4759,99,4868,0,0,,,,|AA100,,,7,1,EU,4868,0;BB100,,,,,EU,4868,1|250||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:250
Runde 13 abbruch-stehen schritte #238|AA100,MAD,MUC,5375,155,,0,1,,,,|AA100,,,,0,EU,,0|250||AA100:needsReroute:0|AA100:likely:250
Runde 13 annull schritte #239|AA100,DXB,IST,4903,272,,1,0,,,,;BB100,DXB,IST,4813,272,5285,0,0,,,,|AA100,,,7,1,EU,5285,0;BB100,,,,,EU,5285,1|0||BB100:none:0 AA100:none:0|BB100:none:0 AA100:none:0
Runde 13 direkt-stehen schritte #241|AA100,MUC,LHR,5253,112,,0,1,,,,;BB100,MUC,LHR,5553,112,5665,0,0,,,,|AA100,,,,1,X,5665,0;BB100,,,,,X,5665,1|250||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:250
Runde 13 umweg-stehen hand #0|AA100,FRA,HAM,4983,71,,0,1,,,,;AA101,HAM,FRA,7159,71,7230,0,0,,,,;BB100,FRA,BRU,5043,60,5103,0,0,,,,;CC100,BRU,HAM,5183,77,5460,0,0,,,,|AA100,,,,1,EU,5460,0;AA101,1,1,,,EU,7230,1;BB100,,,,,EU,5103,1;CC100,1,0,,,EU,5460,1|250||AA100:needsReroute:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:likely:250 AA101:none:0
Runde 13 direkt-annull hand #1|AA100,FRA,MAD,4384,149,4533,0,0,,,,;AA101,MAD,MUC,4756,155,,1,0,,ext,,;BB101,MAD,MUC,5256,155,5411,0,0,,,,|AA100,,,,,X,4533,1;AA101,1,0,0,1,EU,5411,0;BB101,1,0,,,EU,5411,1|0||AA100:none:0 AA101+BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 umweg-stehen hand #2|AA101,MAD,LHR,10033,135,,0,1,,,,;AA100,LHR,MAD,5050,135,5185,0,0,,,,;BB101,MAD,BRU,10093,60,10153,0,0,,,,;CC101,BRU,LHR,10233,66,10299,0,0,,,,|AA101,1,1,,1,X,10299,0;AA100,,,,,EU,5185,1;BB101,1,1,,,X,10153,1;CC101,1,0,,,X,10299,1|250||AA100:none:0 AA101:needsReroute:0 BB101:none:0 CC101:none:0|AA100:none:0 AA101+BB101+CC101:likely:250
Runde 13 umweg-annull hand #3|AA101,LHR,JFK,9265,466,,1,0,,,,;AA100,IST,LHR,4679,231,4910,0,0,,,,;AA102,JFK,IST,9880,657,,0,0,,,,;BB101,LHR,BRU,9565,60,9625,0,0,,,,;CC101,BRU,JFK,9705,492,10207,0,0,,,,;BB102,JFK,IST,10479,657,11146,0,0,,,,|AA101,1,1,7,1,EU,10207,0;AA100,,,,,EU,4910,1;AA102,1,0,,,EU,11146,0;BB101,1,1,,,EU,9625,1;CC101,1,0,,,EU,10207,1;BB102,1,0,,,EU,11146,1|0||AA100:none:0 AA101+AA102+BB101+BB102+CC101:booking:0|AA100:none:0 AA101+AA102+BB101+BB102+CC101:uk:0
Runde 13 direkt-stehen hand #4|AA101,LHR,ORD,4934,528,,0,0,,,,;AA100,HRG,LHR,4381,342,,0,1,,,,;AA103,FRA,HRG,10470,295,10765,0,0,,,,;AA102,ORD,FRA,5587,576,,0,0,,,,;BB100,HRG,FRA,4881,295,5186,0,0,,,,|AA101,1,0,,,EU,,0;AA100,,,,1,X,,0;AA103,1,1,,,EU,10765,1;AA102,1,0,,,X,5186,0;BB100,,,,,X,5186,1|0|unclear|AA100+AA101+AA102:booking:0 BB100:none:0 AA103:none:0|AA100+AA101+AA102:unclear:0 BB100:none:0 AA103:none:0
Runde 13 stehen hand #5|AA100,ORD,HAM,4605,565,,0,1,,,,;BB100,ORD,HAM,4905,565,5480,0,0,,,,|AA100,,,,1,EU,5480,0;BB100,,,,,EU,5480,1|600||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:600
Runde 13 abbruch-annull hand #6|AA100,MAD,MUC,4780,155,,1,0,,,,|AA100,,,0,0,EU,,0|250||AA100:needsNotice:0|AA100:depends:250
Runde 13 umweg-annull hand #7|AA101,HRG,IST,8332,165,8497,0,0,,,,;AA100,IST,HRG,4452,165,,1,0,,,,;BB100,IST,BRU,4602,60,4662,0,0,,,,;CC100,BRU,HRG,4742,317,5259,0,0,,,,|AA101,1,1,,,X,8497,1;AA100,,,0,1,EU,5259,0;BB100,,,,,EU,4662,1;CC100,1,0,,,EU,5259,1|0||AA100:none:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:none:0 AA101:none:0
Runde 13 direkt-stehen hand #8|AA101,BER,LHR,8036,113,,0,1,,,,;AA100,LHR,BER,4326,113,4444,0,0,,,,;BB101,BER,LHR,8536,113,8649,0,0,,,,|AA101,1,1,,1,X,8649,0;AA100,,,,,X,4444,1;BB101,1,1,,,X,8649,1|250||AA100:none:0 AA101:needsReroute:0 BB101:none:0|AA100:none:0 AA101+BB101:likely:250
Runde 13 direkt-annull hand #9|AA100,ORD,HRG,4707,830,,1,0,,,,;AA101,HRG,BKK,5633,582,,0,0,,,,;BB100,ORD,HRG,4857,830,5887,0,0,,,,;BB101,HRG,BKK,6070,582,6652,0,0,,,,|AA100,,,7,1,EU,5887,0;AA101,0,0,,,X,6652,0;BB100,,,,,EU,5887,1;BB101,0,0,,,X,6652,1|0||AA100+BB100:none:0 AA101:none:0 BB101:none:0|AA100+BB100:none:0 AA101:none:0 BB101:none:0
Runde 13 abbruch-stehen hand #10|AA103,BER,BKK,9222,703,,0,0,,,,;AA100,BKK,LHR,5068,776,,0,1,,ext,,;AA102,MAD,BER,8841,182,,0,0,,,,;AA101,LHR,MAD,8590,135,,0,0,,,,|AA103,1,0,,,EU,,0;AA100,,,,0,EU,,0;AA102,1,0,,,EU,,0;AA101,1,1,,,X,,0|0||AA100:uk:0 AA101:flew:0 AA102:flew:0 AA103:flew:0|AA100:uk:0 AA101+AA102+AA103:none:0
Runde 13 abbruch-annull hand #11|AA101,MAD,IST,6372,247,,1,0,,,,;AA100,IST,MAD,5365,247,5612,0,0,,,,|AA101,1,1,0,0,X,,0;AA100,,,,,EU,5612,1|400||AA100:none:0 AA101:needsNotice:0|AA100:none:0 AA101:depends:400
Runde 13 stehen hand #12|AA100,FRA,JFK,5053,516,5569,0,0,,,,;AA102,MAD,FRA,7566,149,,0,1,,,,;AA101,JFK,MAD,5925,483,6408,0,0,,,,;BB102,MAD,FRA,8066,149,8215,0,0,,,,|AA100,,,,,EU,5569,1;AA102,1,1,,1,X,8215,0;AA101,0,0,,,X,6408,1;BB102,1,1,,,X,8215,1|250||AA100+AA101+AA102:stay:0 BB102:none:0|AA100:none:0 AA101:none:0 AA102+BB102:likely:250
Runde 13 abbruch-stehen hand #14|AA100,JFK,MAD,4839,483,,0,1,,,,|AA100,,,,0,EU,,0|600||AA100:carrier:0|AA100:likely:600
Runde 13 umweg-annull hand #15|AA100,BKK,HAM,4501,719,,1,0,,,,;BB100,BKK,BRU,4651,60,4711,0,0,,,,;CC100,BRU,HAM,4791,77,5068,0,0,,,,|AA100,,,0,1,EU,5068,0;BB100,,,,,EU,4711,1;CC100,1,0,,,EU,5068,1|300||AA100:carrier:0 BB100+CC100:booking:0|AA100+BB100+CC100:depends:300
Runde 13 direkt-annull hand #16|AA101,VIE,LHR,6387,138,,1,0,,,,;AA100,LHR,VIE,5508,138,5646,0,0,,,,;BB101,VIE,LHR,6342,138,6490,0,0,,,,|AA101,1,1,0,1,X,6490,0;AA100,,,,,X,5646,1;BB101,1,1,,,X,6490,1|0||AA100:none:0 AA101+BB101:needsNotice:0|AA100:none:0 AA101+BB101:none:0
Runde 13 abbruch-annull hand #17|AA100,MUC,HAM,5048,86,,1,0,,,,;AA101,HAM,MUC,6393,86,,0,0,,,,|AA100,,,0,0,EU,,0;AA101,1,1,,,X,,0|250||AA100:needsNotice:0 AA101:flew:0|AA100:depends:250 AA101:none:0
Runde 13 umweg-stehen hand #18|AA100,JFK,BKK,5440,1112,,0,1,,,,;BB100,JFK,BRU,5500,60,5560,0,0,,,,;CC100,BRU,BKK,5640,752,6392,0,0,,,,|AA100,,,,1,EU,6392,0;BB100,,,,,EU,5560,1;CC100,1,0,,,EU,6392,1|0||AA100:none:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-annull hand #19|AA103,MAD,BER,7936,182,8118,0,0,,,,;AA102,HAM,MAD,5718,176,,0,0,,,,;AA101,VIE,HAM,5458,99,,1,0,,ext,,;AA100,BER,VIE,4920,80,5000,0,0,,,,;BB101,VIE,MAD,5608,178,5986,0,0,,,,|AA103,1,1,,,EU,8118,1;AA102,1,0,,,EU,5986,0;AA101,1,0,0,1,EU,,0;AA100,,,,,X,5000,1;BB101,1,0,,,EU,5986,1|400||AA100+AA101+AA102+BB101:stay:0 AA103:none:0|AA100+AA101+AA102+BB101:depends:400 AA103:none:0
Runde 13 annull hand #20|AA101,HAM,MUC,5341,86,,1,0,,,,;AA102,MUC,VIE,9194,67,9261,0,0,,,,;AA100,VIE,HAM,5106,99,5210,0,0,,,,;BB101,HAM,MUC,5255,86,5341,0,0,,,,|AA101,1,0,0,1,EU,5341,0;AA102,1,1,,,X,9261,1;AA100,,,,,EU,5210,1;BB101,1,0,,,EU,5341,1|125||AA100+AA101+BB101:booking:0 AA102:none:0|AA100+AA101+BB101:depends:125 AA102:none:0
Runde 13 direkt-stehen hand #21|AA101,IST,MAD,6342,247,6594,0,0,,,,;AA100,MAD,IST,5165,247,,0,1,,,,;BB100,MAD,IST,5225,247,5482,0,0,,,,|AA101,1,1,,,X,6594,1;AA100,,,,1,EU,5482,0;BB100,,,,,EU,5482,1|200||AA100+BB100:likely:200 AA101:none:0|AA100+BB100:likely:200 AA101:none:0
Runde 13 direkt-stehen hand #22|AA100,MUC,BER,5019,75,,0,1,,ext,,;AA101,BER,HAM,5409,61,,0,0,,,,;BB100,MUC,HAM,5079,86,5175,0,0,,,,|AA100,,,,1,X,,0;AA101,1,0,,,EU,5175,0;BB100,,,,,X,5175,1|125||AA100+AA101:stay:0 BB100:none:0|AA100+AA101+BB100:likely:125
Runde 13 annull hand #23|AA100,JFK,BER,5467,531,,1,0,,ext,,;AA101,BER,JFK,6599,531,7135,0,0,,,,;BB100,JFK,BER,5467,531,6008,0,0,,,,|AA100,,,7,1,X,6008,0;AA101,1,1,,,EU,7135,1;BB100,,,,,X,6008,1|0||AA100+BB100:none:0 AA101:none:0|AA100+BB100:none:0 AA101:none:0
Runde 13 abbruch-stehen hand #24|AA102,BER,MAD,6757,182,,0,0,,,,;AA101,FRA,BER,6278,73,,0,0,,,,;AA100,MUC,FRA,4943,63,,0,1,,,,;AA103,MAD,MUC,7062,155,,0,0,,,,|AA102,1,0,,,EU,,0;AA101,0,1,,,X,,0;AA100,,,,0,X,,0;AA103,1,0,,,EU,,0|250||AA100+AA101+AA102+AA103:stay:0|AA100:likely:250 AA101+AA102+AA103:none:0
Runde 13 annull hand #25|AA100,MAD,DXB,4917,474,,1,0,,ext,,;AA101,DXB,MAD,6438,474,6917,0,0,,,,;BB100,MAD,DXB,5417,474,6091,0,0,,,,|AA100,,,7,1,EU,6091,0;AA101,1,1,,,X,6917,1;BB100,,,,,EU,6091,1|300||AA100+BB100:depends:300 AA101:none:0|AA100+BB100:depends:300 AA101:none:0
Runde 13 direkt-annull hand #26|AA101,HRG,ORD,5316,830,,0,0,,,,;AA100,DXB,HRG,4657,206,,1,0,,ext,,;BB100,DXB,ORD,5157,935,6092,0,0,,,,|AA101,1,0,,,EU,6092,0;AA100,,,0,1,EU,,0;BB100,,,,,EU,6092,1|0||AA100:none:0 BB100:none:0 AA101:none:0|AA100:none:0 BB100:none:0 AA101:none:0
Runde 13 umweg-stehen hand #27|AA100,DXB,MAD,5721,474,,0,1,,ext,,;AA101,MAD,DXB,6921,474,7395,0,0,,,,;BB100,DXB,BRU,6221,60,6281,0,0,,,,;CC100,BRU,MAD,6361,141,6502,0,0,,,,|AA100,,,,1,EU,6502,0;AA101,1,1,,,EU,7395,1;BB100,,,,,EU,6281,1;CC100,1,0,,,EU,6502,1|600||AA100+BB100+CC100:carrier:0 AA101:none:0|AA100+BB100+CC100:likely:600 AA101:none:0
Runde 13 direkt-stehen hand #28|AA100,FRA,LIS,5422,184,,0,1,,,,;BB100,FRA,LIS,5722,184,6106,0,0,,,,|AA100,,,,1,EU,6106,0;BB100,,,,,EU,6106,1|400||AA100:needsReroute:0 BB100:needsReroute:0|AA100+BB100:likely:400
Runde 13 umweg-stehen hand #29|AA101,MAD,ORD,6031,558,6589,0,0,,,,;AA100,BKK,MAD,5009,824,,0,1,,,,;BB100,BKK,BRU,5309,60,5369,0,0,,,,;CC100,BRU,MAD,5449,141,5590,0,0,,,,|AA101,1,0,,,EU,6589,1;AA100,,,,1,EU,5590,0;BB100,,,,,EU,5369,1;CC100,1,0,,,EU,5590,1|0|unclear|AA100+AA101+BB100+CC100:booking:0|AA100+AA101+BB100+CC100:unclear:0
Runde 13 abbruch-stehen hand #30|AA100,HAM,BER,5407,61,,0,1,,,,;AA101,BER,HAM,11207,61,,0,0,,,,|AA100,,,,0,EU,,0;AA101,0,1,,,X,,0|250||AA100:needsReroute:0 AA101:flew:0|AA100:likely:250 AA101:none:0
Runde 13 umweg-annull hand #31|AA101,FRA,BER,6148,73,,0,0,,,,;AA100,BER,FRA,5630,73,,1,0,,ext,,;BB100,BER,BRU,6130,60,6190,0,0,,,,;CC100,BRU,FRA,6270,63,6343,0,0,,,,;BB101,FRA,BER,6663,73,6736,0,0,,,,|AA101,1,1,,,EU,6736,0;AA100,,,0,1,EU,6343,0;BB100,,,,,EU,6190,1;CC100,1,0,,,EU,6343,1;BB101,1,1,,,EU,6736,1|0||AA100+BB100+CC100:none:0 AA101:flew:0 BB101:none:0|AA100+BB100+CC100:none:0 AA101:none:0 BB101:none:0
Runde 13 stehen hand #32|AA100,MAD,IST,5726,247,,0,1,,,,;AA102,MUC,MAD,8371,155,8526,0,0,,,,;AA101,IST,MUC,8007,159,8166,0,0,,,,;BB100,MAD,IST,6226,247,6473,0,0,,,,|AA100,,,,1,EU,6473,0;AA102,1,0,,,EU,8526,1;AA101,1,1,,,X,8166,1;BB100,,,,,EU,6473,1|400||AA100:needsReroute:0 BB100:none:0 AA101:none:0 AA102:none:0|AA100+BB100:likely:400 AA101:none:0 AA102:none:0
Runde 13 annull hand #33|AA100,LIS,ORD,4841,535,5376,0,0,,,,;AA101,ORD,LIS,7239,535,,1,0,,,,;BB101,ORD,LIS,7239,535,7784,0,0,,,,|AA100,,,,,X,5376,1;AA101,0,1,7,1,EU,7784,0;BB101,0,1,,,EU,7784,1|0||AA100:none:0 AA101:carrier:0 BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 umweg-annull hand #35|AA101,LIS,HAM,10347,209,10576,0,0,,,,;AA100,HAM,LIS,5090,209,,1,0,,,,;BB100,HAM,BRU,5150,60,5210,0,0,,,,;CC100,BRU,LIS,5290,172,5662,0,0,,,,|AA101,1,1,,,EU,10576,1;AA100,,,7,1,EU,5662,0;BB100,,,,,EU,5210,1;CC100,1,0,,,EU,5662,1|400||AA100:needsNotice:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:depends:400 AA101:none:0
Runde 13 annull hand #36|AA102,MAD,BER,9105,182,9292,0,0,,,,;AA101,HRG,MAD,8601,326,8927,0,0,,,,;AA100,BER,HRG,5648,291,,1,0,,,,;BB100,BER,HRG,5948,291,6239,0,0,,,,|AA102,1,0,,,EU,9292,1;AA101,1,1,,,EU,8927,1;AA100,,,0,1,X,6239,0;BB100,,,,,X,6239,1|400||AA100:needsNotice:0 BB100:none:0 AA101:none:0 AA102:none:0|AA100+BB100:depends:400 AA101:none:0 AA102:none:0
Runde 13 abbruch-stehen hand #37|AA100,HRG,BER,5739,291,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:carrier:0|AA100:likely:400
Runde 13 stehen hand #38|AA100,MAD,HAM,4336,176,,0,1,,,,;BB100,MAD,HAM,4396,176,4572,0,0,,,,|AA100,,,,1,X,4572,0;BB100,,,,,X,4572,1|200||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:200
Runde 13 abbruch-stehen hand #39|AA100,BER,VIE,4809,80,,0,1,,ext,,;AA101,VIE,BER,5634,80,,0,0,,,,|AA100,,,,0,EU,,0;AA101,1,1,,,EU,,0|250||AA100:needsReroute:0 AA101:flew:0|AA100:likely:250 AA101:none:0
Runde 13 stehen hand #41|AA101,MAD,HAM,5994,176,,0,1,,ext,,;AA100,HAM,MAD,5271,176,5452,0,0,,,,;BB101,MAD,HAM,6054,176,6230,0,0,,,,|AA101,1,1,,1,EU,6230,0;AA100,,,,,EU,5452,1;BB101,1,1,,,EU,6230,1|200||AA100:none:0 AA101+BB101:likely:200|AA100:none:0 AA101+BB101:likely:200
Runde 13 stehen hand #42|AA101,LIS,VIE,5861,217,,0,1,,,,;AA100,FRA,LIS,5482,184,5666,0,0,,,,;BB101,LIS,VIE,6161,217,6378,0,0,,,,|AA101,0,0,,1,EU,6378,0;AA100,,,,,X,5666,1;BB101,0,0,,,EU,6378,1|400||AA100+AA101+BB101:booking:0|AA100:none:0 AA101+BB101:likely:400
Runde 13 umweg-stehen hand #43|AA100,FRA,HAM,5037,71,,0,1,,,,;BB100,FRA,BRU,5537,60,5597,0,0,,,,;CC100,BRU,HAM,5677,77,5954,0,0,,,,|AA100,,,,1,X,5954,0;BB100,,,,,X,5597,1;CC100,1,0,,,X,5954,1|250||AA100:needsReroute:0 BB100+CC100:booking:0|AA100+BB100+CC100:likely:250
Runde 13 umweg-annull hand #44|AA103,HAM,LIS,6811,209,,0,0,,,,;AA100,LIS,VIE,5584,217,5801,0,0,,,,;AA101,VIE,BER,5954,80,6039,0,0,,,,;AA102,BER,HAM,6559,61,,1,0,,,,;BB102,BER,BRU,6619,60,6679,0,0,,,,;CC102,BRU,HAM,6759,77,6846,0,0,,,,;BB103,HAM,LIS,7180,209,7389,0,0,,,,|AA103,1,0,,,EU,7389,0;AA100,,,,,X,5801,1;AA101,1,0,,,EU,6039,1;AA102,1,1,0,1,EU,6846,0;BB102,1,1,,,EU,6679,1;CC102,1,0,,,EU,6846,1;BB103,1,0,,,EU,7389,1|400||AA100+AA101+AA102+AA103+BB102+BB103+CC102:stay:0|AA100:none:0 AA101:none:0 AA102+AA103+BB102+BB103+CC102:depends:400
Runde 13 abbruch-stehen hand #45|AA101,BER,IST,5636,169,,0,0,,,,;AA100,IST,BER,4506,169,,0,1,,,,|AA101,0,1,,,EU,,0;AA100,,,,0,X,,0|0||AA100:carrier:0 AA101:flew:0|AA100:none:0 AA101:none:0
Runde 13 direkt-annull hand #46|AA101,FRA,HAM,5151,71,,1,0,,,,;AA100,LIS,FRA,4799,184,5003,0,0,,,,;BB101,FRA,HAM,5651,71,5722,0,0,,,,|AA101,1,0,0,1,X,5722,0;AA100,,,,,X,5003,1;BB101,1,0,,,X,5722,1|400||AA100+AA101+BB101:booking:0|AA100+AA101+BB101:depends:400
Runde 13 direkt-stehen hand #47|AA102,VIE,MUC,6104,67,,0,0,,,,;AA101,MAD,VIE,5768,178,,0,0,,,,;AA100,BER,MAD,5449,182,,0,1,,ext,,;BB100,BER,MUC,5599,75,5874,0,0,,,,|AA102,1,0,,,X,5874,0;AA101,1,0,,,X,,0;AA100,,,,1,EU,,0;BB100,,,,,EU,5874,1|250||AA100+AA101+AA102:booking:0 BB100:needsReroute:0|AA100+AA101+AA102+BB100:depends:250
Runde 13 stehen hand #48|AA100,HRG,LIS,4495,360,4855,0,0,,,,;AA101,LIS,HRG,5627,360,,0,1,,ext,,;BB101,LIS,HRG,5777,360,6137,0,0,,,,|AA100,,,,,X,4855,1;AA101,1,1,,1,EU,6137,0;BB101,1,1,,,EU,6137,1|300||AA100:none:0 AA101+BB101:likely:300|AA100:none:0 AA101+BB101:likely:300
Runde 13 direkt-annull hand #50|AA101,HAM,JFK,5990,510,,1,0,,,,;AA100,MAD,HAM,5732,176,5908,0,0,,,,;BB101,HAM,JFK,6140,510,6650,0,0,,,,|AA101,1,0,0,1,EU,6650,0;AA100,,,,,EU,5908,1;BB101,1,0,,,EU,6650,1|300||AA100+AA101+BB101:booking:0|AA100+AA101+BB101:depends:300
Runde 13 stehen hand #52|AA101,LIS,BKK,5051,863,,0,1,,ext,,;AA100,LHR,LIS,4575,160,4740,0,0,,,,;BB101,LIS,BKK,5351,863,6224,0,0,,,,|AA101,1,0,,1,EU,6224,0;AA100,,,,,EU,4740,1;BB101,1,0,,,EU,6224,1|0||AA100+AA101+BB101:stay:0|AA100+AA101+BB101:uk:0
Runde 13 abbruch-annull hand #53|AA100,BER,LIS,4721,217,,1,0,,ext,,|AA100,,,7,0,EU,,0|0||AA100:none:0|AA100:none:0
Runde 13 stehen hand #54|AA100,IST,HAM,5433,190,,0,1,,,,;BB100,IST,HAM,5933,190,6123,0,0,,,,|AA100,,,,1,EU,6123,0;BB100,,,,,EU,6123,1|400||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:400
Runde 13 stehen hand #55|AA102,VIE,LIS,8383,217,8600,0,0,,,,;AA103,LIS,FRA,9051,184,9240,0,0,,,,;AA101,HAM,VIE,8071,99,8175,0,0,,,,;AA100,FRA,HAM,4457,71,,0,1,,,,;BB100,FRA,HAM,4517,71,4588,0,0,,,,|AA102,1,0,,,X,8600,1;AA103,1,0,,,X,9240,1;AA101,1,1,,,EU,8175,1;AA100,,,,1,EU,4588,0;BB100,,,,,EU,4588,1|125||AA100:needsReroute:0 BB100:none:0 AA101:none:0 AA102:none:0 AA103:none:0|AA100+BB100:likely:125 AA101:none:0 AA102:none:0 AA103:none:0
Runde 13 stehen hand #56|AA100,FRA,BKK,4944,732,,0,1,,,,;BB100,FRA,BKK,5244,732,5976,0,0,,,,|AA100,,,,1,EU,5976,0;BB100,,,,,EU,5976,1|600||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:600
Runde 13 umweg-stehen hand #57|AA100,BER,VIE,4519,80,,0,1,,,,;BB100,BER,BRU,4669,60,4729,0,0,,,,;CC100,BRU,VIE,4809,111,4920,0,0,,,,|AA100,,,,1,EU,4920,0;BB100,,,,,EU,4729,1;CC100,1,0,,,EU,4920,1|250||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:250
Runde 13 umweg-stehen hand #58|AA100,MUC,FRA,4767,63,,0,1,,ext,,;BB100,MUC,BRU,5267,60,5327,0,0,,,,;CC100,BRU,FRA,5407,63,5470,0,0,,,,|AA100,,,,1,X,5470,0;BB100,,,,,X,5327,1;CC100,1,0,,,X,5470,1|250||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:250
Runde 13 annull hand #59|AA101,MUC,JFK,6099,538,6637,0,0,,,,;AA102,JFK,LHR,6892,466,,1,0,,,,;AA100,LHR,MUC,5457,112,5574,0,0,,,,;BB102,JFK,LHR,7042,466,7708,0,0,,,,|AA101,1,1,,,X,6637,1;AA102,1,0,7,1,EU,7708,0;AA100,,,,,X,5574,1;BB102,1,0,,,EU,7708,1|250||AA100+AA101+AA102+BB102:stay:0|AA100:none:0 AA101+AA102+BB102:depends:250
Runde 13 umweg-annull hand #60|AA100,FRA,BER,5351,73,,1,0,,,,;AA101,BER,VIE,5686,80,,0,0,,,,;BB100,FRA,BRU,5651,60,5711,0,0,,,,;CC100,BRU,BER,5791,89,5880,0,0,,,,;BB101,BER,VIE,6217,80,6297,0,0,,,,|AA100,,,7,1,EU,5880,0;AA101,1,0,,,X,6297,0;BB100,,,,,EU,5711,1;CC100,1,0,,,EU,5880,1;BB101,1,0,,,X,6297,1|250||AA100+AA101+BB100+BB101+CC100:stay:0|AA100+AA101+BB100+BB101+CC100:depends:250
Runde 13 annull hand #61|AA100,IST,LIS,5122,287,,1,0,,,,;BB100,IST,LIS,5272,287,5569,0,0,,,,|AA100,,,7,1,EU,5569,0;BB100,,,,,EU,5569,1|0||AA100:carrier:0 BB100:none:0|AA100+BB100:none:0
Runde 13 stehen hand #63|AA100,MAD,MUC,5490,155,,0,1,,,,;BB100,MAD,MUC,5550,155,5705,0,0,,,,|AA100,,,,1,EU,5705,0;BB100,,,,,EU,5705,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 direkt-stehen hand #64|AA101,JFK,IST,10596,657,11253,0,0,,,,;AA100,IST,JFK,4462,657,,0,1,,,,;BB100,IST,JFK,4522,657,5179,0,0,,,,|AA101,1,1,,,X,11253,1;AA100,,,,1,EU,5179,0;BB100,,,,,EU,5179,1|0||AA100:none:0 BB100:none:0 AA101:none:0|AA100:none:0 BB100:none:0 AA101:none:0
Runde 13 direkt-stehen hand #65|AA100,MAD,VIE,5192,178,,0,1,,,,;AA101,VIE,LIS,5462,217,,0,0,,,,;BB100,MAD,LIS,5342,79,5421,0,0,,,,|AA100,,,,1,EU,,0;AA101,1,0,,,EU,5421,0;BB100,,,,,EU,5421,1|125||AA100+AA101:booking:0 BB100:none:0|AA100+AA101+BB100:likely:125
Runde 13 direkt-stehen hand #67|AA100,FRA,MUC,4405,63,,0,1,,,,;BB100,FRA,MUC,4465,63,4538,0,0,,,,|AA100,,,,1,EU,4538,0;BB100,,,,,EU,4538,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 umweg-stehen hand #68|AA100,IST,BER,5439,169,,0,1,,,,;BB100,IST,BRU,5739,60,5799,0,0,,,,;CC100,BRU,BER,5879,89,6168,0,0,,,,|AA100,,,,1,EU,6168,0;BB100,,,,,EU,5799,1;CC100,1,0,,,EU,6168,1|400||AA100:carrier:0 BB100+CC100:booking:0|AA100+BB100+CC100:likely:400
Runde 13 umweg-stehen hand #70|AA100,HRG,MAD,5602,326,,0,1,,,,;BB100,HRG,BRU,5662,60,5722,0,0,,,,;CC100,BRU,MAD,5802,141,5953,0,0,,,,|AA100,,,,1,X,5953,0;BB100,,,,,X,5722,1;CC100,1,0,,,X,5953,1|0||AA100:carrier:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-stehen hand #71|AA100,MUC,HAM,5331,86,,0,1,,ext,,;BB100,MUC,HAM,5391,86,5477,0,0,,,,|AA100,,,,1,EU,5477,0;BB100,,,,,EU,5477,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 abbruch-stehen hand #72|AA100,MUC,BER,5641,75,,0,1,,,,;AA101,BER,MAD,5938,182,,0,0,,,,|AA100,,,,0,EU,,0;AA101,1,0,,,EU,,0|250||AA100+AA101:booking:0|AA100+AA101:likely:250
Runde 13 abbruch-stehen hand #73|AA101,MUC,MAD,5434,155,,0,1,,ext,,;AA100,MAD,MUC,4542,155,4717,0,0,,,,|AA101,1,1,,0,X,,0;AA100,,,,,X,4717,1|250||AA100:none:0 AA101:needsReroute:0|AA100:none:0 AA101:likely:250
Runde 13 umweg-stehen hand #77|AA101,BER,MUC,6108,75,,0,1,,,,;AA100,HRG,BER,5665,291,5956,0,0,,,,;BB101,BER,BRU,6168,60,6228,0,0,,,,;CC101,BRU,MUC,6308,85,6393,0,0,,,,|AA101,1,0,,1,X,6393,0;AA100,,,,,EU,5956,1;BB101,1,0,,,X,6228,1;CC101,1,0,,,X,6393,1|400||AA100+AA101+BB101+CC101:booking:0|AA100+AA101+BB101+CC101:likely:400
Runde 13 stehen hand #79|AA100,HRG,ORD,5100,830,,0,1,,,,;BB100,HRG,ORD,5400,830,6230,0,0,,,,|AA100,,,,1,EU,6230,0;BB100,,,,,EU,6230,1|0||AA100:none:0 BB100:none:0|AA100:none:0 BB100:none:0
Runde 13 umweg-annull hand #80|AA102,HAM,DXB,6020,415,6435,0,0,,,,;AA100,JFK,IST,4742,657,5404,0,0,,,,;AA103,DXB,VIE,6545,364,6914,0,0,,,,;AA101,IST,HAM,5550,190,,1,0,,,,;BB101,IST,BRU,5505,60,5565,0,0,,,,;CC101,BRU,HAM,5645,77,5722,0,0,,,,|AA102,1,0,,,EU,6435,1;AA100,,,,,X,5404,1;AA103,1,0,,,X,6914,1;AA101,1,0,7,1,EU,5722,0;BB101,1,0,,,EU,5565,1;CC101,1,0,,,EU,5722,1|0|unclear|AA100+AA101+AA102+AA103+BB101+CC101:stay:0|AA100+AA101+AA102+AA103+BB101+CC101:unclear:0
Runde 13 annull hand #81|AA101,HRG,MUC,5984,272,,1,0,,ext,,;AA100,JFK,HRG,5034,763,5802,0,0,,,,;BB101,HRG,MUC,6134,272,6406,0,0,,,,|AA101,1,0,0,1,EU,6406,0;AA100,,,,,X,5802,1;BB101,1,0,,,EU,6406,1|0||AA100:none:0 AA101+BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 abbruch-annull hand #82|AA100,FRA,IST,5699,181,5885,0,0,,,,;AA101,IST,FRA,7101,181,,1,0,,,,|AA100,,,,,X,5885,1;AA101,1,1,7,0,X,,0|0||AA100:none:0 AA101:carrier:0|AA100:none:0 AA101:none:0
Runde 13 umweg-stehen hand #87|AA100,LIS,BER,4704,217,4926,0,0,,,,;AA101,BER,VIE,5278,80,,0,1,,,,;BB101,BER,BRU,5428,60,5488,0,0,,,,;CC101,BRU,VIE,5568,111,5879,0,0,,,,|AA100,,,,,EU,4926,1;AA101,1,0,,1,EU,5879,0;BB101,1,0,,,EU,5488,1;CC101,1,0,,,EU,5879,1|400||AA100+AA101+BB101+CC101:stay:0|AA100+AA101+BB101+CC101:likely:400
Runde 13 stehen hand #88|AA100,VIE,MUC,4916,67,,0,1,,,,;BB100,VIE,MUC,5416,67,5483,0,0,,,,|AA100,,,,1,EU,5483,0;BB100,,,,,EU,5483,1|250||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:250
Runde 13 umweg-stehen hand #93|AA103,VIE,ORD,12909,622,13536,0,0,,,,;AA100,ORD,FRA,5536,576,6112,0,0,,,,;AA101,FRA,MAD,11817,149,11966,0,0,,,,;AA102,MAD,VIE,12337,178,,0,1,,,,;BB102,MAD,BRU,12487,60,12547,0,0,,,,;CC102,BRU,VIE,12627,111,12738,0,0,,,,|AA103,0,0,,,EU,13536,1;AA100,,,,,X,6112,1;AA101,1,1,,,X,11966,1;AA102,0,0,,1,EU,12738,0;BB102,0,0,,,EU,12547,1;CC102,1,0,,,EU,12738,1|400||AA100:none:0 AA101+AA102+AA103+BB102+CC102:stay:0|AA100:none:0 AA101:none:0 AA102+BB102+CC102:likely:400 AA103:none:0
Runde 13 abbruch-annull hand #95|AA102,IST,JFK,10965,657,,0,0,,,,;AA101,LIS,IST,6467,287,,1,0,,ext,,;AA100,JFK,LIS,5711,455,6166,0,0,,,,|AA102,1,1,,,EU,,0;AA101,1,0,0,0,EU,,0;AA100,,,,,X,6166,1|0||AA100:none:0 AA101:none:0 AA102:none:0|AA100:none:0 AA101:none:0 AA102:none:0
Runde 13 abbruch-stehen hand #96|AA100,VIE,MAD,5154,178,,0,1,,,,|AA100,,,,0,X,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 direkt-annull hand #97|AA100,HAM,MAD,5656,176,,1,0,,,,;BB100,HAM,MAD,5956,176,6142,0,0,,,,|AA100,,,7,1,EU,6142,0;BB100,,,,,EU,6142,1|400||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:400
Runde 13 annull hand #98|AA100,VIE,MAD,5124,178,,1,0,,,,;BB100,VIE,MAD,5274,178,5652,0,0,,,,|AA100,,,7,1,EU,5652,0;BB100,,,,,EU,5652,1|400||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:400
Runde 13 direkt-stehen hand #99|AA100,ORD,MAD,5131,558,,0,1,,,,;BB100,ORD,MAD,5281,558,5849,0,0,,,,|AA100,,,,1,EU,5849,0;BB100,,,,,EU,5849,1|300||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:300
Runde 13 abbruch-stehen hand #100|AA100,MAD,VIE,5497,178,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 abbruch-annull hand #101|AA101,MUC,ORD,4633,599,,1,0,,,,;AA100,IST,MUC,4361,159,4520,0,0,,,,|AA101,1,0,0,0,X,,0;AA100,,,,,EU,4520,1|0|unclear|AA100+AA101:booking:0|AA100+AA101:unclear:0
Runde 13 direkt-annull hand #104|AA100,HAM,VIE,5476,99,,1,0,,,,;BB100,HAM,VIE,5536,99,5835,0,0,,,,|AA100,,,0,1,EU,5835,0;BB100,,,,,EU,5835,1|250||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:250
Runde 13 annull hand #106|AA100,LIS,HAM,4738,209,,1,0,,,,;BB100,LIS,HAM,4738,209,5147,0,0,,,,|AA100,,,0,1,X,5147,0;BB100,,,,,X,5147,1|400||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:400
Runde 13 umweg-annull hand #110|AA100,HRG,JFK,5182,763,,1,0,,,,;BB100,HRG,BRU,5137,60,5197,0,0,,,,;CC100,BRU,JFK,5277,492,5769,0,0,,,,|AA100,,,7,1,EU,5769,0;BB100,,,,,EU,5197,1;CC100,1,0,,,EU,5769,1|0||BB100:none:0 AA100:none:0 CC100:none:0|BB100:none:0 AA100:none:0 CC100:none:0
Runde 13 umweg-stehen hand #112|AA100,VIE,MAD,5706,178,,0,1,,,,;BB100,VIE,BRU,5766,60,5826,0,0,,,,;CC100,BRU,MAD,5906,141,6047,0,0,,,,|AA100,,,,1,EU,6047,0;BB100,,,,,EU,5826,1;CC100,1,0,,,EU,6047,1|200||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:200
Runde 13 abbruch-annull hand #113|AA100,BKK,MUC,4760,716,,1,0,,,,;AA101,MUC,BKK,6234,716,,0,0,,,,|AA100,,,7,0,EU,,0;AA101,1,1,,,EU,,0|600||AA100:carrier:0 AA101:flew:0|AA100:depends:600 AA101:none:0
Runde 13 direkt-annull hand #118|AA100,LIS,DXB,5424,512,,1,0,,,,;BB100,LIS,DXB,5924,512,6436,0,0,,,,|AA100,,,7,1,EU,6436,0;BB100,,,,,EU,6436,1|600||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:600
Runde 13 direkt-annull hand #120|AA100,BER,LHR,4409,113,,1,0,,,,;BB100,BER,LHR,4364,113,4477,0,0,,,,|AA100,,,7,1,X,4477,0;BB100,,,,,X,4477,1|0||BB100:none:0 AA100:needsNotice:0|AA100+BB100:none:0
Runde 13 abbruch-stehen hand #121|AA100,LIS,FRA,4449,184,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 annull hand #123|AA100,MAD,ORD,5618,558,,1,0,,,,;BB100,MAD,ORD,5618,558,6376,0,0,,,,|AA100,,,7,1,EU,6376,0;BB100,,,,,EU,6376,1|300||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:300
Runde 13 direkt-annull hand #127|AA100,LIS,VIE,4615,217,,1,0,,,,;BB100,LIS,VIE,4915,217,5132,0,0,,,,|AA100,,,7,1,X,5132,0;BB100,,,,,X,5132,1|400||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:400
Runde 13 abbruch-annull hand #128|AA101,BKK,MUC,5591,716,,1,0,,,,;AA100,LIS,BKK,4363,863,5226,0,0,,,,|AA101,1,0,7,0,X,,0;AA100,,,,,EU,5226,1|400||AA100+AA101:stay:0|AA100+AA101:depends:400
Runde 13 abbruch-annull hand #131|AA100,BER,HAM,5328,61,,1,0,,ext,,|AA100,,,7,0,X,,0|0||AA100:none:0|AA100:none:0
Runde 13 abbruch-annull hand #133|AA100,MUC,BER,5605,75,,1,0,,,,|AA100,,,7,0,X,,0|250||AA100:needsNotice:0|AA100:depends:250
Runde 13 abbruch-annull hand #137|AA100,MUC,HRG,5570,272,,1,0,,,,|AA100,,,0,0,EU,,0|400||AA100:needsNotice:0|AA100:depends:400
Runde 13 direkt-annull hand #140|AA100,DXB,BER,5509,394,,1,0,,,,;BB100,DXB,BER,5464,394,5868,0,0,,,,|AA100,,,0,1,EU,5868,0;BB100,,,,,EU,5868,1|0||BB100:none:0 AA100:carrier:0|AA100+BB100:none:0
Runde 13 abbruch-annull hand #141|AA100,MAD,HRG,4882,326,,1,0,,,,|AA100,,,7,0,EU,,0|600||AA100:needsNotice:0|AA100:depends:600
Runde 13 direkt-annull hand #143|AA100,BER,FRA,5078,73,,1,0,,ext,,;BB100,BER,FRA,5228,73,5301,0,0,,,,|AA100,,,0,1,EU,5301,0;BB100,,,,,EU,5301,1|0||AA100:none:0 BB100:none:0|AA100:none:0 BB100:none:0
Runde 13 abbruch-annull hand #149|AA100,VIE,LIS,4607,217,,1,0,,,,|AA100,,,7,0,EU,,0|400||AA100:needsNotice:0|AA100:depends:400
Runde 13 umweg-annull hand #155|AA100,HAM,LIS,4411,209,,1,0,,,,;BB100,HAM,BRU,4366,60,4426,0,0,,,,;CC100,BRU,LIS,4506,172,4678,0,0,,,,|AA100,,,0,1,EU,4678,0;BB100,,,,,EU,4426,1;CC100,1,0,,,EU,4678,1|0||BB100:none:0 AA100:needsNotice:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 direkt-stehen hand #163|AA100,LIS,BER,4728,217,,0,1,,,,;BB100,LIS,BER,4788,217,5005,0,0,,,,|AA100,,,,1,X,5005,0;BB100,,,,,X,5005,1|200||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:200
Runde 13 umweg-annull hand #166|AA100,MAD,MUC,5322,155,,1,0,,ext,,;BB100,MAD,BRU,5822,60,5882,0,0,,,,;CC100,BRU,MUC,5962,85,6047,0,0,,,,|AA100,,,7,1,EU,6047,0;BB100,,,,,EU,5882,1;CC100,1,0,,,EU,6047,1|0||AA100:none:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-stehen hand #180|AA100,MAD,BER,5054,182,,0,1,,,,;BB100,MAD,BER,5114,182,5496,0,0,,,,|AA100,,,,1,EU,5496,0;BB100,,,,,EU,5496,1|400||AA100:needsReroute:0 BB100:needsReroute:0|AA100+BB100:likely:400
Runde 13 umweg-annull hand #185|AA100,JFK,BER,5331,531,,1,0,,,,;BB100,JFK,BRU,5286,60,5346,0,0,,,,;CC100,BRU,BER,5426,89,5515,0,0,,,,|AA100,,,0,1,EU,5515,0;BB100,,,,,EU,5346,1;CC100,1,0,,,EU,5515,1|0||BB100:none:0 AA100:carrier:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 umweg-annull hand #202|AA100,FRA,VIE,5580,87,,1,0,,,,;BB100,FRA,BRU,5880,60,5940,0,0,,,,;CC100,BRU,VIE,6020,111,6131,0,0,,,,|AA100,,,0,1,X,6131,0;BB100,,,,,X,5940,1;CC100,1,0,,,X,6131,1|250||AA100:needsNotice:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:depends:250
Runde 13 annull hand #209|AA100,FRA,IST,5187,181,,1,0,,,,;BB100,FRA,IST,5097,181,5478,0,0,,,,|AA100,,,7,1,X,5478,0;BB100,,,,,X,5478,1|400||BB100:needsReroute:0 AA100:needsNotice:0|AA100+BB100:depends:400
Runde 13 abbruch-stehen hand #222|AA100,HAM,JFK,4410,510,,0,1,,,,|AA100,,,,0,EU,,0|600||AA100:needsReroute:0|AA100:likely:600
Runde 13 umweg-annull hand #225|AA100,MAD,BER,4729,182,,1,0,,,,;BB100,MAD,BRU,4789,60,4849,0,0,,,,;CC100,BRU,BER,4929,89,5028,0,0,,,,|AA100,,,7,1,X,5028,0;BB100,,,,,X,4849,1;CC100,1,0,,,X,5028,1|0||AA100:needsNotice:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 annull hand #237|AA100,HAM,VIE,4459,99,,1,0,,,,;BB100,HAM,VIE,4759,99,4868,0,0,,,,|AA100,,,7,1,EU,4868,0;BB100,,,,,EU,4868,1|250||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:250
Runde 13 abbruch-stehen hand #238|AA100,MAD,MUC,5375,155,,0,1,,,,|AA100,,,,0,EU,,0|250||AA100:needsReroute:0|AA100:likely:250
Runde 13 annull hand #239|AA100,DXB,IST,4903,272,,1,0,,,,;BB100,DXB,IST,4813,272,5285,0,0,,,,|AA100,,,7,1,EU,5285,0;BB100,,,,,EU,5285,1|0||BB100:none:0 AA100:none:0|BB100:none:0 AA100:none:0
Runde 13 direkt-stehen hand #241|AA100,MUC,LHR,5253,112,,0,1,,,,;BB100,MUC,LHR,5553,112,5665,0,0,,,,|AA100,,,,1,X,5665,0;BB100,,,,,X,5665,1|250||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:250
Runde 13 umweg-stehen ohneNeu #0|AA100,FRA,HAM,4983,71,,0,1,,,,;AA101,HAM,FRA,7159,71,7230,0,0,,,,;BB100,FRA,BRU,5043,60,5103,0,0,,,,;CC100,BRU,HAM,5183,77,5460,0,0,,,,|AA100,,,,1,EU,5460,0;AA101,1,1,,,EU,7230,1;BB100,,,,,EU,5103,1;CC100,1,0,,,EU,5460,1|250||AA100:needsReroute:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:likely:250 AA101:none:0
Runde 13 direkt-annull ohneNeu #1|AA100,FRA,MAD,4384,149,4533,0,0,,,,;AA101,MAD,MUC,4756,155,,1,0,,ext,,;BB101,MAD,MUC,5256,155,5411,0,0,,,,|AA100,,,,,X,4533,1;AA101,1,0,0,1,EU,5411,0;BB101,1,0,,,EU,5411,1|0||AA100:none:0 AA101+BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 umweg-stehen ohneNeu #2|AA101,MAD,LHR,10033,135,,0,1,,,,;AA100,LHR,MAD,5050,135,5185,0,0,,,,;BB101,MAD,BRU,10093,60,10153,0,0,,,,;CC101,BRU,LHR,10233,66,10299,0,0,,,,|AA101,1,1,,1,X,10299,0;AA100,,,,,EU,5185,1;BB101,1,1,,,X,10153,1;CC101,1,0,,,X,10299,1|250||AA100:none:0 AA101:needsReroute:0 BB101:none:0 CC101:none:0|AA100:none:0 AA101+BB101+CC101:likely:250
Runde 13 umweg-annull ohneNeu #3|AA101,LHR,JFK,9265,466,,1,0,,,,;AA100,IST,LHR,4679,231,4910,0,0,,,,;AA102,JFK,IST,9880,657,,0,0,,,,;BB101,LHR,BRU,9565,60,9625,0,0,,,,;CC101,BRU,JFK,9705,492,10207,0,0,,,,|AA101,1,1,7,1,EU,10207,0;AA100,,,,,EU,4910,1;AA102,1,0,,,EU,11146,0;BB101,1,1,,,EU,9625,1;CC101,1,0,,,EU,10207,1|0||AA100:none:0 AA101+AA102:booking:0 BB101:none:0 CC101:none:0|AA100:none:0 AA101+AA102:uk:0 BB101:none:0 CC101:none:0
Runde 13 direkt-stehen ohneNeu #4|AA101,LHR,ORD,4934,528,,0,0,,,,;AA100,HRG,LHR,4381,342,,0,1,,,,;AA103,FRA,HRG,10470,295,10765,0,0,,,,;AA102,ORD,FRA,5587,576,,0,0,,,,;BB100,HRG,FRA,4881,295,5186,0,0,,,,|AA101,1,0,,,EU,,0;AA100,,,,1,X,,0;AA103,1,1,,,EU,10765,1;AA102,1,0,,,X,5186,0;BB100,,,,,X,5186,1|0|unclear|AA100+AA101+AA102:booking:0 BB100:none:0 AA103:none:0|AA100+AA101+AA102:unclear:0 BB100:none:0 AA103:none:0
Runde 13 stehen ohneNeu #5|AA100,ORD,HAM,4605,565,,0,1,,,,;BB100,ORD,HAM,4905,565,5480,0,0,,,,|AA100,,,,1,EU,5480,0;BB100,,,,,EU,5480,1|600||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:600
Runde 13 abbruch-annull ohneNeu #6|AA100,MAD,MUC,4780,155,,1,0,,,,|AA100,,,0,0,EU,,0|250||AA100:needsNotice:0|AA100:depends:250
Runde 13 umweg-annull ohneNeu #7|AA101,HRG,IST,8332,165,8497,0,0,,,,;AA100,IST,HRG,4452,165,,1,0,,,,;BB100,IST,BRU,4602,60,4662,0,0,,,,;CC100,BRU,HRG,4742,317,5259,0,0,,,,|AA101,1,1,,,X,8497,1;AA100,,,0,1,EU,5259,0;BB100,,,,,EU,4662,1;CC100,1,0,,,EU,5259,1|0||AA100:none:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:none:0 AA101:none:0
Runde 13 direkt-stehen ohneNeu #8|AA101,BER,LHR,8036,113,,0,1,,,,;AA100,LHR,BER,4326,113,4444,0,0,,,,;BB101,BER,LHR,8536,113,8649,0,0,,,,|AA101,1,1,,1,X,8649,0;AA100,,,,,X,4444,1;BB101,1,1,,,X,8649,1|250||AA100:none:0 AA101:needsReroute:0 BB101:none:0|AA100:none:0 AA101+BB101:likely:250
Runde 13 direkt-annull ohneNeu #9|AA100,ORD,HRG,4707,830,,1,0,,,,;AA101,HRG,BKK,5633,582,,0,0,,,,;BB100,ORD,HRG,4857,830,5887,0,0,,,,|AA100,,,7,1,EU,5887,0;AA101,0,0,,,X,6652,0;BB100,,,,,EU,5887,1|0||AA100:none:0 BB100:none:0 AA101:none:0|AA100:none:0 BB100:none:0 AA101:none:0
Runde 13 abbruch-stehen ohneNeu #10|AA103,BER,BKK,9222,703,,0,0,,,,;AA100,BKK,LHR,5068,776,,0,1,,ext,,;AA102,MAD,BER,8841,182,,0,0,,,,;AA101,LHR,MAD,8590,135,,0,0,,,,|AA103,1,0,,,EU,,0;AA100,,,,0,EU,,0;AA102,1,0,,,EU,,0;AA101,1,1,,,X,,0|0||AA100:uk:0 AA101:flew:0 AA102:flew:0 AA103:flew:0|AA100:uk:0 AA101+AA102+AA103:none:0
Runde 13 abbruch-annull ohneNeu #11|AA101,MAD,IST,6372,247,,1,0,,,,;AA100,IST,MAD,5365,247,5612,0,0,,,,|AA101,1,1,0,0,X,,0;AA100,,,,,EU,5612,1|400||AA100:none:0 AA101:needsNotice:0|AA100:none:0 AA101:depends:400
Runde 13 stehen ohneNeu #12|AA100,FRA,JFK,5053,516,5569,0,0,,,,;AA102,MAD,FRA,7566,149,,0,1,,,,;AA101,JFK,MAD,5925,483,6408,0,0,,,,;BB102,MAD,FRA,8066,149,8215,0,0,,,,|AA100,,,,,EU,5569,1;AA102,1,1,,1,X,8215,0;AA101,0,0,,,X,6408,1;BB102,1,1,,,X,8215,1|250||AA100+AA101+AA102:stay:0 BB102:none:0|AA100:none:0 AA101:none:0 AA102+BB102:likely:250
Runde 13 abbruch-stehen ohneNeu #14|AA100,JFK,MAD,4839,483,,0,1,,,,|AA100,,,,0,EU,,0|600||AA100:carrier:0|AA100:likely:600
Runde 13 umweg-annull ohneNeu #15|AA100,BKK,HAM,4501,719,,1,0,,,,;BB100,BKK,BRU,4651,60,4711,0,0,,,,;CC100,BRU,HAM,4791,77,5068,0,0,,,,|AA100,,,0,1,EU,5068,0;BB100,,,,,EU,4711,1;CC100,1,0,,,EU,5068,1|300||AA100:carrier:0 BB100+CC100:booking:0|AA100+BB100+CC100:depends:300
Runde 13 direkt-annull ohneNeu #16|AA101,VIE,LHR,6387,138,,1,0,,,,;AA100,LHR,VIE,5508,138,5646,0,0,,,,;BB101,VIE,LHR,6342,138,6490,0,0,,,,|AA101,1,1,0,1,X,6490,0;AA100,,,,,X,5646,1;BB101,1,1,,,X,6490,1|0||AA100:none:0 AA101+BB101:needsNotice:0|AA100:none:0 AA101+BB101:none:0
Runde 13 abbruch-annull ohneNeu #17|AA100,MUC,HAM,5048,86,,1,0,,,,;AA101,HAM,MUC,6393,86,,0,0,,,,|AA100,,,0,0,EU,,0;AA101,1,1,,,X,,0|250||AA100:needsNotice:0 AA101:flew:0|AA100:depends:250 AA101:none:0
Runde 13 umweg-stehen ohneNeu #18|AA100,JFK,BKK,5440,1112,,0,1,,,,;BB100,JFK,BRU,5500,60,5560,0,0,,,,;CC100,BRU,BKK,5640,752,6392,0,0,,,,|AA100,,,,1,EU,6392,0;BB100,,,,,EU,5560,1;CC100,1,0,,,EU,6392,1|0||AA100:none:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-annull ohneNeu #19|AA103,MAD,BER,7936,182,8118,0,0,,,,;AA102,HAM,MAD,5718,176,,0,0,,,,;AA101,VIE,HAM,5458,99,,1,0,,ext,,;AA100,BER,VIE,4920,80,5000,0,0,,,,;BB101,VIE,MAD,5608,178,5986,0,0,,,,|AA103,1,1,,,EU,8118,1;AA102,1,0,,,EU,5986,0;AA101,1,0,0,1,EU,,0;AA100,,,,,X,5000,1;BB101,1,0,,,EU,5986,1|400||AA100+AA101+AA102+BB101:stay:0 AA103:none:0|AA100+AA101+AA102+BB101:depends:400 AA103:none:0
Runde 13 annull ohneNeu #20|AA101,HAM,MUC,5341,86,,1,0,,,,;AA102,MUC,VIE,9194,67,9261,0,0,,,,;AA100,VIE,HAM,5106,99,5210,0,0,,,,;BB101,HAM,MUC,5255,86,5341,0,0,,,,|AA101,1,0,0,1,EU,5341,0;AA102,1,1,,,X,9261,1;AA100,,,,,EU,5210,1;BB101,1,0,,,EU,5341,1|125||AA100+AA101+BB101:booking:0 AA102:none:0|AA100+AA101+BB101:depends:125 AA102:none:0
Runde 13 direkt-stehen ohneNeu #21|AA101,IST,MAD,6342,247,6594,0,0,,,,;AA100,MAD,IST,5165,247,,0,1,,,,;BB100,MAD,IST,5225,247,5482,0,0,,,,|AA101,1,1,,,X,6594,1;AA100,,,,1,EU,5482,0;BB100,,,,,EU,5482,1|200||AA100+BB100:likely:200 AA101:none:0|AA100+BB100:likely:200 AA101:none:0
Runde 13 direkt-stehen ohneNeu #22|AA100,MUC,BER,5019,75,,0,1,,ext,,;AA101,BER,HAM,5409,61,,0,0,,,,;BB100,MUC,HAM,5079,86,5175,0,0,,,,|AA100,,,,1,X,,0;AA101,1,0,,,EU,5175,0;BB100,,,,,X,5175,1|125||AA100+AA101:stay:0 BB100:none:0|AA100+AA101+BB100:likely:125
Runde 13 annull ohneNeu #23|AA100,JFK,BER,5467,531,,1,0,,ext,,;AA101,BER,JFK,6599,531,7135,0,0,,,,;BB100,JFK,BER,5467,531,6008,0,0,,,,|AA100,,,7,1,X,6008,0;AA101,1,1,,,EU,7135,1;BB100,,,,,X,6008,1|0||AA100+BB100:none:0 AA101:none:0|AA100+BB100:none:0 AA101:none:0
Runde 13 abbruch-stehen ohneNeu #24|AA102,BER,MAD,6757,182,,0,0,,,,;AA101,FRA,BER,6278,73,,0,0,,,,;AA100,MUC,FRA,4943,63,,0,1,,,,;AA103,MAD,MUC,7062,155,,0,0,,,,|AA102,1,0,,,EU,,0;AA101,0,1,,,X,,0;AA100,,,,0,X,,0;AA103,1,0,,,EU,,0|250||AA100+AA101+AA102+AA103:stay:0|AA100:likely:250 AA101+AA102+AA103:none:0
Runde 13 annull ohneNeu #25|AA100,MAD,DXB,4917,474,,1,0,,ext,,;AA101,DXB,MAD,6438,474,6917,0,0,,,,;BB100,MAD,DXB,5417,474,6091,0,0,,,,|AA100,,,7,1,EU,6091,0;AA101,1,1,,,X,6917,1;BB100,,,,,EU,6091,1|300||AA100+BB100:depends:300 AA101:none:0|AA100+BB100:depends:300 AA101:none:0
Runde 13 direkt-annull ohneNeu #26|AA101,HRG,ORD,5316,830,,0,0,,,,;AA100,DXB,HRG,4657,206,,1,0,,ext,,;BB100,DXB,ORD,5157,935,6092,0,0,,,,|AA101,1,0,,,EU,6092,0;AA100,,,0,1,EU,,0;BB100,,,,,EU,6092,1|0||AA100:none:0 BB100:none:0 AA101:none:0|AA100:none:0 BB100:none:0 AA101:none:0
Runde 13 umweg-stehen ohneNeu #27|AA100,DXB,MAD,5721,474,,0,1,,ext,,;AA101,MAD,DXB,6921,474,7395,0,0,,,,;BB100,DXB,BRU,6221,60,6281,0,0,,,,;CC100,BRU,MAD,6361,141,6502,0,0,,,,|AA100,,,,1,EU,6502,0;AA101,1,1,,,EU,7395,1;BB100,,,,,EU,6281,1;CC100,1,0,,,EU,6502,1|600||AA100+BB100+CC100:carrier:0 AA101:none:0|AA100+BB100+CC100:likely:600 AA101:none:0
Runde 13 direkt-stehen ohneNeu #28|AA100,FRA,LIS,5422,184,,0,1,,,,;BB100,FRA,LIS,5722,184,6106,0,0,,,,|AA100,,,,1,EU,6106,0;BB100,,,,,EU,6106,1|400||AA100:needsReroute:0 BB100:needsReroute:0|AA100+BB100:likely:400
Runde 13 umweg-stehen ohneNeu #29|AA101,MAD,ORD,6031,558,6589,0,0,,,,;AA100,BKK,MAD,5009,824,,0,1,,,,;BB100,BKK,BRU,5309,60,5369,0,0,,,,;CC100,BRU,MAD,5449,141,5590,0,0,,,,|AA101,1,0,,,EU,6589,1;AA100,,,,1,EU,5590,0;BB100,,,,,EU,5369,1;CC100,1,0,,,EU,5590,1|0|unclear|AA100+AA101+BB100+CC100:booking:0|AA100+AA101+BB100+CC100:unclear:0
Runde 13 abbruch-stehen ohneNeu #30|AA100,HAM,BER,5407,61,,0,1,,,,;AA101,BER,HAM,11207,61,,0,0,,,,|AA100,,,,0,EU,,0;AA101,0,1,,,X,,0|250||AA100:needsReroute:0 AA101:flew:0|AA100:likely:250 AA101:none:0
Runde 13 umweg-annull ohneNeu #31|AA101,FRA,BER,6148,73,,0,0,,,,;AA100,BER,FRA,5630,73,,1,0,,ext,,;BB100,BER,BRU,6130,60,6190,0,0,,,,;CC100,BRU,FRA,6270,63,6343,0,0,,,,|AA101,1,1,,,EU,6736,0;AA100,,,0,1,EU,6343,0;BB100,,,,,EU,6190,1;CC100,1,0,,,EU,6343,1|0||AA100:none:0 BB100:none:0 AA101:flew:0 CC100:none:0|AA100:none:0 BB100:none:0 AA101:none:0 CC100:none:0
Runde 13 stehen ohneNeu #32|AA100,MAD,IST,5726,247,,0,1,,,,;AA102,MUC,MAD,8371,155,8526,0,0,,,,;AA101,IST,MUC,8007,159,8166,0,0,,,,;BB100,MAD,IST,6226,247,6473,0,0,,,,|AA100,,,,1,EU,6473,0;AA102,1,0,,,EU,8526,1;AA101,1,1,,,X,8166,1;BB100,,,,,EU,6473,1|400||AA100:needsReroute:0 BB100:none:0 AA101:none:0 AA102:none:0|AA100+BB100:likely:400 AA101:none:0 AA102:none:0
Runde 13 annull ohneNeu #33|AA100,LIS,ORD,4841,535,5376,0,0,,,,;AA101,ORD,LIS,7239,535,,1,0,,,,;BB101,ORD,LIS,7239,535,7784,0,0,,,,|AA100,,,,,X,5376,1;AA101,0,1,7,1,EU,7784,0;BB101,0,1,,,EU,7784,1|0||AA100:none:0 AA101:carrier:0 BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 umweg-annull ohneNeu #35|AA101,LIS,HAM,10347,209,10576,0,0,,,,;AA100,HAM,LIS,5090,209,,1,0,,,,;BB100,HAM,BRU,5150,60,5210,0,0,,,,;CC100,BRU,LIS,5290,172,5662,0,0,,,,|AA101,1,1,,,EU,10576,1;AA100,,,7,1,EU,5662,0;BB100,,,,,EU,5210,1;CC100,1,0,,,EU,5662,1|400||AA100:needsNotice:0 BB100+CC100:booking:0 AA101:none:0|AA100+BB100+CC100:depends:400 AA101:none:0
Runde 13 annull ohneNeu #36|AA102,MAD,BER,9105,182,9292,0,0,,,,;AA101,HRG,MAD,8601,326,8927,0,0,,,,;AA100,BER,HRG,5648,291,,1,0,,,,;BB100,BER,HRG,5948,291,6239,0,0,,,,|AA102,1,0,,,EU,9292,1;AA101,1,1,,,EU,8927,1;AA100,,,0,1,X,6239,0;BB100,,,,,X,6239,1|400||AA100:needsNotice:0 BB100:none:0 AA101:none:0 AA102:none:0|AA100+BB100:depends:400 AA101:none:0 AA102:none:0
Runde 13 abbruch-stehen ohneNeu #37|AA100,HRG,BER,5739,291,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:carrier:0|AA100:likely:400
Runde 13 stehen ohneNeu #38|AA100,MAD,HAM,4336,176,,0,1,,,,;BB100,MAD,HAM,4396,176,4572,0,0,,,,|AA100,,,,1,X,4572,0;BB100,,,,,X,4572,1|200||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:200
Runde 13 abbruch-stehen ohneNeu #39|AA100,BER,VIE,4809,80,,0,1,,ext,,;AA101,VIE,BER,5634,80,,0,0,,,,|AA100,,,,0,EU,,0;AA101,1,1,,,EU,,0|250||AA100:needsReroute:0 AA101:flew:0|AA100:likely:250 AA101:none:0
Runde 13 stehen ohneNeu #41|AA101,MAD,HAM,5994,176,,0,1,,ext,,;AA100,HAM,MAD,5271,176,5452,0,0,,,,;BB101,MAD,HAM,6054,176,6230,0,0,,,,|AA101,1,1,,1,EU,6230,0;AA100,,,,,EU,5452,1;BB101,1,1,,,EU,6230,1|200||AA100:none:0 AA101+BB101:likely:200|AA100:none:0 AA101+BB101:likely:200
Runde 13 stehen ohneNeu #42|AA101,LIS,VIE,5861,217,,0,1,,,,;AA100,FRA,LIS,5482,184,5666,0,0,,,,;BB101,LIS,VIE,6161,217,6378,0,0,,,,|AA101,0,0,,1,EU,6378,0;AA100,,,,,X,5666,1;BB101,0,0,,,EU,6378,1|400||AA100+AA101+BB101:booking:0|AA100:none:0 AA101+BB101:likely:400
Runde 13 umweg-stehen ohneNeu #43|AA100,FRA,HAM,5037,71,,0,1,,,,;BB100,FRA,BRU,5537,60,5597,0,0,,,,;CC100,BRU,HAM,5677,77,5954,0,0,,,,|AA100,,,,1,X,5954,0;BB100,,,,,X,5597,1;CC100,1,0,,,X,5954,1|250||AA100:needsReroute:0 BB100+CC100:booking:0|AA100+BB100+CC100:likely:250
Runde 13 umweg-annull ohneNeu #44|AA103,HAM,LIS,6811,209,,0,0,,,,;AA100,LIS,VIE,5584,217,5801,0,0,,,,;AA101,VIE,BER,5954,80,6039,0,0,,,,;AA102,BER,HAM,6559,61,,1,0,,,,;BB102,BER,BRU,6619,60,6679,0,0,,,,;CC102,BRU,HAM,6759,77,6846,0,0,,,,|AA103,1,0,,,EU,7389,0;AA100,,,,,X,5801,1;AA101,1,0,,,EU,6039,1;AA102,1,1,0,1,EU,6846,0;BB102,1,1,,,EU,6679,1;CC102,1,0,,,EU,6846,1|400||AA100+AA101+AA102+AA103+BB102+CC102:stay:0|AA100:none:0 AA101:none:0 AA102+AA103+BB102+CC102:depends:400
Runde 13 abbruch-stehen ohneNeu #45|AA101,BER,IST,5636,169,,0,0,,,,;AA100,IST,BER,4506,169,,0,1,,,,|AA101,0,1,,,EU,,0;AA100,,,,0,X,,0|0||AA100:carrier:0 AA101:flew:0|AA100:none:0 AA101:none:0
Runde 13 direkt-annull ohneNeu #46|AA101,FRA,HAM,5151,71,,1,0,,,,;AA100,LIS,FRA,4799,184,5003,0,0,,,,;BB101,FRA,HAM,5651,71,5722,0,0,,,,|AA101,1,0,0,1,X,5722,0;AA100,,,,,X,5003,1;BB101,1,0,,,X,5722,1|400||AA100+AA101+BB101:booking:0|AA100+AA101+BB101:depends:400
Runde 13 direkt-stehen ohneNeu #47|AA102,VIE,MUC,6104,67,,0,0,,,,;AA101,MAD,VIE,5768,178,,0,0,,,,;AA100,BER,MAD,5449,182,,0,1,,ext,,;BB100,BER,MUC,5599,75,5874,0,0,,,,|AA102,1,0,,,X,5874,0;AA101,1,0,,,X,,0;AA100,,,,1,EU,,0;BB100,,,,,EU,5874,1|250||AA100+AA101+AA102:booking:0 BB100:needsReroute:0|AA100+AA101+AA102+BB100:depends:250
Runde 13 stehen ohneNeu #48|AA100,HRG,LIS,4495,360,4855,0,0,,,,;AA101,LIS,HRG,5627,360,,0,1,,ext,,;BB101,LIS,HRG,5777,360,6137,0,0,,,,|AA100,,,,,X,4855,1;AA101,1,1,,1,EU,6137,0;BB101,1,1,,,EU,6137,1|300||AA100:none:0 AA101+BB101:likely:300|AA100:none:0 AA101+BB101:likely:300
Runde 13 direkt-annull ohneNeu #50|AA101,HAM,JFK,5990,510,,1,0,,,,;AA100,MAD,HAM,5732,176,5908,0,0,,,,;BB101,HAM,JFK,6140,510,6650,0,0,,,,|AA101,1,0,0,1,EU,6650,0;AA100,,,,,EU,5908,1;BB101,1,0,,,EU,6650,1|300||AA100+AA101+BB101:booking:0|AA100+AA101+BB101:depends:300
Runde 13 stehen ohneNeu #52|AA101,LIS,BKK,5051,863,,0,1,,ext,,;AA100,LHR,LIS,4575,160,4740,0,0,,,,;BB101,LIS,BKK,5351,863,6224,0,0,,,,|AA101,1,0,,1,EU,6224,0;AA100,,,,,EU,4740,1;BB101,1,0,,,EU,6224,1|0||AA100+AA101+BB101:stay:0|AA100+AA101+BB101:uk:0
Runde 13 abbruch-annull ohneNeu #53|AA100,BER,LIS,4721,217,,1,0,,ext,,|AA100,,,7,0,EU,,0|0||AA100:none:0|AA100:none:0
Runde 13 stehen ohneNeu #54|AA100,IST,HAM,5433,190,,0,1,,,,;BB100,IST,HAM,5933,190,6123,0,0,,,,|AA100,,,,1,EU,6123,0;BB100,,,,,EU,6123,1|400||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:400
Runde 13 stehen ohneNeu #55|AA102,VIE,LIS,8383,217,8600,0,0,,,,;AA103,LIS,FRA,9051,184,9240,0,0,,,,;AA101,HAM,VIE,8071,99,8175,0,0,,,,;AA100,FRA,HAM,4457,71,,0,1,,,,;BB100,FRA,HAM,4517,71,4588,0,0,,,,|AA102,1,0,,,X,8600,1;AA103,1,0,,,X,9240,1;AA101,1,1,,,EU,8175,1;AA100,,,,1,EU,4588,0;BB100,,,,,EU,4588,1|125||AA100:needsReroute:0 BB100:none:0 AA101:none:0 AA102:none:0 AA103:none:0|AA100+BB100:likely:125 AA101:none:0 AA102:none:0 AA103:none:0
Runde 13 stehen ohneNeu #56|AA100,FRA,BKK,4944,732,,0,1,,,,;BB100,FRA,BKK,5244,732,5976,0,0,,,,|AA100,,,,1,EU,5976,0;BB100,,,,,EU,5976,1|600||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:600
Runde 13 umweg-stehen ohneNeu #57|AA100,BER,VIE,4519,80,,0,1,,,,;BB100,BER,BRU,4669,60,4729,0,0,,,,;CC100,BRU,VIE,4809,111,4920,0,0,,,,|AA100,,,,1,EU,4920,0;BB100,,,,,EU,4729,1;CC100,1,0,,,EU,4920,1|250||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:250
Runde 13 umweg-stehen ohneNeu #58|AA100,MUC,FRA,4767,63,,0,1,,ext,,;BB100,MUC,BRU,5267,60,5327,0,0,,,,;CC100,BRU,FRA,5407,63,5470,0,0,,,,|AA100,,,,1,X,5470,0;BB100,,,,,X,5327,1;CC100,1,0,,,X,5470,1|250||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:250
Runde 13 annull ohneNeu #59|AA101,MUC,JFK,6099,538,6637,0,0,,,,;AA102,JFK,LHR,6892,466,,1,0,,,,;AA100,LHR,MUC,5457,112,5574,0,0,,,,;BB102,JFK,LHR,7042,466,7708,0,0,,,,|AA101,1,1,,,X,6637,1;AA102,1,0,7,1,EU,7708,0;AA100,,,,,X,5574,1;BB102,1,0,,,EU,7708,1|250||AA100+AA101+AA102+BB102:stay:0|AA100:none:0 AA101+AA102+BB102:depends:250
Runde 13 umweg-annull ohneNeu #60|AA100,FRA,BER,5351,73,,1,0,,,,;AA101,BER,VIE,5686,80,,0,0,,,,;BB100,FRA,BRU,5651,60,5711,0,0,,,,;CC100,BRU,BER,5791,89,5880,0,0,,,,|AA100,,,7,1,EU,5880,0;AA101,1,0,,,X,6297,0;BB100,,,,,EU,5711,1;CC100,1,0,,,EU,5880,1|250||AA100+AA101:stay:0 BB100:none:0 CC100:none:0|AA100+AA101+BB100+CC100:depends:250
Runde 13 annull ohneNeu #61|AA100,IST,LIS,5122,287,,1,0,,,,;BB100,IST,LIS,5272,287,5569,0,0,,,,|AA100,,,7,1,EU,5569,0;BB100,,,,,EU,5569,1|0||AA100:carrier:0 BB100:none:0|AA100+BB100:none:0
Runde 13 stehen ohneNeu #63|AA100,MAD,MUC,5490,155,,0,1,,,,;BB100,MAD,MUC,5550,155,5705,0,0,,,,|AA100,,,,1,EU,5705,0;BB100,,,,,EU,5705,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 direkt-stehen ohneNeu #64|AA101,JFK,IST,10596,657,11253,0,0,,,,;AA100,IST,JFK,4462,657,,0,1,,,,;BB100,IST,JFK,4522,657,5179,0,0,,,,|AA101,1,1,,,X,11253,1;AA100,,,,1,EU,5179,0;BB100,,,,,EU,5179,1|0||AA100:none:0 BB100:none:0 AA101:none:0|AA100:none:0 BB100:none:0 AA101:none:0
Runde 13 direkt-stehen ohneNeu #65|AA100,MAD,VIE,5192,178,,0,1,,,,;AA101,VIE,LIS,5462,217,,0,0,,,,;BB100,MAD,LIS,5342,79,5421,0,0,,,,|AA100,,,,1,EU,,0;AA101,1,0,,,EU,5421,0;BB100,,,,,EU,5421,1|125||AA100+AA101:booking:0 BB100:none:0|AA100+AA101+BB100:likely:125
Runde 13 direkt-stehen ohneNeu #67|AA100,FRA,MUC,4405,63,,0,1,,,,;BB100,FRA,MUC,4465,63,4538,0,0,,,,|AA100,,,,1,EU,4538,0;BB100,,,,,EU,4538,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 umweg-stehen ohneNeu #68|AA100,IST,BER,5439,169,,0,1,,,,;BB100,IST,BRU,5739,60,5799,0,0,,,,;CC100,BRU,BER,5879,89,6168,0,0,,,,|AA100,,,,1,EU,6168,0;BB100,,,,,EU,5799,1;CC100,1,0,,,EU,6168,1|400||AA100:carrier:0 BB100+CC100:booking:0|AA100+BB100+CC100:likely:400
Runde 13 umweg-stehen ohneNeu #70|AA100,HRG,MAD,5602,326,,0,1,,,,;BB100,HRG,BRU,5662,60,5722,0,0,,,,;CC100,BRU,MAD,5802,141,5953,0,0,,,,|AA100,,,,1,X,5953,0;BB100,,,,,X,5722,1;CC100,1,0,,,X,5953,1|0||AA100:carrier:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-stehen ohneNeu #71|AA100,MUC,HAM,5331,86,,0,1,,ext,,;BB100,MUC,HAM,5391,86,5477,0,0,,,,|AA100,,,,1,EU,5477,0;BB100,,,,,EU,5477,1|125||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:125
Runde 13 abbruch-stehen ohneNeu #72|AA100,MUC,BER,5641,75,,0,1,,,,;AA101,BER,MAD,5938,182,,0,0,,,,|AA100,,,,0,EU,,0;AA101,1,0,,,EU,,0|250||AA100+AA101:booking:0|AA100+AA101:likely:250
Runde 13 abbruch-stehen ohneNeu #73|AA101,MUC,MAD,5434,155,,0,1,,ext,,;AA100,MAD,MUC,4542,155,4717,0,0,,,,|AA101,1,1,,0,X,,0;AA100,,,,,X,4717,1|250||AA100:none:0 AA101:needsReroute:0|AA100:none:0 AA101:likely:250
Runde 13 umweg-stehen ohneNeu #77|AA101,BER,MUC,6108,75,,0,1,,,,;AA100,HRG,BER,5665,291,5956,0,0,,,,;BB101,BER,BRU,6168,60,6228,0,0,,,,;CC101,BRU,MUC,6308,85,6393,0,0,,,,|AA101,1,0,,1,X,6393,0;AA100,,,,,EU,5956,1;BB101,1,0,,,X,6228,1;CC101,1,0,,,X,6393,1|400||AA100+AA101+BB101+CC101:booking:0|AA100+AA101+BB101+CC101:likely:400
Runde 13 stehen ohneNeu #79|AA100,HRG,ORD,5100,830,,0,1,,,,;BB100,HRG,ORD,5400,830,6230,0,0,,,,|AA100,,,,1,EU,6230,0;BB100,,,,,EU,6230,1|0||AA100:none:0 BB100:none:0|AA100:none:0 BB100:none:0
Runde 13 umweg-annull ohneNeu #80|AA102,HAM,DXB,6020,415,6435,0,0,,,,;AA100,JFK,IST,4742,657,5404,0,0,,,,;AA103,DXB,VIE,6545,364,6914,0,0,,,,;AA101,IST,HAM,5550,190,,1,0,,,,;BB101,IST,BRU,5505,60,5565,0,0,,,,;CC101,BRU,HAM,5645,77,5722,0,0,,,,|AA102,1,0,,,EU,6435,1;AA100,,,,,X,5404,1;AA103,1,0,,,X,6914,1;AA101,1,0,7,1,EU,5722,0;BB101,1,0,,,EU,5565,1;CC101,1,0,,,EU,5722,1|0|unclear|AA100+AA101+AA102+AA103+BB101+CC101:stay:0|AA100+AA101+AA102+AA103+BB101+CC101:unclear:0
Runde 13 annull ohneNeu #81|AA101,HRG,MUC,5984,272,,1,0,,ext,,;AA100,JFK,HRG,5034,763,5802,0,0,,,,;BB101,HRG,MUC,6134,272,6406,0,0,,,,|AA101,1,0,0,1,EU,6406,0;AA100,,,,,X,5802,1;BB101,1,0,,,EU,6406,1|0||AA100:none:0 AA101+BB101:none:0|AA100:none:0 AA101+BB101:none:0
Runde 13 abbruch-annull ohneNeu #82|AA100,FRA,IST,5699,181,5885,0,0,,,,;AA101,IST,FRA,7101,181,,1,0,,,,|AA100,,,,,X,5885,1;AA101,1,1,7,0,X,,0|0||AA100:none:0 AA101:carrier:0|AA100:none:0 AA101:none:0
Runde 13 umweg-stehen ohneNeu #87|AA100,LIS,BER,4704,217,4926,0,0,,,,;AA101,BER,VIE,5278,80,,0,1,,,,;BB101,BER,BRU,5428,60,5488,0,0,,,,;CC101,BRU,VIE,5568,111,5879,0,0,,,,|AA100,,,,,EU,4926,1;AA101,1,0,,1,EU,5879,0;BB101,1,0,,,EU,5488,1;CC101,1,0,,,EU,5879,1|400||AA100+AA101+BB101+CC101:stay:0|AA100+AA101+BB101+CC101:likely:400
Runde 13 stehen ohneNeu #88|AA100,VIE,MUC,4916,67,,0,1,,,,;BB100,VIE,MUC,5416,67,5483,0,0,,,,|AA100,,,,1,EU,5483,0;BB100,,,,,EU,5483,1|250||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:250
Runde 13 umweg-stehen ohneNeu #93|AA103,VIE,ORD,12909,622,13536,0,0,,,,;AA100,ORD,FRA,5536,576,6112,0,0,,,,;AA101,FRA,MAD,11817,149,11966,0,0,,,,;AA102,MAD,VIE,12337,178,,0,1,,,,;BB102,MAD,BRU,12487,60,12547,0,0,,,,;CC102,BRU,VIE,12627,111,12738,0,0,,,,|AA103,0,0,,,EU,13536,1;AA100,,,,,X,6112,1;AA101,1,1,,,X,11966,1;AA102,0,0,,1,EU,12738,0;BB102,0,0,,,EU,12547,1;CC102,1,0,,,EU,12738,1|400||AA100:none:0 AA101+AA102+AA103+BB102+CC102:stay:0|AA100:none:0 AA101:none:0 AA102+BB102+CC102:likely:400 AA103:none:0
Runde 13 abbruch-annull ohneNeu #95|AA102,IST,JFK,10965,657,,0,0,,,,;AA101,LIS,IST,6467,287,,1,0,,ext,,;AA100,JFK,LIS,5711,455,6166,0,0,,,,|AA102,1,1,,,EU,,0;AA101,1,0,0,0,EU,,0;AA100,,,,,X,6166,1|0||AA100:none:0 AA101:none:0 AA102:none:0|AA100:none:0 AA101:none:0 AA102:none:0
Runde 13 abbruch-stehen ohneNeu #96|AA100,VIE,MAD,5154,178,,0,1,,,,|AA100,,,,0,X,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 direkt-annull ohneNeu #97|AA100,HAM,MAD,5656,176,,1,0,,,,;BB100,HAM,MAD,5956,176,6142,0,0,,,,|AA100,,,7,1,EU,6142,0;BB100,,,,,EU,6142,1|400||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:400
Runde 13 annull ohneNeu #98|AA100,VIE,MAD,5124,178,,1,0,,,,;BB100,VIE,MAD,5274,178,5652,0,0,,,,|AA100,,,7,1,EU,5652,0;BB100,,,,,EU,5652,1|400||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:400
Runde 13 direkt-stehen ohneNeu #99|AA100,ORD,MAD,5131,558,,0,1,,,,;BB100,ORD,MAD,5281,558,5849,0,0,,,,|AA100,,,,1,EU,5849,0;BB100,,,,,EU,5849,1|300||AA100:carrier:0 BB100:none:0|AA100+BB100:likely:300
Runde 13 abbruch-stehen ohneNeu #100|AA100,MAD,VIE,5497,178,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 abbruch-annull ohneNeu #101|AA101,MUC,ORD,4633,599,,1,0,,,,;AA100,IST,MUC,4361,159,4520,0,0,,,,|AA101,1,0,0,0,X,,0;AA100,,,,,EU,4520,1|0|unclear|AA100+AA101:booking:0|AA100+AA101:unclear:0
Runde 13 direkt-annull ohneNeu #104|AA100,HAM,VIE,5476,99,,1,0,,,,;BB100,HAM,VIE,5536,99,5835,0,0,,,,|AA100,,,0,1,EU,5835,0;BB100,,,,,EU,5835,1|250||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:250
Runde 13 annull ohneNeu #106|AA100,LIS,HAM,4738,209,,1,0,,,,;BB100,LIS,HAM,4738,209,5147,0,0,,,,|AA100,,,0,1,X,5147,0;BB100,,,,,X,5147,1|400||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:400
Runde 13 umweg-annull ohneNeu #110|AA100,HRG,JFK,5182,763,,1,0,,,,;BB100,HRG,BRU,5137,60,5197,0,0,,,,;CC100,BRU,JFK,5277,492,5769,0,0,,,,|AA100,,,7,1,EU,5769,0;BB100,,,,,EU,5197,1;CC100,1,0,,,EU,5769,1|0||BB100:none:0 AA100:none:0 CC100:none:0|BB100:none:0 AA100:none:0 CC100:none:0
Runde 13 umweg-stehen ohneNeu #112|AA100,VIE,MAD,5706,178,,0,1,,,,;BB100,VIE,BRU,5766,60,5826,0,0,,,,;CC100,BRU,MAD,5906,141,6047,0,0,,,,|AA100,,,,1,EU,6047,0;BB100,,,,,EU,5826,1;CC100,1,0,,,EU,6047,1|200||AA100:needsReroute:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:likely:200
Runde 13 abbruch-annull ohneNeu #113|AA100,BKK,MUC,4760,716,,1,0,,,,;AA101,MUC,BKK,6234,716,,0,0,,,,|AA100,,,7,0,EU,,0;AA101,1,1,,,EU,,0|600||AA100:carrier:0 AA101:flew:0|AA100:depends:600 AA101:none:0
Runde 13 direkt-annull ohneNeu #118|AA100,LIS,DXB,5424,512,,1,0,,,,;BB100,LIS,DXB,5924,512,6436,0,0,,,,|AA100,,,7,1,EU,6436,0;BB100,,,,,EU,6436,1|600||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:600
Runde 13 direkt-annull ohneNeu #120|AA100,BER,LHR,4409,113,,1,0,,,,;BB100,BER,LHR,4364,113,4477,0,0,,,,|AA100,,,7,1,X,4477,0;BB100,,,,,X,4477,1|0||BB100:none:0 AA100:needsNotice:0|AA100+BB100:none:0
Runde 13 abbruch-stehen ohneNeu #121|AA100,LIS,FRA,4449,184,,0,1,,,,|AA100,,,,0,EU,,0|400||AA100:needsReroute:0|AA100:likely:400
Runde 13 annull ohneNeu #123|AA100,MAD,ORD,5618,558,,1,0,,,,;BB100,MAD,ORD,5618,558,6376,0,0,,,,|AA100,,,7,1,EU,6376,0;BB100,,,,,EU,6376,1|300||AA100:needsNotice:0 BB100:needsReroute:0|AA100+BB100:depends:300
Runde 13 direkt-annull ohneNeu #127|AA100,LIS,VIE,4615,217,,1,0,,,,;BB100,LIS,VIE,4915,217,5132,0,0,,,,|AA100,,,7,1,X,5132,0;BB100,,,,,X,5132,1|400||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:400
Runde 13 abbruch-annull ohneNeu #128|AA101,BKK,MUC,5591,716,,1,0,,,,;AA100,LIS,BKK,4363,863,5226,0,0,,,,|AA101,1,0,7,0,X,,0;AA100,,,,,EU,5226,1|400||AA100+AA101:stay:0|AA100+AA101:depends:400
Runde 13 abbruch-annull ohneNeu #131|AA100,BER,HAM,5328,61,,1,0,,ext,,|AA100,,,7,0,X,,0|0||AA100:none:0|AA100:none:0
Runde 13 abbruch-annull ohneNeu #133|AA100,MUC,BER,5605,75,,1,0,,,,|AA100,,,7,0,X,,0|250||AA100:needsNotice:0|AA100:depends:250
Runde 13 abbruch-annull ohneNeu #137|AA100,MUC,HRG,5570,272,,1,0,,,,|AA100,,,0,0,EU,,0|400||AA100:needsNotice:0|AA100:depends:400
Runde 13 direkt-annull ohneNeu #140|AA100,DXB,BER,5509,394,,1,0,,,,;BB100,DXB,BER,5464,394,5868,0,0,,,,|AA100,,,0,1,EU,5868,0;BB100,,,,,EU,5868,1|0||BB100:none:0 AA100:carrier:0|AA100+BB100:none:0
Runde 13 abbruch-annull ohneNeu #141|AA100,MAD,HRG,4882,326,,1,0,,,,|AA100,,,7,0,EU,,0|600||AA100:needsNotice:0|AA100:depends:600
Runde 13 direkt-annull ohneNeu #143|AA100,BER,FRA,5078,73,,1,0,,ext,,;BB100,BER,FRA,5228,73,5301,0,0,,,,|AA100,,,0,1,EU,5301,0;BB100,,,,,EU,5301,1|0||AA100:none:0 BB100:none:0|AA100:none:0 BB100:none:0
Runde 13 abbruch-annull ohneNeu #149|AA100,VIE,LIS,4607,217,,1,0,,,,|AA100,,,7,0,EU,,0|400||AA100:needsNotice:0|AA100:depends:400
Runde 13 umweg-annull ohneNeu #155|AA100,HAM,LIS,4411,209,,1,0,,,,;BB100,HAM,BRU,4366,60,4426,0,0,,,,;CC100,BRU,LIS,4506,172,4678,0,0,,,,|AA100,,,0,1,EU,4678,0;BB100,,,,,EU,4426,1;CC100,1,0,,,EU,4678,1|0||BB100:none:0 AA100:needsNotice:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 direkt-stehen ohneNeu #163|AA100,LIS,BER,4728,217,,0,1,,,,;BB100,LIS,BER,4788,217,5005,0,0,,,,|AA100,,,,1,X,5005,0;BB100,,,,,X,5005,1|200||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:200
Runde 13 umweg-annull ohneNeu #166|AA100,MAD,MUC,5322,155,,1,0,,ext,,;BB100,MAD,BRU,5822,60,5882,0,0,,,,;CC100,BRU,MUC,5962,85,6047,0,0,,,,|AA100,,,7,1,EU,6047,0;BB100,,,,,EU,5882,1;CC100,1,0,,,EU,6047,1|0||AA100:none:0 BB100:none:0 CC100:none:0|AA100:none:0 BB100:none:0 CC100:none:0
Runde 13 direkt-stehen ohneNeu #180|AA100,MAD,BER,5054,182,,0,1,,,,;BB100,MAD,BER,5114,182,5496,0,0,,,,|AA100,,,,1,EU,5496,0;BB100,,,,,EU,5496,1|400||AA100:needsReroute:0 BB100:needsReroute:0|AA100+BB100:likely:400
Runde 13 umweg-annull ohneNeu #185|AA100,JFK,BER,5331,531,,1,0,,,,;BB100,JFK,BRU,5286,60,5346,0,0,,,,;CC100,BRU,BER,5426,89,5515,0,0,,,,|AA100,,,0,1,EU,5515,0;BB100,,,,,EU,5346,1;CC100,1,0,,,EU,5515,1|0||BB100:none:0 AA100:carrier:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 umweg-annull ohneNeu #202|AA100,FRA,VIE,5580,87,,1,0,,,,;BB100,FRA,BRU,5880,60,5940,0,0,,,,;CC100,BRU,VIE,6020,111,6131,0,0,,,,|AA100,,,0,1,X,6131,0;BB100,,,,,X,5940,1;CC100,1,0,,,X,6131,1|250||AA100:needsNotice:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:depends:250
Runde 13 annull ohneNeu #209|AA100,FRA,IST,5187,181,,1,0,,,,;BB100,FRA,IST,5097,181,5478,0,0,,,,|AA100,,,7,1,X,5478,0;BB100,,,,,X,5478,1|400||BB100:needsReroute:0 AA100:needsNotice:0|AA100+BB100:depends:400
Runde 13 abbruch-stehen ohneNeu #222|AA100,HAM,JFK,4410,510,,0,1,,,,|AA100,,,,0,EU,,0|600||AA100:needsReroute:0|AA100:likely:600
Runde 13 umweg-annull ohneNeu #225|AA100,MAD,BER,4729,182,,1,0,,,,;BB100,MAD,BRU,4789,60,4849,0,0,,,,;CC100,BRU,BER,4929,89,5028,0,0,,,,|AA100,,,7,1,X,5028,0;BB100,,,,,X,4849,1;CC100,1,0,,,X,5028,1|0||AA100:needsNotice:0 BB100:none:0 CC100:none:0|AA100+BB100+CC100:none:0
Runde 13 annull ohneNeu #237|AA100,HAM,VIE,4459,99,,1,0,,,,;BB100,HAM,VIE,4759,99,4868,0,0,,,,|AA100,,,7,1,EU,4868,0;BB100,,,,,EU,4868,1|250||AA100:needsNotice:0 BB100:none:0|AA100+BB100:depends:250
Runde 13 abbruch-stehen ohneNeu #238|AA100,MAD,MUC,5375,155,,0,1,,,,|AA100,,,,0,EU,,0|250||AA100:needsReroute:0|AA100:likely:250
Runde 13 annull ohneNeu #239|AA100,DXB,IST,4903,272,,1,0,,,,;BB100,DXB,IST,4813,272,5285,0,0,,,,|AA100,,,7,1,EU,5285,0;BB100,,,,,EU,5285,1|0||BB100:none:0 AA100:none:0|BB100:none:0 AA100:none:0
Runde 13 direkt-stehen ohneNeu #241|AA100,MUC,LHR,5253,112,,0,1,,,,;BB100,MUC,LHR,5553,112,5665,0,0,,,,|AA100,,,,1,X,5665,0;BB100,,,,,X,5665,1|250||AA100:needsReroute:0 BB100:none:0|AA100+BB100:likely:250
"""
}
