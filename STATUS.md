# Stand der spielbaren Alpha

Stand 21. Dezember 2026. Godot 4.8.stable.official.6b1d9928d, GL Compatibility. Einstieg über `project.godot` oder die separat gelieferte Windows-ZIP. Der Git-Branch enthält den importierbaren Quellstand. Die kompilierten Dateien sind vom Repository ausgeschlossen.

## Mausfix

Die leere Menüfläche konnte Mausbewegungen vor der Spielsteuerung abfangen. Der alte Test rief die Eingabemethode direkt auf und übersprang die Oberfläche. Die neue Fassung verarbeitet die Maus vor der Oberfläche, blendet die leere Menüfläche im Spiel aus und lässt den Blick auch im Auto frei. Beim Wechsel zurück ins Fenster wird die Maus im laufenden Spiel wieder eingefangen.

Der neue Test `tests/look.gd` schickt Mausbewegungen, Klicks und Tastendrücke über das Spielfenster. Sechs von neun Prüfungen schlugen mit der alten PCK fehl. Mit der neuen, aus der ZIP entpackten PCK bestanden alle neun unter Linux mit Xorg und Godot 4.8. Auch der grafische Szenentest mit der entpackten PCK und die übrigen Projektprüfungen einschließlich LAN liefen fehlerfrei. Die Tests simulieren Eingaben im Godot-Fenster. Ein nativer Windows-Test mit physischer Maus bleibt offen.

## Spielumfang

- Begehbares 3D-Motel mit Parkplatz, West- und Ostzimmern, Rezeption, Büro, Wäscherei, Lager, Sicherungskasten, eigenem Zugang zu 13 und Keller mit Rampe.
- Einstieg im Auto, Licht, Anruf, Buchung, Bezahlung, Wäsche, vergabepflichtige Schlüssel, Kameras, Abreise, Zimmerreinigung und Abrechnung. Vier Zimmer zu Beginn, Ausbau auf 16. Ein belegtes Zimmer oder ein reservierter Schlüssel wird aus dem Angebot genommen.
- 14 Schichten, Filmteams als Gruppen- und Veranstaltungsgeschäft, reguläre und riskante Verträge, Warenbestand, Diner, Betriebskosten, Rücklagen, Bewertungen, sichtbare Aufwertungen und Personal.
- Fünf größere Begegnungen, zwölf kleine Ereignistypen, Journal, Hinweise und verschiedene Schlussbilder. Der erste Abschluss schaltet den separaten Endlosmodus frei.
- Solo offline, ENet-Host mit maximal drei Clients. Der Host führt die Geschäftsvorgänge aus, verteilt Zustandskopien und besitzt die Spielstände. Der Portier erscheint im Koop beim Host direkt und lässt sich von anderen über CCTV kontrollieren.

## Tatsächlich ausgeführte Prüfungen

Alle nachfolgenden Testskripte liefen auf Linux mit null gemeldeten Fehlschlägen durch. Befehle stehen in der [README](README.md).

| Prüfung | Umfang |
| --- | --- |
| Import und Start | Godot-Import und Start der Hauptszene, Headless und OpenGL |
| `first.gd` | Erstes Gastpaar, keine doppelte Zahlung oder Schlüsselvergabe, Bett, Anruf, Check-out, Bilanz, Kauf, Laden |
| `shift.gd` | Derselbe Ablauf über Menü-Callbacks und simulierte Tastendrücke mit Kameras, Journal und Rückkehr ins Hauptmenü. Die Objektauswahl wird in diesem Test vorgegeben. |
| `scene.gd` | Objektanvisierung, Kollision an der geschlossenen und geöffneten Tür, Kameradrehung, Mausfang bei grafischer Ausführung, Menüaufbau in beiden Sprachen, Crew und Schlussbilder |
| `walk.gd` | Weg vom Auto durch Rezeption, Wäsche und Zimmer 02 sowie Hin- und Rückweg über die echte Kellerrampe mit CharacterBody3D |
| `incidents.gd` | Fünf Begegnungen und Gegenmittel, zwölf kleine Ereignisse, Vertragsstrafe, Zustandswiederherstellung einschließlich Zufallszustand und Rückgriff auf Sicherung bei beschädigtem Hauptslot |
| `campaign.gd` | Fünf 14-Tage-Simulationen mit unterschiedlichen Buchungen, alle fünf Ausgänge, unzureichende Zahlung, Rettung ohne Geld, 16 Endlosschichten |
| `lan.sh` | Zwei echte Godot-Prozesse auf demselben Rechner über 127.0.0.1. Beitritt, Zahlung, doppelte Zahlung abgewiesen, Schlüsselkonflikt, Inventarrückgabe beim Trennen |
| Windows-Export | Windows Desktop, x86-64, Release-EXE und externe PCK. ZIP-Integrität geprüft, entpackt, `shift.gd` und grafischer `scene.gd` mit der entpackten PCK und Linux-Godot bestanden. |

