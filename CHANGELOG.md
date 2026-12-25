# Änderungen

## Entwicklungsfassung
- Bestandsaufnahme auf b06fd51. Nur README vorhanden, kein bestehender Stack und keine Assets.
- Entwurf für Weidenau und Abnahmekriterien erfasst.
- Godot-4.7.2-Projekt mit Desktop-Presets, Third-Person-Steuerung und eigenständig erzeugten Bauteilen angelegt.
- Weidenau mit Dorfkirche, Glockenturm, Markt, Friedhof, Hof, Wald, Fluss, Ausguck, Kloster, Krypta und Ostpass gebaut.
- Drei Charismen, 20 Auftragsstationen, drei optionale Funde, XP, Ausrüstung, Codex und persistente Veränderungen ergänzt.
- Die goldene Spur aus dem Gefahrenbereich versetzt und ihre Interaktion beim Wechsel der Sichtbarkeit erhalten.
- Glockenrhythmus, niedrigen Kryptadurchlass und physisch geöffneten Ostpass ergänzt.
- Titelkamera vom Spielerkörper getrennt. Flussgrund und Uferblenden aus der Spiegelkamera entfernt.
- Eigene synthetische Klänge und kurze Motive mit Orts- und Gefahrenwechseln ergänzt. Start der Umgebungsgeräusche bis zum Spielbeginn verschoben.
- Zehn automatisierte Tests und eine separate Grafikprüfung bereitgestellt. Testdaten bleiben getrennt von normalen Spielständen.

## Browserfassung
- WebGL-2-Export für GitHub Pages mit lokaler Speicherung und deutschem Ladebildschirm ergänzt.
- Im Web pausiert zusätzlich P. Ein Klick ins Spielfeld kann die Maus wieder einfangen.
- Den direkten Veröffentlichungsablauf des Projekts in AGENTS.md festgehalten.
- Web-HUD verwendet die physischen Tastenbezeichnungen. Die Maus wird im Browser per Klick im Spielfeld eingefangen.
- Chromium-Integrationstest lädt die Spielmodule, betätigt „Neues Spiel“, prüft auf ein geändertes WebGL-Bild und erfasst Fehlermeldungen.
