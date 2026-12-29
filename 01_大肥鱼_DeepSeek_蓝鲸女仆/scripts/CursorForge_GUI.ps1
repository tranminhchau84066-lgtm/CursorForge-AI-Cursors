#Requires -Version 5.1
<#
.SYNOPSIS
  CursorForge AI Visual Control Center (Zero-EXE Native Windows WPF GUI)
  - Switch between all 5 AI themes (or standalone single-suite mode automatically)
  - Real-time Cursor Size slider (32px - 128px) with quick presets + live apply
  - Individual per-slot Static (.cur) / Animated (.ani) toggle for ALL 17 cursor states
  - One-click presets: Video Default (4 ANI + 13 CUR), All Animated (17 ANI), All Static (17 CUR)
  - Permanent Snapshot Restore (restores both original cursors and original cursor size)
#>

param(
    [string]$SuiteDir = ""
)

$ErrorActionPreference = "Stop"

# Ensure STA apartment for WPF
if ([System.Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    $argsList = @('-STA', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', $MyInvocation.MyCommand.Path)
    if ($SuiteDir) { $argsList += @('-SuiteDir', $SuiteDir) }
    Start-Process -FilePath "powershell.exe" -ArgumentList $argsList
    exit 0
}

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# Dot-source the shared backend engine
$ManagerScript = Join-Path $PSScriptRoot "CursorForge_Manager.ps1"
. $ManagerScript

# Discover available suites (works both in 5-in-1 root folder AND in standalone single-character folder!)
function Discover-Suites {
    $found = @()
    $parentDir = Split-Path -Parent $PSScriptRoot

    if ($SuiteDir -and (Test-Path (Join-Path $SuiteDir "manifest.json"))) {
        $m = Get-Content -LiteralPath (Join-Path $SuiteDir "manifest.json") -Raw -Encoding UTF8 | ConvertFrom-Json
        $found += @{ Dir = (Resolve-Path -LiteralPath $SuiteDir).Path; Manifest = $m }
        return ,$found
    }

    # Check if parent folder itself IS a single standalone suite
    if (Test-Path (Join-Path $parentDir "manifest.json")) {
        $m = Get-Content -LiteralPath (Join-Path $parentDir "manifest.json") -Raw -Encoding UTF8 | ConvertFrom-Json
        $found += @{ Dir = $parentDir; Manifest = $m }
        return ,$found
    }

    # Otherwise discover all suites under 5-in-1 root via suites_index.json or subfolder scan
    $idxPath = Join-Path $parentDir "suites_index.json"
    if (Test-Path $idxPath) {
        $idx = Get-Content -LiteralPath $idxPath -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($st in $idx.suites) {
            $sd = Join-Path $parentDir $st.folder
            $mp = Join-Path $sd "manifest.json"
            if (Test-Path $mp) {
                $m = Get-Content -LiteralPath $mp -Raw -Encoding UTF8 | ConvertFrom-Json
                $found += @{ Dir = $sd; Manifest = $m }
            }
        }
    }
    if ($found.Count -eq 0) {
        Get-ChildItem -LiteralPath $parentDir -Directory | Sort-Object Name | ForEach-Object {
            $mp = Join-Path $_.FullName "manifest.json"
            if (Test-Path $mp) {
                $m = Get-Content -LiteralPath $mp -Raw -Encoding UTF8 | ConvertFrom-Json
                $found += @{ Dir = $_.FullName; Manifest = $m }
            }
        }
    }
    return ,$found
}

$DiscoveredSuites = Discover-Suites
if ($DiscoveredSuites.Count -eq 0) {
    [System.Windows.MessageBox]::Show("未找到可用的光标套装目录（缺少 manifest.json）。请确认已完整解压压缩包！", "CursorForge 提示", "OK", "Warning") | Out-Null
    exit 1
}

# Helper to convert hex color string to WPF SolidColorBrush
function New-Brush([string]$hex) {
    $conv = New-Object System.Windows.Media.BrushConverter
    return $conv.ConvertFromString($hex)
}

function Load-BitmapSafe([string]$imgPath) {
    if (-not (Test-Path -LiteralPath $imgPath)) { return $null }
    try {
        $bmp = New-Object System.Windows.Media.Imaging.BitmapImage
        $bmp.BeginInit()
        $bmp.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
        $bmp.UriSource = New-Object System.Uri($imgPath)
        $bmp.DecodePixelWidth = 64
        $bmp.EndInit()
        $bmp.Freeze()
        return $bmp
    } catch {
        return $null
    }
}

# Build clean dark-gold XAML window
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="CursorForge AI 光标控制中心（大小调节 · 17项动静独立配置 · 零EXE）"
        Width="960" Height="700" MinWidth="780" MinHeight="560"
        WindowStartupLocation="CenterScreen"
        Background="#0D1426" Foreground="#F1F5F9"
        FontFamily="Microsoft YaHei UI, Segoe UI">
  <Window.Resources>
    <Style x:Key="PillBtn" TargetType="Button">
      <Setter Property="Background" Value="#1B2846"/>
      <Setter Property="Foreground" Value="#CBD5E1"/>
      <Setter Property="BorderBrush" Value="#33456E"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="12,6"/>
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}"
                    BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}"
                    CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="BorderBrush" Value="#E2C37B"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="GoldBtn" TargetType="Button" BasedOn="{StaticResource PillBtn}">
      <Setter Property="Background" Value="#E2C37B"/>
      <Setter Property="Foreground" Value="#16110A"/>
      <Setter Property="BorderBrush" Value="#F2DC9F"/>
      <Setter Property="FontWeight" Value="Bold"/>
    </Style>
  </Window.Resources>

  <Grid Margin="18,16,18,14">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- Row 0: Header & Suite Switcher Tabs -->
    <Border Grid.Row="0" Background="#131E38" BorderBrush="#2C3E66" BorderThickness="1" CornerRadius="12" Padding="14,12" Margin="0,0,0,12">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="Auto"/>
          <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>
        <StackPanel Grid.Column="0" VerticalAlignment="Center" Margin="0,0,16,0">
          <TextBlock x:Name="TxtHeaderTitle" Text="CursorForge AI 光标控制中心" FontSize="18" FontWeight="Bold" Foreground="#F8FAFC"/>
          <TextBlock x:Name="TxtHeaderSub" Text="零 EXE 免管理员 · 永久快照保护 · 32–128px 多 DPI" FontSize="11.5" Foreground="#94A3B8" Margin="0,2,0,0"/>
        </StackPanel>
        <WrapPanel x:Name="SuiteTabsPanel" Grid.Column="1" HorizontalAlignment="Right" VerticalAlignment="Center"/>
      </Grid>
    </Border>

    <!-- Row 1: Cursor Size Control Panel -->
    <Border Grid.Row="1" Background="#131E38" BorderBrush="#2C3E66" BorderThickness="1" CornerRadius="12" Padding="14,11" Margin="0,0,0,12">
      <Grid>
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <DockPanel Grid.Row="0" Margin="0,0,0,8">
          <TextBlock Text="光标大小实时调节" FontSize="14" FontWeight="Bold" Foreground="#E2C37B" VerticalAlignment="Center"/>
          <TextBlock x:Name="TxtSizeBadge" Text="当前：32 px（默认精巧）" FontSize="13" FontWeight="SemiBold" Foreground="#38BDF8" Margin="14,0,0,0" VerticalAlignment="Center"/>
          <Button x:Name="BtnApplySizeOnly" Content="立即仅应用大小" Style="{StaticResource PillBtn}" DockPanel.Dock="Right" HorizontalAlignment="Right" Margin="0"/>
        </DockPanel>
        <Grid Grid.Row="1">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <Slider x:Name="SliderSize" Grid.Column="0" Minimum="32" Maximum="128" Value="32"
                  TickFrequency="8" IsSnapToTickEnabled="True" VerticalAlignment="Center" Margin="0,0,14,0"/>
          <StackPanel x:Name="SizePresetPanel" Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center"/>
        </Grid>
      </Grid>
    </Border>

    <!-- Row 2: Per-Slot Mode Toolbar -->
    <DockPanel Grid.Row="2" Margin="2,0,2,8">
      <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
        <TextBlock Text="17 枚光标状态 · 逐项配置动态 / 静态" FontSize="14" FontWeight="Bold" Foreground="#F8FAFC"/>
        <TextBlock x:Name="TxtModeSummary" Text="（当前：4 枚动态 ANI · 13 枚静态 CUR）" FontSize="12.5" Foreground="#E2C37B" Margin="10,1,0,0" VerticalAlignment="Center"/>
      </StackPanel>
      <StackPanel Orientation="Horizontal" DockPanel.Dock="Right" HorizontalAlignment="Right">
        <Button x:Name="BtnPresetDefault" Content="视频默认 (4动13静)" Style="{StaticResource PillBtn}" Padding="10,4" FontSize="12"/>
        <Button x:Name="BtnPresetAllAnim" Content="全部动态 (17动)" Style="{StaticResource PillBtn}" Padding="10,4" FontSize="12"/>
        <Button x:Name="BtnPresetAllStatic" Content="全部静态 (17静)" Style="{StaticResource PillBtn}" Padding="10,4" FontSize="12" Margin="0"/>
      </StackPanel>
    </DockPanel>

    <!-- Row 3: Scrollable 2-Column Grid of All 17 Cursor States -->
    <Border Grid.Row="3" Background="#0F182E" BorderBrush="#233356" BorderThickness="1" CornerRadius="12" Padding="8">
      <ScrollViewer VerticalScrollBarVisibility="Auto">
        <UniformGrid x:Name="SlotsGrid" Columns="2" Margin="2"/>
      </ScrollViewer>
    </Border>

    <!-- Row 4: Bottom Action Bar + Status Line -->
    <Grid Grid.Row="4" Margin="0,12,0,0">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>
      <DockPanel Grid.Row="0">
        <StackPanel Orientation="Horizontal" DockPanel.Dock="Left">
          <Button x:Name="BtnRestoreSnap" Content="一键还原原始光标与大小" Style="{StaticResource PillBtn}" Padding="13,9"/>
          <Button x:Name="BtnResetWin" Content="恢复系统默认" Style="{StaticResource PillBtn}" Padding="12,9"/>
          <Button x:Name="BtnOpenStudio" Content="离线 8× 热点工坊" Style="{StaticResource PillBtn}" Padding="12,9"/>
        </StackPanel>
        <Button x:Name="BtnApplyAll" Content="立即应用当前主题、大小与动静配置（1秒生效）"
                Style="{StaticResource GoldBtn}" DockPanel.Dock="Right" HorizontalAlignment="Right"
                Padding="20,9" FontSize="14" Margin="0"/>
      </DockPanel>
      <TextBlock x:Name="TxtStatus" Grid.Row="1" Text="就绪：你可以自由拖动滑块调大小、逐项点击切换动态/静态，然后点击右下角金色按钮立即生效。"
                 FontSize="12" Foreground="#94A3B8" Margin="2,8,2,0" TextTrimming="CharacterEllipsis"/>
    </Grid>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$TxtHeaderTitle   = $window.FindName("TxtHeaderTitle")
