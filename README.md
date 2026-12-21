# Last-stop

## LAST STOP — The Motel

Ein 3D-Horror-Tycoon für Windows 11. Du übernimmst das Motel deines Vaters. Deine Schwester Mia ist verschwunden. Zwischen zwei Schichten musst du entscheiden, ob du dem Mann am Telefon glaubst.

**Spielbare Alpha** · Godot 4.8.stable.official.6b1d9928d · GDScript · GL Compatibility · Deutsch und Englisch · Solo offline oder 1–4 Personen per ENet.

### Windows

1. Die Build-ZIP vollständig in einen normalen Ordner entpacken.
2. `LastStop.exe` starten. `LastStop.pck` muss im selben Ordner bleiben. Es wird kein Editor benötigt.
3. **Neues Spiel** wählen. Mit E aussteigen und zur Rezeption laufen. Der orange Lichtschalter ist rechts neben dem Eingang. Das Telefon liegt auf dem Tresen.

Das GitHub-Quellarchiv enthält das Projekt. Für die Entwicklung mit Godot 4.8 im Projektmanager `project.godot` importieren, öffnen und F5 drücken. Die Startszene ist `main.tscn`. Sämtliche Spielinhalte werden vor Ort erzeugt. Es gibt keine Downloads beim Start.

### Erste Schicht

- Auf den Gast zielen und mit E den Meldeschein öffnen. Buchung prüfen, kassieren und das Fenster mit Esc schließen. Hinter dem Tresen am Schlüsselbrett Zimmer 01 wählen. Zurück zum Gast und den Schlüssel übergeben.
- Für den nächsten Gast in die rechte Hälfte der Rezeption gehen. Den Stapel auf der mittleren Maschine anvisieren. Zimmer 02 ist im linken Flügel. Erst die Tür, dann das Bett mit E benutzen. Ein Schlüssel oder ein Wäschepaket belegt die Hand. Am Brett oder Lager lässt sich ein Gegenstand zurücklegen.
- Das Büro links enthält Kameras, Tonband, Familienfoto und Gästebuch. Vergleiche die Aufnahme mit den Belegen im Journal. Am Telefon kannst du Zimmer 01 erreichen. Im Kameramodus schaltet E die Ansicht um. B löst die Glocke aus.
- Im offenen Kassenbuch auf dem Tresen änderst du Preise und beendest eine ruhige Schicht vorzeitig. Eine volle Nacht dauert 12 Minuten von 22 bis 6 Uhr. Nur das Solo-Pausenmenü stoppt den Betrieb. Ein Checkpoint entsteht morgens, nach einem Kauf, beim Beginn der nächsten Schicht und direkt vor dem Finale.
- Ab Nacht 4 lässt sich die Anreise im Kassenbuch schließen. Das schafft Platz für Filmteams. Für den ersten Vertrag brauchst du einen Busplatz, fünf freie Zimmer und 3,25 Sterne. Beim Diner die Waren im Lager bestellen und die Crew an der Theke gegenüber den Waschmaschinen beliefern. Beschädigte Betten zuerst reparieren, danach frisch beziehen.
- Das Gitter zum Keller liegt hinter Zimmer 09. Folge dem Weg zwischen Wäscherei und Ostflügel. Die zweite Tür zu Zimmer 13 erreichst du außen um die rechte Ecke bei 16.

### Steuerung

| Taste | Funktion |
| --- | --- |
| WASD und Maus | Gehen und frei umsehen |
| Shift / Strg | Sprinten / leise ducken |
| E | Benutzen, im Spind wieder herauskommen |
| F | Taschenlampe |
| Tab | Journal, Zimmerbelegung, Tagesaufgabe |
| Esc | Fenster schließen oder Pause |
| F11 | Vollbild umschalten |

Empfindlichkeit, FOV, Helligkeit, Lautstärke, Sprache, VHS, Wackeln und Flackern sind einstellbar. Schon im Auto kannst du dich ohne gedrückte Maustaste umsehen. Beim Zurückwechseln ins Spiel wird die Maus wieder eingefangen. Falls der Zeiger sichtbar bleibt, einmal ins Spielfenster klicken. Die Maus bleibt im Spiel gefangen, bis ein Menü geöffnet wird.

### Koop

