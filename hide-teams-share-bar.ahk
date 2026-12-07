#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent
; Auto-hides the Microsoft Teams screen-sharing control bar (new Teams, ms-teams.exe)
;   - Runs in the background and starts with Windows (shortcut created in the Startup folder)
;   - Ctrl+Alt+H: show / hide the bar again (e.g. for "Give control" or "Annotate")
;   - Tray menu: "List Teams windows" to troubleshoot when nothing happens

; ===== Settings =====
TITLE_RE := "i)sharing control bar|partage"   ; bar title (English Teams: "Sharing control bar | Microsoft Teams")
MAX_H    := 200                                ; max height (px): guards against a meeting window whose title happens to match
INTERVAL := 250                                ; ms between two checks

paused := false
hidden := Map()                                ; windows hidden by this script

; ===== Start with Windows =====
LNK := A_Startup "\Hide Teams share bar.lnk"
if A_IsCompiled
    FileCreateShortcut(A_ScriptFullPath, LNK, A_ScriptDir)
else
    FileCreateShortcut(A_AhkPath, LNK, A_ScriptDir, '"' A_ScriptFullPath '"')

A_IconTip := "Teams share bar hider"
A_TrayMenu.Add()
A_TrayMenu.Add("List Teams windows", ListTeamsWindows)
A_TrayMenu.Add("Remove from startup and exit", RemoveStartup)

SetTimer(Tick, INTERVAL)

; ===== Hotkey =====
^!h:: {
    global paused
    paused := !paused
    DetectHiddenWindows(true)
    for hwnd in hidden {
        try {
            if paused
                WinShow(hwnd)
            else
                WinHide(hwnd)
        }
    }
    ToolTip(paused ? "Teams bar shown" : "Teams bar hidden")
    SetTimer(() => ToolTip(), -1500)
}

; ===== Functions =====
Tick() {
    global paused
    found := false
    for hwnd in WinGetList("ahk_exe ms-teams.exe") {      ; visible windows only
        if !IsSharingBar(hwnd)
            continue
        found := true
        if !paused {
            WinHide(hwnd)
            hidden[hwnd] := true
        }
    }
    for hwnd in hidden.Clone()                             ; forget destroyed windows
        if !DllCall("IsWindow", "Ptr", hwnd)
            hidden.Delete(hwnd)
    if (!found && !hidden.Count)                           ; sharing ended -> re-arm
        paused := false
}

IsSharingBar(hwnd) {
    try {
        WinGetPos(, , , &h, hwnd)
        return (h <= MAX_H) && RegExMatch(WinGetTitle(hwnd), TITLE_RE)
    }
    return false
}

ListTeamsWindows(*) {
    out := ""
    for hwnd in WinGetList("ahk_exe ms-teams.exe") {
        try {
            WinGetPos(&x, &y, &w, &h, hwnd)
            out .= Format('"{}"  {}x{} @ {},{}{}`n', WinGetTitle(hwnd), w, h, x, y
                , (WinGetExStyle(hwnd) & 0x8) ? "  [topmost]" : "")
        }
    }
    if (out = "")
        out := "No visible Teams window.`n"
    A_Clipboard := out
    MsgBox(out "`n(copied to clipboard)", "Visible Teams windows")
}

RemoveStartup(*) {
    try FileDelete(LNK)
    ExitApp()
}