$TxtHeaderSub     = $window.FindName("TxtHeaderSub")
$SuiteTabsPanel   = $window.FindName("SuiteTabsPanel")
$TxtSizeBadge     = $window.FindName("TxtSizeBadge")
$SliderSize       = $window.FindName("SliderSize")
$SizePresetPanel  = $window.FindName("SizePresetPanel")
$BtnApplySizeOnly = $window.FindName("BtnApplySizeOnly")
$TxtModeSummary   = $window.FindName("TxtModeSummary")
$BtnPresetDefault = $window.FindName("BtnPresetDefault")
$BtnPresetAllAnim = $window.FindName("BtnPresetAllAnim")
$BtnPresetAllStatic = $window.FindName("BtnPresetAllStatic")
$SlotsGrid        = $window.FindName("SlotsGrid")
$BtnRestoreSnap   = $window.FindName("BtnRestoreSnap")
$BtnResetWin      = $window.FindName("BtnResetWin")
$BtnOpenStudio    = $window.FindName("BtnOpenStudio")
$BtnApplyAll      = $window.FindName("BtnApplyAll")
$TxtStatus        = $window.FindName("TxtStatus")

# App state
$script:SelectedSuiteIndex = 0
$script:SuiteSlotModes = @{}   # slug -> hashtable(regKey -> "animated"|"static")
$script:SlotToggleButtons = @{} # regKey -> Button