Alle brauchen dieselbe Version. Im Hauptmenü **Koop / LAN + IP** wählen oder eine laufende Schicht über Esc hosten. Der Host steigt aus. Weitere Spieler tragen die IPv4-Adresse des Hosts ein und klicken auf **Beitreten**. Der Port ist UDP 27413. Eine IP-Verbindung erfordert einen erreichbaren Host. Es gibt keinen Vermittlungsdienst. Das Spiel ist für vertrauenswürdige Mitspieler im LAN ausgelegt. Es hat keine Konten, Transportverschlüsselung oder öffentliche Spielersuche.

Die Uhr läuft im Koop weiter. Der Host entscheidet über die Abrechnung, Käufe und das Finale und speichert den Zustand. Inventar wird beim Trennen freigegeben. Bei Ausfall des Hosts endet die Sitzung. Der Host kann am Checkpoint fortsetzen und erneut hosten.

### Entwicklung und Tests

Die folgenden Befehle im Projektverzeichnis ausführen. In PowerShell bei Bedarf `godot` durch den Pfad zur Godot-Konsolenanwendung ersetzen.

```sh
godot --headless --import
godot --headless --quit-after 12
godot --headless -s tests/first.gd
godot --headless -s tests/shift.gd
godot --headless -s tests/scene.gd
godot --headless -s tests/walk.gd
godot --headless -s tests/incidents.gd
godot --headless -s tests/campaign.gd
bash tests/lan.sh
godot --audio-driver Dummy -s tests/look.gd
godot --audio-driver Dummy -s tests/scene.gd
```

Die letzten beiden Befehle benötigen eine grafische Sitzung. Der Maustest schickt Bewegungen und Klicks durch das gesamte Fenster inklusive HUD. Der Szenentest schreibt Prüfbilder nach `user://`. Für den LAN-Test ohne Bash in zwei Konsolen zuerst `godot --headless -s tests/lan.gd -- --host` und innerhalb von 20 Sekunden `godot --headless -s tests/lan.gd -- --client` starten.

Entwicklermodus mit `godot -- --dev` aktivieren. F8 öffnet während einer laufenden Nacht die Auswahl. Für den Doppelgänger zuerst Zimmer 01 belegen und die Schlange leeren. Der Entwicklermodus verwendet dieselben Slots wie das Spiel. Unter Windows liegen sie in `%APPDATA%\Godot\app_userdata\LAST STOP - The Motel`. Kampagne und Endlosmodus haben eigene Dateien und je eine Vorgängerversion.

### Windows-Export

Im Godot-Editor die Exportvorlagen für **4.8.stable** installieren. Unter Projekt → Exportieren das Profil **Windows Desktop** auswählen. Alternativ einen Ordner `build` anlegen und dann ausführen.

```sh
godot --headless --export-release "Windows Desktop" build/LastStop.exe
godot --headless --main-pack build/LastStop.pck --quit-after 30
```

EXE und PCK zusammen weitergeben. Die Engine-Lizenzhinweise im Build belassen. Der zweite Befehl prüft die Ressourcen mit der lokalen Engine. Die ausführbare Datei braucht einen separaten Windows-Test.

### Aufbau und Nachweise

- `game/sim.gd` verwaltet Zeit, Zahlungen und Spielzustand. `game/guests.gd`, `game/economy.gd` und `game/events.gd` enthalten Gäste, Preise und Ereignisse.
- `game/world.gd`, `game/layout.gd` und `game/art.gd` bauen den Ort und seine Figuren. `game/audio.gd` synthetisiert PCM-Ton. `game/main.gd` und `game/ui.gd` verbinden Bedienung, Kamera und Darstellung.
- `game/save.gd` verwaltet Checkpoints, `game/network.gd` verbindet die Instanzen.
- [Teststand und Grenzen](STATUS.md) · [Wirtschaft und Spielwege](docs/BALANCE.md) · [Spoiler zu den Enden](docs/ENDEN.md)

Alle Modelle, Pixeltexturen, Melodien, Effekte und Skripte wurden für dieses Projekt erstellt. Die Schrift ist Godots Standardschrift. Engine und eingebaute Komponenten siehe [Godot Engine](https://godotengine.org/license/) und die Lizenzdatei im Windows-Paket.
