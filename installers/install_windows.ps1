<#
.SYNOPSIS
    Windows installer for WPS Office Persian (fa_IR) Spellcheck & MUI pack.
.DESCRIPTION
    Works in 3 ways:
      1. One-line remote install (no git clone needed, downloads ~2.8 MB zip + SHA-256 verify):
           irm https://raw.githubusercontent.com/rozbh/wps-office-persian/main/installers/install_windows.ps1 | iex
      2. From an extracted wps-persian-full-pack.zip (double-click install_windows.bat).
      3. From a cloned repository (.\installers\install_windows.ps1).
.PARAMETER DictOnly
    Install only the Persian spellcheck dictionary (or set $env:WPS_DICT_ONLY = "1" when using irm | iex).
.PARAMETER Uninstall
    Remove installed Persian fa_IR files and restore backed-up language lists (or set $env:WPS_UNINSTALL = "1").
#>

[CmdletBinding()]
param(
    [switch]$DictOnly,
    [switch]$SetUiPersian,
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"

# Ensure TLS 1.2 on Windows 10 PowerShell 5.1 (GitHub rejects TLS 1.0)
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch {}

if ($env:WPS_DICT_ONLY -eq "1")      { $DictOnly      = $true }
if ($env:WPS_SET_UI_PERSIAN -eq "1") { $SetUiPersian  = $true }
if ($env:WPS_UNINSTALL -eq "1")      { $Uninstall     = $true }

$RawBase  = if ($env:WPS_PERSIAN_BASE_URL) { $env:WPS_PERSIAN_BASE_URL } else { "https://raw.githubusercontent.com/rozbh/wps-office-persian/main/Build/Persian" }
$PackName = "wps-persian-full-pack.zip"
$TmpWork  = $null

$ScriptPath = $MyInvocation.MyCommand.Path
$ScriptDir  = if ($ScriptPath) { Split-Path -Parent $ScriptPath } else { $null }
$RepoRoot   = if ($ScriptDir)  { Split-Path -Parent $ScriptDir }  else { $null }

function Resolve-PayloadPaths {
    # Mode 1: Cloned repo
    if ($RepoRoot -and (Test-Path (Join-Path $RepoRoot "Build\DICTS\dicts\fa_IR\main.aff"))) {
        return @{
            DictSrc      = Join-Path $RepoRoot "Build\DICTS\dicts\fa_IR"
            MuiSrcV11    = Join-Path $RepoRoot "Build\MUI\mui\fa_IR"
            MuiSrcV12    = Join-Path $RepoRoot "Build\MUI\mui-wps12\fa_IR"
            AddonsSrcV12 = Join-Path $RepoRoot "Build\MUI\mui-wps12\addons"
            LangListV11    = Join-Path $RepoRoot "Fix-language-selector\lang_list_community.json"
            LangListV12    = Join-Path $RepoRoot "Fix-language-selector\lang_list_wps12.json"
            LangSettingV12 = Join-Path $RepoRoot "Fix-language-selector\lang_setting_wps12.json"
        }
    }

    # Mode 2: Extracted standalone wps-persian-full-pack.zip
    foreach ($candidate in @($ScriptDir, $RepoRoot)) {
        if ($candidate -and (Test-Path (Join-Path $candidate "dicts\fa_IR\main.aff"))) {
            return @{
                DictSrc        = Join-Path $candidate "dicts\fa_IR"
                MuiSrcV11      = Join-Path $candidate "mui\fa_IR"
                MuiSrcV12      = Join-Path $candidate "mui-wps12\fa_IR"
                AddonsSrcV12   = Join-Path $candidate "mui-wps12\addons"
                LangListV11    = Join-Path $candidate "lang_list\lang_list_community.json"
                LangListV12    = Join-Path $candidate "lang_list\lang_list.json"
                LangSettingV12 = Join-Path $candidate "lang_list\lang_setting.json"
            }
        }
    }

    # Mode 3: One-line remote install (irm | iex)
    $script:TmpWork = Join-Path ([System.IO.Path]::GetTempPath()) ("wps-persian-" + [System.Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $script:TmpWork -Force | Out-Null
    $zipPath = Join-Path $script:TmpWork $PackName
    $sumPath = Join-Path $script:TmpWork "SHA256SUMS.txt"

    Write-Host "Downloading Persian WPS pack ($PackName)..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri "$RawBase/$PackName" -OutFile $zipPath -UseBasicParsing
    Invoke-WebRequest -Uri "$RawBase/SHA256SUMS.txt" -OutFile $sumPath -UseBasicParsing

    $expected = (Get-Content $sumPath | Where-Object { $_ -match "\s+$([regex]::Escape($PackName))$" } | Select-Object -First 1)
    if (-not $expected) {
        throw "Could not find expected SHA-256 hash for $PackName in SHA256SUMS.txt!"
    }
    $expectedHash = ($expected -split "\s+")[0].ToLowerInvariant()
    $actualHash   = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($expectedHash -ne $actualHash) {
        throw "SHA-256 verification failed for $PackName!"
    }
    Write-Host "  [+] SHA-256 verified ($($actualHash.Substring(0,12))...)" -ForegroundColor Green

    $extractDir = Join-Path $script:TmpWork "pack"
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force
    return @{
        DictSrc      = Join-Path $extractDir "dicts\fa_IR"
        MuiSrcV11    = Join-Path $extractDir "mui\fa_IR"
        MuiSrcV12    = Join-Path $extractDir "mui-wps12\fa_IR"
        AddonsSrcV12 = Join-Path $extractDir "mui-wps12\addons"
        LangListV11    = Join-Path $extractDir "lang_list\lang_list_community.json"
        LangListV12    = Join-Path $extractDir "lang_list\lang_list.json"
        LangSettingV12 = Join-Path $extractDir "lang_list\lang_setting.json"
    }
}

function Get-WpsOffice6Paths {
    $found = New-Object System.Collections.Generic.List[string]

    $localWps = Join-Path $env:LOCALAPPDATA "Kingsoft\WPS Office"
    if (Test-Path $localWps) {
        Get-ChildItem -Path $localWps -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $o6 = Join-Path $_.FullName "office6"
            if (Test-Path $o6) { $found.Add($o6) }
        }
    }

    foreach ($pf in @(${env:ProgramFiles(x86)}, $env:ProgramFiles)) {
        if ($pf) {
            $pfWps = Join-Path $pf "Kingsoft\WPS Office"
            if (Test-Path $pfWps) {
                Get-ChildItem -Path $pfWps -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                    $o6 = Join-Path $_.FullName "office6"
                    if (Test-Path $o6) { $found.Add($o6) }
                }
            }
        }
    }

    # Also inspect Windows Registry InstallRoot for custom installation drives/folders
    foreach ($regKey in @(
        "HKCU:\Software\Kingsoft\Office\6.0\Common",
        "HKLM:\SOFTWARE\Kingsoft\Office\6.0\Common",
        "HKLM:\SOFTWARE\WOW6432Node\Kingsoft\Office\6.0\Common"
    )) {
        if (Test-Path $regKey) {
            try {
                $props = Get-ItemProperty -Path $regKey -ErrorAction SilentlyContinue
                foreach ($propName in @("InstallRoot", "Path")) {
                    $val = $props.$propName
                    if ($val -and (Test-Path $val)) {
                        if ((Split-Path -Leaf $val) -ieq "office6") {
                            $found.Add($val)
                        } else {
                            $subO6 = Join-Path $val "office6"
                            if (Test-Path $subO6) { $found.Add($subO6) }
                            Get-ChildItem -Path $val -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                                $vO6 = Join-Path $_.FullName "office6"
                                if (Test-Path $vO6) { $found.Add($vO6) }
                            }
                        }
                    }
                }
            } catch {}
        }
    }

    $roamingO6 = Join-Path $env:APPDATA "Kingsoft\office6"
    if (-not (Test-Path $roamingO6)) {
        New-Item -ItemType Directory -Path $roamingO6 -Force | Out-Null
    }
    $found.Add($roamingO6)

    return ($found | Select-Object -Unique)
}

