#Requires -Version 5.1
<#
.SYNOPSIS
  CursorForge AI 17-Slot Cursor Suite Manager v3.0 (Zero-EXE, No-Admin)
  - One-click Character Image Toggle: ShowCharacter (On) / HideCharacter (Off -> Pure Pointer Mode) / ToggleCharacter
  - Real-time Cursor Size control (32px - 128px) via Win32 SPI_SETCURSORSIZE
  - Individual per-slot Static (.cur) / Animated (.ani) configuration for all 17 Windows cursor states
  - Permanent Original Snapshot backup & restore (restores both 17 cursor paths and original cursor size)
  - Copies active cursors to clean ASCII %LOCALAPPDATA%\CursorForge_AI\installed\<slug>_char|pure\
#>

param(
    [ValidateSet("Menu", "GUI", "Install", "SetSize", "ShowCharacter", "HideCharacter", "ToggleCharacter", "Restore", "ResetDefault", "Status")]
    [string]$Action = "GUI",

    [string]$SuiteDir = "",
    [string]$Slug = "",
    [string]$DisplayName = "",
    [ValidateSet("Saved", "Default", "AllAnimated", "AllStatic")]
    [string]$Preset = "Saved",
    [ValidateSet("Saved", "On", "Off")]
    [string]$ShowCharacter = "Saved",
    [string]$SlotModesJson = "",
    [int]$CursorSize = 0
)

$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$RegPath      = "HKCU:\Control Panel\Cursors"
$SchemesPath  = "HKCU:\Control Panel\Cursors\Schemes"
$AccRegPath   = "HKCU:\Software\Microsoft\Accessibility"
$AppDataRoot  = Join-Path $env:LOCALAPPDATA "CursorForge_AI"
$SnapshotFile = Join-Path $AppDataRoot "original_cursors_snapshot.json"
$PrefsFile    = Join-Path $AppDataRoot "user_preferences.json"
$InstalledDir = Join-Path $AppDataRoot "installed"

$All17Slots = @(
    @{ Id = "01_Normal";      Reg = "Arrow";       CN = "正常选择";   DefaultAnim = $true;  HasChar = $true  }
    @{ Id = "02_Help";        Reg = "Help";        CN = "帮助选择";   DefaultAnim = $false; HasChar = $true  }
    @{ Id = "03_AppStarting"; Reg = "AppStarting"; CN = "后台运行";   DefaultAnim = $false; HasChar = $true  }
    @{ Id = "04_Wait";        Reg = "Wait";        CN = "加载中";     DefaultAnim = $true;  HasChar = $true  }
    @{ Id = "05_Crosshair";   Reg = "Crosshair";   CN = "精确选择";   DefaultAnim = $false; HasChar = $false }
    @{ Id = "06_IBeam";       Reg = "IBeam";       CN = "文本选择";   DefaultAnim = $true;  HasChar = $true  }
    @{ Id = "07_NWPen";       Reg = "NWPen";       CN = "手写输入";   DefaultAnim = $false; HasChar = $true  }
    @{ Id = "08_No";          Reg = "No";          CN = "不可用";     DefaultAnim = $true;  HasChar = $true  }
    @{ Id = "09_SizeNS";      Reg = "SizeNS";      CN = "垂直缩放";   DefaultAnim = $false; HasChar = $false }
    @{ Id = "10_SizeWE";      Reg = "SizeWE";      CN = "水平缩放";   DefaultAnim = $false; HasChar = $false }
    @{ Id = "11_SizeNWSE";    Reg = "SizeNWSE";    CN = "对角缩放 1"; DefaultAnim = $false; HasChar = $false }
    @{ Id = "12_SizeNESW";    Reg = "SizeNESW";    CN = "对角缩放 2"; DefaultAnim = $false; HasChar = $false }
    @{ Id = "13_SizeAll";     Reg = "SizeAll";     CN = "四向移动";   DefaultAnim = $false; HasChar = $false }
    @{ Id = "14_UpArrow";     Reg = "UpArrow";     CN = "候选选择";   DefaultAnim = $false; HasChar = $true  }
    @{ Id = "15_Hand";        Reg = "Hand";        CN = "链接选择";   DefaultAnim = $false; HasChar = $false }
    @{ Id = "16_Pin";         Reg = "Pin";         CN = "位置选择";   DefaultAnim = $false; HasChar = $true  }
    @{ Id = "17_Person";      Reg = "Person";      CN = "人员选择";   DefaultAnim = $false; HasChar = $true  }
)