# Initialize per-suite slot modes from saved user preferences (or video defaults)
$savedPrefs = Load-UserPreferences
for ($i = 0; $i -lt $DiscoveredSuites.Count; $i++) {
    $sl = [string]$DiscoveredSuites[$i].Manifest.slug
    $script:SuiteSlotModes[$sl] = Resolve-SlotModes -TargetSlug $sl -PresetMode "Saved" -ModesJsonStr ""
    if ($savedPrefs -and $savedPrefs.lastSlug -and ([string]$savedPrefs.lastSlug -eq $sl)) {
        $script:SelectedSuiteIndex = $i
    }
}

# Initialize slider to current real system cursor size
$initPx = Get-CurrentCursorSizePx
if ($initPx -lt 32) { $initPx = 32 }
if ($initPx -gt 128) { $initPx = 128 }
$SliderSize.Value = $initPx

function Format-SizeLabel([int]$px) {
    $desc = if ($px -le 36) { "系统默认精巧" }
            elseif ($px -le 52) { "舒适推荐" }
            elseif ($px -le 68) { "高清清晰" }
            elseif ($px -le 88) { "大号醒目" }
            elseif ($px -le 104) { "超大展示" }
            else { "巨型展示" }
    return "当前：${px} px（$desc）"
}
$TxtSizeBadge.Text = Format-SizeLabel ([int]$SliderSize.Value)

