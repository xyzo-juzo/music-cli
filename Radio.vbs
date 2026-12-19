' Radio launcher button (PowerShell, no cmd window).
' Runs Radio.ps1 -Launch: opens Windows Terminal with PowerShell if available, otherwise a regular PowerShell window.
Option Explicit
Dim fso, sh, dir, ps1, cmd
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
ps1 = fso.BuildPath(dir, "Radio.ps1")
If Not fso.FileExists(ps1) Then
    MsgBox "Radio.ps1 not found next to Radio.vbs.", 16, "Radio"
    WScript.Quit 1
End If
cmd = "powershell.exe -NoLogo -NoProfile -WindowStyle Hidden -STA -ExecutionPolicy Bypass -File """ & ps1 & """ -Launch"
sh.Run cmd, 0, False
