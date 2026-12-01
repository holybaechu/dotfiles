# ShareX

`system/windows/packages.winget` installs ShareX.
`home/Documents/ShareX/modify_HotkeysConfig.json` replaces ShareX's global
hotkeys with these:

| Shortcut | Action |
| --- | --- |
| Ctrl+Shift+X | Rectangle selection |
| Ctrl+Shift+S | Upload clipboard contents |

Rectangle selection uses Ctrl+Shift+X because some keyboards need the Fn key
for Print Screen.

Quit ShareX before you run `chezmoi apply`. Reopen it afterward. Uploader
credentials and destinations stay in your local ShareX settings.