function Copy-FolderClean([string]$Src, [string]$Dst) {
    if (Test-Path $Dst) {
        Remove-Item -Path $Dst -Recurse -Force
    }
    $parent = Split-Path -Parent $Dst
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    Copy-Item -Path $Src -Destination $Dst -Recurse -Force
}

function Add-FaToLangListJson([string]$JsonPath, [string]$RefJsonPath) {
    if (-not (Test-Path $JsonPath)) { return }
    $backup = "$JsonPath.backup.fa_IR"
    if (-not (Test-Path $backup)) {
        Copy-Item -Path $JsonPath -Destination $backup -Force
    }
    try {
        $raw = Get-Content -Path $JsonPath -Raw -Encoding UTF8
        $items = @($raw | ConvertFrom-Json)
        $isV11 = ((Split-Path -Leaf $JsonPath) -ieq "lang_list_community.json") -or (
            $items.Count -gt 0 -and $null -ne $items[0].PSObject.Properties["text"]
        )
        $newEntry = $null
        if ($isV11 -and $RefJsonPath -and (Test-Path $RefJsonPath)) {
            $refItems = @((Get-Content -Path $RefJsonPath -Raw -Encoding UTF8) | ConvertFrom-Json)
            $newEntry = $refItems | Where-Object { $_.locale -eq "fa_IR" } | Select-Object -First 1
        }
        if (-not $newEntry) {
            $newEntry = [PSCustomObject]@{
                locale       = "fa_IR"
                display_name = "فارسی (ایران)"
                plugin_name  = ""
            }
        }
        $filtered = @($items | Where-Object { $_.locale -ne "fa_IR" })
        $insertIdx = -1
        for ($i = 0; $i -lt $filtered.Count; $i++) {
            if ($filtered[$i].locale -eq "en_US") {
                $insertIdx = $i + 1
                break
            }
        }
        $updated = New-Object System.Collections.Generic.List[object]
        if ($insertIdx -lt 0) {
            $updated.Add($newEntry)
            foreach ($it in $filtered) { $updated.Add($it) }
        } else {
            for ($i = 0; $i -lt $filtered.Count; $i++) {
                if ($i -eq $insertIdx) { $updated.Add($newEntry) }
                $updated.Add($filtered[$i])
            }
            if ($insertIdx -ge $filtered.Count) { $updated.Add($newEntry) }
        }
        $jsonOut = $updated.ToArray() | ConvertTo-Json -Depth 10
        $utf8NoBom = New-Object System.Text.UTF8Encoding $false
        [System.IO.File]::WriteAllText($JsonPath, $jsonOut, $utf8NoBom)
        Write-Host "  [+] Registered fa_IR in language selector -> $JsonPath" -ForegroundColor Green
    } catch {
        Write-Warning "Could not merge $JsonPath automatically: $_"
    }
}

