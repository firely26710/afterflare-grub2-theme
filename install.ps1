#Requires -Version 5.1
# Firefly·Afterflare | 流萤·末光 - interactive installer for Windows (Ventoy USB)
param([switch]$Help, [string]$VentoyRoot = '', [string]$Mode = '', [switch]$Yes)

$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$D1080 = Join-Path $Root 'afterflare-1080p'
$D2K = Join-Path $Root 'afterflare-2k'

if ($Help) {
    Write-Host 'Firefly·Afterflare | 流萤·末光 — 主题交互安装脚本（Windows / Ventoy）'
    Write-Host ''
    Write-Host '用法： powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1'
    Write-Host '或双击 install.bat'
    Write-Host ''
    Write-Host '会把 afterflare-1080p / afterflare-2k 复制到 Ventoy 数据分区，并合并 ventoy.json 的 theme 对象。'
    Write-Host '可自动安装 16:9 + 16:10（resolution_fit 自动选）或单分辨率。'
    Write-Host '-Mode 可用： auto、1080p、2k、1200p、1600p。'
    Write-Host '可选参数： -VentoyRoot <路径> 直接指定 Ventoy 数据分区根目录。'
    exit 0
}

function Fail([string]$Message) {
    Write-Host ''
    Write-Host ('错误: ' + $Message) -ForegroundColor Red
    if (-not $Yes) { Read-Host '按 Enter 退出' }
    exit 1
}
function Read-YesNo([string]$Prompt, [bool]$Default = $false) {
    while ($true) {
        if ($Default) { $a = Read-Host ($Prompt + ' [Y/n]') }
        else { $a = Read-Host ($Prompt + ' [y/N]') }
        if ([string]::IsNullOrWhiteSpace($a)) { return $Default }
        if ($a -match '^(y|yes)$') { return $true }
        if ($a -match '^(n|no)$') { return $false }
        Write-Host '请输入 y 或 n。'
    }
}
function Get-VentoyCandidates {
    $out = @()
    try { $disks = Get-CimInstance -ClassName Win32_LogicalDisk } catch { $disks = @() }
    foreach ($d in $disks) {
        if (($d.DriveType -ne 2) -and ($d.DriveType -ne 3)) { continue }
        $r = $d.DeviceID + '\'
        if (Test-Path -LiteralPath (Join-Path $r 'ventoy\ventoy.json')) {
            $out += [pscustomobject]@{ Root = $r; Label = $d.VolumeName; SizeGB = [math]::Round($d.Size / 1GB, 1) }
        }
    }
    return $out
}

