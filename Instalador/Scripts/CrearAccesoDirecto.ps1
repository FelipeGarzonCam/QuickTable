# CrearAccesoDirecto.ps1
param([string]$AppDir, [string]$DesktopIcon='0', [string]$StartupIcon='0')
if (-not $AppDir.EndsWith('\')) { $AppDir += '\' }
$WshShell = New-Object -ComObject WScript.Shell
$VbsPath  = Join-Path $AppDir 'QuickTable.vbs'
$ExePath  = Join-Path $AppDir 'QuickTableProyect.exe'
$Wscript  = "$env:SystemRoot\System32\wscript.exe"
function New-Shortcut($LnkPath) {
    $lnk = $WshShell.CreateShortcut($LnkPath)
    $lnk.TargetPath       = $Wscript
    $lnk.Arguments        = "`"$VbsPath`""
    $lnk.WorkingDirectory = $AppDir
    $lnk.IconLocation     = "$ExePath,0"
    $lnk.Description      = 'QuickTable'
    $lnk.Save()
}
$ProgramsDir = Join-Path ([Environment]::GetFolderPath('StartMenu')) 'Programs\QuickTable'
New-Item -ItemType Directory -Path $ProgramsDir -Force | Out-Null
New-Shortcut (Join-Path $ProgramsDir 'QuickTable.lnk')
if ($DesktopIcon -eq '1') { New-Shortcut (Join-Path ([Environment]::GetFolderPath('Desktop')) 'QuickTable.lnk') }
if ($StartupIcon -eq '1') { New-Shortcut (Join-Path ([Environment]::GetFolderPath('Startup')) 'QuickTable.lnk') }
Write-Host 'Accesos directos creados.'