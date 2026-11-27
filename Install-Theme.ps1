param([string]$Distro = 'Ubuntu', [switch]$DefaultToLinux)
$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false)
$settings = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
if (!(Test-Path -LiteralPath $settings)) { throw 'Open Windows Terminal once before installing.' }
$linuxHome = (& wsl.exe -d $Distro -- printenv HOME | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or !$linuxHome.StartsWith('/')) { throw 'Could not find the Linux home directory.' }
$bashPath = '\\wsl.localhost\' + $Distro + $linuxHome.Replace('/', '\') + '\.bashrc'
if (!(Test-Path -LiteralPath $bashPath)) { throw "Missing Bash configuration: $bashPath" }
$config = Get-Content -LiteralPath $settings -Raw | ConvertFrom-Json
$style = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'theme.json') -Raw | ConvertFrom-Json
$backup = Join-Path $PSScriptRoot ('backups\install-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $backup -Force | Out-Null
Copy-Item -LiteralPath $settings -Destination (Join-Path $backup 'settings.json')
Copy-Item -LiteralPath $bashPath -Destination (Join-Path $backup 'bashrc')
foreach ($key in @('theme','showTabsInTitlebar','tabWidthMode')) {
    $config | Add-Member -NotePropertyName $key -NotePropertyValue $style.$key -Force
}
foreach ($key in @('themes','schemes')) {
    $merged = @($config.$key | Where-Object name -ne 'Kali Charcoal') + @($style.$key)
    $config | Add-Member -NotePropertyName $key -NotePropertyValue $merged -Force
}
foreach ($property in $style.defaults.PSObject.Properties) {
    $config.profiles.defaults | Add-Member -NotePropertyName $property.Name -NotePropertyValue $property.Value -Force
}
$profile = $config.profiles.list | Where-Object { $_.name -eq $Distro -and $_.source -match 'WSL|Wsl' } | Select-Object -First 1
if (!$profile) {
    $profile = [pscustomobject]@{name=$Distro;guid=('{' + [guid]::NewGuid().ToString() + '}');commandline=('wsl.exe -d "' + $Distro + '" --cd ~');hidden=$false}
    $config.profiles.list = @($config.profiles.list) + @($profile)
}
$profile | Add-Member -NotePropertyName startingDirectory -NotePropertyValue (Split-Path $bashPath) -Force
if ($DefaultToLinux) {
    $config.defaultProfile = $profile.guid
} else {
    $config.defaultProfile = '{0caa0dad-35be-5f56-a8ff-afceeeaa6101}'
}
$bash = [IO.File]::ReadAllText($bashPath)
$bash = [regex]::Replace($bash, '(?s)\r?\n?# BEGIN clean-linux-terminal.*?# END clean-linux-terminal\r?\n?', '')
$prompt = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'prompt.bash'))
[IO.File]::WriteAllText($settings, ($config | ConvertTo-Json -Depth 40), $utf8)
[IO.File]::WriteAllText($bashPath, $bash.TrimEnd() + "`n`n" + $prompt.Replace("`r`n", "`n"), $utf8)
Write-Output "Installed. Open a new Windows Terminal window. Backups: $backup"