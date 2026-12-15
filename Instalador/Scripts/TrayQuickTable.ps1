# TrayQuickTable.ps1
# Inicio del servidor QuickTable con icono en la bandeja del sistema
param([string]$AppDir)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Asegurar que AppDir termina en backslash
if (-not $AppDir.EndsWith('\')) { $AppDir = $AppDir + '\' }

# IP local (misma logica que Program.cs)
$script:LocalIP = try {
    [System.Net.Dns]::GetHostEntry([System.Net.Dns]::GetHostName()).AddressList |
    Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
    Select-Object -First 1 -ExpandProperty IPAddressToString
} catch { 'localhost' }
if (-not $script:LocalIP) { $script:LocalIP = 'localhost' }

$script:AppUrl  = "http://$($script:LocalIP):5000"
$script:ExePath = Join-Path $AppDir 'QuickTableProyect.exe'

# Iniciar el servidor oculto
$script:ServerProc = Start-Process -FilePath $script:ExePath -WorkingDirectory $AppDir -PassThru -WindowStyle Hidden

# Crear icono de bandeja
$script:Tray = New-Object System.Windows.Forms.NotifyIcon
try   { $script:Tray.Icon = [System.Drawing.Icon]::ExtractAssociatedIcon($script:ExePath) }
catch { $script:Tray.Icon = [System.Drawing.SystemIcons]::Application }
$script:Tray.Text    = "QuickTable  |  $($script:LocalIP):5000"
$script:Tray.Visible = $true

# Menu contextual
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$lbl  = New-Object System.Windows.Forms.ToolStripMenuItem
$lbl.Text    = "QuickTable  -  $($script:LocalIP)"
$lbl.Enabled = $false
$menu.Items.Add($lbl)  | Out-Null
$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$btnAbrir = New-Object System.Windows.Forms.ToolStripMenuItem
$btnAbrir.Text = 'Abrir en el navegador'
$btnAbrir.Add_Click({ Start-Process $script:AppUrl })
$menu.Items.Add($btnAbrir) | Out-Null
$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$btnDetener = New-Object System.Windows.Forms.ToolStripMenuItem
$btnDetener.Text = 'Detener QuickTable'
$btnDetener.Add_Click({
    $script:Tray.Visible = $false
    try { if (-not $script:ServerProc.HasExited) { $script:ServerProc.Kill() } } catch {}
    Stop-Process -Name 'QuickTableProyect' -Force -ErrorAction SilentlyContinue
    [System.Windows.Forms.Application]::Exit()
})
$menu.Items.Add($btnDetener) | Out-Null
$script:Tray.ContextMenuStrip = $menu
$script:Tray.Add_DoubleClick({ Start-Process $script:AppUrl })

# IMPORTANTE: usar Timer para abrir el navegador DESPUES de Application::Run()
# No usar Start-Sleep aqui porque bloquea el message pump antes de que arranque
$script:Timer = New-Object System.Windows.Forms.Timer
$script:Timer.Interval = 4000
$script:Timer.Add_Tick({
    $script:Timer.Stop()    
    $script:Tray.BalloonTipTitle = 'QuickTable iniciado'
    $script:Tray.BalloonTipText  = "Servidor activo en $($script:AppUrl)"
    $script:Tray.BalloonTipIcon  = [System.Windows.Forms.ToolTipIcon]::Info
    $script:Tray.ShowBalloonTip(4000)
})
$script:Timer.Start()

# Bucle de mensajes - mantiene el proceso vivo y el icono activo
[System.Windows.Forms.Application]::Run()

# Limpieza al salir
$script:Timer.Stop()
$script:Tray.Visible = $false
try { if (-not $script:ServerProc.HasExited) { $script:ServerProc.Kill() } } catch {}