function Update-ModeSummary {
    $suite = $DiscoveredSuites[$script:SelectedSuiteIndex]
    $slug  = [string]$suite.Manifest.slug
    $modes = $script:SuiteSlotModes[$slug]
    $aCnt = 0; $sCnt = 0
    foreach ($s in $All17Slots) {
        if ($modes[$s.Reg] -eq "animated") { $aCnt++ } else { $sCnt++ }
    }
    $TxtModeSummary.Text = "（当前：动态 $aCnt 枚 · 静态 $sCnt 枚）"
}

function Style-ToggleButton($btn, [bool]$isAnim) {
    if ($isAnim) {
        $btn.Content     = "动态 ANI"
        $btn.Background  = New-Brush "#E2C37B"
        $btn.Foreground  = New-Brush "#1A1208"
        $btn.BorderBrush = New-Brush "#F5E2AC"
    } else {
        $btn.Content     = "静态 CUR"
        $btn.Background  = New-Brush "#1E2D4F"
        $btn.Foreground  = New-Brush "#CBD5E1"
        $btn.BorderBrush = New-Brush "#3B5180"
    }
}

function Render-SuiteTabs {
    $SuiteTabsPanel.Children.Clear()
    if ($DiscoveredSuites.Count -le 1) { return }
    for ($i = 0; $i -lt $DiscoveredSuites.Count; $i++) {
        $idx = $i
        $m = $DiscoveredSuites[$i].Manifest
        $btn = New-Object System.Windows.Controls.Button
        $btn.Content = [string]$m.cn_name
        $btn.Tag = $idx
        $btn.Style = if ($idx -eq $script:SelectedSuiteIndex) { $window.Resources["GoldBtn"] } else { $window.Resources["PillBtn"] }
        $btn.Add_Click({
            param($sender, $e)
            $script:SelectedSuiteIndex = [int]$sender.Tag
            Render-SuiteView
        })
        [void]$SuiteTabsPanel.Children.Add($btn)
    }
}

