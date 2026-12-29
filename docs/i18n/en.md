<img align="right" src="../images/findera.png" width="104" alt="Findera">

# Findera

[简体中文](../../README.md) · [繁體中文](zh-Hant.md) · **English** · [日本語](ja.md) · [한국어](ko.md) · [Deutsch](de.md) · [Français](fr.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Italiano](it.md) · [Русский](ru.md)

Create a file, copy paths, or open a terminal directly from the Finder toolbar, a right-click menu, or the Mac menu bar. Findera requires macOS 14 or later and follows the language preferences in macOS.

## Get started

1. Move `Findera.app` to Applications and launch it. Look for the menu bar icon. No main window opens at startup.
2. Click the icon, choose **Settings → Toolbar**, then click **Turn On**. If needed, click **Open System Settings** and enable the Finder extension for Findera.
3. In Finder, right-click an empty area in a folder and choose **New File**. Press ⌘A, type `notes.md`, then press Return. Finder selects the new file.

<img src="../images/toolbar-en.png" width="655" alt="Findera · Settings → Toolbar">

If the toolbar button is missing, choose **View → Customize Toolbar…** in Finder and drag Findera onto the toolbar. If it isn’t listed, use **Restart Finder** in Findera’s toolbar settings. Finder windows will close and reopen.

## Use Findera

| Finder selection | New File and Open Terminal | Copy Path |
| --- | --- | --- |
| Nothing selected | Current folder | Current folder’s path |
| One file | Containing folder | Full file path |
| One folder | Inside that folder | Folder path |
| Multiple items | Location determined by the first item | All paths, one per line |

- **New File** suggests `Undefined.txt`, then `Undefined 2.txt` and so on. Type to replace the name while keeping the extension, or press ⌘A to replace both. Return creates an empty file. Esc cancels without creating anything. Existing files are never overwritten.
- **Copy Path** puts plain text on the clipboard without a success notification. Press ⌘V to paste.
- **Open Terminal** uses the default terminal. If more than one is enabled, **Open with Another Terminal** changes the app for this action only.

## Settings and permissions

Use **General** to launch at login or hide the menu bar icon. To get back to Settings, use the Finder toolbar menu or reopen Findera. Under **Context Menu**, choose individual actions or group them in the Findera submenu. **Terminals** lists installed apps and lets you choose the default.

**Supported terminals**

Terminal · iTerm2 · Ghostty · Warp · Hyper · cmux · Kaku · WezTerm · Alacritty · kitty · Tabby

Only menu bar actions need permission to control Finder. If access was denied, go to **System Settings → Privacy & Security → Automation** and allow Findera to control Finder. The Finder toolbar and context menus work without this permission. For a long error, click **Details…** to read or copy the full message.

## Build from source

Open [Findera.xcodeproj](../../Findera.xcodeproj) in Xcode. Under **Signing & Capabilities**, use the same team and App Group for `Findera` and `FinderaExtension`. Select the `Findera` scheme and `My Mac`, press ⌘B, then copy `Findera.app` from Products to Applications.