try {
    if (-not (Test-Path -LiteralPath (Join-Path $D1080 'theme-ventoy.txt'))) { Fail 'install.ps1 必须放在主题仓库根目录。' }
    if (-not (Test-Path -LiteralPath (Join-Path $D2K 'theme-ventoy.txt'))) { Fail '找不到 afterflare-2k 主题目录。' }

    Write-Host '================================================'
    Write-Host ' Firefly·Afterflare | 流萤·末光 — 交互式主题安装脚本'
    Write-Host '================================================'
    Write-Host 'Windows 版：安装到 Ventoy U盘（GRUB2 系统安装请用 Linux 版 install.sh）'
    Write-Host ''

    if (-not [string]::IsNullOrWhiteSpace($VentoyRoot)) {
        $candidates = @([pscustomobject]@{ Root = $VentoyRoot; Label = '指定'; SizeGB = 0 })
    }
    else {
        $candidates = @(Get-VentoyCandidates)
        if ($candidates.Count -eq 0) {
            Write-Host '没有自动检测到含 ventoy.json 的 Ventoy 分区。'
            $p = Read-Host '请输入 Ventoy 数据分区的根目录（例如 H:\ 或 D:\Ventoy）'
            if ([string]::IsNullOrWhiteSpace($p)) { exit 0 }
            $p = $p.Trim().Trim('"')
            $p = $p -replace '/', '\'
            if ($p -match '^[A-Za-z]:$') { $p = $p + '\' }
            if ($p -notmatch '\\$') { $p = $p + '\' }
            $candidates = @([pscustomobject]@{ Root = $p; Label = ''; SizeGB = 0 })
        }
        elseif ($candidates.Count -eq 1) {
            Write-Host ('检测到 Ventoy 分区: ' + $candidates[0].Root + '  ' + $candidates[0].Label + '  ' + $candidates[0].SizeGB + ' GB')
            if (-not (Read-YesNo '使用这个分区吗？' $true)) {
                $p = Read-Host '请输入 Ventoy 数据分区的根目录（例如 H:\）'
                if ([string]::IsNullOrWhiteSpace($p)) { exit 0 }
                $p = $p.Trim().Trim('"') -replace '/', '\'
                if ($p -match '^[A-Za-z]:$') { $p = $p + '\' }
                if ($p -notmatch '\\$') { $p = $p + '\' }
                $candidates = @([pscustomobject]@{ Root = $p; Label = '手动'; SizeGB = 0 })
            }
        }
        else {
            Write-Host '检测到多个 Ventoy 分区：'
            for ($i = 0; $i -lt $candidates.Count; $i++) {
                Write-Host ('  ' + ($i + 1) + ') ' + $candidates[$i].Root + '  ' + $candidates[$i].Label + '  ' + $candidates[$i].SizeGB + ' GB')
            }
            $pick = Read-Host ('请选择 [1-' + $candidates.Count + ']: ')
            if ($pick -notmatch '^\d+$' -or [int]$pick -lt 1 -or [int]$pick -gt $candidates.Count) { Fail '选择无效。' }
            $candidates = @($candidates[[int]$pick - 1])
        }
    }

    $vroot = $candidates[0].Root
    $jsonPath = Join-Path $vroot 'ventoy\ventoy.json'
    if (-not (Test-Path -LiteralPath $jsonPath)) { Fail ('找不到 ' + $jsonPath + '。请确认这是 Ventoy 数据分区根目录，且 Ventoy 已生成过 ventoy.json。') }

    $themeFolder = 'theme'
    if (-not (Test-Path -LiteralPath (Join-Path $vroot 'ventoy\theme')) -and (Test-Path -LiteralPath (Join-Path $vroot 'ventoy\themes'))) { $themeFolder = 'themes' }
    Write-Host ''
    Write-Host ('Ventoy 主题目录: ' + (Join-Path $vroot ('ventoy\' + $themeFolder)) + '\')
    Write-Host '选择要启用的分辨率：'
    Write-Host '  1) 自动适配（推荐）— 同时安装 16:9 与 16:10，Ventoy 根据屏幕分辨率自动选择'
    Write-Host '  2) 只启用 1920×1080（16:9）'
    Write-Host '  3) 只启用 2560×1440（16:9）'
    Write-Host '  4) 只启用 1920×1200（16:10）'
    Write-Host '  5) 只启用 2560×1600（16:10）'
    Write-Host '  0) 退出'
    $mode = $Mode
    if ([string]::IsNullOrWhiteSpace($mode)) {
        while ($true) {
            $m = Read-Host '请选择 [1-5,0]'
            if ($m -eq '1') { $mode = 'auto'; break }
            elseif ($m -eq '2') { $mode = '1080p'; break }
            elseif ($m -eq '3') { $mode = '2k'; break }
            elseif ($m -eq '4') { $mode = '1200p'; break }
            elseif ($m -eq '5') { $mode = '1600p'; break }
            elseif ($m -eq '0') { exit 0 }
            else { Write-Host '请输入 1–5 或 0。' }
        }
    }
    else {
        $mode = $Mode.Trim().ToLower()
        if (($mode -ne 'auto') -and ($mode -ne '1080p') -and ($mode -ne '2k') -and ($mode -ne '1200p') -and ($mode -ne '1600p')) { Fail '无效的 -Mode，应为 auto、1080p、2k、1200p 或 1600p。' }
    }

    Write-Host ''
    Write-Host '将执行：'
    Write-Host ('  - 复制 afterflare-1080p、afterflare-2k 到 ' + (Join-Path $vroot ('ventoy\' + $themeFolder)) + '\')
    Write-Host ('  - 备份并更新 ' + $jsonPath + ' 的 theme 对象（control / menu_class 等其他字段保留）')
    if ($mode -eq 'auto') { Write-Host '  - 模式: resolution_fit=1, default_file=0, gfxmode=max（16:9 + 16:10 自动）' }
    elseif ($mode -eq '1080p') { Write-Host '  - 模式: 1920x1080 (16:9)' }
    elseif ($mode -eq '2k') { Write-Host '  - 模式: 2560x1440 (16:9)' }
    elseif ($mode -eq '1200p') { Write-Host '  - 模式: 1920x1200 (16:10)' }
    else { Write-Host '  - 模式: 2560x1600 (16:10)' }
    if (-not $Yes) {
        if (-not (Read-YesNo '确认继续？' $false)) { Write-Host '已取消。'; exit 0 }
    }

    foreach ($d in @('afterflare-1080p', 'afterflare-2k')) {
        $src = Join-Path $Root $d
        $dst = Join-Path (Join-Path $vroot ('ventoy\' + $themeFolder)) $d
        New-Item -ItemType Directory -Path $dst -Force | Out-Null
        Copy-Item -Path (Join-Path $src '*') -Destination $dst -Recurse -Force
        Write-Host ('已复制: ' + $dst)
    }

    $raw = [IO.File]::ReadAllText($jsonPath, [Text.Encoding]::UTF8)
    try { $data = $raw | ConvertFrom-Json } catch { Fail ('ventoy.json 解析失败: ' + $_.Exception.Message) }
    if ($null -eq $data) { Fail 'ventoy.json 为空或不是 JSON 对象，未修改。' }

    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backup = $jsonPath + '.afterflare.bak-' + $stamp
    Copy-Item -LiteralPath $jsonPath -Destination $backup -Force

    $base = '/ventoy/' + $themeFolder
    $f1080 = $base + '/afterflare-1080p'
    $f2k = $base + '/afterflare-2k'
    $fonts1080 = @(($f1080 + '/fonts/menu30.pf2'), ($f1080 + '/fonts/small22.pf2'), ($f1080 + '/fonts/orbitron24.pf2'), ($f1080 + '/fonts/small18.pf2'))
    $fonts2k = @(($f2k + '/fonts/menu40.pf2'), ($f2k + '/fonts/small29.pf2'), ($f2k + '/fonts/orbitron32.pf2'), ($f2k + '/fonts/small24.pf2'))

    if ($mode -eq 'auto') {
        $files = @(($f2k + '/theme-2560x1440.txt'), ($f2k + '/theme-2560x1600.txt'), ($f1080 + '/theme-1920x1080.txt'), ($f1080 + '/theme-1920x1200.txt'))
        $theme = [ordered]@{ file = $files; gfxmode = 'max'; default_file = 0; resolution_fit = 1; fonts = ($fonts1080 + $fonts2k) }
    }
    elseif ($mode -eq '1080p') {
        $theme = [ordered]@{ file = ($f1080 + '/theme-ventoy.txt'); gfxmode = '1920x1080'; fonts = $fonts1080 }
    }
    elseif ($mode -eq '2k') {
        $theme = [ordered]@{ file = ($f2k + '/theme-ventoy.txt'); gfxmode = '2560x1440'; fonts = $fonts2k }
    }
    elseif ($mode -eq '1200p') {
        $theme = [ordered]@{ file = ($f1080 + '/theme-1920x1200.txt'); gfxmode = '1920x1200'; fonts = $fonts1080 }
    }
    else {
        $theme = [ordered]@{ file = ($f2k + '/theme-2560x1600.txt'); gfxmode = '2560x1600'; fonts = $fonts2k }
    }
    $themeObj = [pscustomobject]$theme
    if ($data.PSObject.Properties.Match('theme').Count -gt 0) { $data.theme = $themeObj }
    else { $data | Add-Member -NotePropertyName theme -NotePropertyValue $themeObj -Force }

    $jsonOut = ($data | ConvertTo-Json -Depth 100) + [Environment]::NewLine
    [IO.File]::WriteAllText($jsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))

    $check = [IO.File]::ReadAllText($jsonPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
    if ($null -eq $check.theme) { Fail '写入后的 ventoy.json 校验失败。请从备份恢复。' }
    Write-Host ''
    Write-Host ('已备份: ' + $backup) -ForegroundColor DarkGray
    Write-Host '已更新 theme，ventoy.json 校验通过。'
    Write-Host 'Ventoy 主题安装完成。现在可以重启进入 Ventoy。' -ForegroundColor Green
    if (-not $Yes) { Read-Host '按 Enter 退出' }
}
catch {
    Write-Host ''
    Write-Host ('错误: ' + $_.Exception.Message) -ForegroundColor Red
    if (-not $Yes) { Read-Host '按 Enter 退出' }
    exit 1
}