function Render-SlotsGrid {
    $SlotsGrid.Children.Clear()
    $script:SlotToggleButtons = @{}
    $suite = $DiscoveredSuites[$script:SelectedSuiteIndex]
    $sDir  = $suite.Dir
    $m     = $suite.Manifest
    $slug  = [string]$m.slug
    $modes = $script:SuiteSlotModes[$slug]

    $TxtHeaderTitle.Text = "CursorForge · $($m.cn_name)"
    $TxtHeaderSub.Text   = "$($m.en_subtitle)  |  零 EXE 免管理员 · 调大小 & 17 项动静独立配置"

    $slotInfoByReg = @{}
    foreach ($ms in $m.slots) { $slotInfoByReg[[string]$ms.reg_key] = $ms }

    foreach ($s in $All17Slots) {
        $regKey = $s.Reg
        $isAnim = ($modes[$regKey] -eq "animated")
        $ms = $slotInfoByReg[$regKey]
        $aniDesc = if ($ms -and $ms.ani_desc) { [string]$ms.ani_desc } else { "多帧物理动效" }

        $card = New-Object System.Windows.Controls.Border
        $card.Background = New-Brush "#162340"
        $card.BorderBrush = if ($isAnim) { New-Brush "#B8974F" } else { New-Brush "#26375E" }
        $card.BorderThickness = New-Object System.Windows.Thickness(1)
        $card.CornerRadius = New-Object System.Windows.CornerRadius(9)
        $card.Padding = New-Object System.Windows.Thickness(10, 7, 10, 7)
        $card.Margin = New-Object System.Windows.Thickness(4)

        $g = New-Object System.Windows.Controls.Grid
        $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = [System.Windows.GridLength]::Auto
        $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = New-Object System.Windows.GridLength(1, [System.Windows.GridUnitType]::Star)
        $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = [System.Windows.GridLength]::Auto
        $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1); $g.ColumnDefinitions.Add($c2)

        # Icon preview box
        $iconBorder = New-Object System.Windows.Controls.Border
        $iconBorder.Width = 42; $iconBorder.Height = 42
        $iconBorder.CornerRadius = New-Object System.Windows.CornerRadius(8)
        $iconBorder.Background = New-Brush "#0D1529"
        $iconBorder.Margin = New-Object System.Windows.Thickness(0, 0, 10, 0)
        $imgPath = Join-Path (Join-Path (Join-Path $sDir "web") "png64") ($s.Id + ".png")
        $bmp = Load-BitmapSafe $imgPath
        if ($bmp) {
            $img = New-Object System.Windows.Controls.Image
            $img.Source = $bmp; $img.Width = 36; $img.Height = 36
            $iconBorder.Child = $img
        }
        [System.Windows.Controls.Grid]::SetColumn($iconBorder, 0)
        [void]$g.Children.Add($iconBorder)

        # Labels
        $sp = New-Object System.Windows.Controls.StackPanel
        $sp.VerticalAlignment = "Center"
        $t1 = New-Object System.Windows.Controls.TextBlock
        $t1.Text = "$($s.Id.Substring(0,2)) $($s.CN)  ($regKey)"
        $t1.FontSize = 13; $t1.FontWeight = "SemiBold"; $t1.Foreground = New-Brush "#F8FAFC"
        $t2 = New-Object System.Windows.Controls.TextBlock
        $t2.Text = if ($isAnim) { "动态：$aniDesc" } else { "静态：32–128px 多 DPI 静态指针" }
        $t2.FontSize = 11; $t2.Foreground = if ($isAnim) { New-Brush "#E2C37B" } else { New-Brush "#94A3B8" }
        $t2.Margin = New-Object System.Windows.Thickness(0, 2, 0, 0)
        [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)
        [System.Windows.Controls.Grid]::SetColumn($sp, 1)
        [void]$g.Children.Add($sp)

        # Toggle button
        $tbtn = New-Object System.Windows.Controls.Button
        $tbtn.Style = $window.Resources["PillBtn"]
        $tbtn.Margin = New-Object System.Windows.Thickness(8, 0, 0, 0)
        $tbtn.Width = 86; $tbtn.Height = 30; $tbtn.FontSize = 12
        Style-ToggleButton $tbtn $isAnim
        $tbtn.Tag = @{ Reg = $regKey; Card = $card; SubText = $t2; AniDesc = $aniDesc }
        $tbtn.Add_Click({
            param($sender, $e)
            $info = $sender.Tag
            $curSuite = $DiscoveredSuites[$script:SelectedSuiteIndex]
            $curSlug  = [string]$curSuite.Manifest.slug
            $rk = $info.Reg
            $curVal = $script:SuiteSlotModes[$curSlug][$rk]
            $nextAnim = ($curVal -ne "animated")
            $script:SuiteSlotModes[$curSlug][$rk] = if ($nextAnim) { "animated" } else { "static" }
            Style-ToggleButton $sender $nextAnim
            $info.Card.BorderBrush = if ($nextAnim) { New-Brush "#B8974F" } else { New-Brush "#26375E" }
            $info.SubText.Text = if ($nextAnim) { "动态：$($info.AniDesc)" } else { "静态：32–128px 多 DPI 静态指针" }
            $info.SubText.Foreground = if ($nextAnim) { New-Brush "#E2C37B" } else { New-Brush "#94A3B8" }
            Update-ModeSummary
        })
        [System.Windows.Controls.Grid]::SetColumn($tbtn, 2)
        [void]$g.Children.Add($tbtn)

        $card.Child = $g
        [void]$SlotsGrid.Children.Add($card)
        $script:SlotToggleButtons[$regKey] = $tbtn
    }
    Update-ModeSummary
}

