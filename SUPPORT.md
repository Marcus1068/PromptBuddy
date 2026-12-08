# PromptBuddy Support

[Deutsche Fassung](SUPPORT.de.md)

PromptBuddy collects your prompts for AI assistants on Mac, iPad and iPhone, keeps them organized and lets you reuse them with a single click.

**[Download PromptBuddy for iPhone and iPad on the App Store](https://apps.apple.com/app/promptbuddyapp/id6843298456)**

## Contact

Found a bug, have a question or an idea? Please open an [issue on GitHub](https://github.com/Marcus1068/PromptBuddy/issues). Tell us your device, the system version and the PromptBuddy version (*PromptBuddy → About PromptBuddy* on the Mac, *More → About PromptBuddy* on iPhone and iPad), and describe the steps that lead to the problem. Please don't post private prompts.

## Requirements

- macOS 26 or later
- iOS 26 or iPadOS 26 or later
- For syncing: the same Apple Account on all devices, with iCloud turned on

## Frequently asked questions

### My prompts don't show up on my other devices

- Make sure all devices are signed in with the same Apple Account and iCloud Drive is turned on.
- Check that iCloud is allowed for PromptBuddy: on the Mac in *System Settings → [your name] → iCloud*, on iPhone and iPad in *Settings → [your name] → iCloud*.
- The icon at the bottom of the sidebar shows the sync status. Tap or click it for an explanation.
- The first sync after installing can take a few minutes. Keep the app open and connected to the internet.

### How do placeholders work?

Write `{{Name}}` or `<Name>` in a prompt. Before copying or sharing, PromptBuddy asks for the value, with a live preview.

- `{{Language=Swift}}` starts with a default value.
- `{{Tone:formal|casual|short}}` offers a choice.
- `{{>Signature}}` inserts the text of the prompt titled "Signature".

If `<Name>` gets in the way, for example in XML-style prompts, turn it off in Settings under *Editor*. Then only `{{Name}}` counts.

### I deleted a prompt by mistake

Deleted prompts go to the *Trash* in the sidebar. From there *Restore* brings them back, including their place in sequences. After 30 days they are deleted for good.

### I want an earlier version of a prompt back

Open the prompt and choose *Version History* (⌥⌘Y on the Mac, or the clock button in the toolbar). PromptBuddy keeps up to 25 earlier versions per prompt. *Restore* brings one back; the current state stays in the history.

### How do I back up my prompts?

On the Mac, choose *File → Create Backup…* (⌥⌘B). On iPhone and iPad, use the menu at the bottom of the sidebar. The backup is a ZIP file with all prompts, tags, favorites and sequences. *Restore Backup…* brings them back and skips anything that already exists.

### A widget copies nothing, or opens the app

Prompts with placeholders open the app with the fill-in window, because a widget can't ask for input. Prompts without placeholders are copied right away. If a widget shows old content, open PromptBuddy once so it can update its widgets.

### How do I use PromptBuddy with Shortcuts or Siri?

The actions *Copy Prompt*, *Open Prompt*, *New Prompt from Text*, *Get Prompt Text* and *Search Prompts* are in the Shortcuts app without any setup. Siri understands, for example, "Copy Code Review with PromptBuddy".

### Can I hide the Dock icon on the Mac?

Yes. Under *Settings → General* you can turn the menu bar icon and the Dock icon on and off separately. Without the Dock icon, PromptBuddy runs from the menu bar only.

### Does PromptBuddy send my prompts to an AI service?

No. PromptBuddy doesn't connect to any AI service or server of its own. You decide where you paste or share a prompt. Details are in the [privacy policy](PRIVACY.md).

## More

- [Feature overview](README.md)
- [Privacy policy](PRIVACY.md)
- [Source code](https://github.com/Marcus1068/PromptBuddy) (GPL-3.0)
