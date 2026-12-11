# PromptBuddy

**English** | [Deutsch](README.de.md)

PromptBuddy is a native app for Mac, iPad and iPhone that collects your prompts for AI assistants, keeps them organized and lets you reuse them with a single click. Paste prompts in, sort them with tags, group them into sequences and fill in placeholders like `{{Language}}` or `<ProjectFolder>` before copying. Everything syncs between your devices through iCloud.

**[Download PromptBuddy for iPhone and iPad on the App Store](https://apps.apple.com/app/promptbuddyapp/id6843298456)**

Built with SwiftUI, SwiftData and CloudKit in the Liquid Glass design of macOS 26 and iOS 26, without third-party libraries.

## At a Glance

- **Collect:** Create prompts from the clipboard, from files, by drag and drop, from Shortcuts or through the share sheet.
- **Organize:** Favorites, colored tags, smart folders, sequences and a search that marks matches in yellow.
- **Writing help:** Apple Intelligence on your device suggests a clearer version of a prompt, a title and tags.
- **Code:** Keep code snippets in ten languages next to your prompts, with syntax highlighting and line numbers.
- **Reuse:** Copy from the app, the Mac menu bar, widgets, Control Center, Siri or Spotlight.
- **Fill in:** Placeholders are asked for before copying, with a live preview and recently used values.
- **Everywhere:** Mac, iPad and iPhone share the same library through iCloud, in English and German.

## Getting Started

1. On first launch, PromptBuddy adds five sample prompts, such as “Proofread”, “Code Review” and “Summarize Article”, with matching tags. If a library already exists in iCloud on another device, the app waits briefly for the sync and doesn't add duplicate samples.
2. Copy a prompt to the clipboard and press ⇧⌘V (or the paste button above the list) to save it as a new prompt. The app suggests the title and format (Markdown or plain text) from the text itself.
3. Press ⇧⌘C or the copy button in the editor to put it back on the clipboard. If the prompt has placeholders, the app asks for their values first.

## Features

### Library and Editor

- **Three columns:** the sidebar on the left with *All Prompts*, *Favorites*, *Recently Used*, *Untagged*, *Trash*, the smart folders, the sequences and the tags; the prompt list in the middle; the editor on the right.
- **List rows** show the title, a preview of the text without Markdown characters, up to three tags and the date of the last change.
- **Markdown and plain text:** Each prompt is either Markdown or plain text. Markdown is highlighted as you type (headings, emphasis, code, lists, quotes, links, placeholders). The preview shows the prompt formatted.
- **Source code:** Choose *Code* and a language to keep snippets next to your prompts: Swift, Python, JavaScript, TypeScript, JSON, YAML, Shell, HTML, CSS or SQL. Keywords, types, strings, comments, numbers, keys and tags are colored in the theme's colors, always in a monospaced font and without autocorrection. The preview shows the code with line numbers, and the status bar shows the cursor's line instead of the word count. Code is always copied exactly as written: `{{…}}` is no placeholder there, and snippets aren't inserted.
- **Language detection:** Pasting code into an empty entry sets its language, for example Swift or Python. The same goes for new prompts from the clipboard or Shortcuts and for imported `.txt` files. Text with a Markdown code block stays Markdown.
- **Copy as Code Block** (⌥⇧⌘C, also in the context menu) wraps an entry in a Markdown code block tagged with its language, ready to paste into a chat with an AI.
- **Suggested title:** If the title is left empty, the app uses the first line of the text without Markdown characters. For code it takes the first declaration, such as `struct GreetingView`.
- **Status bar** below the editor with words, characters, an estimated token count and the date of the last change. The fill-in window shows the estimate for the finished text. Every AI model counts tokens a little differently, so it is a guide for long prompts, not an exact count.
- **Info** (⌥⌘I): created, modified, how often and when last used, which placeholders the prompt has, and in which sequences it appears at which step. A column next to the editor on Mac and iPad, a sheet on iPhone.
- **Remembered selection:** The last selected prompt is selected again after a relaunch and when switching sections in the sidebar.
- **Trash:** Deleted prompts go to the *Trash* without a question and disappear from lists, sequences, widgets, Spotlight and Shortcuts. After 30 days the app deletes them for good. Until then *Restore* brings them back, including their old place in sequences. *Delete Permanently…* and *Empty Trash…* ask first.
- **Version history** (⌥⌘Y): Before you edit a prompt, the app keeps its title, format and text, up to 25 versions per prompt. For each version the history shows which lines have changed since, or the whole version. *Restore* takes it back; the state before stays in the history. Versions sync through iCloud.

### Writing Help with Apple Intelligence

On devices with Apple Intelligence turned on, the language model on the device helps with writing. Nothing leaves the device, and without Apple Intelligence the buttons don't appear.

- **Improve** (wand in the editor toolbar, also *Improve Prompt…* in the menu) suggests a clearer, better structured version of a Markdown or text prompt. A comparison shows the lines of the original in red and those of the suggestion in green, with short notes on what changed. If the suggestion lost a placeholder or snippet, a warning names it. *Apply* takes it over; the original stays in the version history. *New Suggestion* asks again.
- **Suggest Title and Tags** (sparkles next to the title) offers a title and up to three tags as buttons. A tap takes over one suggestion, *Apply All* takes all of them. Existing tags are reused in their spelling.
- **On import:** With *Settings → Editor → Suggest titles and tags on import*, imported files without a header get a suggested title and tags. Off by default.

### Smart Folders

- A smart folder is a saved search in the sidebar, such as “tag Swift and used in the last 30 days” or “all code entries”. The **+** next to *Smart Folders* creates one; its context menu edits or deletes it.
- **Conditions:** has a tag, format (any code, Markdown, text or one language), is a favorite, used in the last days, not used for days, used at least a number of times, modified or created in the last days, contains a text. A folder matches when all conditions or any of them are met. The editor shows how many prompts match while you edit.
- The count in the sidebar is always current. Renaming a tag updates the folders that use it.
- Smart folders sync through iCloud key-value storage. They aren't part of a backup.

### Search, Filter, Sort

- Search looks through titles, text and tags. Case and accents don't matter, so “uber” finds “Über”.
- **Matches are marked in yellow** like with a highlighter: in the list, the editor, the Markdown preview and the menu bar search. If a match is far into the text, the list's preview line starts shortly before it.
- Tags can be combined as filters in the search field.
- Sort by date modified, date created, title, last use or frequency, ascending or descending.

### Tags

- Type tags in the editor, several separated by commas. Existing tags are suggested.
- Tags can be renamed, colored and deleted (right-click in the sidebar, or touch and hold on iPhone and iPad). The color shows in the list, the sidebar and menus.
- Duplicate tags, such as “swift” and “Swift” from two devices, are merged automatically. Renaming a tag to an existing name merges both tags.

### Sequences

- Prompts used one after another form a sequence, for example “Research → Outline → Draft → Proofread”. A prompt can be part of several sequences.
- Reorder steps by drag and drop. Dragging prompts from the list onto a sequence in the sidebar appends them.
- Sequences have a name and a description. Rename them in the name field or from the context menu.
- **Running a sequence** (*Start Sequence*) goes through it step by step: fill in placeholders, then *Copy & Continue*. Values you enter once apply to all steps of the sequence.

### Placeholders

- `{{Name}}` or `<Name>` in the text is asked for in its own window before copying and sharing, with a live preview of the finished text. The same name in several places is asked for only once.
- **Matching input fields:** Names like `<Path>`, `<Folder>` or `<file.zip>` get a file picker and accept files dropped from Finder. `<URL>` or `<Link>` is checked for a valid address. Names like `<Count>` or `<Year>` get a keyboard with digits on iPhone and iPad. English and German names are recognized.
- Recently entered values are suggested.
- **Default values:** `{{Language=Swift}}` starts with "Swift" already filled in. It can be changed or left as it is.
- **Choices:** `{{Tone:formal|casual|short}}` shows a picker with these options instead of a text field. The first option is preselected.
- **Snippets:** `{{>Role Expert}}` inserts the text of the prompt titled "Role Expert" when copying, sharing and filling in, so recurring parts are kept in one place. Snippets can contain placeholders and other snippets. Unknown titles and a prompt that includes itself stay as written. The editor keeps showing the reference.
- **What counts as `<Name>`:** The name starts with a letter or digit and contains only letters, digits, spaces, `-`, `_` and `.` (at most 40 characters, no period at the end). So `<ProjectFolder>`, `<file.zip>`, `<11>` and `<0.12.0>` are recognized.
- **What stays as written:** XML sections like `<rules>…</rules>`, HTML tags like `<br>` or `<details>`, generics like `Array<String>`, links and email addresses in angle brackets, paths like `<C:\Project>`, arrows like `<-` and anything in Markdown code.
- Recognizing `<Name>` can be turned off in Settings under *Editor*. Then only `{{Name}}` counts.

### Drag and Drop

- Drag a prompt onto *Favorites*, a tag or a sequence in the sidebar to mark it as a favorite, tag it or append it.
- Drag a prompt into another app to insert its text.
- Drop `.md` and `.txt` files or folders onto the list to import them.

### Shortcuts, Siri and Spotlight

PromptBuddy comes with actions for the Shortcuts app that also work with Siri and in Spotlight without any setup:

| Action | What it does |
|---|---|
| Copy Prompt | Copies a prompt. Without placeholders in the background; with placeholders, the fill-in window opens. |
| Open Prompt | Shows a prompt in the app. |
| New Prompt from Text | Saves text as a new prompt, such as text shared to a shortcut from another app. |
| Get Prompt Text | Passes the text on to the next action. Placeholders stay in place, so the shortcut can replace them itself. |
| Search Prompts | Finds prompts by title, text or tags. |

Siri understands, for example, “Copy Code Review with PromptBuddy” or “New prompt in PromptBuddy”. All prompts appear in Spotlight search; a result opens the prompt in the app.

### Widgets and Controls

- **“Prompts” widget** (small, medium, large): shows favorites, recently used prompts or the prompts of a tag. A tap copies the prompt, even when the app isn't running.
- **“Single Prompt” widget:** one prompt as a large copy button, on iPhone and iPad also on the Lock Screen.
- **“Copy Prompt” control** for Control Center, the Lock Screen, the Action button and the Mac menu bar. It briefly confirms the copy with a checkmark.
- **“New Prompt” control** opens the app with an empty prompt.
- Prompts with placeholders open the app with the fill-in window from widgets and controls, because a widget can't ask for input.

### Mac Menu Bar

- Search prompts from the menu bar icon and copy them with one click, without opening the main window. Favorites and recently used prompts are at the top, search matches are marked in yellow. Prompts with placeholders are filled in right in the menu bar window.
- **As a menu bar app:** Under *Settings → General*, the menu bar icon and the Dock icon can be turned on and off separately. Without the Dock icon, PromptBuddy runs in the menu bar only. While one of its windows is open, the Dock icon still appears, so menus and keyboard shortcuts work. Both icons can't be hidden at the same time.
- **Launch at Login** can be turned on in the same tab. If macOS is still waiting for your approval, a button leads straight to Login Items in System Settings.

### Sharing, Import and Export

- **Share** through the share menu by Mail, Messages or AirDrop, with placeholders filled in. In Mail, the title becomes the subject.
- **Import** `.md` and `.txt` files, source code files such as `.swift`, `.py` or `.json`, or whole folders (⇧⌘I), also by drag and drop. Folders like `node_modules`, `build` or `DerivedData` are skipped.
- **Export** a prompt as a file or all prompts as a folder (⇧⌘E). The file format is described below.

### Backup

*File → Create Backup…* (⌥⌘B) saves all prompts with tags, favorites and sequences, including their order, as a ZIP file to a location of your choice. *Restore Backup…* brings them back. Anything that already exists is recognized and skipped. Afterwards the app reports how much was imported.

### Sharing sequences

The context menu of a sequence in the sidebar offers *Export Sequence…* and *Share…*. Both create a ZIP file with the sequence and only the prompts and tags it uses, for example to send it to a colleague by AirDrop or Mail. The receiver imports it with *Import…* or by dropping it on the prompt list. Prompts that already exist are reused instead of duplicated.

### Printing

*File → Print Prompt…* (⌘P) prints the prompt in the editor. When a sequence is selected in the sidebar, the command reads *Print Sequence…* and prints the whole sequence with all its steps. Both are also in the context menus of prompts and sequences.

- The standard macOS Print panel opens with a **page preview**. Choose the printer, copies, page range, paper size, orientation and scaling there, or save the printout as PDF from the *PDF* menu. The file name is the title.
- **Markdown is typeset**, not printed raw: headings, bold, italic, bulleted lists, quotes, rules and code in a monospaced font on a gray background. Links print their address in parentheses. Plain text is printed as written, source code as a block in a monospaced font.
- A sequence starts with its name and notes, followed by each step with its own heading, its note and the prompt.
- In the **PromptBuddy** section of the Print panel, choose whether tags, format and date modified are printed, whether placeholders are highlighted in bold on a light background, and whether each step of a sequence starts on a new page. The preview updates right away, and your choice is kept for next time.
- Printouts are always dark on white, regardless of theme and Dark Mode. The bottom of each page shows the title and page number, as long as headers and footers are turned on in the Print panel.
- **iPhone and iPad:** *Print…* in the context menu of a prompt or sequence, or ⌘P with a keyboard on iPad, opens the system print dialog with its page preview. From there you can print or save a PDF to Files. The printout is typeset the same way. The options are in Settings under *Print*.
- *File → Page Setup…* (⇧⌘P) sets the paper size and orientation.

### Appearance

- **Themes:** Seven themes to choose from: System, Aurora, Ocean, Sunset, Forest, Lavender and Graphite. A theme colors the accents, window background, list rows and Markdown highlighting.
- Light, Dark or matching the system, and the strength of the colored background, can be set separately.
- **Editor:** Turn Markdown highlighting on and off, use a monospaced font for Markdown, recognize `<Name>` placeholders, suggest titles and tags on import.

### Languages and iCloud

- English and German. The app follows the system language. All text lives in the string catalogs `PromptBuddy/Localizable.xcstrings` and `PromptBuddyWidgets/Localizable.xcstrings`.
- Everything is stored in your private CloudKit database. An icon at the bottom of the sidebar shows the sync status; clicking it explains the status.

## iPad and iPhone

The iOS app has the same features and the same library as the Mac app. Differences:

- iPad shows three columns like the Mac; iPhone navigates from the sidebar through the list to the editor.
- On the foldable iPhone Duo, the app switches between one column and list plus editor when folding and unfolding, without relaunching. Selection, input and open windows are kept.
- Settings and *About PromptBuddy* are in the *More* menu at the bottom of the sidebar. With a keyboard on iPad, ⌘, and the menu commands work as well.
- Delete with a swipe in the list and in sequences, each with a confirmation.
- Hide the keyboard with *Done* above the keyboard or by swiping down.
- Sharing uses the iOS share sheet. In the fill-in window on iPhone, the list and the preview are stacked; recently used values are behind the clock icon.
- For placeholders like `<Path>`, the file picker inserts the file name, because iOS has no fixed paths.
- The menu bar, launch at login, Page Setup and window positions are Mac only.

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| ⌘N | New prompt |
| ⇧⌘V | New prompt from clipboard |
| ⇧⌘N | New sequence |
| ⇧⌘C | Copy prompt |
| ⌥⇧⌘C | Copy as code block |
| ⌘D | Toggle favorite |
| ⇧⌘I | Import |
| ⇧⌘E | Export all prompts |
| ⌥⌘B | Create backup |
| ⌘P | Print prompt or sequence |
| ⇧⌘P | Page setup (Mac) |
| ⌥⌘I | Show or hide info |
| ⌥⌘Y | Version history |
| ⌘, | Settings |
| ⌫ | Move selected prompt to the trash or remove step |

## File Format

Exported prompts are regular Markdown or text files with an optional header, so tags and favorites are kept when importing them again:

```markdown
---
title: Code Review
format: markdown
favorite: true
tags: [Swift, Review]
---
Review the following {{Language}} code for bugs and readability.
```

Files without a header are imported as well. The file name then becomes the title, and the extension sets the format.

Source code is exported without a header, so `Greeting.swift` stays valid code. Its title comes from the file name and its language from the extension; tags and the favorite flag are kept in backups only.

### Backup

A backup is a ZIP file with two parts:

- `backup.json` holds everything needed to restore: prompts with tags, favorite flag, use count and dates, tag colors, and sequences with their steps in the right order.
- `Prompts/` additionally holds every prompt as a readable file in the format described above.

When restoring, these rules apply to duplicates:

- A prompt with the same title and text is skipped.
- Tags are matched by name, ignoring case.
- A sequence with the same name and the same prompts in the same order is skipped.

Existing entries are never changed or deleted.

### Links into the App

Widgets open prompts through their own links, which also work from other apps:

- `promptbuddy://prompt/<ID>` shows a prompt.
- `promptbuddy://fill/<ID>` shows a prompt and copies it; if it has placeholders, the app asks for their values first.

The ID is the prompt's identifier that is the same on every device, which Shortcuts uses as well.

## Requirements

- macOS 26 or later, iOS/iPadOS 26 or later
- Xcode 27 or later
- For iCloud sync: a paid Apple Developer account

## Setup

1. Clone the repository and open `PromptBuddy.xcodeproj` in Xcode.
2. Under *Signing & Capabilities*, choose your team for all targets: *PromptBuddy* (Mac), *PromptBuddyiOS* (iPad and iPhone) and the two widget extensions.
3. To build the project under a different account, you need your own identifiers:
   - change the bundle ID of the app targets to the same value (Universal Purchase: one App Store app for all platforms), and the widget extensions to match
   - create a new container in the *iCloud* section and select it in both app targets
   - enter its name in `PromptBuddy/App/PersistenceController.swift` (`cloudKitContainerIdentifier`)
   - create your own App Group for the app and widgets and enter it in `Shared/AppGroup.swift`
4. Choose the *PromptBuddy* or *PromptBuddyiOS* scheme and run with ⌘R. iCloud sync between devices can only be tested on real devices with the same Apple Account, not in the Simulator.

Without team signing, the app still runs but stores data locally only. The iCloud icon in the sidebar shows this.

Before distributing through TestFlight or the App Store, deploy the CloudKit schema to Production once in the [CloudKit Console](https://icloud.developer.apple.com) with *Deploy Schema Changes*.

The data model is versioned (`PromptBuddy/Models/SchemaV1.swift`, `SchemaV2.swift`, `PromptBuddyMigrationPlan.swift`). Version 2 adds the trash (`Prompt.deletedAt`) and the version history (`PromptRevision`); version 1 keeps frozen copies of its models. Because the store syncs with CloudKit, a new version may only add: new optional properties, properties with a default value, or new models with optional relationships. Renaming or removing a property breaks syncing with devices that still run an older version. After shipping a new version, deploy the CloudKit schema to Production again.

Launch at login is best tested with the app in `/Applications`. A build from DerivedData registers a path that changes with every build.

## Project Structure

The `PromptBuddy` folder holds the code shared by both apps, organized by feature. What only the Mac needs (menu bar, Print panel, settings window, window positions, macOS share menu) is excluded from the iOS target or wrapped in `#if os(macOS)`. Small differences are handled by the helpers in `Utilities/View+Platform.swift`.

| Folder | Contents |
|---|---|
| `PromptBuddy/App` | App entry point, menu commands, data store and iCloud status |
| `PromptBuddy/Models` | SwiftData models `Prompt`, `PromptTag`, `PromptSequence`, `SequenceStep` and `PromptRevision`, the schema versions and the migration plan |
| `PromptBuddy/Library` | Sidebar, prompt list, filtering, sorting, sample prompts and the central `LibraryModel` |
| `PromptBuddy/Editor` | Editor, header, preview, info and status bar |
| `PromptBuddy/Highlighting` | Markdown tokenizer, highlighting, preview text and search marking |
| `PromptBuddy/Tags` | Tag input, normalization and merging |
| `PromptBuddy/Sequences` | Sequences and running them step by step |
| `PromptBuddy/Trash` | Trash: moving prompts there, restoring them, deleting them for good after 30 days |
| `PromptBuddy/History` | Version history: keeping versions, line comparison, restoring |
| `PromptBuddy/Placeholders` | Finding and filling in `{{placeholders}}` and `<placeholders>`, fill-in window and sharing |
| `PromptBuddy/DragAndDrop` | Dragging prompts onto favorites, tags, sequences and into other apps |
| `PromptBuddy/Intents` | Shortcuts, Siri and Spotlight |
| `PromptBuddy/Widgets` | Updating the data that widgets read |
| `PromptBuddy/MenuBar` | Menu bar window, menu bar app and launch at login (Mac only) |
| `PromptBuddy/ImportExport` | Reading and writing prompt files |
| `PromptBuddy/Backup` | Creating and restoring backups as ZIP files |
| `PromptBuddy/Printing` | Printing prompts and sequences: typesetting on the Mac and as HTML for iPhone and iPad, page breaks, print options |
| `PromptBuddy/Theme` | Themes, window background and stored appearance settings |
| `PromptBuddy/Settings` | Settings window: General, Appearance, Editor |
| `PromptBuddy/About` | *About PromptBuddy* window |
| `PromptBuddy/Utilities` | Clipboard, layout and platform helpers, preview data |
| `PromptBuddyiOS` | App entry point, settings and info sheet, clipboard and sharing for iPad and iPhone |
| `PromptBuddyWidgets` | Widgets and controls, shared by Mac and iOS |
| `Shared` | Code shared by the app and widgets: App Group, widget data, links and widget actions |

## Tests

The core logic is covered with Swift Testing: placeholders, Markdown tokenizer and preview text, search marking, token estimate, themes, tags, filtering and sorting, file format, sequences, drag and drop, print layout, pagination and HTML printout, Shortcuts, links, widgets, menu bar settings, and backup and ZIP archive. Run them in Xcode with ⌘U or in Terminal:

```bash
xcodebuild test -project PromptBuddy.xcodeproj -scheme PromptBuddy -destination 'platform=macOS' -only-testing:PromptBuddyTests
```

The tests use an in-memory store and touch neither real data nor the real login items.

The code is checked with [SwiftLint](https://github.com/realm/SwiftLint):

```bash
swiftlint
```

## Privacy

PromptBuddy collects no data: no analytics, no tracking, no advertising. Your prompts stay on your devices and in your own iCloud account. Details are in the [privacy policy](PRIVACY.md). For help, see the [support page](SUPPORT.md).

## License

Copyright © 2026 Marcus Deuß

PromptBuddy is free software: you can redistribute it and/or modify it under the terms of the [GNU General Public License](https://www.gnu.org/licenses/gpl-3.0.html) as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version (`SPDX-License-Identifier: GPL-3.0-or-later`).

PromptBuddy is distributed in the hope that it will be useful, but **without any warranty**; without even the implied warranty of merchantability or fitness for a particular purpose. See the GNU General Public License for more details. Every source file carries a matching license notice; the full license text is in [LICENSE](LICENSE).
