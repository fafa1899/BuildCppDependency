# ExifTool 预编译包安装：完整保留 Perl 运行环境，入口参数与其他库一致。
param(
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string]$Name = 'exiftool-13.64_64',
    [string]$SourceDir = "$PSScriptRoot/Precompiled",
    [string]$Generator,
    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 即使已有安装标记，也重新解压覆盖
    [bool]$Cleanup = $true        # 成功后清理解压目录，保留原始 ZIP
)
$ErrorActionPreference = 'Stop'
$InstallDir = [IO.Path]::GetFullPath($InstallDir)
$ArchivePath = [IO.Path]::GetFullPath((Join-Path $SourceDir "$Name.zip"))
$WorkDir = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "$Name-build"))
$PackageDir = Join-Path $WorkDir $Name
$Destination = Join-Path $InstallDir 'bin/exiftool'
$Executable = Join-Path $Destination 'exiftool.exe'
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    Write-Output "Library already installed: $Marker"
    $global:LASTEXITCODE = 0
    return
}

# 清理范围固定在脚本目录下本组件的临时目录；禁止安装或输入路径嵌入其中。
$WorkPrefix = $WorkDir.TrimEnd('\') + '\'
foreach ($path in @($InstallDir, $SymbolDir, $ArchivePath)) {
    if (-not $path) { continue }
    $fullPath = [IO.Path]::GetFullPath($path)
    if ($fullPath.Equals($WorkDir, [StringComparison]::OrdinalIgnoreCase) -or
        $fullPath.StartsWith($WorkPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Path must not be inside the temporary extraction directory: $path"
    }
}
if (-not (Test-Path -LiteralPath $ArchivePath -PathType Leaf)) {
    throw "Archive not found: $ArchivePath"
}
if (Test-Path -LiteralPath $Marker) { Remove-Item -LiteralPath $Marker -Force }
if (Test-Path -LiteralPath $WorkDir) { Remove-Item -LiteralPath $WorkDir -Recurse -Force }
Write-Output "Extracting $ArchivePath to $WorkDir..."
Expand-Archive -LiteralPath $ArchivePath -DestinationPath $WorkDir -Force
foreach ($required in @('exiftool(-k).exe', 'exiftool_files/perl.exe',
                        'exiftool_files/exiftool.pl', 'exiftool_files/LICENSE')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PackageDir $required) -PathType Leaf)) {
        throw "Invalid ExifTool package, missing: $required"
    }
}

# 去掉文件名中的 (-k)，避免命令执行结束后等待用户按键。
$PackagePrefix = $PackageDir.TrimEnd('\') + '\'
foreach ($file in Get-ChildItem -LiteralPath $PackageDir -Recurse -File) {
    $relative = $file.FullName.Substring($PackagePrefix.Length)
    if ($relative -eq 'exiftool(-k).exe') { $relative = 'exiftool.exe' }
    $target = Join-Path $Destination $relative
    New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force | Out-Null
    Copy-Item -LiteralPath $file.FullName -Destination $target -Force
    if ((Get-FileHash -LiteralPath $file.FullName).Hash -ne (Get-FileHash -LiteralPath $target).Hash) {
        throw "Installed file verification failed: $target"
    }
}

# 在写成功标记之前，确认完整运行环境能执行且自动退出。
$process = [Diagnostics.Process]::new()
$process.StartInfo.FileName = $Executable
$process.StartInfo.Arguments = '-ver'
$process.StartInfo.UseShellExecute = $false
$process.StartInfo.CreateNoWindow = $true
$process.StartInfo.RedirectStandardOutput = $true
# Windows 预编译 Perl 不识别部分终端注入的 C.UTF-8；仅调整验证子进程。
foreach ($key in @('LC_ALL', 'LC_CTYPE', 'LANG')) {
    $process.StartInfo.EnvironmentVariables[$key] = 'C'
}
try {
    [void]$process.Start()
    if (-not $process.WaitForExit(30000)) {
        $process.Kill()
        throw 'ExifTool version check timed out.'
    }
    $Version = $process.StandardOutput.ReadToEnd().Trim()
    if ($process.ExitCode -ne 0 -or $Version -notmatch '^\d+\.\d+$') {
        throw "ExifTool version check failed: $Version"
    }
} finally { $process.Dispose() }

Write-Output "Verified ExifTool $Version. Prebuilt x64 package: Generator does not select a compiler; no PDB files are supplied for SymbolDir."
if ($Cleanup) { Remove-Item -LiteralPath $WorkDir -Recurse -Force }
New-Item -ItemType Directory -Path (Split-Path $Marker -Parent) -Force | Out-Null
Set-Content -LiteralPath $Marker -Encoding UTF8 -Value "Installed on $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Package=$Name; Version=$Version; Method=prebuilt; Generator=$Generator"
$global:LASTEXITCODE = 0
Write-Output "Installation completed: $Executable; Marker: $Marker"
