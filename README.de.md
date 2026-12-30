# Linux Force Feedback für Landwirtschafts-Simulator 25

Echtes Force Feedback für Lenkräder, wenn du LS25 unter Linux mit Steam und Proton spielst.

*English: [README.md](README.md)*

Du brauchst **beide Teile**:

| Teil | Aufgabe |
|---|---|
| `FS25_LinuxFFB.zip` (Mod) | Liest aus, was dein Fahrzeug macht, und bringt das Einstellmenü mit |
| `ls25-ffb` (Linux-Programm) | Macht daraus Kräfte und schickt sie ans Lenkrad |

LS25 lässt Mods nicht direkt ans Lenkrad. Deshalb braucht es das kleine Programm. Es wartet im Hintergrund und wird nur aktiv, während du fährst.

**Das ist eine Testversion (Beta).** Bisher getestet: MOZA R5 Pro, EndeavourOS (Arch), Proton 11. Andere Lenkräder sollten gehen, wenn ihr Linux-Treiber Feder- und Konstantkraft kann. Rückmeldungen sind willkommen.

## Installieren

**1. python-evdev installieren**

| System | Befehl |
|---|---|
| Arch, EndeavourOS, Manjaro | `sudo pacman -S python-evdev` |
| Debian, Ubuntu, Mint | `sudo apt install python3-evdev` |
| Fedora | `sudo dnf install python3-evdev` |

**2. `fs25-linux-ffb-….zip` herunterladen** unter [Releases](../../releases) (nicht über „Code > Download ZIP“). **Entpacken, im Ordner ein Terminal öffnen und eingeben**

```bash
python3 ls25-ffb --install
```

Das Spiel muss dabei geschlossen sein. Der Befehl kopiert die Mod ins Spiel, installiert das Programm und startet es ab jetzt im Hintergrund. Er sagt dir auch, ob dein Lenkrad gefunden wurde. **In Steam musst du nichts ändern.**

**3. Spiel starten**, beim Laden vom Spielstand die Mod „Linux Force Feedback“ anhaken, einsteigen und losfahren.

Für ein Update die neue Version herunterladen und Schritt 2 wiederholen. Deine Einstellungen bleiben erhalten.

## Einstellungen

Im Spiel: **Einstellungen > Allgemein**, Abschnitt **Force Feedback (Linux)** weiter unten. Änderungen werden automatisch gespeichert. Solange das Menü offen ist, sind die Kräfte aus. Zum Spüren also das Menü schließen.

![Einstellmenü im Spiel](docs/menu-de.png)

| Einstellung | Standard | Wirkung |
|---|---|---|
| Force Feedback | An | Schaltet alle Kräfte an oder aus |
| Gesamtstärke | 35 % | Jede andere Kraft wird damit multipliziert |
| Zug zur Mitte bei Fahrt | 60 % | Nimmt mit dem Tempo zu, auf Acker und Schnee schwächer |
| Zug zur Mitte im Stand | 8 % | Zug zur Mitte, wenn das Fahrzeug steht |
| Schwere der Lenkung | 30 % | Widerstand beim Drehen |
| Schwere bei Motor aus | 70 % | Schwere Lenkung ohne Servo |
| Bodenwellen | 60 % | Rucke, wenn die Räder links und rechts verschieden einfedern |
| Stöße | 60 % | Schlag bei Aufprall und harter Landung |
| Rauer Untergrund | 30 % | Feines Rütteln, auf dem Acker am stärksten |
| Motorvibration | 12 % | Vibration vom laufenden Motor |
| Bodenwellen umkehren | Aus | Nur falls Bodenwellen in die falsche Richtung ziehen |

Beispiel: 60 % Zug zur Mitte bei 35 % Gesamtstärke ergeben 21 % der größten Kraft deines Lenkrads.

### In fünf Schritten richtig einstellen