Die Grafikprüfung nutzte Xorg und Mesa llvmpipe mit Dummy-Audio. Die Anzeige meldete fehlende VSync-Umschaltung. Die Sichtprüfung umfasste Titel, Auto, Hof, Rezeption, Beleg, Hand mit Schlüssel, Zimmer, Brett, Optionen, Ostzugang, Keller, Crew, Bilanz und die fünf Schlussbilder. Die Tests erzeugen simulierte Eingaben und verwenden an einzelnen Stellen vorgegebene Positionen. Die wirtschaftlichen Ergebnisse stehen in [BALANCE.md](docs/BALANCE.md).

### Windows-Paket

`LAST_STOP_Windows_x64_Mausfix.zip` enthält `LastStop.exe`, `LastStop.pck`, `START.txt` und `Godot-Lizenzen.txt`. Größe 37.662.410 Bytes. SHA-256 des ZIP-Archivs ist `201f90c5fb2b5a370e2c31886e4505ba57bd9ab4948f7b011357d869015e9a86`.

## Offene Prüfungen und nächste Arbeit

1. **Windows 11.** Die neue ZIP kombiniert die unveränderte Godot-4.8-EXE mit der frisch exportierten PCK. Die native EXE ist unsigniert und in dieser Linux-Umgebung nicht ausgeführt worden. Auf Windows entpacken und Start, Mausfang nach Alt-Tab, F11, DPI-Skalierung und Leistung auf integrierter Grafik prüfen. Den Ton mit Kopfhörern auf Balance, Entfernung, Wanddämpfung und Richtung prüfen. Der Export gelang lokal, daher war kein Ersatz-Workflow nötig.
2. **Längerer Spieltest.** Eine manuell durchgespielte Kampagne und ein Balancing mit echten Spielzeiten fehlen. Die Kostenwege sind automatisiert. Bei der nächsten Runde vor allem die Übergänge an Tag 3–4 sowie die Laufwege während der zweiten Filmcrew stoppen. Schlafen bis morgens ist bei offenen Kernentscheidungen gesperrt.
3. **Koop.** Drei bis vier Geräte, fremde Netzwerke, Latenz, Paketverlust und der späte Beitritt ins Finale sind offen. Die direkte Verbindung ist für vertrauenswürdige Mitspieler vorgesehen. Es gibt keine Hostmigration. Die Figurenposition kommt vom Client, Geld, Inventar und Belegung entscheidet der Host. Bei größeren Sitzungen die Größe der regelmäßig versendeten Zustandskopien messen.
4. **Inszenierung.** Telefonate, Mias Stimme und Gespräche sind über Text, Geräusche und die komponierte Spieluhr erzählt. Gesprochene Dialogaufnahmen fehlen. Die Schlussbilder sind kurze 3D-Tableaus mit Text. Die Mitarbeitenden arbeiten über Zeitregeln und stehen als Figuren an ihren Stationen. Die Filmcrew hat gemeinsame Buchungen und vorgegebene Wege. Fahrzeuge und Gäste können sich optisch überschneiden. Der Wanderer arbeitet mit Sichtprüfung und Wegpunkten und kann an Hindernissen hängen bleiben. Für die nächste Ausbaustufe zuerst die Routen in `guests.gd` und `events.gd` im Stresstest prüfen.
5. **Kleine Ereignisse.** Ein Teil der zwölf Varianten besteht aus Geräusch, Untertitel und Journaleintrag. Der Rhythmus ist nach Nächten kuratiert. Spuren, der Besucher auf dem Bild, die Fahrt auf der Straße und die bewegte Gardine sind als sichtbare Änderungen angelegt. Aushänge in der 3D-Welt nutzen teilweise feste englische Motelbeschriftungen.