function Render-SuiteView {
    Render-SuiteTabs
    Render-SlotsGrid
}

# Build Size Quick-Preset Buttons
$sizePresets = @(
    @{ Px = 32;  Lbl = "32 精巧" }
    @{ Px = 48;  Lbl = "48 舒适" }
    @{ Px = 64;  Lbl = "64 高清" }
    @{ Px = 80;  Lbl = "80 醒目" }
    @{ Px = 96;  Lbl = "96 超大" }
    @{ Px = 128; Lbl = "128 展示" }
)
foreach ($spItem in $sizePresets) {
    $b = New-Object System.Windows.Controls.Button
    $b.Content = $spItem.Lbl
    $b.Tag = $spItem.Px
    $b.Style = $window.Resources["PillBtn"]
    $b.Padding = New-Object System.Windows.Thickness(8, 4, 8, 4)
    $b.FontSize = 11.5
    $b.Margin = New-Object System.Windows.Thickness(0, 0, 5, 0)
    $b.Add_Click({
        param($sender, $e)
        $px = [int]$sender.Tag
        $SliderSize.Value = $px
        $TxtSizeBadge.Text = Format-SizeLabel $px
        try {
            Set-SystemCursorSize -SizePx $px
            $TxtStatus.Text = "✓ 已实时将鼠标光标大小调整为 ${px}px！"
            $TxtStatus.Foreground = New-Brush "#4ADE80"
        } catch {
            $TxtStatus.Text = "调整大小出错：$($_.Exception.Message)"
            $TxtStatus.Foreground = New-Brush "#F87171"
        }
    })
    [void]$SizePresetPanel.Children.Add($b)
}

# Events
$SliderSize.Add_ValueChanged({
    $px = [int][Math]::Round($SliderSize.Value)
    $TxtSizeBadge.Text = Format-SizeLabel $px
})

$BtnApplySizeOnly.Add_Click({
    $px = [int][Math]::Round($SliderSize.Value)
    try {
        Set-SystemCursorSize -SizePx $px
        $TxtStatus.Text = "✓ 已立即将系统光标大小调整为 ${px}px（未改动当前主题方案）！"
        $TxtStatus.Foreground = New-Brush "#4ADE80"
    } catch {
        $TxtStatus.Text = "调整大小失败：$($_.Exception.Message)"
        $TxtStatus.Foreground = New-Brush "#F87171"
    }
})

$BtnPresetDefault.Add_Click({
    $slug = [string]$DiscoveredSuites[$script:SelectedSuiteIndex].Manifest.slug
    $script:SuiteSlotModes[$slug] = Resolve-SlotModes -TargetSlug $slug -PresetMode "Default" -ModesJsonStr ""
    Render-SlotsGrid
    $TxtStatus.Text = "已切换为「视频同款默认（4动 13静）」，点击右下角金色按钮即可应用到系统。"
    $TxtStatus.Foreground = New-Brush "#E2C37B"
})

$BtnPresetAllAnim.Add_Click({
    $slug = [string]$DiscoveredSuites[$script:SelectedSuiteIndex].Manifest.slug
    $script:SuiteSlotModes[$slug] = Resolve-SlotModes -TargetSlug $slug -PresetMode "AllAnimated" -ModesJsonStr ""
    Render-SlotsGrid
    $TxtStatus.Text = "已将全部 17 个状态设为「动态 ANI」，点击右下角金色按钮即可应用到系统。"
    $TxtStatus.Foreground = New-Brush "#E2C37B"
})