if (-not ("CursorForgeWin32V3" -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class CursorForgeWin32V3 {
    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern bool SystemParametersInfoW(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfoW(uint uiAction, uint uiParam, ref uint pvParam, uint fWinIni);

    public static bool RefreshCursors() {
        // SPI_SETCURSORS = 0x0057, SPIF_UPDATEINIFILE | SPIF_SENDCHANGE = 0x0003
        return SystemParametersInfoW(0x0057, 0, IntPtr.Zero, 0x0003);
    }

    public static bool SetCursorSize(int pixelSize) {
        // SPI_SETCURSORSIZE = 0x2029
        return SystemParametersInfoW(0x2029, 0, new IntPtr(pixelSize), 0x0003);
    }

    public static int GetCursorSize() {
        uint sz = 32;
        if (SystemParametersInfoW(0x2028, 0, ref sz, 0) && sz >= 16 && sz <= 256) {
            return (int)sz;
        }
        return 32;
    }
}
"@
}

function Ensure-Dirs {
    if (-not (Test-Path $AppDataRoot))  { New-Item -ItemType Directory -Path $AppDataRoot -Force | Out-Null }
    if (-not (Test-Path $InstalledDir)) { New-Item -ItemType Directory -Path $InstalledDir -Force | Out-Null }
}

function Get-CurrentCursorSizePx {
    try {
        $reg = Get-ItemProperty -Path $RegPath -ErrorAction SilentlyContinue
        if ($reg -and $null -ne $reg.CursorBaseSize -and [int]$reg.CursorBaseSize -ge 32) {
            return [int]$reg.CursorBaseSize
        }
    } catch {}
    return [CursorForgeWin32V3]::GetCursorSize()
}

function Save-OriginalSnapshotIfNeeded {
    Ensure-Dirs
    if (Test-Path $SnapshotFile) {
        try {
            $oldSnap = Get-Content -Path $SnapshotFile -Raw -Encoding UTF8 | ConvertFrom-Json
            if (-not ($oldSnap.PSObject.Properties.Name -contains "cursorBaseSize")) {
                $curPx = Get-CurrentCursorSizePx
                $accItem = Get-ItemProperty -Path $AccRegPath -ErrorAction SilentlyContinue
                $accVal = if ($accItem -and $null -ne $accItem.CursorSize) { [int]$accItem.CursorSize } else { 1 }
                $oldSnap | Add-Member -NotePropertyName "cursorBaseSize" -NotePropertyValue $curPx -Force
                $oldSnap | Add-Member -NotePropertyName "accessibilityCursorSize" -NotePropertyValue $accVal -Force
                $oldSnap | ConvertTo-Json -Depth 6 | Set-Content -Path $SnapshotFile -Encoding UTF8
            }
        } catch {}
        return $false
    }
    $regItem = Get-ItemProperty -Path $RegPath -ErrorAction SilentlyContinue
    $accItem = Get-ItemProperty -Path $AccRegPath -ErrorAction SilentlyContinue
    $curPx   = Get-CurrentCursorSizePx
    $accSize = if ($accItem -and $null -ne $accItem.CursorSize) { [int]$accItem.CursorSize } else { 1 }

    $snap = [ordered]@{
        capturedAt              = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        schemeName              = ""
        schemeSource            = 0
        cursorBaseSize          = $curPx
        accessibilityCursorSize = $accSize
        slots                   = [ordered]@{}
    }
    if ($regItem) {
        if ($null -ne $regItem."(default)") { $snap.schemeName = [string]$regItem."(default)" }
        if ($null -ne $regItem."Scheme Source") { $snap.schemeSource = [int]$regItem."Scheme Source" }
        foreach ($s in $All17Slots) {
            $k = $s.Reg
            $val = $regItem.$k
            $snap.slots[$k] = if ($null -ne $val) { [string]$val } else { "" }
        }
    }
    $snap | ConvertTo-Json -Depth 6 | Set-Content -Path $SnapshotFile -Encoding UTF8
    Write-Host "  [快照] 已首次保存系统原始光标与原始大小($curPx px)永久快照" -ForegroundColor Cyan
    return $true
}

function Load-UserPreferences {
    Ensure-Dirs
    if (Test-Path $PrefsFile) {
        try {
            return (Get-Content -Path $PrefsFile -Raw -Encoding UTF8 | ConvertFrom-Json)
        } catch {}
    }
    return $null
}

function Get-SavedShowCharacter {
    $prefs = Load-UserPreferences
    if ($prefs -and ($prefs.PSObject.Properties.Name -contains "showCharacter")) {
        return [bool]$prefs.showCharacter
    }
    return $true
}

function Save-UserPreferences {
    param(
        [string]$TargetSlug,
        [int]$SizePx,
        [hashtable]$ModesMap,
        [object]$ShowCharVal = $null,
        [string]$LastSuiteDir = ""
    )
    Ensure-Dirs
    $existing = Load-UserPreferences

    $effSlug = if ($TargetSlug) { $TargetSlug } elseif ($existing -and $existing.lastSlug) { [string]$existing.lastSlug } else { "" }
    $effSize = if ($SizePx -ge 32) { $SizePx } elseif ($existing -and $existing.cursorSize) { [int]$existing.cursorSize } else { Get-CurrentCursorSizePx }
    $effShow = if ($null -ne $ShowCharVal) { [bool]$ShowCharVal } elseif ($existing -and ($existing.PSObject.Properties.Name -contains "showCharacter")) { [bool]$existing.showCharacter } else { $true }
    $effDir  = if ($LastSuiteDir) { $LastSuiteDir } elseif ($existing -and ($existing.PSObject.Properties.Name -contains "lastSuiteDir")) { [string]$existing.lastSuiteDir } else { "" }

    $root = [ordered]@{
        lastSlug      = $effSlug
        lastSuiteDir  = $effDir
        cursorSize    = $effSize
        showCharacter = $effShow
        suites        = [ordered]@{}
    }
    if ($existing -and $existing.suites) {
        foreach ($prop in $existing.suites.PSObject.Properties) {
            $copy = [ordered]@{}
            foreach ($sp in $prop.Value.PSObject.Properties) {
                $copy[$sp.Name] = [string]$sp.Value
            }
            $root.suites[$prop.Name] = $copy
        }
    }
    if ($effSlug -and $ModesMap) {
        $orderedModes = [ordered]@{}
        foreach ($s in $All17Slots) {
            $k = $s.Reg
            $orderedModes[$k] = if ($ModesMap.ContainsKey($k)) { [string]$ModesMap[$k] } else { if ($s.DefaultAnim) { "animated" } else { "static" } }
        }
        $root.suites[$effSlug] = $orderedModes
    }
    $root | ConvertTo-Json -Depth 6 | Set-Content -Path $PrefsFile -Encoding UTF8
}

function Set-SystemCursorSize {
    param([int]$SizePx)
    if ($SizePx -lt 32)  { $SizePx = 32 }
    if ($SizePx -gt 128) { $SizePx = 128 }
    Save-OriginalSnapshotIfNeeded | Out-Null

    $accLevel = [int][Math]::Max(1, [Math]::Min(15, [Math]::Round(($SizePx - 32) / 16.0) + 1))

    if (-not (Test-Path $RegPath))    { New-Item -Path $RegPath -Force | Out-Null }
    if (-not (Test-Path $AccRegPath)) { New-Item -Path $AccRegPath -Force | Out-Null }

    Set-ItemProperty -Path $RegPath -Name "CursorBaseSize" -Value $SizePx -Type DWord
    Set-ItemProperty -Path $AccRegPath -Name "CursorSize" -Value $accLevel -Type DWord

    [CursorForgeWin32V3]::SetCursorSize($SizePx) | Out-Null
    [CursorForgeWin32V3]::RefreshCursors() | Out-Null

    Save-UserPreferences -TargetSlug "" -SizePx $SizePx -ModesMap $null -ShowCharVal $null -LastSuiteDir ""

    Write-Host "  [大小] 已立即将系统光标大小调整为 ${SizePx}px（Windows 辅助功能档位 $accLevel）！" -ForegroundColor Green
}

function Resolve-SlotModes {
    param([string]$TargetSlug, [string]$PresetMode, [string]$ModesJsonStr)
    $map = @{}
    foreach ($s in $All17Slots) {
        $map[$s.Reg] = if ($s.DefaultAnim) { "animated" } else { "static" }
    }

    if ($PresetMode -eq "AllAnimated") {
        foreach ($s in $All17Slots) { $map[$s.Reg] = "animated" }
    }
    elseif ($PresetMode -eq "AllStatic") {
        foreach ($s in $All17Slots) { $map[$s.Reg] = "static" }
    }
    elseif ($PresetMode -eq "Saved") {
        $prefs = Load-UserPreferences
        if ($prefs -and $prefs.suites -and $TargetSlug -and ($prefs.suites.PSObject.Properties.Name -contains $TargetSlug)) {
            $savedObj = $prefs.suites.$TargetSlug
            foreach ($s in $All17Slots) {
                $k = $s.Reg
                if ($savedObj.PSObject.Properties.Name -contains $k) {
                    $v = [string]$savedObj.$k
                    if ($v -eq "animated" -or $v -eq "static") { $map[$k] = $v }
                }
            }
        }
    }

    if ($ModesJsonStr) {
        $parsed = $ModesJsonStr | ConvertFrom-Json
        foreach ($s in $All17Slots) {
            $k = $s.Reg
            if ($parsed.PSObject.Properties.Name -contains $k) {
                $v = [string]$parsed.$k
                if ($v -eq "animated" -or $v -eq "static") { $map[$k] = $v }
            }
        }
    }
    return $map
}

function Resolve-EffectiveShowCharacter {
    param([string]$ShowMode)
    if ($ShowMode -eq "On")  { return $true }
    if ($ShowMode -eq "Off") { return $false }
    return (Get-SavedShowCharacter)
}

function Resolve-ActiveSuiteDir {
    param([string]$ExplicitSuiteDir)
    if ($ExplicitSuiteDir -and (Test-Path (Join-Path $ExplicitSuiteDir "cursors"))) {
        return (Resolve-Path -LiteralPath $ExplicitSuiteDir).Path
    }
    $parentDir = Split-Path -Parent $PSScriptRoot
    # If running inside a standalone single-character folder
    if (Test-Path (Join-Path $parentDir "cursors")) {
        return $parentDir
    }
    $prefs = Load-UserPreferences
    # Prefer suite folder inside current 5-in-1 root matching lastSlug (safe even if user moved folder!)
    $idxPath = Join-Path $parentDir "suites_index.json"
    if (Test-Path $idxPath) {
        $idx = Get-Content -LiteralPath $idxPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($prefs -and $prefs.lastSlug) {
            foreach ($st in $idx.suites) {
                if ([string]$st.slug -eq [string]$prefs.lastSlug) {
                    $cand = Join-Path $parentDir $st.folder
                    if (Test-Path (Join-Path $cand "cursors")) { return $cand }
                }
            }
        }
        # Fallback to first available suite in 5-in-1 root
        foreach ($st in $idx.suites) {
            $cand = Join-Path $parentDir $st.folder
            if (Test-Path (Join-Path $cand "cursors")) { return $cand }
        }
    }
    if ($prefs -and ($prefs.PSObject.Properties.Name -contains "lastSuiteDir") -and $prefs.lastSuiteDir) {
        if (Test-Path (Join-Path $prefs.lastSuiteDir "cursors")) {
            return $prefs.lastSuiteDir
        }
    }
    throw "未找到可用的光标套装目录，请确认已完整解压压缩包！"
}

function Install-Suite {
    param(
        [string]$TargetSuiteDir,
        [string]$TargetSlug = "",
        [string]$TargetDisplayName = "",
        [string]$PresetMode = "Saved",
        [string]$ModesJsonStr = "",
        [int]$SizePx = 0,
        [string]$ShowCharacterMode = "Saved"
    )

    $resolvedDir = Resolve-ActiveSuiteDir -ExplicitSuiteDir $TargetSuiteDir
    $srcCurRoot      = Join-Path $resolvedDir "cursors"
    $srcStatic       = Join-Path $srcCurRoot "static"
    $srcAnimated     = Join-Path $srcCurRoot "animated"
    $srcPureStatic   = Join-Path $srcCurRoot "pure_static"
    $srcPureAnimated = Join-Path $srcCurRoot "pure_animated"

    if (-not (Test-Path $srcCurRoot)) {
        throw "找不到 cursors 文件夹：$srcCurRoot"
    }

    $manifestPath = Join-Path $resolvedDir "manifest.json"
    if (Test-Path $manifestPath) {
        $manifest = Get-Content -Path $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if (-not $TargetSlug)        { $TargetSlug = [string]$manifest.slug }
        if (-not $TargetDisplayName) { $TargetDisplayName = [string]$manifest.cn_name }
    }
    if (-not $TargetSlug)        { $TargetSlug = "custom_suite" }
    if (-not $TargetDisplayName) { $TargetDisplayName = $TargetSlug }

    Save-OriginalSnapshotIfNeeded | Out-Null

    $showChar = Resolve-EffectiveShowCharacter -ShowMode $ShowCharacterMode
    $modesMap = Resolve-SlotModes -TargetSlug $TargetSlug -PresetMode $PresetMode -ModesJsonStr $ModesJsonStr

    $variantTag = if ($showChar) { "char" } else { "pure" }
    $destDir = Join-Path $InstalledDir ("${TargetSlug}_${variantTag}")
    if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }

    $schemeEntries = @()
    $animCount = 0
    $staticCount = 0
    $pureUsedCount = 0

    foreach ($s in $All17Slots) {
        $wantAnim = ($modesMap[$s.Reg] -eq "animated")
        $candAnim       = Join-Path $srcAnimated     ($s.Id + ".ani")
        $candStatic     = Join-Path $srcStatic       ($s.Id + ".cur")
        $candPureAnim   = Join-Path $srcPureAnimated ($s.Id + ".ani")
        $candPureStatic = Join-Path $srcPureStatic   ($s.Id + ".cur")

        $srcFile = $null
        $chosenExt = ".cur"

        if (-not $showChar) {
            # Character OFF -> prioritize pure_animated / pure_static, fallback to shared animated / static for the 7 character-free slots
            if ($wantAnim -and (Test-Path $candPureAnim)) {
                $srcFile = $candPureAnim; $chosenExt = ".ani"; $animCount++; $pureUsedCount++
            } elseif ((-not $wantAnim) -and (Test-Path $candPureStatic)) {
                $srcFile = $candPureStatic; $chosenExt = ".cur"; $staticCount++; $pureUsedCount++
            } elseif ($wantAnim -and (Test-Path $candAnim)) {
                $srcFile = $candAnim; $chosenExt = ".ani"; $animCount++
            } elseif (Test-Path $candStatic) {
                $srcFile = $candStatic; $chosenExt = ".cur"; $staticCount++
            }
        } else {
            # Character ON -> use full character-bearing animated / static cursors
            if ($wantAnim -and (Test-Path $candAnim)) {
                $srcFile = $candAnim; $chosenExt = ".ani"; $animCount++
            } elseif ((-not $wantAnim) -and (Test-Path $candStatic)) {
                $srcFile = $candStatic; $chosenExt = ".cur"; $staticCount++
            } elseif (Test-Path $candAnim) {
                $srcFile = $candAnim; $chosenExt = ".ani"; $animCount++
            } elseif (Test-Path $candStatic) {
                $srcFile = $candStatic; $chosenExt = ".cur"; $staticCount++
            }
        }

        if (-not $srcFile) {
            throw "缺少指针文件：$($s.Id)"
        }

        $dstFile = Join-Path $destDir ($s.Id + $chosenExt)
        Copy-Item -LiteralPath $srcFile -Destination $dstFile -Force
        Set-ItemProperty -Path $RegPath -Name $s.Reg -Value $dstFile -Type ExpandString
        $schemeEntries += $dstFile
    }

    $modeLabel = if ($showChar) { "含人物" } else { "纯净指针" }
    $schemeTitle = "CursorForge - $TargetDisplayName ($modeLabel)"
    Set-ItemProperty -Path $RegPath -Name "(Default)" -Value $schemeTitle -Type String
    Set-ItemProperty -Path $RegPath -Name "Scheme Source" -Value 1 -Type DWord
    if (-not (Test-Path $SchemesPath)) { New-Item -Path $SchemesPath -Force | Out-Null }
    Set-ItemProperty -Path $SchemesPath -Name $schemeTitle -Value ($schemeEntries[0..14] -join ",") -Type ExpandString

    $effectiveSize = if ($SizePx -ge 32) { $SizePx } else { Get-CurrentCursorSizePx }
    if ($SizePx -ge 32) {
        $clamped = [Math]::Max(32, [Math]::Min(128, $SizePx))
        $accLevel = [int][Math]::Max(1, [Math]::Min(15, [Math]::Round(($clamped - 32) / 16.0) + 1))
        if (-not (Test-Path $AccRegPath)) { New-Item -Path $AccRegPath -Force | Out-Null }
        Set-ItemProperty -Path $RegPath -Name "CursorBaseSize" -Value $clamped -Type DWord
        Set-ItemProperty -Path $AccRegPath -Name "CursorSize" -Value $accLevel -Type DWord
        [CursorForgeWin32V3]::SetCursorSize($clamped) | Out-Null
        $effectiveSize = $clamped
    }

    [CursorForgeWin32V3]::RefreshCursors() | Out-Null
    Save-UserPreferences -TargetSlug $TargetSlug -SizePx $effectiveSize -ModesMap $modesMap -ShowCharVal $showChar -LastSuiteDir $resolvedDir

    Write-Host ""
    Write-Host "  ================================================================" -ForegroundColor Green
    Write-Host "  [成功] 已秒切至【$TargetDisplayName · $modeLabel】！" -ForegroundColor Green
    Write-Host "  当前状态：人物图像=$(if($showChar){'开启'}else{'关闭（保留纯净版指针）'}) · 动态 $animCount 枚 · 静态 $staticCount 枚 · 大小 ${effectiveSize}px" -ForegroundColor Cyan
    Write-Host "  方案名称：$schemeTitle" -ForegroundColor Gray
    Write-Host "  安装目录：$destDir" -ForegroundColor Gray
    Write-Host "  ================================================================" -ForegroundColor Green
}

function Switch-CharacterDisplay {
    param(
        [string]$Mode,          # "On", "Off", "Toggle"
        [string]$ExplicitDir = ""
    )
    $currentShow = Get-SavedShowCharacter
    $targetMode = if ($Mode -eq "Toggle") {
        if ($currentShow) { "Off" } else { "On" }
    } else {
        $Mode
    }
    $resolvedDir = Resolve-ActiveSuiteDir -ExplicitSuiteDir $ExplicitDir
    Install-Suite -TargetSuiteDir $resolvedDir -PresetMode "Saved" -ShowCharacterMode $targetMode
}

function Restore-FromSnapshot {
    if (-not (Test-Path $SnapshotFile)) {
        Write-Host "  [提示] 尚未检测到永久快照文件，将直接为你恢复 Windows 默认系统光标与默认大小..." -ForegroundColor Yellow
        Reset-WindowsDefault
        return
    }
    $snap = Get-Content -Path $SnapshotFile -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($s in $All17Slots) {
        $k = $s.Reg
        $val = ""
        if ($snap.slots -and ($snap.slots.PSObject.Properties.Name -contains $k)) {
            $val = [string]$snap.slots.$k
        }
        Set-ItemProperty -Path $RegPath -Name $k -Value $val -Type ExpandString
    }
    Set-ItemProperty -Path $RegPath -Name "(Default)" -Value ([string]$snap.schemeName) -Type String
    Set-ItemProperty -Path $RegPath -Name "Scheme Source" -Value ([int]$snap.schemeSource) -Type DWord

    $origPx = if ($snap.PSObject.Properties.Name -contains "cursorBaseSize" -and [int]$snap.cursorBaseSize -ge 32) { [int]$snap.cursorBaseSize } else { 32 }
    $origAcc = if ($snap.PSObject.Properties.Name -contains "accessibilityCursorSize" -and [int]$snap.accessibilityCursorSize -ge 1) { [int]$snap.accessibilityCursorSize } else { 1 }
    if (-not (Test-Path $AccRegPath)) { New-Item -Path $AccRegPath -Force | Out-Null }
    Set-ItemProperty -Path $RegPath -Name "CursorBaseSize" -Value $origPx -Type DWord
    Set-ItemProperty -Path $AccRegPath -Name "CursorSize" -Value $origAcc -Type DWord

    [CursorForgeWin32V3]::SetCursorSize($origPx) | Out-Null
    [CursorForgeWin32V3]::RefreshCursors() | Out-Null

    Write-Host ""
    Write-Host "  ================================================================" -ForegroundColor Cyan
    Write-Host "  [已还原] 已从永久快照（$($snap.capturedAt)）精准还原原始光标与原始大小(${origPx}px)！" -ForegroundColor Cyan
    Write-Host "  ================================================================" -ForegroundColor Cyan
}

function Reset-WindowsDefault {
    foreach ($s in $All17Slots) {
        Set-ItemProperty -Path $RegPath -Name $s.Reg -Value "" -Type ExpandString
    }
    Set-ItemProperty -Path $RegPath -Name "(Default)" -Value "Windows Default" -Type String
    Set-ItemProperty -Path $RegPath -Name "Scheme Source" -Value 2 -Type DWord
    if (-not (Test-Path $AccRegPath)) { New-Item -Path $AccRegPath -Force | Out-Null }
    Set-ItemProperty -Path $RegPath -Name "CursorBaseSize" -Value 32 -Type DWord
    Set-ItemProperty -Path $AccRegPath -Name "CursorSize" -Value 1 -Type DWord
    [CursorForgeWin32V3]::SetCursorSize(32) | Out-Null
    [CursorForgeWin32V3]::RefreshCursors() | Out-Null

    Write-Host ""
    Write-Host "  ================================================================" -ForegroundColor Cyan
    Write-Host "  [已重置] 已恢复为 Windows 系统默认光标与 32px 默认大小！" -ForegroundColor Cyan
    Write-Host "  ================================================================" -ForegroundColor Cyan
}

function Show-Status {
    $regItem = Get-ItemProperty -Path $RegPath -ErrorAction SilentlyContinue
    $curScheme = if ($regItem -and $regItem."(default)") { $regItem."(default)" } else { "(Windows 默认)" }
    $curPx = Get-CurrentCursorSizePx
    $showChar = Get-SavedShowCharacter
    $hasSnap = Test-Path $SnapshotFile
    Write-Host "  当前系统光标方案：$curScheme" -ForegroundColor White
    Write-Host "  人物图像显示状态：$(if($showChar){'开启（含 Q 版角色）'}else{'关闭（纯净指针版）'})" -ForegroundColor Cyan
    Write-Host "  当前系统光标大小：${curPx}px" -ForegroundColor White
    Write-Host "  永久原始快照状态：$(if($hasSnap){'已保护 (' + $SnapshotFile + ')'}else{'尚未建立（首次安装时自动建立）'})" -ForegroundColor DarkGray
}

function Launch-GUI {
    $guiPath = Join-Path $PSScriptRoot "CursorForge_GUI.ps1"
    if (Test-Path $guiPath) {
        & $guiPath -SuiteDir $SuiteDir
    } else {
        Write-Host "  [提示] 未找到图形界面脚本，已回退至状态查看。" -ForegroundColor Yellow
        Show-Status
    }
}

# Only dispatch CLI action when invoked directly (not dot-sourced by CursorForge_GUI.ps1)
if ($MyInvocation.InvocationName -ne '.') {
    switch ($Action) {
        "Install"         { Install-Suite -TargetSuiteDir $SuiteDir -TargetSlug $Slug -TargetDisplayName $DisplayName -PresetMode $Preset -ModesJsonStr $SlotModesJson -SizePx $CursorSize -ShowCharacterMode $ShowCharacter }
        "ShowCharacter"   { Switch-CharacterDisplay -Mode "On"     -ExplicitDir $SuiteDir }
        "HideCharacter"   { Switch-CharacterDisplay -Mode "Off"    -ExplicitDir $SuiteDir }
        "ToggleCharacter" { Switch-CharacterDisplay -Mode "Toggle" -ExplicitDir $SuiteDir }
        "SetSize"         { Set-SystemCursorSize -SizePx $CursorSize }
        "Restore"         { Restore-FromSnapshot }
        "ResetDefault"    { Reset-WindowsDefault }
        "Status"          { Show-Status }
        "GUI"             { Launch-GUI }
        default           { Launch-GUI }
    }
}
