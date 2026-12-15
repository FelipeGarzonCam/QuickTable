' IniciarQuickTable.vbs
' Lanza TrayQuickTable.ps1 que gestiona el servidor y el icono de bandeja

Option Explicit

Dim WshShell, fso
Dim AppDir, AppDirParam, TrayScript, ExePath
Dim oExec, sLine, bCorriendo, psCmd

Set WshShell = CreateObject("WScript.Shell")
Set fso      = CreateObject("Scripting.FileSystemObject")

AppDir      = fso.GetParentFolderName(WScript.ScriptFullName) & "\"
' Quitar el backslash final para pasarlo como parametro (evita el problema del backslash-comilla)
AppDirParam = Left(AppDir, Len(AppDir) - 1)
TrayScript  = AppDir & "Scripts\TrayQuickTable.ps1"
ExePath     = AppDir & "QuickTableProyect.exe"

' --- Verificar que el exe existe ---
If Not fso.FileExists(ExePath) Then
    MsgBox "No se encontro QuickTableProyect.exe en:" & Chr(13) & AppDir & Chr(13) & Chr(13) & _
           "Asegurese de haber ejecutado el instalador completo.", _
           vbCritical, "QuickTable - Error"
    WScript.Quit 1
End If

' --- Verificar si ya esta corriendo ---
bCorriendo = False
Set oExec = WshShell.Exec("tasklist /FI ""IMAGENAME eq QuickTableProyect.exe"" /NH")
Do While Not oExec.StdOut.AtEndOfStream
    sLine = oExec.StdOut.ReadLine()
    If InStr(LCase(sLine), "quicktableproyect.exe") > 0 Then bCorriendo = True
Loop

If bCorriendo Then
    Dim oPS, localIP, getIPCmd
    getIPCmd = "powershell -NoProfile -Command """"[System.Net.Dns]::GetHostEntry([System.Net.Dns]::GetHostName()).AddressList | Where-Object {$_.AddressFamily -eq ""InterNetwork""} | Select-Object -First 1 -ExpandProperty IPAddressToString"""""
    Set oPS  = WshShell.Exec(getIPCmd)
    localIP  = Trim(oPS.StdOut.ReadAll())
    If localIP = "" Then localIP = "localhost"
    WshShell.Run "http://" & localIP & ":5000", 1, False
    WScript.Quit
End If

' --- Lanzar TrayQuickTable.ps1 ---
' AppDirParam NO tiene backslash final: evita que chr(34) cierre mal el argumento
psCmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File " & _
        Chr(34) & TrayScript & Chr(34) & " -AppDir " & Chr(34) & AppDirParam & Chr(34)

WshShell.Run psCmd, 0, False

Set fso      = Nothing
Set oExec    = Nothing
Set WshShell = Nothing