$BtnPresetAllStatic.Add_Click({
    $slug = [string]$DiscoveredSuites[$script:SelectedSuiteIndex].Manifest.slug
    $script:SuiteSlotModes[$slug] = Resolve-SlotModes -TargetSlug $slug -PresetMode "AllStatic" -ModesJsonStr ""
    Render-SlotsGrid
    $TxtStatus.Text = "已将全部 17 个状态设为「静态 CUR」，点击右下角金色按钮即可应用到系统。"
    $TxtStatus.Foreground = New-Brush "#E2C37B"
})

$BtnApplyAll.Add_Click({
    $suite = $DiscoveredSuites[$script:SelectedSuiteIndex]
    $m     = $suite.Manifest
    $slug  = [string]$m.slug
    $px    = [int][Math]::Round($SliderSize.Value)
    $modesJson = ($script:SuiteSlotModes[$slug] | ConvertTo-Json -Compress)
    try {
        Install-Suite -TargetSuiteDir $suite.Dir -TargetSlug $slug -TargetDisplayName ([string]$m.cn_name) -PresetMode "Saved" -ModesJsonStr $modesJson -SizePx $px
        $aCnt = ($script:SuiteSlotModes[$slug].Values | Where-Object { $_ -eq "animated" }).Count
        $sCnt = 17 - $aCnt
        $TxtStatus.Text = "✓ 已秒切至【$($m.cn_name)】！当前配置：大小 ${px}px · 动态 ${aCnt} 枚 · 静态 ${sCnt} 枚（已自动记住偏好）"
        $TxtStatus.Foreground = New-Brush "#4ADE80"
    } catch {
        $TxtStatus.Text = "应用失败：$($_.Exception.Message)"
        $TxtStatus.Foreground = New-Brush "#F87171"
    }
})

$BtnRestoreSnap.Add_Click({
    try {
        Restore-FromSnapshot
        $restoredPx = Get-CurrentCursorSizePx
        $SliderSize.Value = [Math]::Max(32, [Math]::Min(128, $restoredPx))
        $TxtStatus.Text = "✓ 已从永久快照精准还原你首次安装前的原始光标与原始大小（${restoredPx}px）！"
        $TxtStatus.Foreground = New-Brush "#38BDF8"
    } catch {
        $TxtStatus.Text = "还原失败：$($_.Exception.Message)"
        $TxtStatus.Foreground = New-Brush "#F87171"
    }
})

$BtnResetWin.Add_Click({
    try {
        Reset-WindowsDefault
        $SliderSize.Value = 32
        $TxtStatus.Text = "✓ 已恢复为 Windows 系统默认光标与 32px 默认大小！"
        $TxtStatus.Foreground = New-Brush "#38BDF8"
    } catch {
        $TxtStatus.Text = "重置失败：$($_.Exception.Message)"
        $TxtStatus.Foreground = New-Brush "#F87171"
    }
})

$BtnOpenStudio.Add_Click({
    $parentDir = Split-Path -Parent $PSScriptRoot
    $suite = $DiscoveredSuites[$script:SelectedSuiteIndex]
    $cand1 = Join-Path $parentDir "00_离线8倍热点校准工坊_与全套预览.html"
    $cand2 = Join-Path $suite.Dir "离线8倍热点校准工坊.html"
    $target = if (Test-Path -LiteralPath $cand1) { $cand1 } elseif (Test-Path -LiteralPath $cand2) { $cand2 } else { $null }
    if ($target) {
        Start-Process -FilePath $target
        $TxtStatus.Text = "✓ 已在默认浏览器打开离线 8× 热点校准工坊！"
        $TxtStatus.Foreground = New-Brush "#E2C37B"
    } else {
        $TxtStatus.Text = "未找到离线热点校准工坊 HTML 文件。"
        $TxtStatus.Foreground = New-Brush "#F87171"
    }
})

Render-SuiteView
[void]$window.ShowDialog()