1. **Zuerst die Lenkrad-Software.** Zusätzliche Feder, Dämpfung und Reibung dort ausschalten (bei MOZA: in Boxflat). Sonst kommen sie zu den Kräften der Mod dazu.
2. **Gesamtstärke.** Niedrig anfangen und auf der Straße fahren. In 5er-Schritten erhöhen, bis es passt. Starke Direct-Drive-Lenkräder brauchen weniger, kleine mit Riemen oder Zahnrädern meistens mehr.
3. **Zug zur Mitte und Schwere.** Pendelt das Lenkrad von selbst hin und her? Weniger Zug zur Mitte oder mehr Schwere. Fühlt es sich tot an? Umgekehrt.
4. **Bodenwellen und rauer Untergrund.** Über einen Acker fahren. Werden die Arme müde, beide senken. Spürst du nichts, zuerst die Bodenwellen erhöhen.
5. **Motorvibration.** Zum Schluss, im Stand mit laufendem Motor. Man soll sie merken, sie soll aber nicht nerven.

Immer nur eine Einstellung auf einmal ändern.

## Probleme

| Problem | Lösung |
|---|---|
| Gar keine Kraft | `journalctl --user -u ls25-ffb -n 20` zeigt (auf Englisch), was das Programm macht und was fehlt |
| Es bleibt bei „waiting for the game“ | Ist die Mod im Spielstand angehakt? Sitzt du im Fahrzeug und das Menü ist zu? |
| „game not found“ | Spiel einmal starten und neu installieren. Hilft das nicht: `LS25_FFB_DATA="/voller/pfad/modSettings/FS25_LinuxFFB.txt" python3 ls25-ffb --install` |
| „no force feedback wheel found“ | Das Lenkrad braucht einen Linux-Treiber mit Force Feedback, und dein Benutzer muss darauf zugreifen dürfen |
| Falsches Lenkrad | `LS25_FFB_WHEEL=/dev/input/by-id/...-event-joystick python3 ls25-ffb --install` |
| Lenkrad verhält sich seltsam | Force Feedback vom Spiel ausschalten: `<forceFeedback enable="false"/>` in der `game.xml` |
| Prüfen, ohne dass sich das Lenkrad bewegt | `~/.local/bin/ls25-ffb --test` zeigt Daten und Kräfte |

Meldungen der Mod stehen im Protokoll vom Spiel: `log.txt` im Ordner FarmingSimulator2025. Dort nach `LinuxFFB` suchen.

### Für Erfahrene: Steam-Startoption statt Hintergrundprogramm

Soll das Programm nur zusammen mit dem Spiel laufen, schalte den Autostart mit `systemctl --user disable --now ls25-ffb` aus und trag in Steam diese Startoption ein (`DEINNAME` ersetzen):

```
/home/DEINNAME/.local/bin/ls25-ffb -- %command%
```

## Sicherheit

- Ein Direct-Drive-Lenkrad kann stark ziehen und die Hände verletzen. Mit wenig Kraft anfangen und gut festhalten.
- Kinder und Haustiere vom Lenkrad fernhalten, solange das Spiel läuft.
- Die Kräfte sollen ausgehen, wenn das Spiel im Menü ist, hängt oder beendet wird. Verlass dich nicht darauf und hab den Ausschalter vom Lenkrad in Reichweite.
- Benutzung auf eigene Gefahr.

## Selbst bauen

`python3 build.py` baut die Mod und das Download-Paket im Ordner `dist/`.

## Entfernen

Spiel schließen und diesen Befehl eingeben. Er entfernt die Mod, ihre Einstellungen und das Programm:

```bash
~/.local/bin/ls25-ffb --uninstall
```

## Dank

Von Punt27, entwickelt mit Hilfe von Claude (KI). MIT-Lizenz, siehe `LICENSE`.

Idee und Datenformat stammen von [FS22_WheelFFB](https://github.com/egeSlop/FS22_WheelFFB) und [ffb-server](https://github.com/egeSlop/ffb-server) von egeSlop (MIT-Lizenz, siehe `LICENSE_FS22_WheelFFB.txt`). Das Lenkradbild kommt aus FS22_WheelFFB und wurde verändert.

Keine Verbindung zu GIANTS Software oder MOZA.
