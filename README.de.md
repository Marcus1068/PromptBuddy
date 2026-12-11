# PromptBuddy

[English](README.md) | **Deutsch**

PromptBuddy ist eine native App für Mac, iPad und iPhone, mit der du Prompts für KI-Assistenten sammelst, ordnest und mit einem Klick wiederverwendest. Prompts legst du per Copy & Paste an, sortierst sie mit Tags, fasst sie zu Abläufen zusammen und füllst Platzhalter wie `{{Sprache}}` oder `<Projektordner>` vor dem Kopieren aus. Alles wird über iCloud zwischen deinen Geräten synchronisiert.

**[PromptBuddy für iPhone und iPad im App Store laden](https://apps.apple.com/app/promptbuddyapp/id6843298456)**

Gebaut mit SwiftUI, SwiftData und CloudKit im Liquid-Glass-Design von macOS 26 und iOS 26, ohne Fremdbibliotheken.

## Auf einen Blick

- **Sammeln:** Prompts aus der Zwischenablage, aus Dateien, per Drag & Drop, aus Kurzbefehlen oder über das Teilen-Menü anlegen.
- **Ordnen:** Favoriten, farbige Tags, intelligente Ordner, Abläufe und eine Suche mit gelb markierten Fundstellen.
- **Schreibhilfe:** Apple Intelligence schlägt auf dem Gerät eine klarere Fassung eines Prompts vor, dazu Titel und Tags.
- **Code:** Code-Schnipsel in zehn Sprachen neben den Prompts verwalten, mit Syntaxhervorhebung und Zeilennummern.
- **Wiederverwenden:** Kopieren aus der App, aus der Mac-Menüleiste, aus Widgets, aus dem Kontrollzentrum, mit Siri oder aus Spotlight.
- **Ausfüllen:** Platzhalter werden vor dem Kopieren abgefragt, mit Live-Vorschau und zuletzt benutzten Werten.
- **Überall:** Mac, iPad und iPhone mit demselben Datenbestand über iCloud, auf Deutsch und Englisch.

## Erste Schritte

1. Beim ersten Start legt PromptBuddy fünf Beispiel-Prompts an, etwa „Korrekturlesen“, „Code-Review“ und „Artikel zusammenfassen“, mit passenden Tags. Ist auf einem anderen Gerät schon eine Bibliothek in iCloud, wartet die App kurz auf den Sync und fügt keine doppelten Beispiele hinzu.
2. Einen Prompt in die Zwischenablage kopieren und mit ⇧⌘V (oder dem Einfügen-Knopf über der Liste) als neuen Prompt anlegen. Titel und Format (Markdown oder Text) schlägt die App aus dem Text selbst vor.
3. Mit ⇧⌘C oder dem Kopieren-Knopf im Editor wieder in die Zwischenablage holen. Hat der Prompt Platzhalter, fragt die App vorher nach den Werten.

## Funktionen

### Bibliothek und Editor

- **Drei Spalten:** links die Seitenleiste mit *Alle Prompts*, *Favoriten*, *Zuletzt verwendet*, *Ohne Tags*, *Papierkorb*, den intelligenten Ordnern, den Abläufen und den Tags, in der Mitte die Prompt-Liste, rechts der Editor.
- **Listenzeilen** zeigen Titel, eine Vorschau des Textes ohne Markdown-Zeichen, bis zu drei Tags und das Änderungsdatum.
- **Markdown und Text:** Jeder Prompt ist entweder Markdown oder reiner Text. Markdown wird beim Tippen eingefärbt (Überschriften, Hervorhebungen, Code, Listen, Zitate, Links, Platzhalter). Die Vorschau zeigt den Prompt formatiert.
- **Source Code:** Mit *Code* und einer Sprache lassen sich Schnipsel neben den Prompts ablegen: Swift, Python, JavaScript, TypeScript, JSON, YAML, Shell, HTML, CSS oder SQL. Schlüsselwörter, Typen, Strings, Kommentare, Zahlen, Schlüssel und Tags werden in den Farben des Themes eingefärbt, immer in Festbreitenschrift und ohne Autokorrektur. Die Vorschau zeigt den Code mit Zeilennummern, die Statusleiste die Zeile der Einfügemarke statt der Wortzahl. Code wird immer genau so kopiert, wie er dasteht: `{{…}}` ist dort kein Platzhalter, und Snippets werden nicht eingesetzt.
- **Spracherkennung:** Wird Code in einen leeren Eintrag eingefügt, setzt die App die Sprache, etwa Swift oder Python. Das gilt auch für neue Prompts aus der Zwischenablage oder aus Kurzbefehlen und für importierte `.txt`-Dateien. Text mit einem Markdown-Codeblock bleibt Markdown.
- **Als Codeblock kopieren** (⌥⇧⌘C, auch im Kontextmenü) setzt einen Eintrag in einen Markdown-Codeblock mit seiner Sprache, fertig zum Einfügen in einen KI-Chat.
- **Titelvorschlag:** Bleibt der Titel leer, nimmt die App die erste Zeile des Textes ohne Markdown-Zeichen. Bei Code nimmt sie die erste Deklaration, etwa `struct GreetingView`.
- **Statusleiste** unter dem Editor mit Wörtern, Zeichen, geschätzten Token und Änderungsdatum. Das Ausfüll-Fenster zeigt die Schätzung für den fertigen Text. Jedes KI-Modell zählt Token etwas anders, die Zahl ist also ein Anhaltspunkt für lange Prompts, keine genaue Zählung.
- **Informationen** (⌥⌘I): Erstellt, Geändert, wie oft und wann zuletzt verwendet, welche Platzhalter der Prompt hat und in welchen Abläufen er an welcher Stelle steht. Auf dem Mac und iPad als Spalte neben dem Editor, auf dem iPhone als Blatt.
- **Auswahl merken:** Der zuletzt gewählte Prompt ist nach einem Neustart und beim Wechsel in der Seitenleiste wieder ausgewählt.
- **Papierkorb:** Gelöschte Prompts landen ohne Rückfrage im *Papierkorb* und verschwinden aus Listen, Abläufen, Widgets, Spotlight und Kurzbefehlen. Nach 30 Tagen löscht die App sie endgültig. Bis dahin holt *Wiederherstellen* sie zurück, auch an ihre alte Stelle in den Abläufen. *Endgültig löschen …* und *Papierkorb leeren …* fragen vorher nach.
- **Versionsverlauf** (⌥⌘Y): Bevor du einen Prompt bearbeitest, merkt sich die App Titel, Format und Text, bis zu 25 Versionen je Prompt. Der Verlauf zeigt zu jeder Version, welche Zeilen sich seitdem geändert haben, oder die ganze Version. *Wiederherstellen* übernimmt sie; der Stand davor bleibt im Verlauf. Die Versionen synchronisieren über iCloud mit.

### Schreibhilfe mit Apple Intelligence

Auf Geräten mit eingeschalteter Apple Intelligence hilft das Sprachmodell auf dem Gerät beim Schreiben. Nichts verlässt das Gerät; ohne Apple Intelligence erscheinen die Knöpfe nicht.

- **Verbessern** (Zauberstab in der Werkzeugleiste des Editors, auch *Prompt verbessern …* im Menü) schlägt eine klarere, besser gegliederte Fassung eines Markdown- oder Text-Prompts vor. Ein Vergleich zeigt die Zeilen des Originals rot und die des Vorschlags grün, dazu kurze Hinweise, was sich geändert hat. Fehlt im Vorschlag ein Platzhalter oder Snippet, nennt eine Warnung ihn. *Übernehmen* setzt den Vorschlag ein, das Original bleibt im Versionsverlauf. *Neuer Vorschlag* fragt noch einmal.
- **Titel und Tags vorschlagen** (Funkeln neben dem Titel) bietet einen Titel und bis zu drei Tags als Knöpfe an. Ein Tippen übernimmt einen Vorschlag, *Alle übernehmen* alle. Vorhandene Tags werden in ihrer Schreibweise wiederverwendet.
- **Beim Import:** Mit *Einstellungen → Editor → Titel und Tags beim Import vorschlagen* bekommen importierte Dateien ohne Kopfbereich einen vorgeschlagenen Titel und Tags. Standardmäßig aus.

### Intelligente Ordner

- Ein intelligenter Ordner ist eine gespeicherte Suche in der Seitenleiste, etwa „Tag Swift und in den letzten 30 Tagen benutzt“ oder „alle Code-Einträge“. Das **+** neben *Intelligente Ordner* legt einen an, sein Kontextmenü bearbeitet oder löscht ihn.
- **Bedingungen:** hat ein Tag, Format (beliebiger Code, Markdown, Text oder eine Sprache), ist Favorit, in den letzten Tagen benutzt, seit Tagen nicht benutzt, mindestens so oft benutzt, in den letzten Tagen geändert oder erstellt, enthält einen Text. Ein Ordner passt, wenn alle Bedingungen oder eine davon erfüllt sind. Der Editor zeigt beim Bearbeiten, wie viele Prompts passen.
- Die Zahl in der Seitenleiste ist immer aktuell. Wird ein Tag umbenannt, passen sich die Ordner an, die es verwenden.
- Intelligente Ordner werden über den iCloud-Schlüssel-Wert-Speicher abgeglichen. Sie sind nicht Teil eines Backups.

### Suchen, Filtern, Sortieren

- Die Suche durchsucht Titel, Text und Tags. Groß- und Kleinschreibung und Akzente spielen keine Rolle, „uber“ findet also „Über“.
- **Fundstellen werden gelb markiert** wie mit einem Textmarker: in der Liste, im Editor, in der Markdown-Vorschau und in der Menüleisten-Suche. Liegt ein Treffer weit hinten im Text, beginnt die Vorschauzeile der Liste kurz davor.
- Tags lassen sich im Suchfeld als Filter kombinieren.
- Sortiert wird nach Änderungsdatum, Erstelldatum, Titel, letzter Verwendung oder Häufigkeit, jeweils auf- oder absteigend.

### Tags

- Stichworte im Editor eingeben, mehrere mit Komma getrennt. Bestehende Tags werden vorgeschlagen.
- Tags lassen sich umbenennen, einfärben und löschen (Rechtsklick in der Seitenleiste, auf iPhone und iPad gedrückt halten). Die Farbe erscheint in Liste, Seitenleiste und Menüs.
- Doppelte Tags, etwa „swift“ und „Swift“ von zwei Geräten, werden automatisch zusammengeführt. Ein Umbenennen auf einen vorhandenen Namen führt beide Tags zusammen.

### Abläufe

- Prompts, die nacheinander gebraucht werden, bilden einen Ablauf, etwa „Recherche → Gliederung → Text → Korrektur“. Ein Prompt kann in mehreren Abläufen vorkommen.
- Schritte per Drag & Drop ordnen. Prompts aus der Liste auf einen Ablauf in der Seitenleiste ziehen hängt sie hinten an.
- Abläufe haben einen Namen und eine Beschreibung. Umbenennen geht über das Namensfeld oder das Kontextmenü.
- Der **Ablauf-Modus** geht Schritt für Schritt durch: Platzhalter ausfüllen, „Kopieren & weiter“. Werte, die du einmal eingibst, gelten für alle Schritte des Ablaufs.

### Platzhalter

- `{{Name}}` oder `<Name>` im Text wird vor dem Kopieren und Teilen in einem eigenen Fenster abgefragt, mit Live-Vorschau des fertigen Textes. Derselbe Name an mehreren Stellen wird nur einmal abgefragt.
- **Passende Eingabefelder:** Namen wie `<Pfad>`, `<Ordner>` oder `<datei.zip>` bekommen eine Dateiauswahl und nehmen Dateien aus dem Finder per Drag & Drop an. `<URL>` oder `<Link>` wird auf eine gültige Adresse geprüft. Namen wie `<Anzahl>` oder `<Jahr>` bekommen auf iPhone und iPad eine Tastatur mit Ziffern.
- Zuletzt eingegebene Werte werden vorgeschlagen.
- **Standardwerte:** `{{Sprache=Swift}}` ist schon mit „Swift“ ausgefüllt. Der Wert lässt sich ändern oder einfach übernehmen.
- **Auswahllisten:** `{{Ton:förmlich|locker|knapp}}` zeigt statt eines Textfelds eine Auswahl mit diesen Optionen. Die erste ist vorausgewählt.
- **Textbausteine:** `{{>Rolle Experte}}` setzt beim Kopieren, Teilen und Ausfüllen den Text des Prompts mit dem Titel „Rolle Experte“ ein. So stehen wiederkehrende Teile nur an einer Stelle. Bausteine dürfen selbst Platzhalter und Bausteine enthalten. Unbekannte Titel und ein Prompt, der sich selbst einbindet, bleiben unverändert stehen. Im Editor bleibt der Verweis sichtbar.
- **Was als `<Name>` zählt:** Der Name beginnt mit einem Buchstaben oder einer Ziffer und enthält nur Buchstaben, Ziffern, Leerzeichen, `-`, `_` und `.` (höchstens 40 Zeichen, kein Punkt am Ende). So werden `<Projektordner>`, `<datei.zip>`, `<11>` und `<0.12.0>` erkannt.
- **Was unverändert bleibt:** XML-Abschnitte wie `<rules>…</rules>`, HTML-Tags wie `<br>` oder `<details>`, Generics wie `Array<String>`, Links und Mail-Adressen in spitzen Klammern, Pfade wie `<C:\Projekt>`, Pfeile wie `<-` und alles in Markdown-Code.
- Die Erkennung von `<Name>` lässt sich in den Einstellungen unter *Editor* abschalten. Dann zählt nur noch `{{Name}}`.

### Drag & Drop

- Einen Prompt auf *Favoriten*, einen Tag oder einen Ablauf in der Seitenleiste ziehen, um ihn zu markieren, zu taggen oder anzuhängen.
- Einen Prompt in eine andere App ziehen fügt seinen Text ein.
- `.md`- und `.txt`-Dateien oder Ordner auf die Liste ziehen importiert sie.

### Kurzbefehle, Siri und Spotlight

PromptBuddy bringt Aktionen für die Kurzbefehle-App mit, die ohne Einrichtung auch mit Siri und in Spotlight funktionieren:

| Aktion | Was sie tut |
|---|---|
| Prompt kopieren | Kopiert einen Prompt. Ohne Platzhalter im Hintergrund, mit Platzhaltern öffnet sich das Ausfüll-Fenster. |
| Prompt öffnen | Zeigt einen Prompt in der App. |
| Neuer Prompt aus Text | Speichert Text als neuen Prompt, etwa Text, der aus einer anderen App an einen Kurzbefehl geteilt wurde. |
| Prompt-Text holen | Gibt den Text an die nächste Aktion weiter. Platzhalter bleiben stehen, damit der Kurzbefehl sie selbst ersetzen kann. |
| Prompts suchen | Findet Prompts nach Titel, Text oder Tags. |

Siri versteht zum Beispiel „Kopiere Code-Review mit PromptBuddy“ oder „Neuer Prompt in PromptBuddy“. Alle Prompts stehen in der Spotlight-Suche; ein Treffer öffnet den Prompt in der App.

### Widgets und Steuerelemente

- **Widget „Prompts“** (klein, mittel, groß): zeigt Favoriten, zuletzt verwendete Prompts oder die Prompts eines Tags. Ein Tipp kopiert den Prompt, auch wenn die App nicht läuft.
- **Widget „Ein Prompt“**: ein bestimmter Prompt als großer Kopier-Knopf, auf iPhone und iPad auch auf dem Sperrbildschirm.
- **Steuerelement „Prompt kopieren“** für Kontrollzentrum, Sperrbildschirm, Aktionstaste und die Mac-Menüleiste. Es bestätigt das Kopieren kurz mit einem Häkchen.
- **Steuerelement „Neuer Prompt“** öffnet die App mit einem leeren Prompt.
- Prompts mit Platzhaltern öffnen aus Widgets und Steuerelementen die App mit dem Ausfüll-Fenster, weil ein Widget keine Eingaben abfragen kann.

### Mac-Menüleiste

- Über das Symbol in der Menüleiste Prompts suchen und mit einem Klick kopieren, ohne das Hauptfenster zu öffnen. Favoriten und zuletzt benutzte stehen oben, Fundstellen der Suche sind gelb markiert. Prompts mit Platzhaltern werden direkt im Menüleisten-Fenster ausgefüllt.
- **Als Menüleisten-App:** Unter *Einstellungen → Allgemein* lassen sich das Menüleisten-Symbol und das Dock-Symbol getrennt ein- und ausschalten. Ohne Dock-Symbol startet PromptBuddy nur in der Menüleiste. Solange eines seiner Fenster offen ist, erscheint das Dock-Symbol trotzdem, damit Menüs und Tastenkürzel funktionieren. Beide Symbole gleichzeitig ausblenden geht nicht.
- **Bei der Anmeldung starten** lässt sich im selben Tab einschalten. Wartet macOS noch auf deine Erlaubnis, führt ein Knopf direkt zu den Anmeldeobjekten in den Systemeinstellungen.

### Teilen, Import und Export

- **Teilen** über das Teilen-Menü per Mail, Nachrichten oder AirDrop, mit ausgefüllten Platzhaltern. Bei Mail wird der Titel zum Betreff.
- **Import** von `.md`- und `.txt`-Dateien, Quellcode-Dateien wie `.swift`, `.py` oder `.json` oder ganzen Ordnern (⇧⌘I), auch per Drag & Drop. Ordner wie `node_modules`, `build` oder `DerivedData` werden übersprungen.
- **Export** eines Prompts als Datei oder aller Prompts als Ordner (⇧⌘E). Das Dateiformat ist unten beschrieben.

### Backup

*Ablage → Backup erstellen …* (⌥⌘B) sichert alle Prompts mit Tags, Favoriten und Abläufen samt Reihenfolge als ZIP-Datei an einem frei wählbaren Ort. *Backup wiederherstellen …* spielt sie wieder ein. Was schon vorhanden ist, wird erkannt und übersprungen. Danach meldet die App, wie viel importiert wurde.

### Abläufe teilen

Das Kontextmenü eines Ablaufs in der Seitenleiste bietet *Ablauf exportieren …* und *Teilen …*. Beides erzeugt eine ZIP-Datei mit dem Ablauf und nur den Prompts und Tags, die er verwendet, etwa um ihn per AirDrop oder Mail an Kolleg:innen zu schicken. Empfänger importieren sie mit *Importieren …* oder indem sie die Datei auf die Prompt-Liste ziehen. Vorhandene Prompts werden wiederverwendet statt verdoppelt.

### Drucken

*Ablage → Prompt drucken …* (⌘P) druckt den Prompt im Editor. Ist links ein Ablauf gewählt, heißt der Befehl *Ablauf drucken …* und druckt den ganzen Ablauf mit allen Schritten. Beides gibt es auch im Kontextmenü von Prompt und Ablauf.

- Es erscheint das Druckfenster von macOS mit **Seitenvorschau**. Dort lassen sich Drucker, Kopien, Seitenbereich, Papierformat, Ausrichtung und Skalierung wählen, oder der Ausdruck wird über das Menü *PDF* als PDF gesichert. Der Dateiname ist der Titel.
- **Markdown wird gesetzt**, nicht roh gedruckt: Überschriften, fett, kursiv, Listen mit Aufzählungspunkten, Zitate, Trennlinien und Code in Festbreitenschrift auf grauem Grund. Bei Links steht die Adresse in Klammern dahinter. Reiner Text wird unverändert gedruckt, Source Code als Block in Festbreitenschrift.
- Ein Ablauf beginnt mit Name und Notizen. Danach folgt jeder Schritt mit eigener Überschrift, seiner Notiz und dem Prompt.
- Im Bereich **PromptBuddy** des Druckfensters lässt sich wählen, ob Tags, Format und Änderungsdatum mitgedruckt werden, ob Platzhalter fett auf hellem Grund hervorgehoben werden und ob jeder Schritt eines Ablaufs auf einer neuen Seite beginnt. Die Vorschau zeigt Änderungen sofort, die Wahl bleibt für das nächste Mal.
- Gedruckt wird immer dunkel auf weiß, unabhängig von Farbthema und Dunkelmodus. Unten auf jeder Seite stehen Titel und Seitenzahl, solange „Kopf- und Fußzeilen“ im Druckfenster eingeschaltet ist.
- **iPhone und iPad:** *Drucken …* im Kontextmenü von Prompt oder Ablauf, auf dem iPad mit Tastatur auch ⌘P, öffnet den Druckdialog des Systems mit Seitenvorschau. Von dort wird gedruckt oder als PDF in Dateien gesichert. Der Text wird genauso gesetzt. Die Optionen stehen in den Einstellungen unter *Drucken*.
- *Ablage → Seite einrichten …* (⇧⌘P) legt Papierformat und Ausrichtung fest.

### Darstellung

- **Farbthemen:** Sieben Themen stehen zur Wahl: System, Polarlicht, Ozean, Abendrot, Wald, Lavendel und Graphit. Ein Thema färbt Akzente, Fensterhintergrund, Listenzeilen und die Markdown-Hervorhebung.
- Hell, Dunkel oder wie das System, und die Stärke des farbigen Hintergrunds lassen sich getrennt einstellen.
- **Editor:** Markdown-Hervorhebung ein- und ausschalten, Festbreitenschrift für Markdown, Erkennung von `<Name>`-Platzhaltern, Titel und Tags beim Import vorschlagen.

### Sprachen und iCloud

- Deutsch und Englisch. Die App folgt der Systemsprache. Alle Texte stehen in den String-Katalogen `PromptBuddy/Localizable.xcstrings` und `PromptBuddyWidgets/Localizable.xcstrings`.
- Alles liegt in der privaten CloudKit-Datenbank. Ein Symbol unten in der Seitenleiste zeigt den Sync-Status; ein Klick darauf erklärt ihn.

## iPad und iPhone

Die iOS-App hat dieselben Funktionen und denselben Datenbestand wie die Mac-App. Unterschiede:

- Das iPad zeigt drei Spalten wie der Mac, das iPhone navigiert von der Seitenleiste über die Liste zum Editor.
- Auf dem faltbaren iPhone Duo wechselt die App beim Auf- und Zuklappen ohne Neustart zwischen einer Spalte und Liste plus Editor. Auswahl, Eingaben und offene Fenster bleiben dabei erhalten.
- Einstellungen und *Über PromptBuddy* stehen im Menü *Mehr* unten in der Seitenleiste. Mit Tastatur am iPad gehen auch ⌘, und die Menübefehle.
- Löschen geht per Wischgeste in der Liste und in Abläufen, jeweils mit Rückfrage.
- Die Tastatur lässt sich mit „Fertig“ über der Tastatur oder durch Wischen nach unten ausblenden.
- Teilen nutzt das iOS-Teilen-Menü. Im Ausfüll-Fenster stehen Liste und Vorschau auf dem iPhone untereinander, zuletzt benutzte Werte gibt es über das Uhr-Symbol.
- Bei Platzhaltern wie `<Pfad>` übernimmt die Dateiauswahl den Dateinamen, weil iOS keine festen Pfade kennt.
- Menüleiste, Anmeldestart, „Seite einrichten“ und Fenster-Positionen gibt es nur auf dem Mac.

## Tastenkürzel

| Kürzel | Aktion |
|---|---|
| ⌘N | Neuer Prompt |
| ⇧⌘V | Neuer Prompt aus der Zwischenablage |
| ⇧⌘N | Neuer Ablauf |
| ⇧⌘C | Prompt kopieren |
| ⌥⇧⌘C | Als Codeblock kopieren |
| ⌘D | Favorit an/aus |
| ⇧⌘I | Importieren |
| ⇧⌘E | Alle Prompts exportieren |
| ⌥⌘B | Backup erstellen |
| ⌘P | Prompt oder Ablauf drucken |
| ⇧⌘P | Seite einrichten (Mac) |
| ⌥⌘I | Informationen ein-/ausblenden |
| ⌥⌘Y | Versionsverlauf |
| ⌘, | Einstellungen |
| ⌫ | Ausgewählten Prompt in den Papierkorb legen oder Schritt entfernen |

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

Source Code wird ohne Kopfbereich exportiert, damit `Begruessung.swift` gültiger Code bleibt. Der Titel kommt aus dem Dateinamen, die Sprache aus der Endung; Tags und Favorit bleiben nur im Backup erhalten.

### Backup

Ein Backup ist eine ZIP-Datei mit zwei Teilen:

- `backup.json` enthält alles für die Wiederherstellung: Prompts mit Tags, Favorit, Nutzungszähler und Datumsangaben, Tag-Farben und Abläufe mit ihren Schritten in der richtigen Reihenfolge.
- `Prompts/` enthält jeden Prompt zusätzlich als lesbare Datei im oben beschriebenen Format.

Beim Wiederherstellen gelten diese Regeln für doppelte Einträge:

- Ein Prompt mit gleichem Titel und Text wird übersprungen.
- Tags werden über ihren Namen zugeordnet, ohne Rücksicht auf Groß- und Kleinschreibung.
- Ein Ablauf mit gleichem Namen und denselben Prompts in derselben Reihenfolge wird übersprungen.

Bestehende Einträge werden nie verändert oder gelöscht.

### Links in die App

Widgets öffnen Prompts über eigene Links, die auch aus anderen Apps funktionieren:

- `promptbuddy://prompt/<ID>` zeigt einen Prompt.
- `promptbuddy://fill/<ID>` zeigt einen Prompt und kopiert ihn; hat er Platzhalter, fragt die App vorher nach den Werten.

Die ID ist die geräteübergreifende Kennung des Prompts, die auch Kurzbefehle verwenden.

## Voraussetzungen

- macOS 26 oder neuer, iOS/iPadOS 26 oder neuer
- Xcode 27 oder neuer
- Für iCloud-Sync: ein kostenpflichtiger Apple-Developer-Account

## Einrichtung

1. Repository klonen und `PromptBuddy.xcodeproj` in Xcode öffnen.
2. Unter *Signing & Capabilities* bei allen Targets das eigene Team wählen: *PromptBuddy* (Mac), *PromptBuddyiOS* (iPad und iPhone) und die beiden Widget-Erweiterungen.
3. Wer das Projekt unter einem anderen Account baut, braucht eigene Kennungen:
   - Bundle-ID in den App-Targets ändern, auf denselben Wert (Universal Purchase: eine App-Store-App für alle Plattformen), und die Widget-Erweiterungen entsprechend
   - im Abschnitt *iCloud* einen neuen Container anlegen und in beiden App-Targets auswählen
   - den Namen in `PromptBuddy/App/PersistenceController.swift` (`cloudKitContainerIdentifier`) eintragen
   - eine eigene App Group für App und Widgets anlegen und in `Shared/AppGroup.swift` eintragen
4. Schema *PromptBuddy* oder *PromptBuddyiOS* wählen und mit ⌘R starten. iCloud-Sync zwischen Geräten lässt sich nur auf echten Geräten mit demselben Apple-Account prüfen, nicht im Simulator.

Ohne Team-Signierung läuft die App trotzdem, speichert dann aber nur lokal. Das iCloud-Symbol in der Seitenleiste zeigt das an.

Vor einer Verteilung per TestFlight oder App Store muss das CloudKit-Schema einmal in der [CloudKit Console](https://icloud.developer.apple.com) mit *Deploy Schema Changes* nach Production übertragen werden.

Das Datenmodell ist versioniert (`PromptBuddy/Models/SchemaV1.swift`, `SchemaV2.swift`, `PromptBuddyMigrationPlan.swift`). Version 2 bringt den Papierkorb (`Prompt.deletedAt`) und den Versionsverlauf (`PromptRevision`); Version 1 behält eingefrorene Kopien ihrer Modelle. Weil der Speicher mit CloudKit synchronisiert, darf eine neue Version nur etwas hinzufügen: neue optionale Eigenschaften, Eigenschaften mit Standardwert oder neue Modelle mit optionalen Beziehungen. Eine Eigenschaft umzubenennen oder zu entfernen bricht den Sync mit Geräten, auf denen noch eine ältere Version läuft. Nach dem Ausliefern einer neuen Version muss das CloudKit-Schema erneut nach Production übertragen werden.

Den Start bei der Anmeldung prüft man am besten mit einer App in `/Applications`. Ein Build aus DerivedData meldet einen Pfad an, der sich mit jedem Build ändert.

## Projektstruktur

Der Ordner `PromptBuddy` enthält den gemeinsamen Code beider Apps, nach Funktionen gegliedert. Was nur auf dem Mac gebraucht wird (Menüleiste, Druckfenster, Einstellungsfenster, Fenster-Positionen, macOS-Teilen-Menü), ist vom iOS-Target ausgenommen oder steht hinter `#if os(macOS)`. Kleine Unterschiede regeln die Helfer in `Utilities/View+Platform.swift`.

| Ordner | Inhalt |
|---|---|
| `PromptBuddy/App` | App-Einstieg, Menübefehle, Datenspeicher und iCloud-Status |
| `PromptBuddy/Models` | SwiftData-Modelle `Prompt`, `PromptTag`, `PromptSequence`, `SequenceStep` und `PromptRevision`, die Schema-Versionen und der Migrationsplan |
| `PromptBuddy/Library` | Seitenleiste, Prompt-Liste, Filtern, Sortieren, Beispiel-Prompts und der zentrale `LibraryModel` |
| `PromptBuddy/Editor` | Editor, Kopfbereich, Vorschau, Informationen und Statusleiste |
| `PromptBuddy/Highlighting` | Markdown-Tokenizer, Einfärbung, Vorschautext und Suchmarkierung |
| `PromptBuddy/Tags` | Tag-Eingabe, Normalisierung und Zusammenführen |
| `PromptBuddy/Sequences` | Abläufe und Ablauf-Modus |
| `PromptBuddy/Trash` | Papierkorb: in den Papierkorb legen, wiederherstellen, nach 30 Tagen endgültig löschen |
| `PromptBuddy/History` | Versionsverlauf: Versionen festhalten, Zeilenvergleich, Wiederherstellen |
| `PromptBuddy/Placeholders` | Erkennen und Ausfüllen von `{{Platzhaltern}}` und `<Platzhaltern>`, Ausfüll-Fenster und Teilen |
| `PromptBuddy/DragAndDrop` | Ziehen von Prompts auf Favoriten, Tags, Abläufe und in andere Apps |
| `PromptBuddy/Intents` | Kurzbefehle, Siri und Spotlight |
| `PromptBuddy/Widgets` | Aktualisieren der Daten, die Widgets lesen |
| `PromptBuddy/MenuBar` | Menüleisten-Fenster, Menüleisten-App und Start bei der Anmeldung (nur Mac) |
| `PromptBuddy/ImportExport` | Lesen und Schreiben von Prompt-Dateien |
| `PromptBuddy/Backup` | Backup als ZIP-Datei erstellen und wiederherstellen |
| `PromptBuddy/Printing` | Drucken von Prompts und Abläufen: Satz des Textes auf dem Mac und als HTML für iPhone und iPad, Seitenumbruch, Druckoptionen |
| `PromptBuddy/Theme` | Farbthemen, Fensterhintergrund und gespeicherte Darstellungseinstellungen |
| `PromptBuddy/Settings` | Einstellungsfenster: Allgemein, Darstellung, Editor |
| `PromptBuddy/About` | Fenster *Über PromptBuddy* |
| `PromptBuddy/Utilities` | Zwischenablage, Layout- und Plattform-Helfer, Vorschaudaten |
| `PromptBuddyiOS` | App-Einstieg, Einstellungs- und Info-Blatt, Zwischenablage und Teilen für iPad und iPhone |
| `PromptBuddyWidgets` | Widgets und Steuerelemente, gemeinsam für Mac und iOS |
| `Shared` | Code, den App und Widgets teilen: App Group, Widget-Daten, Links und Widget-Aktionen |

## Tests

Die Kernlogik ist mit Swift Testing abgedeckt: Platzhalter, Markdown-Tokenizer und Vorschautext, Suchmarkierung, Token-Schätzung, Farbthemen, Tags, Filtern und Sortieren, Dateiformat, Abläufe, Drag & Drop, Druck-Layout, Seitenumbruch und HTML-Ausdruck, Kurzbefehle, Links, Widgets, Menüleisten-Einstellungen sowie Backup und ZIP-Archiv. Ausführen in Xcode mit ⌘U oder im Terminal:

```bash
xcodebuild test -project PromptBuddy.xcodeproj -scheme PromptBuddy -destination 'platform=macOS' -only-testing:PromptBuddyTests
```

Die Tests verwenden einen Speicher nur im Arbeitsspeicher und berühren weder echte Daten noch die echten Anmeldeobjekte.

Der Code wird mit [SwiftLint](https://github.com/realm/SwiftLint) geprüft:

```bash
swiftlint
```

## Datenschutz

PromptBuddy erhebt keine Daten: keine Analyse, kein Tracking, keine Werbung. Deine Prompts bleiben auf deinen Geräten und in deinem eigenen iCloud-Account. Einzelheiten stehen in der [Datenschutzerklärung](PRIVACY.de.md). Hilfe gibt es auf der [Support-Seite](SUPPORT.de.md).

## Lizenz

Copyright © 2026 Marcus Deuß

PromptBuddy ist freie Software: Sie können sie unter den Bedingungen der [GNU General Public License](https://www.gnu.org/licenses/gpl-3.0.html), wie von der Free Software Foundation veröffentlicht, weitergeben und/oder verändern, entweder gemäß Version 3 der Lizenz oder (nach Ihrer Wahl) jeder späteren Version (`SPDX-License-Identifier: GPL-3.0-or-later`).

PromptBuddy wird in der Hoffnung verbreitet, dass es nützlich ist, aber **ohne jede Gewährleistung** – sogar ohne die implizite Gewährleistung der Marktfähigkeit oder der Eignung für einen bestimmten Zweck. Einzelheiten stehen in der GNU General Public License. Jede Quelldatei trägt einen entsprechenden Lizenzhinweis; den vollständigen Lizenztext enthält die Datei [LICENSE](LICENSE).
