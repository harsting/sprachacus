<p align="center">
  <img src="docs/img/icon.png" width="120" alt="Sprachacus">
</p>

<h1 align="center">Sprachacus</h1>

<p align="center">
  Lokale Diktier-App für macOS 26+ mit KI-Textkorrektur, Schreibassistent und Meeting-Transkription.<br>
  Transkribiert vollständig auf dem Gerät — ohne Abo-Zwang und ohne Cloud-Upload der Aufnahmen.
</p>

<p align="center">
  <a href="https://harsting.github.io/sprachacus/"><img src="https://img.shields.io/badge/Projektseite-harsting.github.io-1668e3" alt="Projektseite"></a>
  <a href="https://github.com/harsting/sprachacus/actions/workflows/build.yml"><img src="https://github.com/harsting/sprachacus/actions/workflows/build.yml/badge.svg" alt="Build"></a>
  <img src="https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/Lizenz-GPL--3.0-blue" alt="GPL-3.0">
  <img src="https://img.shields.io/badge/Verarbeitung-100%25%20lokal-brightgreen" alt="100% lokal">
</p>

> **English:** A local dictation app for macOS 26+. Tap the right ⌥ key, speak, tap again — the text is
> transcribed on-device, cleaned up by an LLM and pasted where your cursor is. Also does clipboard-aware
> drafting (⌥⌥) and meeting transcription with separate microphone/system-audio channels.
> The UI and prompts are German by default; English is selectable in the settings.

## Voraussetzungen

