#requires -Version 5.1
<#
.SYNOPSIS
  预览或清理当前 Codex Atlas 仓库的本地构建产物。
.EXAMPLE
  .\Clean-Atlas.ps1
.EXAMPLE
  .\Clean-Atlas.ps1 -Deep -List
.EXAMPLE
  .\Clean-Atlas.ps1 -Apply
.EXAMPLE
  .\Clean-Atlas.ps1 -Deep -Apply
.NOTES
  -Apply 永久删除预览范围内的文件。请在构建结束后运行。
  -Deep 包含 node_modules、生成的协议文件和测试截图，下次构建前运行 npm ci。
  保留当前及更高版本的安装包、无法判断版本的安装包、签名材料和 Git 跟踪文件。
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Apply,
    [switch]$Deep,
    [switch]$List
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath($PSScriptRoot)
$prefix = $root + [IO.Path]::DirectorySeparatorChar
$reparse = [IO.FileAttributes]::ReparsePoint
if (([IO.File]::GetAttributes($root) -band $reparse) -or
    !(Test-Path -LiteralPath "$root\.git") -or
    !(Test-Path -LiteralPath "$root\src-tauri\Cargo.toml" -PathType Leaf) -or
    !(Test-Path -LiteralPath "$root\android\app\build.gradle.kts" -PathType Leaf)) {
    throw '请从 Codex Atlas Git 仓库根目录运行此脚本。'
}
$package = Get-Content -LiteralPath "$root\package.json" -Raw -Encoding UTF8 | ConvertFrom-Json
if ($package.name -ne 'codex-atlas' -or $package.version -notmatch '^\d+\.\d+\.\d+$') {
    throw '无法确认项目名称或当前版本，已停止。'
}
$current = [version]$package.version

# Read the index with NUL separators so spaces, Unicode and quoted names are unambiguous.
$git = [Diagnostics.ProcessStartInfo]::new()
$git.FileName = (Get-Command git.exe -CommandType Application | Select-Object -First 1).Source
$git.WorkingDirectory = $root
$git.Arguments = 'ls-files --cached -z'
$git.UseShellExecute = $false
$git.CreateNoWindow = $true
$git.RedirectStandardOutput = $true
$git.StandardOutputEncoding = [Text.Encoding]::UTF8
$proc = [Diagnostics.Process]::Start($git)
$index = $proc.StandardOutput.ReadToEnd()
$proc.WaitForExit()
if ($proc.ExitCode -ne 0) { throw '无法读取 Git 跟踪文件，已停止。' }
$proc.Dispose()
$tracked = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($name in $index.Split([char]0)) { [void]$tracked.Add($name) }
if (!$tracked.Contains('package.json')) { throw 'Git 索引不属于此项目，已停止。' }

function Test-AtlasDirectory([string]$Path) {
    $dir = [IO.DirectoryInfo]::new($Path)
    if (!$dir.FullName.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "目录越界 $Path"
    }
    while ($dir.FullName -ne $root) {
        if (!$dir.Exists -or ($dir.Attributes -band $reparse) -or
            (Test-Path -LiteralPath (Join-Path $dir.FullName '.git'))) { return $false }
        $dir = $dir.Parent
    }
    return $true
}

