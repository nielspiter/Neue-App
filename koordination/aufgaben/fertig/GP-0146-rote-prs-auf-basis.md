# GP-0146 GainPlate: rote PRs 229, 231, 234, 239, 241, 242 auf die grüne Basis bringen

| Feld | Inhalt |
| --- | --- |
| Ziel | Diese PRs sind rot, meist weil sie auf einer alten, roten Basis stehen oder die Datei-übergreifenden Prüftests (D237, D276 SurfaceStyle, D283 Z2Motion) verletzen: 229 (GP-0132 a), 231 (GP-0132 b), 234 (GP-0128), 239 (GP-0134), 241 (GP-0125), 242 (GP-0126). Je PR-Zweig `claude/project-thread-rszyxa` @ c1756c66 (grün) einmischen (merge, kein Force-Push), Konflikte lösen, Fehler im PR beheben. GP-0136 hat nur 233 erledigt. |
| Abnahmekriterien | Je PR „App bauen (GainPlate)“ grün; Tests nicht aufweichen; gleiche Regeln wie die Ursprungspakete. Ergebnis je PR hier eintragen. Nicht: PR 222 (Abnehmen, wartet auf Niels). |
| Eingaben | rszyxa @ c1756c66. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) – Vorrang |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2): Sonnet-Helfer, Zugang 2 geprüft 23:00 UTC |
| Ergebnis | 6 PRs per Merge der Basis rszyxa c1ced8e3 grün (je 2 grüne Läufe App bauen (GainPlate), nur Apps/GainPlate): 229 5feb5148 (1909 Tests), 231 899a3a61 (1901), 234 ec2d398f (1903), 239 e77871f4 (1907), 241 fc25da35 (1904), 242 9ddf9b48 (1903), je 1 skipped, 0 failures. Begriffstest Z2Gp0142: target→goal, training→workout experience. Konflikte en Localizable in 229/239 je eine Fassung gewählt. 229/234/241/242 inzwischen zusammengeführt (22:49 UTC), 231/239 offen. |

Angelegt von Zugang 1 am 06.12.2026 21:52 UTC. Keine neue PR nötig.
