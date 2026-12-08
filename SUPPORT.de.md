# PromptBuddy Support

[English version](SUPPORT.md)

PromptBuddy sammelt deine Prompts für KI-Assistenten auf Mac, iPad und iPhone, hält sie geordnet und macht sie mit einem Klick wieder verfügbar.

**[PromptBuddy für iPhone und iPad im App Store laden](https://apps.apple.com/app/promptbuddyapp/id6843298456)**

## Kontakt

Einen Fehler gefunden, eine Frage oder eine Idee? Bitte leg ein [Issue auf GitHub](https://github.com/Marcus1068/PromptBuddy/issues) an. Gib dein Gerät, die Systemversion und die Version von PromptBuddy an (auf dem Mac unter *PromptBuddy → Über PromptBuddy*, auf iPhone und iPad unter *Mehr → Über PromptBuddy*) und beschreib die Schritte, die zum Problem führen. Bitte veröffentliche dabei keine privaten Prompts.

## Voraussetzungen

- macOS 26 oder neuer
- iOS 26 oder iPadOS 26 oder neuer
- Zum Abgleich: derselbe Apple Account auf allen Geräten, mit eingeschaltetem iCloud

## Häufige Fragen

### Meine Prompts erscheinen nicht auf meinen anderen Geräten

- Prüfe, ob alle Geräte mit demselben Apple Account angemeldet sind und iCloud Drive eingeschaltet ist.
- Prüfe, ob iCloud für PromptBuddy erlaubt ist: auf dem Mac unter *Systemeinstellungen → [dein Name] → iCloud*, auf iPhone und iPad unter *Einstellungen → [dein Name] → iCloud*.
- Das Symbol unten in der Seitenleiste zeigt den Abgleich-Status. Ein Klick oder Tippen darauf erklärt ihn.
- Der erste Abgleich nach der Installation kann einige Minuten dauern. Lass die App dabei geöffnet und mit dem Internet verbunden.

### Wie funktionieren Platzhalter?

Schreib `{{Name}}` oder `<Name>` in einen Prompt. Vor dem Kopieren oder Teilen fragt PromptBuddy nach dem Wert, mit einer Vorschau des fertigen Texts.

- `{{Sprache=Swift}}` beginnt mit einem Standardwert.
- `{{Ton:förmlich|locker|knapp}}` bietet eine Auswahl an.
- `{{>Signatur}}` fügt den Text des Prompts mit dem Titel „Signatur“ ein.

Stört `<Name>`, etwa bei Prompts im XML-Stil, schalte es in den Einstellungen unter *Editor* aus. Dann zählt nur noch `{{Name}}`.

### Ich habe einen Prompt versehentlich gelöscht

Gelöschte Prompts landen im *Papierkorb* in der Seitenleiste. Dort holt *Wiederherstellen* sie zurück, auch an ihren Platz in Abläufen. Nach 30 Tagen werden sie endgültig gelöscht.

### Ich möchte eine frühere Fassung eines Prompts zurück

Öffne den Prompt und wähl *Versionsverlauf* (auf dem Mac ⌥⌘Y, sonst die Uhr-Taste in der Symbolleiste). PromptBuddy merkt sich bis zu 25 frühere Fassungen pro Prompt. *Wiederherstellen* holt eine zurück, der aktuelle Stand bleibt im Verlauf erhalten.

### Wie sichere ich meine Prompts?

Auf dem Mac über *Ablage → Backup erstellen …* (⌥⌘B), auf iPhone und iPad über das Menü unten in der Seitenleiste. Das Backup ist eine ZIP-Datei mit allen Prompts, Tags, Favoriten und Abläufen. *Backup wiederherstellen …* holt sie zurück und überspringt, was schon vorhanden ist.

### Ein Widget kopiert nichts oder öffnet die App

Prompts mit Platzhaltern öffnen die App mit dem Ausfüllfenster, weil ein Widget nicht nach Eingaben fragen kann. Prompts ohne Platzhalter werden sofort kopiert. Zeigt ein Widget veraltete Inhalte, öffne PromptBuddy einmal, damit die App ihre Widgets aktualisiert.

### Wie nutze ich PromptBuddy mit Kurzbefehlen oder Siri?

Die Aktionen *Prompt kopieren*, *Prompt öffnen*, *Neuer Prompt aus Text*, *Prompt-Text holen* und *Prompts suchen* stehen ohne Einrichtung in der Kurzbefehle-App bereit. Siri versteht zum Beispiel „Kopiere Code-Review mit PromptBuddy“.

### Kann ich das Dock-Symbol auf dem Mac ausblenden?

Ja. Unter *Einstellungen → Allgemein* lassen sich Menüleisten- und Dock-Symbol getrennt ein- und ausschalten. Ohne Dock-Symbol läuft PromptBuddy nur in der Menüleiste.

### Schickt PromptBuddy meine Prompts an einen KI-Dienst?

Nein. PromptBuddy verbindet sich mit keinem KI-Dienst und keinem eigenen Server. Du entscheidest, wo du einen Prompt einfügst oder teilst. Einzelheiten stehen in der [Datenschutzerklärung](PRIVACY.de.md).

## Mehr

- [Funktionsübersicht](README.de.md)
- [Datenschutzerklärung](PRIVACY.de.md)
- [Quellcode](https://github.com/Marcus1068/PromptBuddy) (GPL-3.0)
