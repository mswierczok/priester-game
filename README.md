# priester-game

## Priester · Die letzte Flamme

**[Im Browser spielen](https://mswierczok.github.io/priester-game/)**

Ein spielbarer 3D-Prototyp für Browser und Desktop-PCs. Ein Kind ist verschwunden.
Über dem Markt von Weidenau hängt eine Glocke, die seit vierzig Jahren
schweigt. Erkunde das Tal als Silas, ein junger Priester mit einer
unerwarteten Gabe.

![Silas auf der Dorfstraße von Weidenau](docs/screenshots/village.png)

### Im Browser

Ein aktueller Desktop-Browser mit WebGL 2, aktivierter Grafikbeschleunigung,
Tastatur und Maus wird benötigt. Beim ersten Start lädt die Seite die
WebAssembly-Engine und erzeugt das Dorf. Wähle „Neues Spiel“ und klicke
bei Bedarf ins Spielfeld, um die Maus wieder einzufangen. Mit P pausierst du
auch dann, wenn der Browser Escape für die Mausfreigabe verwendet.

Der Spielstand bleibt im Browserprofil auf diesem Gerät. Das Löschen der
Websitedaten oder das Schließen einer privaten Sitzung kann den Spielstand
entfernen. Es gibt keine Synchronisierung mit der Desktop-Version.

### Auf dem Desktop

Die Desktop-Ausgabe vollständig entpacken. Unter Windows `Priester.exe`
starten, unter Linux `./Priester.x86_64`. Die Datei `Priester.pck` muss im
gleichen Ordner bleiben. Falls Linux das Ausführungsrecht beim Entpacken
verliert, hilft `chmod +x Priester.x86_64`.

Für die Entwicklung den Projektordner mit **Godot 4.7.2 Stable** öffnen und
F5 drücken oder im Repository `godot --path .` ausführen. Die Welt entsteht
beim Start. Das erste Laden kann wegen der Shader etwas dauern. Forward+
mit Vulkan ist die Zielkonfiguration. Bei Grafikproblemen im Menü die
Grafikstufe „Sparsam“ wählen oder beim Start
`--rendering-method gl_compatibility` anhängen. Der OpenGL-Modus hat weniger
Lichteffekte.

**Erste Schritte**  Wähle „Neues Spiel“ und gehe die Dorfstraße bis zur
Zimmerin mit dem goldenen Zeichen entlang. Sprich mit ihr. Der Pfeil oben
zeigt die Richtung zum Ziel aus Sicht der Kamera. Er kennt keine Hindernisse.
Karte und Journal helfen bei Umwegen.

| Eingabe | Aktion |
| --- | --- |
| W A S D, Maus, Mausrad | Laufen, umsehen, Kameraabstand |
| Alt, Umschalt, Strg | Gehen, sprinten, ducken |
| Leertaste | Springen |
| E | Untersuchen, sprechen, am Glockenseil ziehen |
| 1, 2, 3 | Lumen, Aegis, Echo nach Freischaltung |
| M, J | Karte und Journal |
| I, K | Ausrüstung und Codex, Gaben verbessern |
| Esc | Pause, Einstellungen oder zurück |
| Eingabe, Leertaste, E | Dialog weiter |

Laufe an der Südseite von Turm und Ausguck gerade auf die Leiter zu.
Auf dem Balken drosselt Silas automatisch das Tempo. Ein Sturz ins Wasser
bringt ihn ans Ufer zurück. Warte während der Begleitung in den goldenen
Kreisen, bis Aegis wieder bereit ist. Auf dem Turm lädt Lumen das Seil.
Drücke E zum Starten und dann dreimal im goldenen Bereich.

Ein lokaler Spielstand wird nach Interaktionen, bei Fortschritt der
Begleitung, alle 20 Sekunden auf festem Boden und beim Wechsel zum Titel
gesichert. „Neues Spiel“ ersetzt ihn nach Bestätigung. Beim Laden beginnt
eine laufende Begleitung am letzten sicheren Kreis. Die Tasten sind in den
Einstellungen änderbar. Bei Doppelbelegung tauschen zwei Aktionen die Tasten.

### Stand und Tests

Die Region ist ein früher Vertical Slice mit eigenständigen, prozeduralen
Modellen und synthetischem Klang. Die Zielspielzeit von 30–60 Minuten wurde
noch nicht in einem vollständigen Nutzertest gemessen. Die gezielt geprüften
Wege und der Ablauf mit automatischen Ortswechseln ersetzen diesen Test nicht.

- [Spielablauf und Abnahmekriterien](GAME_DESIGN.md)
- [Hintergrund und offene Fragen](LORE.md)
- [Architektur, Tests und Export](TECHNICAL_ARCHITECTURE.md)
- [Rendertechniken und Grenzen](RENDERING_REQUIREMENTS.md)
- [Nächste Schritte](ROADMAP.md)
- [Änderungen](CHANGELOG.md)

Für die automatisierten Tests im Repository `bash tests/check.sh` ausführen.
Die Testdateien verwenden eigene Spielstände und Eingabeeinstellungen.
