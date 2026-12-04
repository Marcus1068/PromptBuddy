# PromptBuddy

Eine native App für Mac, iPad und iPhone zum Sammeln, Ordnen und schnellen Wiederverwenden von Prompts. Prompts werden per Copy & Paste angelegt, mit Tags sortiert, zu Abläufen gruppiert und über iCloud zwischen allen eigenen Geräten synchronisiert.

Gebaut mit SwiftUI, SwiftData und CloudKit im Liquid-Glass-Design von macOS 26 und iOS 26.

## Funktionen

- **Drei-Spalten-Ansicht:** Seitenleiste mit Bibliothek, Abläufen und Tags, eine Prompt-Liste und der Editor.
- **Markdown und Text:** Jeder Prompt ist entweder Markdown oder reiner Text. Markdown wird beim Tippen eingefärbt (Überschriften, Hervorhebungen, Code, Listen, Zitate, Links), dazu gibt es eine Vorschau.
- **Tags:** Stichworte eingeben, mehrere mit Komma getrennt. Bestehende Tags werden vorgeschlagen. Tags lassen sich umbenennen, einfärben und löschen. Doppelte Tags, etwa „swift“ und „Swift“ von zwei Macs, werden automatisch zusammengeführt.
- **Suchen, Filtern, Sortieren:** Die Suche durchsucht Titel, Text und Tags. Tags können im Suchfeld als Filter kombiniert werden. Sortiert wird nach Titel, Erstell- oder Änderungsdatum, letzter Verwendung oder Häufigkeit.
- **Abläufe:** Prompts, die nacheinander gebraucht werden, lassen sich zu einem Ablauf gruppieren und per Drag & Drop ordnen. Ein Prompt kann in mehreren Abläufen vorkommen. Der Ablauf-Modus geht Schritt für Schritt durch: ausfüllen, „Kopieren & weiter“.
- **Platzhalter:** `{{Name}}` oder `<Name>` im Text wird vor dem Kopieren und Teilen in einem eigenen Fenster abgefragt, mit Live-Vorschau. Felder wie `<path>` oder `<Datei>` haben eine Dateiauswahl und nehmen Dateien aus dem Finder per Drag & Drop an, `<URL>` wird geprüft. Zuletzt eingegebene Werte werden vorgeschlagen und gelten innerhalb eines Ablaufs für alle Schritte. XML-Abschnitte wie `<rules>…</rules>`, HTML-Tags, Generics wie `Array<String>` und Code bleiben unverändert. Die Erkennung von `<Name>` lässt sich in den Einstellungen abschalten.
- **Menüleiste:** Prompts suchen und mit einem Klick kopieren, ohne das Hauptfenster zu öffnen. Favoriten und zuletzt benutzte stehen oben.
- **Teilen:** Über das macOS-Teilen-Menü per Mail, Nachrichten oder AirDrop. Bei Mail wird der Titel zum Betreff.
- **Import und Export:** `.md`- und `.txt`-Dateien oder ganze Ordner importieren, auch per Drag & Drop. Export als einzelne Datei oder als Ordner.
- **Backup:** *Ablage → Backup erstellen …* (⌥⌘B) sichert alle Prompts mit Tags, Favoriten und Abläufen samt Reihenfolge als ZIP-Datei an einem frei wählbaren Ort. *Backup wiederherstellen …* spielt sie wieder ein. Was schon vorhanden ist, wird erkannt und übersprungen, danach meldet die App, wie viel importiert wurde.
- **Farbthemen:** In den Einstellungen (⌘,) stehen sieben Themen zur Wahl, etwa Polarlicht, Ozean, Abendrot oder Graphit. Ein Thema färbt Akzente, den Fensterhintergrund und die Markdown-Hervorhebung. Hell, Dunkel und die Stärke des farbigen Hintergrunds lassen sich getrennt einstellen.
- **Sprachen:** Deutsch und Englisch. Die App folgt der Systemsprache. Alle Texte stehen im String-Katalog `PromptBuddy/Localizable.xcstrings`.
- **iCloud-Sync:** Alles liegt in der privaten CloudKit-Datenbank. Ein Symbol unten in der Seitenleiste zeigt den Sync-Status.

