# InstalarSQLServer.ps1
$LogFile="$env:TEMP\QT_SQLInstall.log"
function Write-Log([string]$m){"$(Get-Date -Format HH:mm:ss) $m"|Add-Content $LogFile -Enc UTF8;Write-Host $m}
function Test-DefaultSQL{$r=Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL' -EA SilentlyContinue;if($r -and $r.MSSQLSERVER){return $true};$r=Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Microsoft SQL Server\Instance Names\SQL' -EA SilentlyContinue;if($r -and $r.MSSQLSERVER){return $true};return $false}
if(Test-DefaultSQL){Write-Log 'SQL Server OK.';exit 0}
Write-Log 'Descargando SQL Server 2022 Express...'
$tmp="$env:TEMP\QT_SQL";New-Item -ItemType Directory $tmp -Force|Out-Null
$exe="$tmp\SQLEXPR.exe";$media="$tmp\media"
try{
    $ProgressPreference='SilentlyContinue'
    Invoke-WebRequest 'https://go.microsoft.com/fwlink/p/?linkid=2216019&clcid=0x409' -OutFile $exe -UseBasicParsing
    New-Item -ItemType Directory $media -Force|Out-Null
    Start-Process $exe -ArgumentList "/ACTION=Download","/MEDIAPATH=$media","/MEDIATYPE=Core","/QUIET" -Wait -NoNewWindow
    $setup=(Get-ChildItem $media -Filter 'setup.exe' -Recurse|Select-Object -First 1)?.FullName
    if(-not $setup){$setup=$exe}
    $a='/Q','/IACCEPTSQLSERVERLICENSETERMS','/ACTION=Install','/FEATURES=SQLEngine','/INSTANCENAME=MSSQLSERVER','/INSTANCEID=MSSQLSERVER','/TCPENABLED=1','/NPENABLED=1','/SQLSVCACCOUNT=NT AUTHORITY\NETWORK SERVICE','/SQLSYSADMINACCOUNTS=BUILTIN\Administrators','/SKIPRULES=RebootRequiredCheck'
    $p=Start-Process $setup -ArgumentList $a -Wait -NoNewWindow -PassThru
    if($p.ExitCode -eq 0 -or $p.ExitCode -eq 3010){try{Start-Service MSSQLSERVER -EA SilentlyContinue}catch{};Write-Log 'SQL Server instalado.'}
    else{Write-Log "ERROR exit=$($p.ExitCode)";exit 1}
}catch{Write-Log "ERROR: $_";exit 1}finally{Remove-Item $tmp -Recurse -Force -EA SilentlyContinue}