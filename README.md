# PromptBuddy

Eine native macOS-App zum Sammeln, Ordnen und schnellen Wiederverwenden von Prompts. Prompts werden per Copy & Paste angelegt, mit Tags sortiert, zu Abläufen gruppiert und über iCloud zwischen allen eigenen Macs synchronisiert.

Gebaut mit SwiftUI, SwiftData und CloudKit im Liquid-Glass-Design von macOS 26.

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

- macOS 26 oder neuer
- Xcode 27 oder neuer
- Für iCloud-Sync: ein kostenpflichtiger Apple-Developer-Account

## Einrichtung

1. Repository klonen und `PromptBuddy.xcodeproj` in Xcode öffnen.
2. Unter *Target PromptBuddy → Signing & Capabilities* das eigene Team wählen.
3. Wer das Projekt unter einem anderen Account baut, braucht eine eigene Bundle-ID und einen eigenen iCloud-Container:
   - Bundle-ID im Target ändern
   - im Abschnitt *iCloud* einen neuen Container anlegen
   - den Namen in `PromptBuddy/App/PersistenceController.swift` (`cloudKitContainerIdentifier`) eintragen
4. Mit ⌘R starten.

Ohne Team-Signierung läuft die App trotzdem, speichert dann aber nur lokal. Das iCloud-Symbol in der Seitenleiste zeigt das an.

Vor einer Verteilung per TestFlight oder App Store muss das CloudKit-Schema einmal in der [CloudKit Console](https://icloud.developer.apple.com) mit *Deploy Schema Changes* nach Production übertragen werden.

## Projektstruktur

Der Code ist nach Funktionen gegliedert:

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
| `Utilities` | Zwischenablage, Layout-Helfer, Vorschaudaten |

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