function Set-FaInLangSettingJson([string]$SettingPath, [string]$LangListPath, [string]$RefSettingPath) {
    $llDir = Split-Path -Parent $SettingPath
    if (-not (Test-Path $llDir)) { return }
    $marker = "$SettingPath.created_by_fa_IR"
    $backup = "$SettingPath.backup.fa_IR"
    if ((Test-Path $SettingPath) -and (-not (Test-Path $marker)) -and (-not (Test-Path $backup))) {
        Copy-Item -Path $SettingPath -Destination $backup -Force
    } elseif ((-not (Test-Path $SettingPath)) -and (-not (Test-Path $backup))) {
        New-Item -ItemType File -Path $marker -Force | Out-Null
    }
    try {
        $faEntry = [PSCustomObject]@{
            lang              = "fa_IR"
            name_current_lang = "فارسی (ایران)"
            plugin_name       = ""
            type              = ""
            online            = $false
        }
        $items = $null
        if (Test-Path $SettingPath) {
            try {
                $parsed = (Get-Content -Path $SettingPath -Raw -Encoding UTF8) | ConvertFrom-Json
                if ($null -ne $parsed.list) {
                    $items = @($parsed.list)
                }
            } catch {}
        }
        if (($null -eq $items) -and (Test-Path $LangListPath)) {
            $llItems = @((Get-Content -Path $LangListPath -Raw -Encoding UTF8) | ConvertFrom-Json)
            $built = New-Object System.Collections.Generic.List[object]
            foreach ($x in $llItems) {
                if ($x.locale) {
                    $plug = if ($x.locale -eq "fa_IR") { "" } else { [string]$x.plugin_name }
                    $built.Add([PSCustomObject]@{
                        lang              = [string]$x.locale
                        name_current_lang = if ($x.display_name) { [string]$x.display_name } else { [string]$x.locale }
                        plugin_name       = $plug
                        type              = ""
                        online            = [bool]$plug
                    })
                }
            }
            $items = $built.ToArray()
        }
        $utf8NoBom = New-Object System.Text.UTF8Encoding $false
        if ($null -ne $items) {
            $filtered = @($items | Where-Object { $_.lang -ne "fa_IR" })
            $insertIdx = -1
            for ($i = 0; $i -lt $filtered.Count; $i++) {
                if ($filtered[$i].lang -eq "en_US") {
                    $insertIdx = $i + 1
                    break
                }
            }
            $updated = New-Object System.Collections.Generic.List[object]
            if ($insertIdx -lt 0) {
                $updated.Add($faEntry)
                foreach ($it in $filtered) { $updated.Add($it) }
            } else {
                for ($i = 0; $i -lt $filtered.Count; $i++) {
                    if ($i -eq $insertIdx) { $updated.Add($faEntry) }
                    $updated.Add($filtered[$i])
                }
                if ($insertIdx -ge $filtered.Count) { $updated.Add($faEntry) }
            }
            $payload = [PSCustomObject]@{ list = $updated.ToArray() }
            [System.IO.File]::WriteAllText($SettingPath, ($payload | ConvertTo-Json -Depth 10), $utf8NoBom)
        } elseif ($RefSettingPath -and (Test-Path $RefSettingPath)) {
            Copy-Item -Path $RefSettingPath -Destination $SettingPath -Force
        }
        Write-Host "  [+] Enabled Settings language selector -> $SettingPath" -ForegroundColor Green
    } catch {
        Write-Warning "Could not update $SettingPath automatically: $_"
    }
}