## iPad und iPhone

Die iOS-App hat dieselben Funktionen und denselben Datenbestand wie die Mac-App. Sie nutzt denselben iCloud-Container, sodass Prompts, Tags und Abläufe zwischen allen Geräten synchronisiert werden. Unterschiede zur Mac-App:

- Das iPad zeigt drei Spalten wie der Mac, das iPhone navigiert von der Seitenleiste über die Liste zum Editor.
- Auf dem faltbaren iPhone Duo wechselt die App beim Auf- und Zuklappen ohne Neustart zwischen einer Spalte und Liste plus Editor. Auswahl, Eingaben und offene Fenster bleiben dabei erhalten.
- Einstellungen und *Über PromptBuddy* stehen im Menü *Mehr* unten in der Seitenleiste. Mit Tastatur am iPad gehen auch ⌘, und die Menübefehle.
- Löschen geht per Wischgeste in der Liste und in Abläufen.
- Teilen nutzt das iOS-Teilen-Menü. Im Ausfüll-Fenster stehen Liste und Vorschau auf dem iPhone untereinander, zuletzt benutzte Werte gibt es über das Uhr-Symbol.
- Bei Platzhaltern wie `<path>` übernimmt die Dateiauswahl den Dateinamen, weil iOS keine festen Pfade kennt.
- Menüleisten-Fenster und Fenster-Positionen gibt es nur auf dem Mac.

## Tastenkürzel

| Kürzel | Aktion |
|---|---|
| ⌘N | Neuer Prompt |
| ⇧⌘V | Neuer Prompt aus der Zwischenablage |
| ⇧⌘N | Neuer Ablauf |
| ⇧⌘C | Prompt kopieren |
| ⌘D | Favorit an/aus |
| ⇧⌘I | Importieren |
| ⇧⌘E | Alle Prompts exportieren |
| ⌥⌘B | Backup erstellen |
| ⌥⌘I | Informationen ein-/ausblenden |
| ⌘, | Einstellungen |
| ⌫ | Ausgewählten Prompt oder Schritt löschen |

## Dateiformat

Exportierte Prompts sind normale Markdown- oder Textdateien mit einem optionalen Kopfbereich, damit Tags und Favoriten beim erneuten Import erhalten bleiben:

```markdown
---
title: Code Review
format: markdown
favorite: true
tags: [Swift, Review]
---
Prüfe den folgenden {{Sprache}}-Code auf Fehler und Lesbarkeit.
```

Dateien ohne Kopfbereich werden ebenfalls importiert. Der Dateiname wird dann zum Titel, die Endung bestimmt das Format.

### Backup

Ein Backup ist eine ZIP-Datei mit zwei Teilen:

- `backup.json` enthält alles für die Wiederherstellung: Prompts mit Tags, Favorit, Nutzungszähler und Datumsangaben, Tag-Farben und Abläufe mit ihren Schritten in der richtigen Reihenfolge.
- `Prompts/` enthält jeden Prompt zusätzlich als lesbare Datei im oben beschriebenen Format.

Beim Wiederherstellen gelten diese Regeln für doppelte Einträge:

- Ein Prompt mit gleichem Titel und Text wird übersprungen.
- Tags werden über ihren Namen zugeordnet, ohne Rücksicht auf Groß- und Kleinschreibung.
- Ein Ablauf mit gleichem Namen und denselben Prompts in derselben Reihenfolge wird übersprungen.

Bestehende Einträge werden nie verändert oder gelöscht.

## Voraussetzungen

- macOS 26 oder neuer, iOS/iPadOS 26 oder neuer
- Xcode 27 oder neuer
- Für iCloud-Sync: ein kostenpflichtiger Apple-Developer-Account

## Einrichtung

