# Technische Architektur

Ausgangspunkt ist ein Repository mit ausschließlich README. Zielplattform
ist Godot 4.7.2 Stable, Desktop, Forward+, GDScript. Maßeinheit ist ein Meter,
Y zeigt nach oben, Norden liegt in Richtung −Z.

Die Hauptszene verbindet getrennte Controller für Figur und Kamera, Region,
Interaktion, Gaben, Quests, dauerhaften Zustand, Audio und CanvasLayer.
Geometrie entsteht deterministisch aus lokalen Bauteilen. Spielregeln verwenden
stabile IDs statt Mesh-Namen. Ein Austausch der Modelle soll nur die
Darstellung betreffen. Flüchtige Effekte gehören nicht in den Spielstand.

Prüfung pro Inkrement über SceneTree-Tests und zusätzlich Bildkontrolle mit
echtem Renderer. Headless-Läufe allein belegen keine Shaderfunktion.

## Laufzeit

| Modul | Aufgabe |
| --- | --- |
| `main.tscn`, `scripts/game.gd` | Instanzen verbinden, Titelkamera, Aktionen, Szenenwechsel zwischen Oberfläche und Krypta |
| `scripts/player.gd`, `camera.gd` | CharacterBody3D, Kapsel, Sprungpuffer, Kanten, Leiter, Gliedmaßen und SpringArm3D |
| `world/region.gd`, `land.gd`, `buildings.gd`, `landmarks.gd` | Region aufbauen, Wege und Kollisionsformen erzeugen, Brücke und Markt umschalten |
| `world/kit.gd`, `people.gd` | Bauteile, Texturen, Materialcache, MultiMesh-Gruppen und Figuren |
| `scripts/interaction.gd`, `world/sites.gd` | Nächstes aktives Ziel in 2,5 m Umkreis, Bewohner, Erinnerungen und Anzeigen |
| `scripts/story.gd`, `data/*.json` | Auftragskette, Dialogtexte, Funde, XP, Relikte, Aufwertung und Verfügbarkeit |
| `scripts/gifts.gd`, `hazards.gd`, `bell.gd` | Zeitfenster, Effekte, Begleitung, Rücksetzungen, Glockenrhythmus |
| `scripts/save.gd`, `settings.gd`, `controls.gd` | Lokale Daten, Tasten, Lautstärke und Grafikstufe |
| `ui/interface.gd`, `map.gd`, `rope.gd` | CanvasLayer mit pausierbaren Menüs, Dialogen, Karte und Timing-Anzeige |
| `world/lighting.gd`, `river.gd`, `shaders/` | Environment, Sonne, Spiegelkamera, Himmel und Effekte |
| `scripts/audio.gd` | Eigene PCM-Samples, Schritte, Hallbus, Motive, Wind, Wasser und Glocke |

## Datenverträge und Grenzen

`sites.json` ordnet einer ID die Bezeichnung, x, y, z sowie optional
die Gewandfarbe einer Figur zu. `story.json` enthält die geordnete Liste der
Stationen mit Ziel, Text und optionalen Anforderungen und Belohnungen.
`gifts.json` enthält Dauer, Abklingzeit, Farbe, Erklärung und zwei Aufwertungen.
Die Aufgabenlogik für Sonderfälle steckt noch in Skripten. Neue Regionen,
Dialogverzweigungen und ein vollständig generischer Questgraph erfordern
weitere Arbeit. Austauschbare Modelle müssen die Fußposition als Ursprung
und die vier Gelenkanker der Figur berücksichtigen.

`user://weidenau.json` enthält einen versionierten Einzelspielstand. Die
Datei wird erst als `.new` geschrieben und nach dem Schließen umbenannt.
Eine unbekannte Version oder unvollständige Struktur bricht das Laden ab.
Die Szene leitet Veränderungen aus dem Fortschritt und der Ausrüstung ab.
Kurze Effekte, Restzeiten und der aktuelle Glockenversuch werden beim Laden
zurückgesetzt. Die Reihenfolge der Stationen ist in Version 1 Bestandteil des
Speicherformats. Vor einer Umsortierung ist eine Migration auf stabile
Stations-IDs nötig. Einstellungen stehen in `user://options.cfg`.

## Tests und Export

```sh
godot --headless --import
bash tests/check.sh
mkdir -p build/views build/linux build/windows
godot --audio-driver Dummy -s tests/view.gd -- "$PWD/build/views"
godot --headless --export-release Linux "$PWD/build/linux/Priester.x86_64"
godot --headless --export-release Windows "$PWD/build/windows/Priester.exe"
```

Der Bildtest braucht ein Display. Die Exporte setzen die zur Engine passenden
Godot-Exportvorlagen voraus. Das PCK enthält die drei JSON-Dateien.
Für die Weitergabe auch Godots Lizenz und die Lizenzhinweise der enthaltenen
Bibliotheken aus dem passenden Engine-Release beilegen.

Der Testlauf setzt eigene XDG-Verzeichnisse, prüft auf Godot-Fehlermeldungen
und erwartet explizite Erfolgsmeldungen. `play.gd` prüft Eingaben, Menüs,
Stationen, Inventarstatus und Laden mit gezielten Positionswechseln.
`routes.gd` läuft Teilstrecken physisch. Der Rest prüft Controller,
Kollision, Gaben, Glocke, Story, Spielstände, Einstellungen und PCM-Signale.

## Web und GitHub Pages

Die Website läuft unter dem Projektpfad `/priester-game/`. GitHub Pages
liefert den Stamm von `main` mit `.nojekyll` direkt aus. Die Seite referenziert
die Engine relativ über `web/`. Godot 4.7.2 mit der Exportvorlage
`web_nothreads_release.zip` erzeugt WebAssembly ohne SharedArrayBuffer.
Der Build benötigt keine benutzerdefinierten COOP- oder COEP-Header.
WebGL 2 nutzt den Compatibility-Renderer. Die Browserfassung startet
mit weniger Vegetation, ohne MSAA und mit der Grafikstufe „Sparsam“.
Mausfang und Wiedergabe können eine Eingabe des Spielers erfordern.

1. `tools/build-web.sh` mit den zur Engine passenden Vorlagen ausführen.
2. `python3 tests/web_smoke.py` prüft den Export mit Chromium und
   Software-WebGL über einen lokalen Server mit dem Pages-Unterpfad.
3. `index.html` und `web/` mit den Quellen übernehmen. Der GitHub-eigene
   Pages-Build veröffentlicht nach dem Push auf `main` die eingecheckte
   Webversion. GitHub führt selbst keinen Godot-Export aus.

Für eine lokale Vorschau einen HTTP-Server im Repository-Stamm starten.
Direktes Öffnen der HTML-Datei per Doppelklick unterstützt die Engine nicht.