function Find-AtlasAapt {
    $sdkRoots = @($env:ANDROID_SDK_ROOT, $env:ANDROID_HOME)
    $properties = Join-Path $root 'android\local.properties'
    if ([IO.File]::Exists($properties)) {
        foreach ($line in [IO.File]::ReadLines($properties)) {
            if ($line -match '^sdk\.dir=(.+)$') {
                $sdkRoots += $Matches[1].Trim().Replace('\\','\').Replace('\:',':')
            }
        }
    }
    foreach ($sdk in $sdkRoots) {
        if (!$sdk -or $sdk -notmatch '^[a-z]:[\\/]') { continue }
        $toolsDir = Join-Path $sdk 'build-tools'
        if (![IO.Directory]::Exists($toolsDir)) { continue }
        $tool = Get-ChildItem -LiteralPath $toolsDir -Directory |
            Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' } |
            Sort-Object { [version]$_.Name } -Descending |
            ForEach-Object { Join-Path $_.FullName 'aapt.exe' } |
            Where-Object { [IO.File]::Exists($_) } | Select-Object -First 1
        if ($tool) { return $tool }
    }
}

function Test-AtlasOldPackage([IO.FileInfo]$File) {
    if ($File.Extension -eq '.apk') {
        if (!$aapt) { return $false }
        try {
            $info = & $aapt dump badging $File.FullName 2>$null
            if ($LASTEXITCODE -eq 0 -and $info) {
                $first = @($info)[0]
                if ($first -match "^package: name='com\.codexatlas\.mobile' .*?versionName='(\d+\.\d+\.\d+)'") {
                    return [version]$Matches[1] -lt $current
                }
            }
        } catch { Write-Warning "无法识别 APK，保留 $($File.Name)" }
        return $false
    }
    if ($File.Name -match '^Codex[ .-]Atlas_(\d+\.\d+\.\d+)_(?:x64|x86|arm64)(?:-setup\.exe|_[\w-]+\.msi)$' -or
        $File.Name -match '^(?:release-verify-v|update-probe-)(\d+\.\d+\.\d+)\.exe$') {
        return [version]$Matches[1] -lt $current
    }
    return $false
}

function Test-AtlasOldArtifactZip([IO.FileInfo]$File) {
    # Only a one-file archive with an identical, verified old package is disposable.
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $archive = [IO.Compression.ZipFile]::OpenRead($File.FullName)
        try {
            if ($archive.Entries.Count -ne 1) { return $false }
            $entry = $archive.Entries[0]
            if ($entry.FullName -notmatch '^(?:nsis/[^/\\:]+\.exe|release/codex-atlas-android\.apk)$') { return $false }
            $copy = [IO.FileInfo]::new((Join-Path $File.DirectoryName ($File.BaseName + '/' + $entry.FullName)))
            if (!(Test-AtlasDirectory $copy.DirectoryName) -or !$copy.Exists -or
                ($copy.Attributes -band $reparse) -or $copy.Length -ne $entry.Length -or
                !(Test-AtlasOldPackage $copy)) { return $false }
            $stream = $entry.Open()
            try {
                return (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash -eq
                    (Get-FileHash -LiteralPath $copy.FullName -Algorithm SHA256).Hash
            } finally { $stream.Dispose() }
        } finally { $archive.Dispose() }
    } catch { return $false }
}

$aapt = Find-AtlasAapt
$plan = [Collections.Generic.List[object]]::new()
$summary = @{}
$stats = @{ Kept = 0; Links = 0; Failed = 0; Removed = 0; Bytes = 0L }
$packageRoots = '^(?:output/|src-tauri/target(?:-live|-final)?/(?:.+/)?bundle/|android/(?:app/)?build/outputs/)'

function Add-AtlasDirectory([IO.DirectoryInfo]$Dir, [string]$Group) {
    $files = [Collections.Generic.List[IO.FileInfo]]::new()
    $canPrune = $true
    $relativeDir = $Dir.FullName.Substring($prefix.Length).Replace('\','/')
    foreach ($item in $Dir.EnumerateFileSystemInfos()) {
        $path = "$relativeDir/$($item.Name)"
        if ($item.Attributes -band $reparse) {
            $stats.Links++
            $canPrune = $false
            continue
        }
        if ($tracked.Contains($path) -or $item.Name -match '^(?:\.git|\.env(?:\..*)?|local\.properties|gradle\.properties|key\.properties|keystore\.properties|signing\.properties|.*\.(?:jks|keystore|pfx|p12|pem|key|kdbx|sqlite|sqlite3))$') {
            $canPrune = $false
            continue
        }
        if ($item -is [IO.DirectoryInfo]) {
            if ($Group -eq '发布记录' -and $relativeDir -eq 'output' -and
                $item.Name -notmatch '^(?:app-server-schema|atlas-legacy-fixture-[\w-]+|gh-(?:android|windows|artifacts|run-\d+)|publish-\d+\.\d+\.\d+|verify-\d+\.\d+\.\d+|release-signing|playwright)$') {
                $canPrune = $false
                continue
            }
            if ([IO.Directory]::Exists("$($item.FullName)\.git") -or [IO.File]::Exists("$($item.FullName)\.git") -or
                !(Add-AtlasDirectory $item $Group)) { $canPrune = $false }
            continue
        }

        $category = $Group
        if ($item.Extension -in '.apk','.aab','.msi' -or
            ($item.Extension -eq '.exe' -and ($path -match $packageRoots -or $item.Name -like '*-setup.exe'))) {
            if ($path -notmatch $packageRoots -or !(Test-AtlasOldPackage $item)) {
                $stats.Kept++
                $canPrune = $false
                continue
            }
            $category = '过期安装包'
        } elseif ($path -match '/bundle/' -and $Group -eq 'Rust / Tauri') {
            $canPrune = $false
            continue
        } elseif ($Group -eq '发布记录') {
            if ($path -match '^output/gh-artifacts/(?:android|windows)\.zip$' -and (Test-AtlasOldArtifactZip $item)) {
                $category = '重复发布压缩包'
            } elseif ($path -match '^output/atlas-[\w.-]+\.log$' -or
                $path -match '^output/atlas-legacy-fixture-[\w-]+/(?:config\.toml|hooks\.json)(?:\.atlas-backup-\d+)?$') {
                $category = '测试和日志'
            } elseif ($Deep -and ($path -match '^output/app-server-schema/.*\.json$' -or
                $path -match '^output/playwright/.*\.(?:png|webp)$' -or
                $path -match '^output/(?:floating|runtime)-[\w-]+\.png$')) {
                $category = '生成文件和截图'
            } else {
                $canPrune = $false
                continue
            }
        } elseif ($Group -eq 'Android' -and $path -match '/outputs/(?:apk|bundle)/') {
            # Keep Android Studio metadata for retained builds.
            $canPrune = $false
            continue
        } elseif ($Group -eq '协议临时文件') {
            if ($item.Extension -ne '.ts') {
                $canPrune = $false
                continue
            }
            $reader = [IO.File]::OpenText($item.FullName)
            try { $header = $reader.ReadLine() } finally { $reader.Dispose() }
            if ($header -ne '// GENERATED CODE! DO NOT MODIFY BY HAND!') {
                $canPrune = $false
                continue
            }
        } elseif ($Group -eq '测试和日志' -and $item.Extension -notin '.log','.yml') {
            $canPrune = $false
            continue
        }
        $files.Add($item)
        if (!$summary.ContainsKey($category)) { $summary[$category] = @{ Count = 0; Bytes = 0L } }
        $summary[$category].Count++
        $summary[$category].Bytes += $item.Length
        if ($List -or $category -eq '过期安装包') { Write-Host "  $path" }
    }
    if ($files.Count -or $canPrune) {
        $plan.Add([pscustomobject]@{ Path = $Dir.FullName; Files = $files; Prune = $canPrune })
    }
    return $canPrune
}

$groups = [ordered]@{
    'Rust / Tauri' = @('src-tauri/target','src-tauri/target-live','src-tauri/target-final')
    'Android' = @('android/app/build','android/build','android/.gradle','android/.kotlin/errors')
    '前端构建' = @('dist','.vite')
    '测试和日志' = @('.playwright-cli')
    '发布记录' = @('output')
}
if ($Deep) {
    $groups['前端依赖'] = @('node_modules')
    $groups['协议临时文件'] = @('.tmp-codex-protocol')
} else {
    $groups['前端构建'] += @('node_modules/.vite','node_modules/.vite-temp')
}
Write-Host "Codex Atlas $current  |  $root"
if (!$aapt) { Write-Host '未找到 Android SDK 的 aapt，保留所有 APK。' }
foreach ($entry in $groups.GetEnumerator()) {
    foreach ($relative in $entry.Value) {
        $path = Join-Path $root $relative
        if (Test-AtlasDirectory $path) {
            [void](Add-AtlasDirectory ([IO.DirectoryInfo]::new($path)) $entry.Key)
        }
    }
}

$total = 0L
$count = 0
foreach ($label in ($summary.Keys | Sort-Object)) {
    $row = $summary[$label]
    $total += $row.Bytes
    $count += $row.Count
    Write-Host ('{0,10:N1} MiB  {1,7}  {2}' -f ($row.Bytes / 1MB), $row.Count, $label)
}
Write-Host ('共 {0} 个文件，预计可释放 {1:N2} GiB。保留安装包 {2} 个，跳过链接 {3} 个。' -f $count, ($total / 1GB), $stats.Kept, $stats.Links)
if (!$Apply) {
    Write-Host '当前仅预览。添加 -Apply 执行清理，添加 -Deep 包含前端依赖、协议临时文件和测试截图。'
    return
}
if (!$plan.Count -or !$PSCmdlet.ShouldProcess($root, "永久删除 $count 个文件并移除空构建目录")) { return }

# Revalidate parents and each planned file. Never recursively remove a directory.
foreach ($batch in $plan) {
    if (!(Test-AtlasDirectory $batch.Path)) {
        $stats.Failed++
        Write-Warning "目录已变更，跳过 $($batch.Path)"
        continue
    }
    foreach ($file in $batch.Files) {
        try {
            $now = [IO.FileInfo]::new($file.FullName)
            if (!$now.Exists) { continue }
            if (($now.Attributes -band $reparse) -or $file.Length -ne $now.Length -or
                $file.LastWriteTimeUtc -ne $now.LastWriteTimeUtc) { throw '文件已变更' }
            $now.Delete()
            $stats.Removed++
            $stats.Bytes += $file.Length
        } catch {
            $stats.Failed++
            Write-Warning "跳过 $($file.FullName)  $($_.Exception.Message)"
        }
    }
    if ($batch.Prune) {
        try {
            if ([IO.Directory]::GetFileSystemEntries($batch.Path).Length -eq 0) {
                [IO.Directory]::Delete($batch.Path, $false)
            }
        } catch {
            $stats.Failed++
            Write-Warning "保留目录 $($batch.Path)  $($_.Exception.Message)"
        }
    }
}
Write-Host ('已清理 {0} 个文件，合计 {1:N2} GiB，异常跳过 {2} 项。' -f $stats.Removed, ($stats.Bytes / 1GB), $stats.Failed)
if ($stats.Failed) { throw '部分项目未清理，请查看上方提示。' }
