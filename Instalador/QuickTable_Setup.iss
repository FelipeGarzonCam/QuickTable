; QuickTable - Inno Setup 6.x
#define AppName    "QuickTable"
#define AppVersion "1.8"
#define AppExeName "QuickTableProyect.exe"
#define AppVBS     "QuickTable.vbs"

[Setup]
AppId={{B3F2A1D4-9C8E-4F7B-A2D1-CF3E5B6A7D89}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Felipe Garzon
DefaultDirName={autopf64}\{#AppName}
DefaultGroupName={#AppName}
AllowNoIcons=yes
OutputDir=.\Output
OutputBaseFilename=QuickTable_Installer_v{#AppVersion}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
UninstallDisplayIcon={app}\{#AppExeName}

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "Crear icono en el &escritorio"; GroupDescription: "Iconos:"; Flags: checkedonce
Name: "startupicon"; Description: "Iniciar con &Windows"; GroupDescription: "Inicio automatico:"; Flags: unchecked

[Files]
Source: "PublicacionPortable\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "Launcher\QuickTable.vbs"; DestDir: "{app}"; Flags: ignoreversion
Source: "Launcher\DetenerQuickTable.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "Scripts\TrayQuickTable.ps1"; DestDir: "{app}\Scripts"; Flags: ignoreversion
Source: "Scripts\InstalarSQLServer.ps1"; DestDir: "{app}\Scripts"; Flags: ignoreversion
Source: "Scripts\CrearAccesoDirecto.ps1"; DestDir: "{app}\Scripts"; Flags: ignoreversion

[Run]
Filename: "powershell.exe"; Parameters: "-ExecutionPolicy Bypass -NonInteractive -File ""{app}\Scripts\InstalarSQLServer.ps1"""; StatusMsg: "Verificando SQL Server..."; Check: not IsSQLServerPresente; Flags: waituntilterminated runhidden
Filename: "powershell.exe"; Parameters: "-ExecutionPolicy Bypass -NonInteractive -File ""{app}\Scripts\CrearAccesoDirecto.ps1"" -AppDir ""{app}"" -DesktopIcon {code:GetDesktopTask} -StartupIcon {code:GetStartupTask}"; StatusMsg: "Creando accesos directos..."; Flags: waituntilterminated runhidden
Filename: "wscript.exe"; Parameters: """{app}\{#AppVBS}"""; WorkingDir: "{app}"; Description: "Iniciar QuickTable ahora"; Flags: nowait postinstall skipifsilent shellexec

[UninstallRun]
Filename: "taskkill.exe"; Parameters: "/F /IM {#AppExeName}"; Flags: runhidden waituntilterminated; RunOnceId: "KillApp"

[UninstallDelete]
Type: files; Name: "{commondesktop}\QuickTable.lnk"
Type: files; Name: "{userstartup}\QuickTable.lnk"

[Code]
function IsSQLServerPresente: Boolean;
var S: String;
begin
  Result := RegQueryStringValue(HKLM64, 'SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL', 'MSSQLSERVER', S);
  if not Result then
    Result := RegQueryStringValue(HKLM32, 'SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL', 'MSSQLSERVER', S);
end;
function GetDesktopTask(Param: String): String;
begin if IsTaskSelected('desktopicon') then Result := '1' else Result := '0'; end;
function GetStartupTask(Param: String): String;
begin if IsTaskSelected('startupicon') then Result := '1' else Result := '0'; end;