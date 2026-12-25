/// Erzeugt mit einem eigenen Nachbau der Regeln in Python, nicht von Hand ändern (Runde 11).
///
/// `reisen`: Name | Flüge | wahre Antworten | was wirklich zusteht | Ergebnis ohne Betrag | Fälle am Anfang | Fälle nach allen Antworten.
/// Was zusteht, ist getrennt von den Regeln aus der wirklichen Reise gerechnet. Zeiten in Minuten.
/// Flug: Nummer, von, nach, Abflug, Dauer, Ankunft, annulliert, nicht mitgenommen, Ersatz, Grund, ersetzt durch, gefordert.
/// Antwort: Flug, eine Buchung, geblieben, Vorlauf, Ersatz, Airline, Ankunft.
/// `berichtigungen`: Abflug, Minuten zu spät | neuer Abflug, neue geplante Ankunft, eingetragene Ankunft danach (leer: neu fragen), Ortszeit Wien.
enum FallTabelle {
    static let reisen = """
Umstieg FRA-JFK 0/0 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/0 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/100 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/100 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 0/200 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,1,0,,,,|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 0/200 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,0,0,,,,|300||A1+B1:booking:0|A1:none:0 B1:depends:300
Umstieg FRA-JFK 0/400 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,1,0,,,,|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 0/400 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,0,0,,,,|600||A1+B1:booking:0|A1:none:0 B1:depends:600
Umstieg FRA-JFK 60/0 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/0 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1135,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/100 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/100 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1235,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-JFK 60/200 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,1,0,,,,|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 60/200 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1335,0,0,,,,|B1,0,0,,,,|300||A1+B1:booking:0|A1:none:0 B1:depends:300
Umstieg FRA-JFK 60/400 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,1,0,,,,|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 60/400 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,JFK,605,530,1535,0,0,,,,|B1,0,0,,,,|600||A1+B1:booking:0|A1:none:0 B1:depends:600
Umstieg FRA-JFK 130/0 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1135|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 130/0 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1135,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/0 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1135,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/100 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1235|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 130/100 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1235,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/100 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1235,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/200 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1335|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 130/200 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1335,0,0,,,,|B1,1,0,,,,|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg FRA-JFK 130/200 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1335,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 130/400 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1535|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 130/400 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1535,0,0,,,,|B1,1,0,,,,|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg FRA-JFK 130/400 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,855,530,1535,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/0 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1135|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 240/0 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1135,0,0,,,,|B1,1,0,,,,|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg FRA-JFK 240/0 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1135,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/100 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1235|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-JFK 240/100 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1235,0,0,,,,|B1,1,0,,,,|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg FRA-JFK 240/100 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1235,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/200 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1335|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg FRA-JFK 240/200 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1335,0,0,,,,|B1,1,0,,,,|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg FRA-JFK 240/200 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1335,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-JFK 240/400 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,,|B1,1,0,,,,1535|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg FRA-JFK 240/400 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1535,0,0,,,,|B1,1,0,,,,|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg FRA-JFK 240/400 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,,0,0,,,C1,;C1,FRA,JFK,965,530,1535,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 0/0 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/0 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/100 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/100 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 0/200 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,1,0,,,,|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 0/200 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,0,0,,,,|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 0/400 eine neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,1,0,,,,|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 0/400 zwei neu=nein|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,0,0,,,,|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 60/0 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/0 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,665,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/100 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/100 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,765,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg FRA-HAM 60/200 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,1,0,,,,|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 60/200 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,865,0,0,,,,|B1,0,0,,,,|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 60/400 eine neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,1,0,,,,|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 60/400 zwei neu=nein|A1,VIE,FRA,410,85,555,0,0,,,,;B1,FRA,HAM,605,60,1065,0,0,,,,|B1,0,0,,,,|250||A1+B1:booking:0|A1:none:0 B1:depends:250
Umstieg FRA-HAM 130/0 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,665|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 130/0 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/0 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 130/100 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,765|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 130/100 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/100 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,915,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 130/200 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,865|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 130/200 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,865,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/200 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,865,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 130/400 eine neu=nein|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,1065|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 130/400 eine neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,1065,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 130/400 zwei neu=ja|A1,VIE,FRA,410,85,625,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,855,60,1065,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/0 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,665|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 240/0 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/0 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/100 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,765|0||A1+B1:booking:0|A1+B1:none:0
Umstieg FRA-HAM 240/100 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/100 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/200 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,865|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 240/200 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/200 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1025,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg FRA-HAM 240/400 eine neu=nein|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,,|B1,1,0,,,,1065|250||A1+B1:booking:0|A1+B1:depends:250
Umstieg FRA-HAM 240/400 eine neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1065,0,0,,,,|B1,1,0,,,,|250||A1+B1+C1:booking:0|A1+B1+C1:depends:250
Umstieg FRA-HAM 240/400 zwei neu=ja|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,HAM,605,60,,0,0,,,C1,;C1,FRA,HAM,965,60,1065,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 0/0 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/0 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/100 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/100 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/200 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,1,0,,,,|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 0/200 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,0,0,,,,|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 0/400 eine neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,1,0,,,,|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 0/400 zwei neu=nein|A1,VIE,IST,410,85,495,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,0,0,,,,|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/0 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/0 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1175,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/100 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/100 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1275,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/200 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,1,0,,,,|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 60/200 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1375,0,0,,,,|B1,0,0,,,,|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 60/400 eine neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,1,0,,,,|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 60/400 zwei neu=nein|A1,VIE,IST,410,85,555,0,0,,,,;B1,IST,BKK,605,570,1575,0,0,,,,|B1,0,0,,,,|0||A1+B1:booking:0|A1:none:0 B1:none:0
Umstieg IST-BKK 130/0 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1175|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 130/0 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1175,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/0 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1175,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/100 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1275|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 130/100 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1275,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/100 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1275,0,0,,,,|B1,0,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/200 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1375|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 130/200 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1375,0,0,,,,|B1,1,0,,,,|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg IST-BKK 130/200 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1375,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 130/400 eine neu=nein|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1575|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 130/400 eine neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1575,0,0,,,,|B1,1,0,,,,|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg IST-BKK 130/400 zwei neu=ja|A1,VIE,IST,410,85,625,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,855,570,1575,0,0,,,,|B1,0,0,,,,|0||A1+B1+C1:booking:0|A1:none:0 B1:none:0 C1:none:0
Umstieg IST-BKK 240/0 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1175|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 240/0 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1175,0,0,,,,|B1,1,0,,,,|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg IST-BKK 240/0 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1175,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 240/100 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1275|0||A1+B1:booking:0|A1+B1:none:0
Umstieg IST-BKK 240/100 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1275,0,0,,,,|B1,1,0,,,,|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Umstieg IST-BKK 240/100 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1275,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 240/200 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1375|300||A1+B1:booking:0|A1+B1:depends:300
Umstieg IST-BKK 240/200 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1375,0,0,,,,|B1,1,0,,,,|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Umstieg IST-BKK 240/200 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1375,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Umstieg IST-BKK 240/400 eine neu=nein|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,,|B1,1,0,,,,1575|600||A1+B1:booking:0|A1+B1:depends:600
Umstieg IST-BKK 240/400 eine neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1575,0,0,,,,|B1,1,0,,,,|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Umstieg IST-BKK 240/400 zwei neu=ja|A1,VIE,IST,410,85,735,0,0,,,,;B1,IST,BKK,605,570,,0,0,,,C1,;C1,IST,BKK,965,570,1575,0,0,,,,|B1,0,0,,,,|250||A1+B1+C1:booking:0|A1:depends:250 B1:none:0 C1:none:0
Hin/Rück direkt 0/0|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|0||A1:none:0 Z1:none:0|A1:none:0 Z1:none:0
Hin/Rück umstieg zurück 0/0|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|0||A1:none:0 Z1:none:0 Z2:none:0|A1:none:0 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 0/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|0||A1:none:0 A2:none:0 Z1:none:0|A1:none:0 A2:none:0 Z1:none:0
Hin/Rück beide 0/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|0||A1:none:0 A2:none:0 Z1:none:0 Z2:none:0|A1:none:0 A2:none:0 Z1:none:0 Z2:none:0
Hin/Rück direkt 0/200|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 0/200|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 0/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 0/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 0/400|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 0/400|A1,VIE,HAM,420,95,515,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 0/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 0/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,575,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 90/0|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|0||A1:none:0 Z1:none:0|A1:none:0 Z1:none:0
Hin/Rück umstieg zurück 90/0|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|0||A1:none:0 Z1:none:0 Z2:none:0|A1:none:0 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 90/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|0||A1:none:0 A2:none:0 Z1:none:0|A1:none:0 A2:none:0 Z1:none:0
Hin/Rück beide 90/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|0||A1:none:0 A2:none:0 Z1:none:0 Z2:none:0|A1:none:0 A2:none:0 Z1:none:0 Z2:none:0
Hin/Rück direkt 90/200|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 90/200|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 90/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 90/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 90/400|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|250||A1:none:0 Z1:depends:250|A1:none:0 Z1:depends:250
Hin/Rück umstieg zurück 90/400|A1,VIE,HAM,420,95,605,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:none:0 Z1+Z2:depends:250
Hin/Rück umstieg hin 90/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|250||A1+A2+Z1:stay:0|A1:none:0 A2:none:0 Z1:depends:250
Hin/Rück beide 90/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,665,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1:none:0 A2:none:0 Z1+Z2:booking:0|A1:none:0 A2:none:0 Z1+Z2:depends:250
Hin/Rück direkt 200/0|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|250||A1:depends:250 Z1:none:0|A1:depends:250 Z1:none:0
Hin/Rück umstieg zurück 200/0|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 200/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|250||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:none:0
Hin/Rück beide 200/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+A2:booking:0 Z1:none:0 Z2:none:0|A1+A2:depends:250 Z1:none:0 Z2:none:0
Hin/Rück direkt 200/200|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 200/200|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 200/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 200/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Hin/Rück direkt 200/400|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 200/400|A1,VIE,HAM,420,95,715,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 200/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 200/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Hin/Rück direkt 260/0|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|250||A1:depends:250 Z1:none:0|A1:depends:250 Z1:none:0
Hin/Rück umstieg zurück 260/0|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1:none:0 Z2:none:0
Hin/Rück umstieg hin 260/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,VIE,1100,95,1195,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|250||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:none:0
Hin/Rück beide 260/0|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1290,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|250||A1+A2:booking:0 Z1:none:0 Z2:none:0|A1+A2:depends:250 Z1:none:0 Z2:none:0
Hin/Rück direkt 260/200|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 260/200|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 260/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,VIE,1100,95,1395,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 260/200|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Hin/Rück direkt 260/400|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,|500||A1:depends:250 Z1:depends:250|A1:depends:250 Z1:depends:250
Hin/Rück umstieg zurück 260/400|A1,VIE,HAM,420,95,775,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Hin/Rück umstieg hin 260/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,VIE,1100,95,1595,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,|500||A1+A2+Z1:stay:0|A1+A2:depends:250 Z1:depends:250
Hin/Rück beide 260/400|A1,VIE,MUC,360,60,420,0,0,,,,;A2,MUC,HAM,500,75,835,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1690,0,0,,,,|A1,1,0,,,,;A2,1,0,,,,;Z1,1,1,,,,;Z2,1,0,,,,|500||A1+A2:booking:0 Z1+Z2:booking:0|A1+A2:depends:250 Z1+Z2:depends:250
Dreieck Mitte annulliert 1 Tage ext=False|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,1,0,,;C1,1,1,,,,|250||A1+B1+C1:stay:0|A1:none:0 B1:depends:250 C1:none:0
Dreieck Mitte annulliert 1 Tage ext=True|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,ext,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,1,0,,;C1,1,1,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck Mitte annulliert 10 Tage ext=False|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,10,0,,;C1,1,1,,,,|250||A1+B1+C1:stay:0|A1:none:0 B1:depends:250 C1:none:0
Dreieck Mitte annulliert 10 Tage ext=True|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,ext,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,10,0,,;C1,1,1,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck Mitte annulliert 20 Tage ext=False|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,20,0,,;C1,1,1,,,,|0||A1+B1+C1:stay:0|A1:none:0 B1:none:0 C1:none:0
Dreieck Mitte annulliert 20 Tage ext=True|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,1080,70,,1,0,,ext,,;C1,BER,VIE,2340,75,2415,0,0,,,,|B1,1,1,20,0,,;C1,1,1,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck, geblieben in FRA 0/0|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,1,,,,;C1,1,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck, geblieben in BER 0/0|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,0,,,,;C1,1,1,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Dreieck, geblieben in FRA 0/200|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,1,,,,;C1,1,0,,,,|250||A1+B1+C1:stay:0|A1:none:0 B1+C1:depends:250
Dreieck, geblieben in BER 0/200|A1,VIE,FRA,420,85,505,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,0,,,,;C1,1,1,,,,|250||A1+B1+C1:stay:0|A1:none:0 B1:none:0 C1:depends:250
Dreieck, geblieben in FRA 200/0|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,1,,,,;C1,1,0,,,,|250||A1+B1+C1:stay:0|A1:depends:250 B1:none:0 C1:none:0
Dreieck, geblieben in BER 200/0|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,1070,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,0,,,,;C1,1,1,,,,|250||A1+B1+C1:stay:0|A1+B1:depends:250 C1:none:0
Dreieck, geblieben in FRA 200/200|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,1,,,,;C1,1,0,,,,|500||A1+B1+C1:stay:0|A1:depends:250 B1+C1:depends:250
Dreieck, geblieben in BER 200/200|A1,VIE,FRA,420,85,705,0,0,,,,;B1,FRA,BER,800,70,1070,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,0,,,,;C1,1,1,,,,|500||A1+B1+C1:stay:0|A1+B1:depends:250 C1:depends:250
Dreieck, geblieben in FRA 260/0|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,1,,,,;C1,1,0,,,,|250||A1+B1+C1:stay:0|A1:depends:250 B1:none:0 C1:none:0
Dreieck, geblieben in BER 260/0|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,1130,0,0,,,,;C1,BER,VIE,1200,75,1275,0,0,,,,|B1,1,0,,,,;C1,1,1,,,,|250||A1+B1+C1:stay:0|A1+B1:depends:250 C1:none:0
Dreieck, geblieben in FRA 260/200|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,870,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,1,,,,;C1,1,0,,,,|500||A1+B1+C1:stay:0|A1:depends:250 B1+C1:depends:250
Dreieck, geblieben in BER 260/200|A1,VIE,FRA,420,85,765,0,0,,,,;B1,FRA,BER,800,70,1130,0,0,,,,;C1,BER,VIE,1200,75,1475,0,0,,,,|B1,1,0,,,,;C1,1,1,,,,|500||A1+B1+C1:stay:0|A1+B1:depends:250 C1:depends:250
Annulliert einzeln 2 Tage Ersatz=None l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,0,,|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 2 Tage Ersatz=None l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,0,,|0||X1:none:0|X1:none:0
Annulliert einzeln 2 Tage Ersatz=None l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,2,0,,|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 2 Tage Ersatz=None l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,2,0,,|0||X1:none:0|X1:none:0
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|125||E1+X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|125||E1:none:0 X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-150 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1:depends:250 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-150 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1:depends:250 X1:none:0|E1:depends:250 X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1:none:0 X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1:depends:250 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=-40 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1:depends:250 X1:none:0|E1:depends:250 X1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||X1:needsNotice:0 E1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||X1:none:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:none:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 2 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 2 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|250||X1:none:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert einzeln 10 Tage Ersatz=None l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,0,,|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 10 Tage Ersatz=None l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,0,,|0||X1:none:0|X1:none:0
Annulliert einzeln 10 Tage Ersatz=None l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,10,0,,|250||X1:needsNotice:0|X1:depends:250
Annulliert einzeln 10 Tage Ersatz=None l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,10,0,,|0||X1:none:0|X1:none:0
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|125||E1+X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|125||E1:none:0 X1:needsNotice:0|E1+X1:depends:125
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-150 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1:depends:250 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-150 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1:depends:250 X1:none:0|E1:depends:250 X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1:none:0 X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1:depends:250 X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=-40 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1:depends:250 X1:none:0|E1:depends:250 X1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||X1:needsNotice:0 E1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||X1:none:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:none:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 10 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 10 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|250||X1:none:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=None l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,0,,|0||X1:needsNotice:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=None l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,0,,|0||X1:none:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=None l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,|X1,1,0,20,0,,|0||X1:needsNotice:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=None l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,|X1,1,0,20,0,,|0||X1:none:0|X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1:none:0 X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,450,75,525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1:depends:250 X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=-150 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,450,75,825,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1:depends:250 X1:none:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1:none:0 X1:needsNotice:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,560,75,635,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1:none:0 X1:none:0|E1:none:0 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1:depends:250 X1:needsNotice:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=-40 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,560,75,935,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1:depends:250 X1:none:0|E1:depends:250 X1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||X1:needsNotice:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,765,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,690,75,1065,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||X1:none:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:needsNotice:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||X1:needsNotice:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||E1+X1:none:0|E1+X1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,975,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||X1:none:0 E1:none:0|X1:none:0 E1:none:0
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,BER,600,75,,1,0,1,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:needsNotice:0|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,BER,600,75,,1,0,,,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||X1:needsNotice:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,BER,600,75,,1,0,1,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||E1+X1:depends:250|E1+X1:depends:250
Annulliert einzeln 20 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,BER,600,75,,1,0,,ext,,;E1,VIE,BER,900,75,1275,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|250||X1:none:0 E1:depends:250|X1:none:0 E1:depends:250
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-150 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-150 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=-40 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 2 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,2,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|300||B1+E1+X1:stay:0|B1+E1+X1:depends:300
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-150 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-150 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=-40 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1+X1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 10 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,10,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-150 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,260,85,345,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|B1+E1:none:0 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1:depends:600 X1:none:0
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=-40 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,370,85,455,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=90 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,500,85,585,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||B1+E1+X1:stay:0|X1:none:0 B1+E1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=0 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1430,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|0||E1+X1:none:0 B1:none:0|E1+X1:none:0 B1:none:0
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=False gesagt=True|X1,VIE,FRA,410,85,,1,0,1,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=False gesagt=None|X1,VIE,FRA,410,85,,1,0,,,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|X1:none:0 B1+E1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=True gesagt=True|X1,VIE,FRA,410,85,,1,0,1,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert erster 20 Tage Ersatz=300 l2=300 ext=True gesagt=None|X1,VIE,FRA,410,85,,1,0,,ext,,;B1,FRA,JFK,900,530,1730,0,0,,,,;E1,VIE,FRA,710,85,795,0,0,,,,|X1,1,0,20,1,,;B1,1,0,,,,;E1,1,0,,,,|600||B1+E1+X1:stay:0|B1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=None l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,2,0,,|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=None l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,2,0,,|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 2 Tage Ersatz=None l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,2,0,,|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=None l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,2,0,,|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=-40 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=90 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=300 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 2 Tage Ersatz=300 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,2,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=None l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,10,0,,|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=None l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,10,0,,|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 10 Tage Ersatz=None l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,10,0,,|600||A1+X1:booking:0|A1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=None l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,10,0,,|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=-40 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1+E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=90 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=300 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 10 Tage Ersatz=300 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,10,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=None l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,20,0,,|0||A1+X1:booking:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=None l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,20,0,,|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=None l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,|X1,1,0,20,0,,|0||A1+X1:booking:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=None l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,|X1,1,0,20,0,,|0||A1:none:0 X1:none:0|A1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1:none:0 E1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1:none:0 E1:none:0 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,565,530,1095,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=-40 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,565,530,1395,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1225,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=90 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,695,530,1525,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1+E1+X1:booking:0|A1:none:0 X1:none:0 E1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=0 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1435,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|0||A1:none:0 E1+X1:none:0|A1:none:0 E1+X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=False gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=False gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1:depends:600 X1:none:0
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=True gesagt=True|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,1,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Annulliert letzter 20 Tage Ersatz=300 l2=300 ext=True gesagt=None|A1,VIE,FRA,410,85,495,0,0,,,,;X1,FRA,JFK,605,530,,1,0,,ext,,;E1,FRA,JFK,905,530,1735,0,0,,,,|X1,1,0,20,1,,;E1,1,0,,,,|600||A1+E1+X1:booking:0|A1+E1+X1:depends:600
Zwei Anschlüsse 0/0 neu=False|A1,GRZ,VIE,300,45,345,0,0,,,,;B1,VIE,FRA,460,85,545,0,0,,,,;C1,FRA,JFK,660,530,1190,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|0||A1:none:0 B1:none:0 C1:none:0|A1:none:0 B1:none:0 C1:none:0
Zwei Anschlüsse 0/200 neu=False|A1,GRZ,VIE,300,45,345,0,0,,,,;B1,VIE,FRA,460,85,545,0,0,,,,;C1,FRA,JFK,660,530,1390,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Zwei Anschlüsse 0/420 neu=False|A1,GRZ,VIE,300,45,345,0,0,,,,;B1,VIE,FRA,460,85,545,0,0,,,,;C1,FRA,JFK,660,530,1610,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Zwei Anschlüsse 100/0 neu=False|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,1190|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Zwei Anschlüsse 100/0 neu=True|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;C1,FRA,JFK,660,530,,0,0,,,N2,;N1,VIE,FRA,515,85,600,0,0,,,,;N2,FRA,JFK,680,530,1210,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|0||A1:none:0 B1:none:0 N1:none:0 C1:none:0 N2:none:0|A1:none:0 B1:none:0 N1:none:0 C1:none:0 N2:none:0
Zwei Anschlüsse 100/200 neu=False|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,1390|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Zwei Anschlüsse 100/200 neu=True|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;C1,FRA,JFK,660,530,,0,0,,,N2,;N1,VIE,FRA,515,85,600,0,0,,,,;N2,FRA,JFK,680,530,1390,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|300||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:300
Zwei Anschlüsse 100/420 neu=False|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,1610|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Zwei Anschlüsse 100/420 neu=True|A1,GRZ,VIE,300,45,445,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;C1,FRA,JFK,660,530,,0,0,,,N2,;N1,VIE,FRA,515,85,600,0,0,,,,;N2,FRA,JFK,680,530,1610,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|600||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:600
Zwei Anschlüsse 240/0 neu=False|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,1190|0||A1+B1+C1:booking:0|A1+B1+C1:none:0
Zwei Anschlüsse 240/0 neu=True|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;C1,FRA,JFK,660,530,,0,0,,,N2,;N1,VIE,FRA,655,85,740,0,0,,,,;N2,FRA,JFK,820,530,1350,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|0||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:none:0
Zwei Anschlüsse 240/200 neu=False|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,1390|300||A1+B1+C1:booking:0|A1+B1+C1:depends:300
Zwei Anschlüsse 240/200 neu=True|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;C1,FRA,JFK,660,530,,0,0,,,N2,;N1,VIE,FRA,655,85,740,0,0,,,,;N2,FRA,JFK,820,530,1390,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|300||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:300
Zwei Anschlüsse 240/420 neu=False|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,,;C1,FRA,JFK,660,530,,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,1610|600||A1+B1+C1:booking:0|A1+B1+C1:depends:600
Zwei Anschlüsse 240/420 neu=True|A1,GRZ,VIE,300,45,585,0,0,,,,;B1,VIE,FRA,460,85,,0,0,,,N1,;C1,FRA,JFK,660,530,,0,0,,,N2,;N1,VIE,FRA,655,85,740,0,0,,,,;N2,FRA,JFK,820,530,1610,0,0,,,,|B1,1,0,,,,;C1,1,0,,,,|600||A1+B1+C1+N1+N2:booking:0|A1+B1+C1+N1+N2:depends:600
Über Mitternacht 110 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1485,130,1615,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 110 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1485,130,1815,0,0,,,,|B1,1,0,,,,|250||A1+B1:booking:0|A1+B1:depends:250
Über Mitternacht 230 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1605,130,1735,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 230 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1605,130,1935,0,0,,,,|B1,1,0,,,,|250||A1+B1:booking:0|A1+B1:depends:250
Über Mitternacht 300 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1675,130,1805,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 300 min, geblieben=True 0|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,1675,130,1805,0,0,,,,|B1,1,1,,,,|250||A1+B1:stay:0|A1:depends:250 B1:none:0
Über Mitternacht 300 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,1675,130,2005,0,0,,,,|B1,1,0,,,,|250||A1+B1:stay:0|A1+B1:depends:250
Über Mitternacht 300 min, geblieben=True 200|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,1675,130,2005,0,0,,,,|B1,1,1,,,,|500||A1+B1:stay:0|A1:depends:250 B1:depends:250
Über Mitternacht 900 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2275,130,2405,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 900 min, geblieben=True 0|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2275,130,2405,0,0,,,,|B1,1,1,,,,|250||A1+B1:stay:0|A1:depends:250 B1:none:0
Über Mitternacht 900 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2275,130,2605,0,0,,,,|B1,1,0,,,,|250||A1+B1:stay:0|A1+B1:depends:250
Über Mitternacht 900 min, geblieben=True 200|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2275,130,2605,0,0,,,,|B1,1,1,,,,|500||A1+B1:stay:0|A1:depends:250 B1:depends:250
Über Mitternacht 1300 min, geblieben=False 0|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2675,130,2805,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
Über Mitternacht 1300 min, geblieben=True 0|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2675,130,2805,0,0,,,,|B1,1,1,,,,|250||A1+B1:stay:0|A1:depends:250 B1:none:0
Über Mitternacht 1300 min, geblieben=False 200|A1,VIE,FRA,1290,85,1375,0,0,,,,;B1,FRA,OSL,2675,130,3005,0,0,,,,|B1,1,0,,,,|250||A1+B1:stay:0|A1+B1:depends:250
Über Mitternacht 1300 min, geblieben=True 200|A1,VIE,FRA,1290,85,1575,0,0,,,,;B1,FRA,OSL,2675,130,3005,0,0,,,,|B1,1,1,,,,|500||A1+B1:stay:0|A1:depends:250 B1:depends:250
LAX-JFK-FRA EU/EU 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,EU,;B1,1,0,,,EU,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA EU/X 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,EU,;B1,1,0,,,X,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA X/EU 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,X,;B1,1,0,,,EU,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA X/X 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,890,0,0,,,,|A1,,,,,X,;B1,1,0,,,X,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
JFK-FRA-DXB 0|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,DXB,600,370,970,0,0,,,,|A1,,,,,EU,;B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
MAN-LHR-JFK 0|A1,MAN,LHR,0,60,60,0,0,,,,;B1,LHR,JFK,180,480,660,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-LHR 0|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,LHR,450,420,870,0,0,,,,|B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
JFK-FRA-VIE EU 0|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,655,0,0,,,,|A1,,,,,EU,;B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
JFK-FRA-VIE X 0|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,655,0,0,,,,|A1,,,,,X,;B1,1,0,,,,|0||A1:none:0 B1:none:0|A1:none:0 B1:none:0
LAX-JFK-FRA EU/EU 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,EU,;B1,1,0,,,EU,|300||A1+B1:booking:0|A1+B1:depends:300
LAX-JFK-FRA EU/X 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,EU,;B1,1,0,,,X,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/EU 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,X,;B1,1,0,,,EU,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/X 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1090,0,0,,,,|A1,,,,,X,;B1,1,0,,,X,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
JFK-FRA-DXB 200|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,DXB,600,370,1170,0,0,,,,|A1,,,,,EU,;B1,1,0,,,,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
MAN-LHR-JFK 200|A1,MAN,LHR,0,60,60,0,0,,,,;B1,LHR,JFK,180,480,860,0,0,,,,|B1,1,0,,,,|0|uk|A1+B1:booking:0|A1+B1:uk:0
LAX-JFK-LHR 200|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,LHR,450,420,1070,0,0,,,,|B1,1,0,,,,|0|uk|A1+B1:booking:0|A1+B1:uk:0
JFK-FRA-VIE EU 200|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,855,0,0,,,,|A1,,,,,EU,;B1,1,0,,,,|300||A1+B1:booking:0|A1+B1:depends:300
JFK-FRA-VIE X 200|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,855,0,0,,,,|A1,,,,,X,;B1,1,0,,,,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA EU/EU 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,EU,;B1,1,0,,,EU,|600||A1+B1:booking:0|A1+B1:depends:600
LAX-JFK-FRA EU/X 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,EU,;B1,1,0,,,X,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/EU 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,X,;B1,1,0,,,EU,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
LAX-JFK-FRA X/X 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,FRA,450,440,1190,0,0,,,,|A1,,,,,X,;B1,1,0,,,X,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
JFK-FRA-DXB 300|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,DXB,600,370,1270,0,0,,,,|A1,,,,,EU,;B1,1,0,,,,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
MAN-LHR-JFK 300|A1,MAN,LHR,0,60,60,0,0,,,,;B1,LHR,JFK,180,480,960,0,0,,,,|B1,1,0,,,,|0|uk|A1+B1:booking:0|A1+B1:uk:0
LAX-JFK-LHR 300|A1,LAX,JFK,0,330,330,0,0,,,,;B1,JFK,LHR,450,420,1170,0,0,,,,|B1,1,0,,,,|0|uk|A1+B1:booking:0|A1+B1:uk:0
JFK-FRA-VIE EU 300|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,955,0,0,,,,|A1,,,,,EU,;B1,1,0,,,,|600||A1+B1:booking:0|A1+B1:depends:600
JFK-FRA-VIE X 300|A1,JFK,FRA,0,440,440,0,0,,,,;B1,FRA,VIE,570,85,955,0,0,,,,|A1,,,,,X,;B1,1,0,,,,|0|unclear|A1+B1:booking:0|A1+B1:unclear:0
Schon gefordert A1, dann eine Buchung|A1,VIE,FRA,410,85,735,0,0,,,,0;B1,FRA,JFK,605,530,1555,0,0,,,,|B1,1,0,,,,|0||A1+B1:booking:0|A1+B1:depends:600
Schon gefordert B1, dann eine Buchung|A1,VIE,FRA,410,85,735,0,0,,,,;B1,FRA,JFK,605,530,1555,0,0,,,,0|B1,1,0,,,,|0||A1+B1:booking:0|A1+B1:depends:600
Schon gefordert A1, Hin/Rück|A1,VIE,HAM,420,95,755,0,0,,,,0;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,|Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Schon gefordert Z2, Hin/Rück|A1,VIE,HAM,420,95,755,0,0,,,,;Z1,HAM,MUC,1080,75,1155,0,0,,,,;Z2,MUC,VIE,1230,60,1490,0,0,,,,0|Z1,1,1,,,,;Z2,1,0,,,,|250||A1+Z1+Z2:stay:0|A1:depends:250 Z1+Z2:depends:250
Nicht mitgenommen 100|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1235,0,1,,,,|B1,1,0,,,,|300||A1+B1:booking:0|A1+B1:likely:300
Nicht mitgenommen 300|A1,VIE,FRA,410,85,495,0,0,,,,;B1,FRA,JFK,605,530,1435,0,1,,,,|B1,1,0,,,,|600||A1+B1:booking:0|A1+B1:likely:600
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
7620,775,8700,8785,9920
7620,775,8700,9145,9920
7620,775,7620,8785,
7620,775,6540,6625,7040
7620,775,6540,7705,
7620,775,7620,8065,8480
7620,775,8940,9025,9920
7620,775,8940,9145,9920
7620,775,7620,9025,
7620,775,6300,6385,7040
7620,775,6300,7705,
7620,775,7620,7825,8480
7620,775,9000,9085,9920
7620,775,9000,9145,9920
7620,775,7620,7645,8480
7620,775,6240,6325,7040
7620,775,6240,6265,7040
7620,775,7620,7765,8480
7620,775,9060,9145,9920
7620,775,9060,9145,9920
7620,775,7620,7705,8480
7620,775,6180,6265,7040
7620,775,6180,6265,7040
7620,775,7620,7705,8480
7620,775,10500,10585,11360
7620,775,10500,10585,11360
7620,775,7620,7705,8480
7620,775,4740,4825,5600
7620,775,4740,4825,5600
7620,775,7620,7705,8480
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
8340,200,9060,9145,10065
8340,200,9060,9865,
8340,200,8340,9145,
8340,200,7620,7705,8625
8340,200,7620,8425,
8340,200,8340,9145,
8340,200,9120,9205,10065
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
8340,775,9060,9145,10640
8340,775,9060,9865,
8340,775,8340,9145,
8340,775,7620,7705,9200
8340,775,7620,8425,
8340,775,8340,9145,
8340,775,9120,9205,10640
8340,775,9120,9865,10640
8340,775,8340,9205,
8340,775,7560,7645,9200
8340,775,7560,8425,
8340,775,8340,9085,9200
8340,775,9420,9505,10640
8340,775,9420,9865,10640
8340,775,8340,9505,
8340,775,7260,7345,9200
8340,775,7260,8425,
8340,775,8340,8785,9200
8340,775,9660,9745,10640
8340,775,9660,9865,10640
8340,775,8340,9745,
8340,775,7020,7105,7760
8340,775,7020,8425,
8340,775,8340,8545,9200
8340,775,9720,9805,10640
8340,775,9720,9865,10640
8340,775,8340,8365,9200
8340,775,6960,7045,7760
8340,775,6960,6985,7760
8340,775,8340,8485,9200
8340,775,9780,9865,10640
8340,775,9780,9865,10640
8340,775,8340,8425,9200
8340,775,6900,6985,7760
8340,775,6900,6985,7760
8340,775,8340,8425,9200
8340,775,11220,11305,12080
8340,775,11220,11305,12080
8340,775,8340,8425,9200
8340,775,5460,5545,6320
8340,775,5460,5545,6320
8340,775,8340,8425,9200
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
8610,200,9330,9415,10335
8610,200,9330,10135,
8610,200,8610,9415,
8610,200,7890,7975,8895
8610,200,7890,8695,
8610,200,8610,9415,
8610,200,9390,9475,10335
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
8610,775,9330,9415,10910
8610,775,9330,10135,
8610,775,8610,9415,
8610,775,7890,7975,9470
8610,775,7890,8695,
8610,775,8610,9415,
8610,775,9390,9475,10910
8610,775,9390,10135,10910
8610,775,8610,9475,
8610,775,7830,7915,9470
8610,775,7830,8695,
8610,775,8610,9355,9470
8610,775,9690,9775,10910
8610,775,9690,10135,10910
8610,775,8610,9775,
8610,775,7530,7615,9470
8610,775,7530,8695,
8610,775,8610,9055,9470
8610,775,9930,10015,10910
8610,775,9930,10135,10910
8610,775,8610,10015,
8610,775,7290,7375,9470
8610,775,7290,8695,
8610,775,8610,8815,9470
8610,775,9990,10075,10910
8610,775,9990,10135,10910
8610,775,8610,8635,9470
8610,775,7230,7315,9470
8610,775,7230,7255,9470
8610,775,8610,8755,9470
8610,775,10050,10135,10910
8610,775,10050,10135,10910
8610,775,8610,8695,9470
8610,775,7170,7255,8030
8610,775,7170,7255,8030
8610,775,8610,8695,9470
8610,775,11490,11575,12350
8610,775,11490,11575,12350
8610,775,8610,8695,9470
8610,775,5730,5815,6590
8610,775,5730,5815,6590
8610,775,8610,8695,9470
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
7220,775,5840,5865,6640
7220,775,7220,7365,8080
7220,775,8660,8745,9520
7220,775,8660,8745,9520
7220,775,7220,7305,8080
7220,775,5780,5865,6640
7220,775,5780,5865,6640
7220,775,7220,7305,8080
7220,775,10100,10185,10960
7220,775,10100,10185,10960
7220,775,7220,7305,8080
7220,775,4340,4425,5200
7220,775,4340,4425,5200
7220,775,7220,7305,8080
"""
}