1. Repository klonen und `PromptBuddy.xcodeproj` in Xcode öffnen.
2. Unter *Signing & Capabilities* bei beiden Targets (*PromptBuddy* für den Mac, *PromptBuddyiOS* für iPad und iPhone) das eigene Team wählen.
3. Wer das Projekt unter einem anderen Account baut, braucht eine eigene Bundle-ID und einen eigenen iCloud-Container:
   - Bundle-ID in beiden Targets ändern, auf denselben Wert (Universal Purchase: eine App-Store-App für alle Plattformen)
   - im Abschnitt *iCloud* einen neuen Container anlegen und in beiden Targets auswählen
   - den Namen in `PromptBuddy/App/PersistenceController.swift` (`cloudKitContainerIdentifier`) eintragen
4. Schema *PromptBuddy* oder *PromptBuddyiOS* wählen und mit ⌘R starten. iCloud-Sync zwischen Geräten lässt sich nur auf echten Geräten mit demselben Apple-Account prüfen, nicht im Simulator.

Ohne Team-Signierung läuft die App trotzdem, speichert dann aber nur lokal. Das iCloud-Symbol in der Seitenleiste zeigt das an.

Vor einer Verteilung per TestFlight oder App Store muss das CloudKit-Schema einmal in der [CloudKit Console](https://icloud.developer.apple.com) mit *Deploy Schema Changes* nach Production übertragen werden.

## Projektstruktur

Der Ordner `PromptBuddy` enthält den gemeinsamen Code beider Apps, nach Funktionen gegliedert. Was nur auf dem Mac gebraucht wird (Menüleiste, Einstellungsfenster, Fenster-Positionen, macOS-Teilen-Menü), ist im Projekt vom iOS-Target ausgenommen. Kleine Unterschiede regeln die Helfer in `Utilities/View+Platform.swift`. Der Ordner `PromptBuddyiOS` enthält App-Einstieg, Einstellungs- und Info-Fenster, Zwischenablage und Teilen für iPad und iPhone.

| Ordner | Inhalt |
|---|---|
| `App` | App-Einstieg, Menübefehle, Datenspeicher und iCloud-Status |
| `Models` | SwiftData-Modelle: `Prompt`, `PromptTag`, `PromptSequence`, `SequenceStep` |
| `Library` | Seitenleiste, Prompt-Liste, Filtern, Sortieren und der zentrale `LibraryModel` |
| `Editor` | Editor, Kopfbereich, Vorschau und Informationsleiste |
| `Theme` | Farbthemen, Fensterhintergrund und gespeicherte Darstellungseinstellungen |
| `Settings` | Einstellungsfenster mit Themen-Auswahl und Editor-Optionen |
| `Highlighting` | Markdown-Tokenizer und Einfärbung |
| `Tags` | Tag-Eingabe, Normalisierung und Zusammenführen |
| `Sequences` | Abläufe und Ablauf-Modus |
| `Placeholders` | Erkennen und Ausfüllen von `{{Platzhaltern}}` und `<Platzhaltern>`, Ausfüll-Fenster und Teilen |
| `MenuBar` | Menüleisten-Fenster |
| `ImportExport` | Lesen und Schreiben von Prompt-Dateien |
| `Backup` | Backup als ZIP-Datei erstellen und wiederherstellen |
| `Utilities` | Zwischenablage, Layout- und Plattform-Helfer, Vorschaudaten |

## Tests

Die Kernlogik ist mit Swift Testing abgedeckt: Platzhalter, Markdown-Tokenizer, Farbthemen, Tags, Filtern und Sortieren, Dateiformat, Abläufe sowie Backup und ZIP-Archiv. Ausführen in Xcode mit ⌘U oder im Terminal:

```bash
xcodebuild test -project PromptBuddy.xcodeproj -scheme PromptBuddy -destination 'platform=macOS' -only-testing:PromptBuddyTests
```

Die Tests verwenden einen Speicher nur im Arbeitsspeicher und berühren keine echten Daten.

Der Code wird mit [SwiftLint](https://github.com/realm/SwiftLint) geprüft:

```bash
swiftlint
```
