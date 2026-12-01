# Prohlížeč 3D – registrace / odregistrace přípon pro aktuálního uživatele (bez admin práv)
param([switch]$Odinstalovat)
$ErrorActionPreference = 'Stop'

$exts    = '.glb', '.gltf', '.fbx', '.obj', '.stl', '.ply'
$progId  = 'Prohlizec3D.Model'
$appName = 'Prohlížeč 3D'
$appDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$html    = Join-Path $appDir 'index.html'
$icon    = Join-Path $appDir 'prohlizec3d.ico'
$profil  = Join-Path $env:LOCALAPPDATA 'Prohlizec3D\EdgeProfil'
$HKCU    = [Microsoft.Win32.Registry]::CurrentUser
$cls     = 'Software\Classes'
$appKey  = 'Software\Prohlizec3D'
$fileExts = 'Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts'
$exe     = Join-Path $appDir 'Prohlizec3D.exe'
$src     = Join-Path $appDir 'Prohlizec3D.cs'
$lnk     = Join-Path ([Environment]::GetFolderPath('Programs')) 'Prohlížeč 3D.lnk'

Add-Type -Namespace Win32 -Name Shell -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("shell32.dll")]
public static extern void SHChangeNotify(int eventId, int flags, System.IntPtr item1, System.IntPtr item2);
'@
function Obnovit-Explorer { [Win32.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero) }

function Set-Val($path, $name, $value) {
    $k = $HKCU.CreateSubKey($path); $k.SetValue($name, $value); $k.Close()
}
function Get-Val($path, $name) {
    $k = $HKCU.OpenSubKey($path); if (-not $k) { return $null }
    $v = $k.GetValue($name); $k.Close(); return $v
}

# ---------------- ODINSTALACE ----------------
if ($Odinstalovat) {
    foreach ($e in $exts) {
        $k = $HKCU.OpenSubKey("$cls\$e\OpenWithProgids", $true)
        if ($k) { $k.DeleteValue($progId, $false); $k.Close() }
        if ((Get-Val "$cls\$e" '') -eq $progId) {
            $old = Get-Val "$appKey\Zaloha" $e
            $k = $HKCU.OpenSubKey("$cls\$e", $true)
            if ($old) { $k.SetValue('', $old) } else { $k.DeleteValue('', $false) }
            $k.Close()
        }
    }
    $HKCU.DeleteSubKeyTree("$cls\$progId", $false)
    $HKCU.DeleteSubKeyTree("$cls\Applications\Prohlizec3D.exe", $false)
    if (Test-Path $lnk) { Remove-Item $lnk -Force }
    $HKCU.DeleteSubKeyTree($appKey, $false)
    $k = $HKCU.OpenSubKey('Software\RegisteredApplications', $true)
    if ($k) { $k.DeleteValue($appName, $false); $k.Close() }
    Obnovit-Explorer
    Write-Host "Asociace přípon byly odebrány." -ForegroundColor Green
    return
}

# ---------------- INSTALACE ----------------
if (-not (Test-Path $html)) { throw "Nenalezen index.html vedle skriptu ($appDir)." }

# Zkompilovat spouštěč Prohlizec3D.exe (csc.exe je součástí .NET Framework 4 ve Windows)
$csc = @("$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe",
         "$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\csc.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $csc) { throw 'Nenalezen kompilátor .NET Framework (csc.exe).' }
Write-Host "Kompiluji spouštěč Prohlizec3D.exe ..."
$out = & $csc /nologo /target:winexe /optimize+ /utf8output /codepage:65001 "/win32icon:$icon" "/out:$exe" $src 2>&1
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $exe)) {
    $out | ForEach-Object { Write-Host $_ }
    throw 'Kompilace spouštěče selhala.'
}
Unblock-File $exe -ErrorAction SilentlyContinue

$cmd = "`"$exe`" `"%1`""

# ProgID
Set-Val "$cls\$progId" '' '3D model'
Set-Val "$cls\$progId" 'FriendlyTypeName' '3D model'
Set-Val "$cls\$progId\DefaultIcon" '' "`"$icon`",0"
Set-Val "$cls\$progId\shell" '' 'open'
Set-Val "$cls\$progId\shell\open" '' "Otevřít v aplikaci $appName"
Set-Val "$cls\$progId\shell\open" 'Icon' "`"$icon`",0"
Set-Val "$cls\$progId\shell\open\command" '' $cmd

# Applications\Prohlizec3D.exe – hezký název v nabídce „Otevřít v programu“
$appsKey = "$cls\Applications\Prohlizec3D.exe"
Set-Val $appsKey 'FriendlyAppName' $appName
Set-Val "$appsKey\DefaultIcon" '' "`"$icon`",0"
Set-Val "$appsKey\shell\open\command" '' $cmd
foreach ($e in $exts) { Set-Val "$appsKey\SupportedTypes" $e '' }

# Zástupce v nabídce Start
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($lnk)
$sc.TargetPath = $exe
$sc.WorkingDirectory = $appDir
$sc.IconLocation = "$icon,0"
$sc.Description = 'Prohlížeč 3D modelů'
$sc.Save()

# Capabilities -> aplikace se objeví v Nastavení > Výchozí aplikace
Set-Val "$appKey\Capabilities" 'ApplicationName' $appName
Set-Val "$appKey\Capabilities" 'ApplicationIcon' "`"$icon`",0"
Set-Val "$appKey\Capabilities" 'ApplicationDescription' 'Prohlížeč 3D modelů GLB, GLTF, FBX, OBJ, STL a PLY'
Set-Val 'Software\RegisteredApplications' $appName "$appKey\Capabilities"

$rucne = @()
foreach ($e in $exts) {
    Set-Val "$appKey\Capabilities\FileAssociations" $e $progId
    Set-Val "$cls\$e\OpenWithProgids" $progId ''

    $cur = Get-Val "$cls\$e" ''
    if ($cur -and $cur -ne $progId) { Set-Val "$appKey\Zaloha" $e $cur }
    Set-Val "$cls\$e" '' $progId

    # Volbu „Vždy otevírat pomocí“ (UserChoice) Windows chrání – nelze ji změnit skriptem.
    $uc = Get-Val "$fileExts\$e\UserChoice" 'ProgId'
    if ($uc -and $uc -ne $progId) { $rucne += "$e  (teď: $uc)" }
}
Obnovit-Explorer

Write-Host ""
Write-Host "Hotovo – přípony $($exts -join ', ') jsou zaregistrované." -ForegroundColor Green
Write-Host "Program: $exe"
Write-Host "Zástupce přidán do nabídky Start (Prohlížeč 3D)." 
if ($rucne.Count) {
    Write-Host ""
    Write-Host "Tyto přípony má Windows napevno přiřazené jiné aplikaci:" -ForegroundColor Yellow
    $rucne | ForEach-Object { Write-Host "   $_" }
    Write-Host ""
    Write-Host "Pro každou z nich jednou: pravým na soubor > Otevřít v programu > Zvolit jinou aplikaci"
    Write-Host "> '$appName' > zaškrtnout 'Vždy' (nebo tlačítko 'Vždy')."
    Write-Host "Případně teď otevřu Nastavení > Výchozí aplikace."
    $a = Read-Host "Otevřít Nastavení? (a/n)"
    if ($a -match '^[aAyY]') {
        try { Start-Process "ms-settings:defaultapps?registeredAppUser=$([uri]::EscapeDataString($appName))" }
        catch { Start-Process 'ms-settings:defaultapps' }
    }
}
Write-Host ""
Write-Host "Pozn.: když složku s programem přesuneš, spusť instalaci asociací znovu."
