# priester-game

Der Projektinhaber wünscht, dass eigene beauftragte Änderungen direkt nach
den Tests ohne zusätzliche Freigaberunde in `main` übernommen und auf
GitHub veröffentlicht werden. Bestehende fremde Änderungen erhalten.
Bei Konflikten oder erforderlichen GitHub-Prüfungen die regulären
Repository-Regeln beachten. Die Freigabe betrifft die eigenen Änderungen
am Spiel. Sie erstreckt sich nicht auf fremde Pull Requests.

GitHub Pages veröffentlicht `main` aus dem Repository-Stamm. Bei Änderungen
am Spiel oder der Weboberfläche den Web-Build mit `tools/build-web.sh`
aktualisieren und `index.html` sowie `web/` zusammen mit den Quellen
einchecken. Der HTML-Quelltext liegt in `tools/web.html`.

Tests für den Spielablauf laufen mit `bash tests/check.sh`. Für den
Web-Integrationstest sind Python 3 und Chromium erforderlich.
Der Aufruf lautet `python3 tests/web_smoke.py`.