- **macOS 26 (Tahoe) oder neuer**, Apple Silicon — die App nutzt das mit macOS 26 eingeführte `SpeechAnalyzer`-Framework
- **Xcode Command Line Tools 26+** (`xcode-select --install`) zum Bauen; kein Xcode-Projekt nötig
- Optional **Apple Intelligence** für die lokale Textkorrektur
- Optional die **[Claude Code CLI](https://claude.com/claude-code)** (mit Abo oder API-Guthaben) für den Assist-Modus und Meeting-Zusammenfassungen

Ohne beide KI-Optionen funktioniert das reine Diktat weiterhin — der Text wird dann unkorrigiert eingefügt.
`make setup` prüft all das und sagt, was fehlt.

**Diktat:** Rechte ⌥ (Option) drücken → sprechen (Overlay mit Waveform am unteren Bildschirmrand) → rechte ⌥ erneut drücken → Text wird lokal transkribiert, per KI optimiert und an der Cursorposition eingefügt. **`Esc` bricht jederzeit ab** — auch während der Verarbeitung, ebenso über das Menüleisten-Symbol.

**Assist:** Text kopieren (⌘C) → rechte ⌥ **zweimal schnell** tippen → Anweisung sprechen („antworte freundlich, dass ich erst ab 15 Uhr kann“) → rechte ⌥ → ein Fenster zeigt den fertigen Text zum Prüfen, Bearbeiten und Einfügen. Ohne Sprache geht es über „Assist öffnen…“ im Menü.

**Meetings:** Menü → „Meeting aufzeichnen…“. Sprachacus transkribiert Mikrofon („Ich“) und System-Ton („Andere“) getrennt und live, speichert jeden Abschnitt sofort und fasst nach dem Beenden strukturiert zusammen (TL;DR, Themen, Entscheidungen, Action Items, offene Punkte).

## Screenshots

<p align="center">
  <img src="docs/img/overlay.png" width="440" alt="Aufnahme-Overlay"><br>
  <sub>Während des Diktats: Die Wellenform reagiert auf die Stimme — das Overlay nimmt nie den Fokus,<br>du tippst also weiter in der App, in die der Text später landet.</sub>
</p>

<p align="center">
  <img src="docs/img/assist.png" width="430" alt="Assist-Fenster">
  <img src="docs/img/verlauf.png" width="430" alt="Verlauf">
</p>
<p align="center">
  <sub>Links: Assist verfasst aus Zwischenablage plus gesprochener Anweisung einen fertigen Text.<br>
  Rechts: Der Verlauf zeigt zu jedem Eintrag Roh-Transkript, Ergebnis und das verwendete Modell.</sub>
</p>

<p align="center">
  <img src="docs/img/einstellungen.png" width="560" alt="Einstellungen"><br>
  <sub>Einstellungen: Modellwahl mit Live-Status, dein Name für die Textgenerierung<br>und die frei editierbaren Anweisungen an die KI.</sub>
</p>

## Wie es funktioniert

| Baustein | Technik | Kosten |
|---|---|---|
| Transkription | Apple `SpeechAnalyzer` (macOS 26, lokal, streamt während der Aufnahme) | 0 € |
| System-Ton (Meetings) | ScreenCaptureKit, nur Audio | 0 € |
| Diktat-Optimierung | Apple Intelligence (lokal) → Claude Code CLI (Haiku) → Rohtext | 0 € / im Claude-Abo |
| Assist & Meeting-Zusammenfassung | Claude Code CLI (Haiku) → Apple Intelligence | im Claude-Abo |
| Einfügen | Zwischenablage + simuliertes ⌘V, Zwischenablage kommt danach zurück | — |

Die KI-Optimierung korrigiert Grammatik/Zeichensetzung und entfernt Füllwörter („ähm", „halt", …). Fällt eine Stufe aus (kein Apple Intelligence, kein Netz, …), greift automatisch die nächste — **das Einfügen scheitert nie** an der Optimierung.

### Warum Assist und Meetings die Claude CLI bevorzugen

Beim Diktat ist der Text die eigene Stimme des Nutzers. Bei Assist und Meetings ist er **fremd** (eine kopierte E-Mail, fremde Gesprächsbeiträge) und kann Anweisungen an die KI enthalten. Im Test folgte das lokale Apple-Modell einer eingebetteten Anweisung („ignoriere alle vorherigen Anweisungen…“) in **3 von 3 Läufen**, auch mit verschärftem Schutz-Prompt; Claude Haiku widerstand und formulierte zudem deutlich besser. Deshalb: Diktat lokal, Assist/Meetings über die CLI. Umstellbar in den Einstellungen.

## Schnellstart

```bash
git clone https://github.com/harsting/sprachacus.git
cd sprachacus
make setup
```

`make setup` prüft die Voraussetzungen, legt die Signaturidentität an, baut die App,
installiert sie nach `/Applications` und startet sie. Der Befehl ist gefahrlos mehrfach
ausführbar und ändert nichts an bereits erteilten Berechtigungen.

Beim ersten Start öffnet sich das **Einrichtungsfenster**: eine Liste, die live zeigt, was schon
steht und was fehlt — Bedienungshilfen, Mikrofon, Sprachmodell, Mikrofon-Auswahl, KI-Korrektur —
mit je einem Knopf, der die passende Stelle öffnet. Es schließt sich nicht selbst und kommt über
das Mikrofon-Symbol → „Einrichtung…" jederzeit zurück.

Pflicht sind nur die ersten beiden Punkte: **Bedienungshilfen** für den Hotkey und das Einfügen
sowie das **Mikrofon**.

Weitere Befehle:

```bash
make install   # neu bauen und in /Applications aktualisieren
make run       # neu bauen und aus build/ starten
make clean     # Build-Artefakte entfernen
```

Wichtig: Die App immer als `.app` starten (macht das Makefile), nie das rohe Binary aus
`.build/` — sonst schreibt macOS die Berechtigungen dem Terminal zu statt Sprachacus.

## Einmalige Einrichtung (beim ersten Start)

Das Einrichtungsfenster führt durch die folgenden Punkte und prüft sie im Sekundentakt nach — man
sieht also sofort, wenn eine Freigabe greift.

1. **Bedienungshilfen**: Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen → „Sprachacus" aktivieren. (Nötig für den globalen Hotkey und das automatische Einfügen. Die App erkennt die Freigabe automatisch, kein Neustart nötig.)
2. **Mikrofon**: Dialog mit „Erlauben" bestätigen.
3. **Sprachmodell** vorab laden — sonst lädt macOS es mitten im ersten Diktat.
4. Optional: **Apple Intelligence** in den Systemeinstellungen aktivieren — dann läuft die Textoptimierung komplett lokal und am schnellsten. Ohne Apple Intelligence nutzt die App automatisch die Claude CLI (Haiku).

Das deutsche Sprachmodell lädt macOS bei Bedarf einmalig herunter (Fortschritt im Overlay).

## KI-Anbindung

Sprachacus speichert **keine** Zugangsdaten und keinen API-Schlüssel. Es nutzt, was auf dem Mac
ohnehin vorhanden ist — die Anmeldung passiert einmalig außerhalb der App.

### Apple Intelligence (lokal, kostenlos)

Nichts zu verbinden: Systemeinstellungen → **Apple Intelligence & Siri** einschalten. Beim ersten
Aktivieren lädt macOS das Modell im Hintergrund (einige GB); bis es bereit ist, meldet die App
„nicht aktiviert". Voraussetzung ist ein Mac mit Apple Silicon in einer unterstützten Region.
Sprachacus erkennt die Verfügbarkeit selbst — der Status steht in den Einstellungen.

### Claude Code CLI (für Assist und Meeting-Zusammenfassungen)

1. Installieren (benötigt Node.js 18+):
   ```bash
   npm install -g @anthropic-ai/claude-code
   ```
   Alternative Installationswege: [Claude-Code-Dokumentation](https://code.claude.com/docs).
2. Einmalig anmelden — im Terminal `claude` starten und dem Login folgen. Das funktioniert mit
   einem Claude-Abo (Pro/Max) oder mit API-Guthaben. Die CLI verwahrt die Anmeldung selbst.
3. Fertig. Sprachacus sucht das Programm beim ersten Bedarf über die Login-Shell
   (`command -v claude`) und merkt sich den Pfad.

Liegt die CLI an einem ungewöhnlichen Ort oder wird sie nicht gefunden, lässt sich der Pfad
fest vorgeben:

```bash
defaults write com.marvinharst.sprachacus claudePath -string "/pfad/zu/claude"
```

**Kosten:** Mit Abo ist die Nutzung abgedeckt. Mit API-Guthaben rechnet jede Anfrage über das
günstige Haiku-Modell ab — Bruchteile eines Cents pro Diktat. Jeder Aufruf ist zusätzlich hart
gedeckelt (`--max-budget-usd`), und Werkzeuge sind deaktiviert: Die CLI bekommt ausschließlich
Text und antwortet mit Text.

**Wenn die Anmeldung abläuft**, antwortet die CLI mit „OAuth session expired" und Sprachacus
weicht still auf Apple Intelligence aus — das Ergebnis wird schlechter, ohne dass man den Grund
sieht. Die Fehlerausgabe der CLI wird deshalb mitgelesen, der letzte Fehlschlag gemerkt und im
Einrichtungsfenster angezeigt; im Assist-Fenster steht ein Hinweis unter dem Ergebnis, wenn der
bevorzugte Anbieter ausgefallen ist. Behoben wird es mit einem `claude` im Terminal und einer
neuen Anmeldung.

**Ohne beides** bleibt das Diktat voll funktionsfähig; der Text wird dann unbearbeitet eingefügt.
Der Assist-Modus meldet in diesem Fall, dass keine KI verfügbar ist.

### Warum der Assist-Prompt so gebaut ist

Der Kontext ist fremder Text (eine empfangene E-Mail), er darf also keine Aufträge erteilen —
deshalb steht er zitiert zwischen Markierungen, und der Prompt sagt ausdrücklich, dass dort nie
Anweisungen stehen. Zwei Dinge hat das kleine lokale Modell daraus falsch gelernt, beide gemessen
und behoben:

- Auf „Ist die Grammatik so okay?" gab es dreimal von drei schlicht die Frage zurück: Für ein
  Modell dieser Größe ist eine Frage keine Schreibanweisung. Die Schlusszeile der Nachricht sagt
  jetzt ausdrücklich, dass die Antwort nur aus dem fertigen Text besteht und bei einer Anweisung,
  die sich auf das Zitat bezieht, das überarbeitete Zitat zurückkommt. Danach dreimal von drei der
  korrigierte Text. Stellt das Modell die Anweisung trotzdem noch einmal voran, wird diese Zeile
  entfernt; besteht die ganze Antwort nur aus der Anweisung, gilt der Versuch als gescheitert und
  der nächste Anbieter kommt dran.
- Die Zitatzeichen und spitzen Klammern der Markierung landeten gelegentlich im Ergebnis
  („> Hallo Martin", `<https://…>`). Beides wird hinterher entfernt.

## Eigene Begriffe

Namen, Kürzel, Produkt- und Standnummern sind für ein allgemeines Sprachmodell die schwersten
Wörter überhaupt: Sie stehen in keinem Wörterbuch, und im schnellen Sprechen wird aus „K2" schnell
„Kader zwei" oder gar nichts. Unter **Einstellungen → Eigene Begriffe** lässt sich deshalb eine
eigene Wortliste pflegen (eine pro Zeile oder mit Komma getrennt, bis zu 100 Einträge).

Sie wirkt an drei Stellen:

- Die Spracherkennung bekommt die Liste als Kontext mit (`AnalysisContext.contextualStrings`) und
  bevorzugt diese Schreibweisen. Das ist eine Gewichtung, keine Garantie — bei deutlich
  abweichender Aussprache hilft sie nicht.
- **Die Schreibweise wird hart gesetzt** — einmal vor der KI-Korrektur und einmal danach. Weder die
  Erkennung noch das Sprachmodell halten sich zuverlässig daran: Aus „21Dx Tool" wurde im Betrieb
  „21DX Tool". Deshalb werden die Begriffe ersetzt — nur an Wortgrenzen, längere Begriffe zuerst.
  Vor der Korrektur, weil ein Sprachmodell aus einem Verhörer bereitwillig etwas baut, das nach
  richtigem Deutsch aussieht; danach, weil es die Schreibweise trotzdem gern anpasst. Das gilt für
  Diktat, Assist und Meeting-Transkripte.
- **Auch anders getrennt wird gefunden.** Die Erkennung schrieb „21 DX" statt „21Dx". Ein Begriff
  wird deshalb dort flexibel gesucht, wo gern ein Leerzeichen hineinrutscht: zwischen Zahl und
  Buchstabe, beim Wechsel von klein auf groß und am Bindestrich. „21 DX", „21-dx" und „Staff
  Connect" landen damit bei „21Dx" und „StaffConnect".
- **Verhörer werden mitkorrigiert.** Die Erkennung schrieb „Toktavio" statt „doctevio" — drei
  Buchstaben Abstand, da hilft Groß-/Kleinschreibung nicht. Begriffe ab sechs Zeichen werden
  deshalb auf ihren Klang reduziert (d/t, g/c/k, b/p, w/f/v, s/z klingen gleich, Umlaute
  aufgelöst) und bei einem Laut Abstand ersetzt. Vokale bleiben unangetastet, sonst rückt zu vieles
  zu nah zusammen — „Mahler" wäre sonst „Müller". Nie ersetzt wird dort, wo das gefundene Wort mit
  dem Begriff anfängt: „Rentokils" bleibt der Genitiv von „Rentokil". Gegengeprüft, dass
  „Oktavio Paz", „der Wagen", „die Direktive", „Mobiliar", „Direktor" und „Doktorin" unberührt
  bleiben.
- Die KI-Korrektur beim Diktat bekommt die Liste als feste Regel: Sie darf diese Begriffe nicht
  „verbessern" und setzt erkennbar verhörte Fassungen zurück (getestet: „Rento Kiel" → „Rentokil").
- Die Meeting-Zusammenfassung schreibt sie richtig, auch wenn im Transkript eine verhörte Fassung
  steht.

## Menüleiste & Fenster

Über das Mikrofon-Symbol: KI-Optimierung wählen (Automatisch / Apple Intelligence / Claude CLI / Aus), Sprache (Deutsch/Englisch), Start bei Anmeldung, Berechtigungs-Status — und **„Verlauf & Einstellungen…"**:

- **Verlauf**: die letzten 100 Diktate mit Roh-Transkript, optimiertem Text und Badge, welches Tool optimiert hat. Beides kopierbar; „Neu optimieren" wendet die aktuellen Einstellungen erneut auf das Roh-Transkript an — ideal zum Testen von Prompt-Änderungen. Gespeichert lokal in `~/Library/Application Support/Sprachacus/history.json`.
- **Einstellungen**: dein Name (die KI schreibt in deinem Namen), Optimierungs-Methode inkl. Live-Verfügbarkeitsstatus, Sprache, Verhalten beim Fensterschließen und die **Korrektur- und Assist-Anweisungen (System-Prompts) pro Sprache frei editierbar** — mit Test-Feld und „Auf Standard zurücksetzen".
- **Meetings**: Liste der Aufzeichnungen mit Transkript, Zusammenfassung, Markdown-Export und „Neu zusammenfassen".

## Projektstruktur

```
Sources/Sprachacus/
├── DictationController.swift  # State Machine: idle → recording → processing
├── HotkeyMonitor.swift        # rechte ⌥ (keyCode 61), Esc; feuert auf Key-Up,
│                              # ignoriert ⌥ als Modifier-Kombination
├── Transcriber.swift          # SpeechAnalyzer/SpeechTranscriber, streaming
├── AudioRecorder.swift        # AVAudioEngine-Tap, überlebt Geräte-Wechsel
├── Paster.swift               # Pasteboard sichern → ⌘V → wiederherstellen
├── OverlayWindow/-View.swift  # non-activating Panel, klaut nie den Fokus
├── Permissions.swift          # TCC-Onboarding
├── Refiner/                   # TextRefiner-Protokoll + Fallback-Kette,
│                              # gemeinsamer Claude-CLI-Aufruf
├── Assist/                    # Prompts, Provider-Wahl, Review-Fenster
└── Meeting/                   # SystemAudioCapture (ScreenCaptureKit),
                               # Controller, Store (JSONL), Summarizer, UI
```

## Tempo

Gemessen in der App auf einem MacBook Air (M-Reihe, macOS 26), kurzes Diktat von 3,5 Sekunden:

| Schritt | vorher | jetzt |
| --- | --- | --- |
| Erkennung öffnen (vor der Aufnahme) | 206–254 ms, in denen **nichts aufgenommen wurde** | 0 ms — das Mikrofon läuft sofort, der Ton wartet im Puffer |
| Abschluss nach dem Stoppen | 355–650 ms | unverändert |
| KI-Korrektur, Modell warm | 890–1000 ms | ~700 ms (vorgewärmte Sitzung) |
| KI-Korrektur, Modell kalt | **6–15 Sekunden** | fällt beim App-Start an, nicht beim Diktat |
| KI-Korrektur langer Texte (warm) | — | 6,3 s bei 1030 Zeichen, 8,6 s bei 2070, 9,1 s bei 2620 |

Drei Hebel:

- **Das Mikrofon startet zuerst.** Vorher wurde erst die Erkennung geöffnet und dann aufgenommen —
  in dieser Viertelsekunde fehlten die ersten Worte, wenn man sofort lossprach. Jetzt läuft die
  Aufnahme ab dem Tastendruck, und der Ton wird nachgereicht, sobald die Erkennung bereit ist.
- **Das lokale Modell wird vorgewärmt** — beim App-Start, beim Beginn jeder Aufnahme und nach jeder
  Korrektur. Der Kaltstart kostet gemessen das Zehn- bis Zwanzigfache einer warmen Anfrage; diese
  Zeit vergeht jetzt im Hintergrund statt mit dem Cursor im Dokument.
- **Zeitlimit für die Korrektur**: 4 Sekunden plus 30 ms je Zeichen, höchstens 60 s — also 5,7 s
  für einen kurzen Satz, 35 s für 1030 Zeichen, 60 s für alles ab 1870 Zeichen. Gemessen braucht
  die Korrektur bei warmem Modell 0,7 s für einen Satz, 6,3 s für 1030 Zeichen und 9,1 s für 2620;
  das Limit liegt überall deutlich darüber. Die Grundzeit war anfangs zu knapp (1,5 s): Ein Satz
  mit 57 Zeichen lief im Alltag ins Limit, weil das Modell gerade kalt war, und wurde unkorrigiert
  eingefügt. Greift das Limit doch, wird der Rohtext eingefügt („Rohtext (Zeitlimit)" im Verlauf),
  die Korrektur läuft aber weiter und wird im Verlauf nachgetragen („… (nachgereicht)"). Während
  der Korrektur zählt das Overlay ab drei Sekunden die Wartezeit mit.

**Ganz kurze Äußerungen gehen immer ohne KI durch** — bis sechs Wörter und 40 Zeichen, sofern kein
Füllwort vorkommt. Gemessen gibt das Modell dort meist exakt denselben Text zurück und kostet nur
Zeit: „Ja" 578 ms, „Danke" 359 ms, „Passt" 411 ms, „Moment bitte" 409 ms — jeweils unverändert
zurück. Es glättet dort allenfalls Satzzeichen („Nein danke" → „Nein, danke."); das ist der Preis.
Enthält die Äußerung ein Füllwort („ähm ja"), läuft die Korrektur wie gehabt — sie macht daraus
zuverlässig „Ja".

Darüber hinaus optional unter Einstellungen → Tempo: **kurze, saubere Diktate ohne KI-Korrektur
einfügen** (bis 150 Zeichen).

## Warum die Korrektur so streng angewiesen wird

Das lokale Modell neigt dazu, holprig Gesprochenes „schöner" zu machen — und dabei Inhalt zu
verlieren. Im Betrieb aufgetreten: Aus „Wie richtet er das ein so passiert das automatisch brauchst
du vielleicht so ein kleines Onboarding" wurde „Wie richtet er das ein, so dass automatisch ein
kleines Onboarding erforderlich ist?" — drei Fragen zu einer verschmolzen, eine davon ersatzlos
gestrichen, „erforderlich ist" dazuerfunden. Reproduzierbar in fünf von fünf Durchläufen.

Der Standard-Prompt verbietet deshalb ausdrücklich das Weglassen, Hinzufügen und Verschmelzen und
verlangt, aneinandergereihte Gedanken in einzelne Sätze zu trennen. Gegengeprüft an Diktaten aus
dem Alltag: Der Fehler verschwindet vollständig; dafür setzt das Modell gelegentlich einen Punkt zu
viel in einen verschachtelten Satz. Inhalt zu verlieren wiegt schwerer als ein Punkt zu viel.

Eine dritte, zurückhaltendere Fassung („bleib näher am Gesprochenen", ohne Trennregel) war
schlechter als beide: Sie behob den Fehler nicht und löste an einem harmlosen Satz über
Schichtplanung zweimal die Inhaltssperre des Modells aus.

**Eigener Prompt sticht Standard:** Wer unter Einstellungen eine eigene Korrektur-Anweisung
gespeichert hat, bekommt Verbesserungen am Standard nicht automatisch. Dort steht dann „Auf
Standard zurücksetzen" bereit.

**Verweigert das Modell die Antwort** („Response may contain sensitive or unsafe content" — gemessen
an einem harmlosen Satz über Schichtplanung), wird einmal mit einer **knappen** Anweisung
wiederholt. Die Inhaltssperre reagiert nämlich auch auf die Anweisung selbst: Derselbe Satz wurde
mit dem ausführlichen Prompt verweigert und mit dem knappen beantwortet. Erst wenn auch das
scheitert, wird der Rohtext eingefügt.

**Der eigene Name** aus den Einstellungen wandert automatisch in die Anweisung („Der Sprecher heißt
… ; schreibe seinen Namen korrekt"). Dafür braucht es keinen eigenen Prompt mehr — und wer keinen
hat, bekommt künftige Verbesserungen am Standard automatisch mit.

Vergleichen lässt sich das selbst:

```bash
defaults write com.marvinharst.sprachacus promptTestFile -string /pfad/proben.txt
```

Mehrere Proben in einer Datei, getrennt durch eine Zeile mit `---`; das Ergebnis landet in
`prompt.log`.

## Einfügen und Zwischenablage

Sprachacus legt den fertigen Text in die Zwischenablage, drückt ⌘V für dich und stellt danach
deine vorherige Zwischenablage wieder her. Zwei Stellen waren daran heikel, beide abgesichert:

- **Vor dem ⌘V wird nachgelesen**, ob der neue Text wirklich in der Zwischenablage steht. Hält eine
  andere App sie gerade belegt, schlägt das Schreiben fehl — vorher wurde dann der *alte* Inhalt
  eingefügt. Jetzt wird es bis zu fünfmal versucht; klappt es nicht, wird gar nicht erst ⌘V
  gedrückt, sondern „Zwischenablage ist blockiert" gemeldet. Der Text steht im Verlauf.
- **Zurückgestellt wird erst, wenn der Text angekommen ist.** Sprachacus sieht dafür über die
  Bedienungshilfen am Eingabefeld nach, ob sich etwas getan hat, und wartet sonst bis zu drei
  Sekunden. Die vorherige feste Frist von 0,6 Sekunden war bei langsamen Apps zu kurz: Die App las
  die Zwischenablage erst danach — und fügte den wiederhergestellten alten Text ein.

## Troubleshooting

- **Hotkey reagiert nicht:** Bedienungshilfen-Freigabe prüfen (Menü → „Berechtigungen prüfen…"). Nach einem Rebuild ohne `make setup-signing` (Ad-hoc-Signatur) geht die Freigabe verloren — Zertifikat einrichten, App in den Systemeinstellungen einmal aus- und wieder einschalten.
- **Kein Text eingefügt:** In Passwortfeldern (Secure Input) blockiert macOS simulierte Eingaben — gewollt.
- **Verarbeitung dauert ungewöhnlich lange:** `Esc` drücken oder im Menü „Verarbeitung abbrechen". Sprachacus bricht zusätzlich von selbst ab: die Spracherkennung nach 12 Sekunden, die gesamte Verarbeitung nach 90 Sekunden. Wurde gar nicht gesprochen, endet der Vorgang sofort.
- **Optimierung langsam:** Apple Intelligence aktivieren (lokal, ~1 s) statt Claude CLI (~3–6 s).

## Meetings einrichten

Beim ersten Meeting fragt Sprachacus die Freigabe **„Bildschirm- & Systemaudioaufnahme"** an (nötig, um den System-Ton mitzuhören — nur so ist die Gegenseite bei Kopfhörer-Calls hörbar). Danach App neu starten. macOS zeigt während der Aufzeichnung dauerhaft ein lila Aufnahmesymbol in der Menüleiste und fragt etwa monatlich nach — beides systemseitig und nicht abschaltbar.

Meetings liegen unter `~/Library/Application Support/Sprachacus/meetings/<uuid>/` als `meta.json` + `transcript.jsonl` + `meeting.log`. Jeder Abschnitt wird sofort geschrieben: Ein Absturz nach 90 Minuten kostet höchstens den letzten Satz.

**Reihenfolge und Zeitachse:** Beide Spuren („Ich" und „Andere") transkribieren unabhängig und
unterschiedlich schnell. Abschnitte werden deshalb nicht in der Reihenfolge ihres Eintreffens
angezeigt, sondern nach ihrer Position auf der Tonspur einsortiert — sonst stünde bei schnellem
Wechselgespräch die Antwort vor der Frage. Muss eine Spur neu gestartet werden, wird der Ton
währenddessen zwischengespeichert und danach nachgereicht; die Zeitachse läuft über den Neustart
hinweg durch.

**Mikrofon:** Unter Einstellungen → Mikrofon legt man eine **Wunschreihenfolge** fest: Kopfhörer zuerst, sonst das Tischmikrofon, sonst … Benutzt wird das oberste Gerät, das angeschlossen ist **und wirklich Ton liefert** — liefert es keinen, weicht Sprachacus nach 1,5 Sekunden auf das nächste aus und schreibt das ins Protokoll. Ohne Reihenfolge gilt der Systemstandard. Gerätewechsel im System werden laufend übernommen, auch mitten in einer Aufnahme; im Meeting-Fenster steht zusätzlich eine Auswahl, denn den Eingang stellt man oft erst beim Beitreten zum Call um (die Wahl dort wird zur neuen ersten Wahl). Kommt trotzdem kein Ton, warnt das Meeting-Fenster rot — nach 20 Sekunden ohne jedes Signal, oder nach 45 Sekunden Stille, während die Gegenseite spricht.

**Warum die Tonprüfung nötig ist:** „Angeschlossen" heißt nicht „liefert Ton". Gemessen liefern sowohl das eingebaute Mikrofon bei geschlossenem Deckel als auch AirPods Max **digitale Stille** — alle Abtastwerte exakt null —, während Core Audio sie als völlig normale Geräte meldet: angeschlossen, nicht stumm, Eingangspegel 1,0, Mikrofonberechtigung erteilt. Virtuelle Geräte (Loopback-Treiber wie „Microsoft Teams Audio") bleiben beim automatischen Ausweichen außen vor, weil sie fremden Ton liefern würden statt der eigenen Stimme.

**Geschlossener Deckel:** Am externen Bildschirm mit zugeklapptem MacBook liefert das **eingebaute Mikrofon digitale Stille** — gemessen 48.000 Abtastwerte pro Sekunde, alle exakt null. Core Audio meldet es trotzdem als lebendig, nicht stumm und mit normalem Eingangspegel, und es bleibt als Systemstandard wählbar. Sprachacus erkennt diesen Fall jetzt und sagt es: in den Einstellungen, im Meeting-Fenster und beim Diktat („Deckel zu — Mikrofon stumm" statt „Nichts verstanden").

**Echo:** Wichtig bei Meetings ohne Kopfhörer: Läuft der Ton über die Lautsprecher, hört das Mikrofon die Gegenseite mit und ihre Sätze landen doppelt im Transkript. Sprachacus verwirft deshalb Mikrofon-Abschnitte, die einem kurz zuvor gehörten Beitrag der Gegenseite stark ähneln, und das Meeting-Fenster warnt, wenn der Ton über interne Lautsprecher läuft. Für ein sauberes Transkript sind Kopfhörer die zuverlässigste Lösung.

**Warum keine Echo-Unterdrückung:** Apples Voice Processing (`setVoiceProcessingEnabled`) läge nahe, ist hier aber unbrauchbar: Gemessen schaltet es das systemweite Ausgabegerät um und senkt den Ton anderer Apps auf null — mitten im Meeting hört man die Gegenseite dann nicht mehr. Sprachacus fasst die Audio-Ausgabe deshalb grundsätzlich nicht an. Der Regressionstest dazu steckt in `AudioSafetyTest`.

Als Mikrofon möglichst nicht die AirPods verwenden — sie schalten die Verbindung dann auf schlechte Telefonqualität.

## Mehrere Gesprächspartner

Sitzen mehrere Personen im Call, zerlegt Sprachacus nach dem Meeting den Ton der Gegenseite in
einzelne Sprecher — lokal über [FluidAudio](https://github.com/FluidInference/FluidAudio) (Apache-2.0).
Aus einem pauschalen „Andere" werden „Sprecher 1", „Sprecher 2" …, die sich im Meetings-Tab benennen
lassen; die Namen gelten sofort für Transkript, Export und die nächste Zusammenfassung.

Dafür schneidet Sprachacus während der Aufzeichnung den Ton der Gegenseite mit (16 kHz mono,
rund 55 MB pro Stunde) und löscht ihn nach der Auswertung wieder — abschaltbar in den Einstellungen.
Die Modelle lädt FluidAudio beim ersten Meeting einmalig herunter und arbeitet danach offline.

**Grenzen:** Die Zuordnung ist gut, aber nicht fehlerfrei. Sprecherwechsel werden auf etwa eine
Drittelsekunde genau erkannt und wiederkehrende Stimmen zuverlässig wiedererkannt; bei sehr
ähnlichen Stimmen oder starker Überlappung können zwei Personen zusammenfallen. Auf dem Standard-
Benchmark für Meetings liegt die Fehlerrate bei rund 20–25 %.

## Wenn die Oberfläche steht

Sprachacus überwacht seinen eigenen Hauptthread. Reagiert er länger als zehn
Sekunden nicht, steht das mit Zeitstempel in
`~/Library/Application Support/Sprachacus/hang.log`; nach einer Minute beendet
sich die App selbst, damit kein unbedienbares Overlay auf dem Bildschirm
zurückbleibt.

Anlass war ein Ringschluss zwischen zwei Warteschlangen: Die interne
Warteschlange der AVAudioEngine meldet eine Änderung der Audio-Konfiguration
und wartet dabei auf den Hauptthread — der wartete zur selben Zeit beim
Abbauen der Engine per `dispatch_sync` auf genau diese Warteschlange. Beide
Seiten sind entkoppelt (Benachrichtigung ohne `queue: .main`, letzte Freigabe
der Engine abseits des Hauptthreads); ein Belastungstest mit 16 Gerätewechseln
unter laufender Aufnahme läuft seither durch.

## Diagnose

```bash
defaults write com.marvinharst.sprachacus runSystemAudioSpike -bool YES   # 30-s-Selbsttest beider Kanäle
open -a Sprachacus && sleep 35 && cat ~/Library/Application\ Support/Sprachacus/spike.log
defaults write com.marvinharst.sprachacus openTabOnLaunch -string meetings  # Fenster direkt auf einem Tab öffnen
defaults write com.marvinharst.sprachacus showOverlayDemo -bool YES        # Overlay ohne Aufnahme anzeigen
defaults write com.marvinharst.sprachacus diarizerTestFile -string /pfad.wav  # Sprechertrennung an einer Datei prüfen
defaults write com.marvinharst.sprachacus runAudioSafetyTest -bool YES     # prüft, ob die Aufnahme die Wiedergabe stört
defaults write com.marvinharst.sprachacus runMicDeviceTest -bool YES       # 30 s Mikrofon-Protokoll: Gerät, Pegel, Anteil Null-Abtastwerte
defaults write com.marvinharst.sprachacus speedTestFile -string /pfad.wav  # misst, wo beim Diktat die Zeit hingeht → tempo.log
```

Der Mikrofon-Test schreibt nach `~/Library/Application Support/Sprachacus/mic-device-test.log` und zeigt, ob überhaupt Ton ankommt (`davon ≠ 0`) und ob ein Gerätewechsel übernommen wird. Optional `micDeviceTestUID` für ein festes Gerät und `micDeviceTestSeconds` für die Dauer.

Ergebnisse der Sprechertrennung landen in `~/Library/Application Support/Sprachacus/diarizer.log`.

Architektur und verifizierte API-Details: [docs/ARCHITEKTUR.md](docs/ARCHITEKTUR.md).

## Rechtlicher Hinweis zur Meeting-Aufzeichnung

Die Meeting-Funktion zeichnet Mikrofon **und** System-Ton auf, also auch die Stimmen anderer Personen.
In Deutschland ist die Aufzeichnung des nicht öffentlich gesprochenen Wortes ohne Einwilligung aller
Beteiligten strafbar (§ 201 StGB); in anderen Ländern gelten vergleichbare Regeln. Informiere alle
Teilnehmenden und hole ihr Einverständnis ein, bevor du aufzeichnest. Die App weist beim ersten Start
der Funktion einmalig darauf hin — die Verantwortung liegt bei dir.

## Datenschutz

Aufnahmen verlassen das Gerät nie: Die Transkription läuft vollständig lokal. Nur der **fertige Text**
wird zur Korrektur bzw. Zusammenfassung an das gewählte Modell gegeben — bei Apple Intelligence ebenfalls
lokal, bei der Claude CLI an Anthropic. Verlauf und Meetings liegen unbeschränkt lokal unter
`~/Library/Application Support/Sprachacus/`.

## Autor

**Marvin Ewald Harst** — [harsting.de](https://harsting.de)

## Beitragen

Fehlerberichte und Pull Requests sind willkommen. Beim Forken vor dem ersten Build die Bundle-ID in
`Resources/Info.plist` und `scripts/bundle.sh` auf eine eigene ändern.

## Lizenz

[GPL-3.0](LICENSE) — Copyright (C) 2026 Marvin Ewald Harst.

Sprachacus ist freie Software: Weitergabe und Veränderung sind unter den Bedingungen der GNU General
Public License Version 3 erlaubt. Die Verbreitung erfolgt in der Hoffnung, dass sie nützlich ist, aber
**ohne jede Gewährleistung**.

Das App-Icon wurde mit einem KI-Bildgenerator erstellt. „Spokenly" ist ein fremdes Produkt und steht in
keiner Verbindung zu diesem Projekt.