try {
    $office6List = Get-WpsOffice6Paths

    if ($Uninstall) {
        Write-Host "=== Uninstalling WPS Office Persian (fa_IR) Pack ===" -ForegroundColor Cyan
        foreach ($o6 in $office6List) {
            foreach ($rel in @("dicts\spellcheck\fa_IR", "dicts\fa_IR", "mui\fa_IR", "templates\wps\fa_IR")) {
                $target = Join-Path $o6 $rel
                if (Test-Path $target) {
                    Remove-Item -Path $target -Recurse -Force
                    Write-Host "  [-] Removed $target" -ForegroundColor Yellow
                }
            }
            $addonsDir = Join-Path $o6 "addons"
            if (Test-Path $addonsDir) {
                Get-ChildItem -Path $addonsDir -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                    $faAddon = Join-Path $_.FullName "mui\fa_IR"
                    if (Test-Path $faAddon) {
                        Remove-Item -Path $faAddon -Recurse -Force
                    }
                }
            }
            foreach ($ll in @("mui\lang_list\lang_list.json", "mui\lang_list\lang_list_community.json", "mui\lang_list\lang_setting.json")) {
                $orig   = Join-Path $o6 $ll
                $bak    = "$orig.backup.fa_IR"
                $marker = "$orig.created_by_fa_IR"
                if (Test-Path $marker) {
                    Remove-Item -Path $orig, $marker, $bak -Force -ErrorAction SilentlyContinue
                    Write-Host "  [-] Removed $orig" -ForegroundColor Yellow
                } elseif (Test-Path $bak) {
                    $hasFa = (Test-Path $orig) -and ((Get-Content -Path $orig -Raw -Encoding UTF8 -ErrorAction SilentlyContinue) -match '"fa_IR"')
                    if ((-not (Test-Path $orig)) -or $hasFa) {
                        Move-Item -Path $bak -Destination $orig -Force
                        Write-Host "  [-] Restored $orig" -ForegroundColor Yellow
                    } else {
                        Remove-Item -Path $bak -Force -ErrorAction SilentlyContinue
                    }
                } elseif (Test-Path $orig) {
                    try {
                        $raw = Get-Content -Path $orig -Raw -Encoding UTF8
                        if ($raw -match '"fa_IR"') {
                            $parsed = $raw | ConvertFrom-Json
                            $utf8NoBom = New-Object System.Text.UTF8Encoding $false
                            if ($null -ne $parsed.list) {
                                $parsed.list = @($parsed.list | Where-Object { $_.lang -ne "fa_IR" })
                                [System.IO.File]::WriteAllText($orig, ($parsed | ConvertTo-Json -Depth 10), $utf8NoBom)
                            } else {
                                $arr = @($parsed | Where-Object { $_.locale -ne "fa_IR" })
                                [System.IO.File]::WriteAllText($orig, ($arr | ConvertTo-Json -Depth 10), $utf8NoBom)
                            }
                            Write-Host "  [-] Removed fa_IR entry from $orig" -ForegroundColor Yellow
                        }
                    } catch {}
                }
            }
        }
        $regCommon = "HKCU:\Software\Kingsoft\Office\6.0\Common"
        if (Test-Path $regCommon) {
            try {
                $props = Get-ItemProperty -Path $regCommon -ErrorAction SilentlyContinue
                $resetDone = $false
                if ($props.Language -eq "fa_IR") {
                    Set-ItemProperty -Path $regCommon -Name "Language" -Value "en_US" -ErrorAction SilentlyContinue
                    $resetDone = $true
                }
                if ($props.DefaultLanguage -eq 1065 -or $props.DefaultLanguage -eq "1065") {
                    Set-ItemProperty -Path $regCommon -Name "DefaultLanguage" -Value 1033 -ErrorAction SilentlyContinue
                    $resetDone = $true
                }
                if ($props.onlineLangPath -and $props.onlineLangPath -like "klangfair*") {
                    Remove-ItemProperty -Path $regCommon -Name "onlineLangPath" -ErrorAction SilentlyContinue
                    $resetDone = $true
                }
                $regLocal = Join-Path $regCommon "Local"
                if (Test-Path $regLocal) {
                    $localProps = Get-ItemProperty -Path $regLocal -ErrorAction SilentlyContinue
                    if ($localProps.UILanguage -eq 1065 -or $localProps.UILanguage -eq "1065") {
                        Set-ItemProperty -Path $regLocal -Name "UILanguage" -Value 1033 -ErrorAction SilentlyContinue
                        $resetDone = $true
                    }
                }
                if ($resetDone) {
                    Write-Host "  [-] Reset WPS Windows Registry UI language to English (en_US / LCID 1033)" -ForegroundColor Yellow
                }
            } catch {}
        }
        Write-Host "Uninstall complete. Please restart WPS Office." -ForegroundColor Green
        exit 0
    }

    $paths          = Resolve-PayloadPaths
    $DictSrc        = $paths.DictSrc
    $MuiSrcV11      = $paths.MuiSrcV11
    $MuiSrcV12      = $paths.MuiSrcV12
    $AddonsSrcV12   = $paths.AddonsSrcV12
    $LangListV11    = $paths.LangListV11
    $LangListV12    = $paths.LangListV12
    $LangSettingV12 = $paths.LangSettingV12

    if (-not (Test-Path (Join-Path $DictSrc "main.aff"))) {
        throw "Persian dictionary not found at $DictSrc"
    }
    if (-not $DictOnly -and -not (Test-Path (Join-Path $MuiSrcV11 "lang.conf"))) {
        throw "Persian MUI pack not found at $MuiSrcV11"
    }

    # Detect whether any installed WPS Office on this PC is WPS 12
    $hasAnyV12 = $false
    foreach ($probe in $office6List) {
        if ((Test-Path (Join-Path $probe "mui\en_US\kdesign.qm")) -or
            (Test-Path (Join-Path $probe "mui\lang_list\lang_list.json")) -or
            ($probe -match "\\12\.")) {
            $hasAnyV12 = $true
            break
        }
    }

    Write-Host "=== Installing WPS Office Persian (fa_IR) Pack ===" -ForegroundColor Cyan
    foreach ($o6 in $office6List) {
        Write-Host "-> Target: $o6" -ForegroundColor White
        try {
            Copy-FolderClean $DictSrc (Join-Path $o6 "dicts\spellcheck\fa_IR")
            Write-Host "  [+] Installed spellcheck -> $o6\dicts\spellcheck\fa_IR" -ForegroundColor Green
            Copy-FolderClean $DictSrc (Join-Path $o6 "dicts\fa_IR")

            if (-not $DictOnly) {
                $isRoaming = ($o6 -eq (Join-Path $env:APPDATA "Kingsoft\office6"))
                $useV12 = (Test-Path $MuiSrcV12) -and (
                    (Test-Path (Join-Path $o6 "mui\en_US\kdesign.qm")) -or
                    (Test-Path (Join-Path $o6 "mui\lang_list\lang_list.json")) -or
                    ($o6 -match "\\12\.") -or
                    ($isRoaming -and $hasAnyV12)
                )
                $muiPick = if ($useV12) { $MuiSrcV12 } else { $MuiSrcV11 }
                Copy-FolderClean $muiPick (Join-Path $o6 "mui\fa_IR")
                Write-Host "  [+] Installed Persian MUI -> $o6\mui\fa_IR" -ForegroundColor Green
                if ($useV12 -and $AddonsSrcV12 -and (Test-Path $AddonsSrcV12) -and (Test-Path (Join-Path $o6 "addons"))) {
                    Get-ChildItem -Path $AddonsSrcV12 -Directory | ForEach-Object {
                        $addonDst = Join-Path $o6 ("addons\" + $_.Name + "\mui\fa_IR")
                        $addonSrc = Join-Path $_.FullName "mui\fa_IR"
                        if ((Test-Path (Split-Path -Parent $addonDst)) -and (Test-Path $addonSrc)) {
                            Copy-FolderClean $addonSrc $addonDst
                        }
                    }
                    Write-Host "  [+] Installed Main Page Persian addons -> $o6\addons\*\mui\fa_IR" -ForegroundColor Green
                }
                Add-FaToLangListJson (Join-Path $o6 "mui\lang_list\lang_list.json") $LangListV12
                Add-FaToLangListJson (Join-Path $o6 "mui\lang_list\lang_list_community.json") $LangListV11
                if ($useV12) {
                    Set-FaInLangSettingJson (Join-Path $o6 "mui\lang_list\lang_setting.json") (Join-Path $o6 "mui\lang_list\lang_list.json") $LangSettingV12
                }
            }
        } catch {
            Write-Warning "Skipped $o6 (may require Administrator privileges): $_"
        }
    }

    if ($SetUiPersian -and -not $DictOnly) {
        $regCommon = "HKCU:\Software\Kingsoft\Office\6.0\Common"
        if (-not (Test-Path $regCommon)) {
            New-Item -Path $regCommon -Force | Out-Null
        }
        Set-ItemProperty -Path $regCommon -Name "Language" -Value "fa_IR"
        Set-ItemProperty -Path $regCommon -Name "DefaultLanguage" -Value 1065
        $regLocal = Join-Path $regCommon "Local"
        if (-not (Test-Path $regLocal)) {
            New-Item -Path $regLocal -Force | Out-Null
        }
        Set-ItemProperty -Path $regLocal -Name "UILanguage" -Value 1065
        Write-Host "  [+] Set WPS UI language to Persian (fa_IR / LCID 1065) in Windows Registry" -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "Installation complete!" -ForegroundColor Green
    Write-Host "Next steps:"
    Write-Host "  1. Close WPS Office completely (including system tray icon) and reopen WPS Writer."
    Write-Host "  2. Enable Persian spellcheck: Review -> Spell Check -> Set Language -> فارسی (ایران) / Persian (Iran)."
    if (-not $DictOnly) {
        Write-Host "  3. Switch UI language:"
        Write-Host "     - In WPS, open the settings menu (top right) -> Switch Language, or Settings -> Language, whichever your version has -> فارسی (ایران), then restart WPS."
        Write-Host '     - If Persian is not listed, run this installer again with -SetUiPersian (or set $env:WPS_SET_UI_PERSIAN = "1" when using irm | iex).'
    }
} finally {
    if ($TmpWork -and (Test-Path $TmpWork)) {
        Remove-Item -Path $TmpWork -Recurse -Force -ErrorAction SilentlyContinue
    }
}
