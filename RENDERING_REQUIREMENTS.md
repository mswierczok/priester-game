# Renderziele

Für Forward+ vorgesehen sind prozedurales Rauschen, Normal- und
Rauheitskarten, Ambient Occlusion, weiche Sonnenschatten, Subsurface
Scattering, planare Wasserspiegelung, Kaustiken, Fresnel-Ränder, volumetrischer
Nebel, Bloom und ACES. Erst Implementierung und Testprotokoll unten sind
ein Funktionsnachweis. Teure Effekte müssen abschaltbar sein.

## Umsetzungsstand von Weidenau

Bildprüfung mit Godot 4.7.2, Forward+, Vulkan 1.4 über Mesa llvmpipe
auf einem isolierten X11-Bildschirm bei 960 × 540. Der reguläre
Projektstart verwendet 1280 × 720. Die Aufnahme erfolgte aus der
laufenden Hauptszene. Testergebnisse beziehen sich auf die Kombination
der Effekte. Eine isolierte Messung aller zwölf Verfahren steht aus.

| Technik | Implementierung | Prüfung und Grenzen |
| --- | --- | --- |
| Procedural Noise | FastNoiseLite für Farbvariation des Bodens und zur Erzeugung von Oberflächen, Werterauschen im Himmel | Boden und Wolken im Bild. Höhenprofil der begehbaren Fläche weitgehend eben. |
| Normal Mapping | Aus Höhenwerten erzeugte Normalenkarten mit Mipmaps, triplanare Projektion in `kit.gd` | Im Material zugewiesen, beleuchtete Oberflächen gerendert. Keine isolierte Messung der Normalen. |
| Roughness Maps | Separates Graustufenbild pro Oberflächentyp im StandardMaterial3D | Karte im aktiven Material. Keine messtechnische PBR-Kalibrierung. |
| Ambient Occlusion | SSAO des Forward+-Renderers, Radius 1,4 m | In hoher Stufe aktiv. Keine gesonderte Vergleichsaufnahme. |
| Soft Directional Shadows | DirectionalLight3D mit Schattenkarten, Filter und 1,2 Grad Winkeldurchmesser | Schatten von Häusern, Laternen und Figur auf der Straße sichtbar. Reichweite 82 m. |
| Subsurface Scattering | Godots Subsurface Scattering mit Stärke 0,29 an Laub und Haut, mittlere Qualität | Forward+ aktiv. Wirkung auf kleinen Gesichtern im Bild schwer einzeln zu beurteilen. Kein Wachsmodell. |
| Planar Reflections | Spiegelung von Kameraposition und Basis an der Wasserhöhe, SubViewport mit 640 Pixeln Breite, verzerrte Projektion im Wassershader | Gesondertes Kamerabild sowie Spiegelung der Bäume geprüft. Bett, Uferblenden und Oberfläche sind aus der Spiegelkamera ausgeschlossen. Keine exakte schräge Schnittebene für alle Modelle. |
| Water Caustics | Zeitabhängige Interferenzlinien auf dem Flussbett, als gebrochene Bildschirmfarbe im Wasser sichtbar | Muster im Flussbild sichtbar. Künstlerische Annäherung, keine Lichtstrahlverfolgung. |
| Fresnel Rim Light | Winkel zwischen Oberflächennormale und Blickrichtung im additiven Gaben-Shader | Blauer Aegis-Rand im Flussbild sichtbar. |
| Volumetric Fog | Räumlicher Forward+-Nebel bis 78 m und zusätzlicher Entfernungsnebel | Für hohe Stufe aktiviert und mit Außenbeleuchtung gerendert. Keine lokalen Nebelvolumen je Raum. |
| Emissive Bloom | Environment-Glow mit emissiven Fenstern, Zeichen und Gaben | Leuchtende Flächen im Titel- und Flussbild. Kein einzelner Bloom-Vergleich. |
| ACES Filmic Tone Mapping | Environment.TONE_MAPPER_ACES | In der Forward+-Szene aktiv. Keine Referenzmessung gegen eine Farbtabelle. |

**Sparsam** schaltet SSAO, volumetrischen Nebel, Glow, weiche Sonnenschatten,
Subsurface Scattering, planare Spiegelungen und MSAA aus. Das Wasser nutzt
dann eine feste Himmelsfarbe und den sichtbaren Flussgrund. In der hohen
Stufe arbeitet die Spiegelkamera nur innerhalb von 38 Metern um die Flussachse.
OpenGL Compatibility ist eine Ausweichmöglichkeit mit reduziertem Effektumfang.
Für beide Stufen stehen Benchmarks auf dedizierten Desktop-GPUs aus.

### Aufnahmen aus der Entwicklung

[Titel](docs/screenshots/title.png) · [Dorf](docs/screenshots/village.png) ·
[Aegis am Wasser](docs/screenshots/river.png) ·
[Spiegelkamera vor der Projektion](docs/screenshots/mirror.png)
