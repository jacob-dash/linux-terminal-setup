param([string]$Distro = 'AlmaLinux', [switch]$Restore)
# Makes Windows Terminal Linux-only: the WSL distro becomes the default and the
# only visible profile, and Terminal becomes the default console for anything
# that launches cmd/PowerShell. Other profiles are hidden, not deleted.
# -Restore unhides everything and puts Command Prompt back as the default.
$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false)
$settings = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
$backup = Join-Path $PSScriptRoot ('backups\linuxonly-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $backup -Force | Out-Null
Copy-Item -LiteralPath $settings -Destination (Join-Path $backup 'settings.json')

$config = Get-Content -LiteralPath $settings -Raw | ConvertFrom-Json
$linux = $config.profiles.list | Where-Object { $_.name -eq $Distro } | Select-Object -First 1
$wslProfile = $config.profiles.list | Where-Object { $_.name -eq $Distro -and $_.source -match 'WSL' } | Select-Object -First 1
if ($wslProfile) {
    # Prefer Terminal's own WSL profile; drop any hand-made duplicate.
    $config.profiles.list = @($config.profiles.list | Where-Object { $_.name -ne $Distro -or $_.guid -eq $wslProfile.guid })
    $linux = $wslProfile
}
if (!$linux) {
    # Terminal adds WSL profiles lazily; create one if it has not appeared yet.
    $linux = [pscustomobject]@{ guid = ('{' + [guid]::NewGuid().ToString() + '}'); name = $Distro; hidden = $false }
    $config.profiles.list = @($config.profiles.list) + @($linux)
}

foreach ($p in $config.profiles.list) {
    $hide = (-not $Restore) -and ($p.guid -ne $linux.guid)
    $p | Add-Member -NotePropertyName hidden -NotePropertyValue $hide -Force
}
if ($Restore) {
    $config.defaultProfile = '{0caa0dad-35be-5f56-a8ff-afceeeaa6101}'
    foreach ($p in $config.profiles.list | Where-Object { $_.guid -eq '{0caa0dad-35be-5f56-a8ff-afceeeaa6101}' }) {
        foreach ($k in 'icon','tabTitle','suppressApplicationTitle') { $p.PSObject.Properties.Remove($k) }
    }
} else {
    $config.defaultProfile = $linux.guid
    # Start on the current user's Windows Desktop (follows OneDrive redirection).
    $desktop = [Environment]::GetFolderPath('Desktop')
    $linux | Add-Member -NotePropertyName commandline -NotePropertyValue ("wsl.exe -d $Distro --cd `"$desktop`"") -Force
    # Clean tab: always titled with the distro name.
    $linux | Add-Member -NotePropertyName tabTitle -NotePropertyValue $Distro -Force
    $linux | Add-Member -NotePropertyName suppressApplicationTitle -NotePropertyValue $true -Force
    # Keep the shared charcoal theme: remove any per-profile color overrides.
    foreach ($k in 'colorScheme','background','foreground','opacity','useAcrylic','cursorShape') { $linux.PSObject.Properties.Remove($k) }
    $linux.PSObject.Properties.Remove('startingDirectory')
    # The cmd AutoRun hook runs Linux inside a cmd.exe tab, which Terminal matches
    # to the (hidden) Command Prompt profile: give it the distro's icon and title.
    $lxss = Get-ChildItem 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss' |
        ForEach-Object { Get-ItemProperty $_.PSPath } | Where-Object DistributionName -eq $Distro | Select-Object -First 1
    $ico = if ($lxss) { Join-Path ($lxss.BasePath -replace '^\\\\\?\\', '') 'shortcut.ico' }
    $cmdProfile = $config.profiles.list | Where-Object { $_.guid -eq '{0caa0dad-35be-5f56-a8ff-afceeeaa6101}' }
    if ($cmdProfile) {
        if ($ico -and (Test-Path $ico)) {
            $linux | Add-Member -NotePropertyName icon -NotePropertyValue $ico -Force
            $cmdProfile | Add-Member -NotePropertyName icon -NotePropertyValue $ico -Force
        }
        $cmdProfile | Add-Member -NotePropertyName tabTitle -NotePropertyValue $Distro -Force
        $cmdProfile | Add-Member -NotePropertyName suppressApplicationTitle -NotePropertyValue $true -Force
    }
    # Stop Terminal from re-adding profiles for newly installed shells.
    $config | Add-Member -NotePropertyName disabledProfileSources -NotePropertyValue @('Windows.Terminal.Azure', 'Windows.Terminal.VisualStudio') -Force
}
[IO.File]::WriteAllText($settings, ($config | ConvertTo-Json -Depth 40), $utf8)

# Windows Terminal as the default terminal application (instead of the old console window).
$key = 'HKCU:\Console\%%Startup'
New-Item -Path $key -Force | Out-Null
Set-ItemProperty -Path $key -Name DelegationConsole  -Value '{2EACA947-7F5F-4CFA-BA87-8F7FBEEFBE69}'
Set-ItemProperty -Path $key -Name DelegationTerminal -Value '{E12CFF52-A866-4C77-9A90-F570A7AA2C6B}'

# Win+R names "kali"/"linux" -> Terminal (default profile = Ubuntu), and the
# CMD AutoRun hook that sends a bare interactive "cmd" into Ubuntu.
$wt = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\wt.exe'
$hookDir = Join-Path $env:USERPROFILE '.local\bin'
$hook = Join-Path $hookDir 'cmd-to-linux.cmd'
$cp = 'HKCU:\Software\Microsoft\Command Processor'
New-Item -Path $cp -Force | Out-Null
foreach ($n in 'kali.exe', 'linux.exe') {
    $k = "HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\$n"
    if ($Restore) { Remove-Item $k -Force -ErrorAction SilentlyContinue }
    else { New-Item $k -Force | Out-Null; Set-ItemProperty $k '(default)' $wt }
}
if ($Restore) {
    Remove-ItemProperty -Path $cp -Name AutoRun -ErrorAction SilentlyContinue
} else {
    New-Item -ItemType Directory -Path $hookDir -Force | Out-Null
    $text = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'cmd-to-linux.cmd'))
    $text = $text.Replace('__DISTRO__', $Distro).Replace('__DESKTOP__', [Environment]::GetFolderPath('Desktop'))
    [IO.File]::WriteAllText($hook, ($text -replace "`r?`n", "`r`n"), [Text.Encoding]::ASCII)
    Set-ItemProperty -Path $cp -Name AutoRun -Value ('"' + $hook + '"')
}

Write-Output "Done. Open a new Terminal window. Backup: $backup"
