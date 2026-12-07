<div align="center">
 
# 🙈 Hide Teams Share Bar
 
**The Microsoft Teams screen-sharing bar, gone before you even notice it.**<br>
*Your browser tabs send their regards.*
 
[![AutoHotkey v2](https://img.shields.io/badge/AutoHotkey-v2-334455?logo=autohotkey&logoColor=white)](https://www.autohotkey.com/)
![Platform: Windows](https://img.shields.io/badge/platform-Windows-0078D6)
![Lines of code](https://img.shields.io/badge/lines_of_code-%3C100-blueviolet)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
 
</div>
 
---
 
## 😤 The problem
 
You click **Share** in Teams. Teams minimizes itself and parks a toolbar at the top of your screen, right on top of your browser tabs. Then it stays there.
 
- ❌ No close button
- ❌ No setting to turn it off
- ✅ A [Microsoft forum thread](https://techcommunity.microsoft.com/discussions/microsoftteams/hide-bar-at-top-of-teams-sharing/3256203) where people have been asking for one since 2022, politely at first, then less so
 
**😩 Before**
 
```text
┌───────────────────────────────────────────────┐
│ ▓▓▓▓▓▓▓▓▓▓▓  SHARING CONTROL BAR  ▓▓▓▓▓▓▓▓▓▓▓ │  ◄ your tabs are somewhere under here
├───────────────────────────────────────────────┤
│                                               │
│         the slide you're presenting           │
│                                               │
└───────────────────────────────────────────────┘
```
 
**😎 After**
 
```text
┌───────────────────────────────────────────────┐
│ [PR #42]  [Prod logs]  [Lunch menu]  [+]      │  ◄ oh hi
├───────────────────────────────────────────────┤
│                                               │
│         the slide you're presenting           │
│                                               │
└───────────────────────────────────────────────┘
```
 
The community workaround is to click the bar, then press <kbd>Ctrl</kbd>+<kbd>W</kbd>. It works. You'll also forget it at the worst possible moment, while a dozen colleagues watch you squint at tabs you can't click.
 
## 🪄 The fix
 
This script remembers it for you. The bar shows up, the bar goes away.
 
- ⚡ Hides the bar within a quarter of a second of its arrival
- 🚀 Starts with Windows, adding its own shortcut to your Startup folder
- ⌨️ <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>H</kbd> brings the bar back when you need it, and sends it away again
- 🧘 Leaves the rest of Teams alone: the meeting window and that chat you've been ignoring stay where they are
 
## 📦 Install
 
1. Install AutoHotkey v2:
```powershell
winget install AutoHotkey.AutoHotkey
```
2. Download `hide-teams-share-bar.ahk` 🇬🇧 or `masquer-barre-teams.ahk` 🇫🇷
3. Put it somewhere it can live a quiet life
4. Double-click it. A green **H** appears in the notification area. 🎉
 
> [!WARNING]
> The startup shortcut points to the file, so pick its home with care. Your Downloads folder is a bad idea: you'll empty it one day in a fit of productivity. Moved it anyway? Double-click it once from its new spot and it fixes its own shortcut.
 
> [!NOTE]
> Your IT department has to let you run AutoHotkey. If it doesn't, this README can't help you, but it feels for you. 🫂
 
## 🎮 Usage
 
Share your screen. Admire your tabs. 👀
 
| You want to… | Do this |
|---|---|
| 🔁 Show or hide the bar | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>H</kbd> |
| 🔍 Find out why nothing happens | Tray icon → **List Teams windows** |
| 👋 Stop for good | Tray icon → **Remove from startup and exit**, then delete the file |
 
> [!TIP]
> As far as anyone can tell, **Give control** and **Annotate** only live in that bar. Press <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>H</kbd>, hand over the mouse or draw your arrows, then press it again. The script normally re-arms itself when you stop sharing; if the bar greets you at your next share, the same shortcut sends it away.
 
## 🔧 How it works
 
Every 250 ms, the script:
 
1. 👀 lists the visible windows that belong to `ms-teams.exe`
2. 🎯 picks the one whose title matches `TITLE_RE` and which is at most 200 px tall
3. 🫥 hides it with `WinHide`
 
Nothing gets closed or killed, and Teams doesn't seem to notice.
 
The height check is there so a meeting window titled *"Partage des connaissances"* doesn't vanish halfway through your knowledge sharing session. 😅
 
## 🌍 Languages
 
Teams translates the window title along with the rest of its UI. Out of the box, the script understands:
 
| Language | Matches |
|---|---|
| 🇬🇧 English | `Sharing control bar \| Microsoft Teams` |
| 🇫🇷 French | any title containing `partage` |
 
Your Teams speaks something else? 🗣️
 
1. Start a share
2. Tray icon → **List Teams windows** (the list lands in your clipboard 📋)
3. Find the bar and add a word from its title to `TITLE_RE`:
 
```ahk
TITLE_RE := "i)sharing control bar|partage|your-word-here"
```
 
Pull requests adding other languages are welcome. 🙌
 
## 🧠 Two scripts, one brain
 
`hide-teams-share-bar.ahk` 🇬🇧 and `masquer-barre-teams.ahk` 🇫🇷 run the same code; only comments, menus and tooltips change language. Run **one** of them. Run both and each adds its own startup shortcut, then they compete to hide the same bar, which is harmless and a little sad. 🥲
 
## ❓ FAQ
 
<details>
<summary><b>Is it safe?</b></summary>
 
Under 100 lines of AutoHotkey, no network access. You can read it in less time than Teams takes to start. ⏱️
 
</details>
 
<details>
<summary><b>Will it break my share?</b></summary>
 
It hides one window and does nothing else. Your audience keeps seeing your screen, you keep seeing your tabs.
 
</details>
 
<details>
<summary><b>Does Microsoft approve?</b></summary>
 
Nobody asked. 🤷
 
</details>
 
## 🙏 Credits
 
The window title came from [TeamsOverlayHider](https://github.com/Krishnakrish77/TeamsOverlayHider) by Krishna Krish, which hides the same bar and brings it back when you hover the top edge of the screen. Prefer that behavior? Go give it a ⭐.
 
## 📄 License
 
[MIT](LICENSE). Not affiliated with Microsoft. Microsoft Teams is a trademark of Microsoft Corporation, and the share bar was their idea.
 
---
 
<div align="center"><sub>Made with 🍺 and mild irritation.</sub></div>
