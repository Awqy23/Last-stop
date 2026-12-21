# Wirtschaftstest mit 14 Schichten

Der Test in `tests/campaign.gd` startet mit 240 €, vier nutzbaren Zimmern, acht Wäschepaketen und drei Sternen. Die Uhr läuft in Schritten von 0,25 Sekunden bis zu 720 Sekunden pro Nacht. Der Zufallsstartwert ist 818. Für Geld, Zeit, Gäste, Zimmer, Personal, Ereignisse und Abschlüsse nutzt er dieselbe Simulation wie das Spiel. Die Strategie ruft die Aktionen mit Zeitabständen auf. Sie steuert keine Figur durch die 3D-Welt. Die getrennte Wegeprüfung steht in `tests/walk.gd`.

| Weg | Verfügbare Kasse nach Nacht 14 | Abstand zum Ziel |
| --- | ---: | ---: |
| Standard, beide Blöcke ab Nacht 4 | 546.990 € | +46.990 € |
| Jeweils zweiten Block in Nacht 13 und 14 auslassen | 498.919 € | −1.081 € |
| Nur Sonderdrehs, jede Lieferung pünktlich | 754.471 € | +254.471 € |

### Der Standardweg

- **Nacht 1.** Beide Gäste für je 80 € aufnehmen, den Zweitschlüssel verweigern. Nach 38 € Grundkosten bleiben 362 €. Zunächst sparen.
- **Nächte 2–3.** Auf 120 € wechseln. Schmutzige Betten beziehen, defekte reparieren und Kurzaufenthalte nach tatsächlicher Abreise neu vergeben. Für die Wäsche kalkuliert der Test 12 Sekunden hin und 14 zurück. Bis zu sechs Einzelgäste je Nacht. Auf Telefon und Schlüsselbrett achten. Nach Nacht 2 den Busplatz für 280 € und nach Nacht 3 zwei weitere Zimmer für 380 € kaufen.
- **Nacht 4.** Die Anreise früh im Kassenbuch schließen. Sechs Zimmer aufbereiten und zweimal als Drehort für jeweils 144 Sekunden buchen. Dazwischen erneut reinigen. Ein Busplatz, mindestens fünf freie Zimmer und 3,25 Sterne sind erforderlich. Der Betrag enthält die Nutzung des Motels als Drehort. Das ist der größte Einnahmeposten des Spiels.
- **Nach Nacht 4.** Fünf weitere Zimmerpaare, Reinigung, Diner, Notstrom, Kameras, Federbetten und Kiosk kaufen. Insgesamt 3.810 €. Bei 16 renovierten Zimmern kann die Reinigung parallel zum Betrieb arbeiten. Sie benötigt je Bett neun Sekunden und bestellt Wäsche bei Bedarf nach. Der Test kauft keinen Empfang.
- **Nächte 5–14.** Zwei Standardblöcke pro Nacht anbieten, Waren im Lager kaufen und an der Theke in der Wäscherei ausgeben. Die Crew braucht eine Ware pro Zimmer. Der Test wartet 14 Sekunden vor der Bestellung, drei Sekunden pro Paket und neun bis zur Ausgabe. Er rechnet mit mindestens 30 Sekunden Vorbereitung vor jedem Block und 149 Sekunden nach der Ausgabe. In den letzten Nächten bleibt zusätzliche Zeit für die Suche im Keller.
- Zimmer 13 wird aus den Gruppenverträgen herausgehalten. Bei den entsprechenden Buchungen bleibt es geschlossen. In Nacht 6 und 13 das Brett abschließen. Unterwegs werden Hinweise gesichert. Die Teststrategie setzt voraus, dass der Wanderer den Spieler nicht erwischt.

### Vertragsrechnung

Ein regulärer Block zahlt 1.980 € je Zimmer. Die maximale Nachfrage steigt mit der Bewertung bis auf zwölf Zimmer im Storymodus. Der Dinerbonus beträgt 370 € je Zimmer bei vollständiger Lieferung. Ein Sonderdreh erhöht die Grundvergütung um 45 %. Versäumte Lieferung bei einem Sonderdreh streicht das Honorar und kostet 25 % des vereinbarten Grundbetrags sowie einen halben Stern. Der negative Ausgang wird gesondert in `tests/incidents.gd` geprüft.

5 % jeder positiven Gruppenabrechnung bleiben bis zur nächsten Schicht als Reserve gesperrt. Am letzten Tag bleiben sie gesperrt. Es gibt keinen Bonus am letzten Tag. Preise und Nachfrage stehen in `game/economy.gd`. Die erste Fassung mit 900 € pro Zimmerpaar verfehlte den Einstieg der Teststrategie. Für die jetzige Fassung wurde das Paar auf 380 € gesetzt.

### Kasse vor den jeweiligen Morgenkäufen

| Nacht | Verfügbar | Reserve |
| ---: | ---: | ---: |
| 1 | 362 € | 0 € |
| 2 | 1.026 € | 0 € |
| 3 | 1.187 € | 0 € |
| 4 | 23.321 € | 1.188 € |
| 5 | 73.072 € | 2.585 € |
| 6 | 124.450 € | 2.585 € |
| 7 | 175.688 € | 2.585 € |
| 8 | 227.066 € | 2.585 € |
| 9 | 280.624 € | 2.703 € |
| 10 | 335.720 € | 2.585 € |
| 11 | 386.958 € | 2.585 € |
| 12 | 438.336 € | 2.585 € |
| 13 | 491.894 € | 2.703 € |
| 14 | 546.990 € | 2.585 € |
