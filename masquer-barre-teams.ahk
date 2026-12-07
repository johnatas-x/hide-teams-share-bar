#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent
; Masque automatiquement la barre de contrôle du partage d'écran Teams (nouveau Teams, ms-teams.exe)
;   - Tourne en tâche de fond, se lance avec Windows (raccourci créé dans le dossier Démarrage)
;   - Ctrl+Alt+H : réafficher / remasquer la barre (ex. pour « Donner le contrôle » ou « Annoter »)
;   - Menu de l'icône : « Lister les fenêtres Teams » pour diagnostiquer si rien ne se passe

; ===== Réglages =====
TITLE_RE := "i)sharing control bar|partage"   ; titre de la barre (Teams EN : « Sharing control bar | Microsoft Teams »)
MAX_H    := 200                                ; hauteur max (px) : garde-fou contre une fenêtre de réunion nommée « …partage… »
INTERVAL := 250                                ; ms entre deux vérifications

paused := false
hidden := Map()                                ; fenêtres masquées par le script

; ===== Démarrage avec Windows =====
LNK := A_Startup "\Masquer barre Teams.lnk"
if A_IsCompiled
    FileCreateShortcut(A_ScriptFullPath, LNK, A_ScriptDir)
else
    FileCreateShortcut(A_AhkPath, LNK, A_ScriptDir, '"' A_ScriptFullPath '"')

A_IconTip := "Masquage barre de partage Teams"
A_TrayMenu.Add()
A_TrayMenu.Add("Lister les fenêtres Teams", ListTeamsWindows)
A_TrayMenu.Add("Retirer du démarrage et quitter", RemoveStartup)

SetTimer(Tick, INTERVAL)

; ===== Raccourci =====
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
    ToolTip(paused ? "Barre Teams affichée" : "Barre Teams masquée")
    SetTimer(() => ToolTip(), -1500)
}

; ===== Fonctions =====
Tick() {
    global paused
    found := false
    for hwnd in WinGetList("ahk_exe ms-teams.exe") {      ; fenêtres visibles uniquement
        if !IsSharingBar(hwnd)
            continue
        found := true
        if !paused {
            WinHide(hwnd)
            hidden[hwnd] := true
        }
    }
    for hwnd in hidden.Clone()                             ; oublie les fenêtres détruites
        if !DllCall("IsWindow", "Ptr", hwnd)
            hidden.Delete(hwnd)
    if (!found && !hidden.Count)                           ; partage terminé -> on réarme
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
        out := "Aucune fenêtre Teams visible.`n"
    A_Clipboard := out
    MsgBox(out "`n(copié dans le presse-papiers)", "Fenêtres Teams visibles")
}

RemoveStartup(*) {
    try FileDelete(LNK)
    ExitApp()
}
