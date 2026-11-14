# ONNX Runtime 预编译包安装：统一参数、安装标记、符号归档和清理行为
param(
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string]$Name = 'onnxruntime-win-x64-1.30.0',
    [string]$SourceDir = "$PSScriptRoot/../Source",
    [string]$Generator,
    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)

$ErrorActionPreference = 'Stop'
$InstallDir = [IO.Path]::GetFullPath($InstallDir)
$WorkDir = Join-Path $PSScriptRoot "$Name-build"
$PackagePath = Join-Path $WorkDir $Name
$ArchivePath = [IO.Path]::GetFullPath((Join-Path $SourceDir "$Name.zip"))
$InstallMarker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $InstallMarker -PathType Leaf)) {
    Write-Output "Library already installed: $InstallMarker"
    $global:LASTEXITCODE = 0
    return
}

# 安装目录、符号目录和原始压缩包不能位于待清理目录内
$WorkFullPath = [IO.Path]::GetFullPath($WorkDir).TrimEnd('\')
$WorkPrefix = $WorkFullPath + '\'
foreach ($path in @($InstallDir, $SymbolDir, $ArchivePath)) {
    if (-not $path) { continue }
    $fullPath = [IO.Path]::GetFullPath($path)
    if ($fullPath.Equals($WorkFullPath, [StringComparison]::OrdinalIgnoreCase) -or
        $fullPath.StartsWith($WorkPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Path must not be inside the temporary extraction directory: $path"
    }
}
if (Test-Path -LiteralPath $InstallMarker) {
    Remove-Item -LiteralPath $InstallMarker -Force
}
if (-not (Test-Path -LiteralPath $ArchivePath -PathType Leaf)) {
    throw "Archive not found: $ArchivePath"
}

# 每次完整解压，避免上一次解压内容残留；仅清理当前组件的工作目录
if (Test-Path -LiteralPath $WorkDir) {
    Remove-Item -LiteralPath $WorkFullPath -Recurse -Force
}
Write-Output "Extracting $ArchivePath to $WorkDir..."
Expand-Archive -LiteralPath $ArchivePath -DestinationPath $WorkDir -Force
foreach ($required in @('include/onnxruntime_cxx_api.h', 'include/onnxruntime_c_api.h',
                        'lib/onnxruntime.dll', 'lib/onnxruntime.lib', 'VERSION_NUMBER', 'LICENSE')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PackagePath $required) -PathType Leaf)) {
        throw "Invalid ONNX Runtime package, missing: $required"
    }
}
$Version = (Get-Content -LiteralPath (Join-Path $PackagePath 'VERSION_NUMBER') -Raw).Trim()
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "Invalid package version: $Version" }
$HasCuda = Test-Path -LiteralPath (Join-Path $PackagePath 'lib/onnxruntime_providers_cuda.dll') -PathType Leaf
if (-not $HasCuda -and (Test-Path -LiteralPath (Join-Path $InstallDir 'bin/onnxruntime_providers_cuda.dll'))) {
    throw 'An existing CUDA provider would conflict with this CPU package; use a separate prefix or remove the previous ONNX Runtime installation first.'
}

function Install-PackageFile([string]$Source, [string]$Destination) {
    New-Item -ItemType Directory -Path (Split-Path $Destination -Parent) -Force | Out-Null
    Copy-Item -LiteralPath $Source -Destination $Destination -Force
    if ((Get-FileHash -LiteralPath $Source).Hash -ne (Get-FileHash -LiteralPath $Destination).Hash) {
        throw "Installed file verification failed: $Destination"
    }
    Write-Output "Installed: $Destination"
}

# 使用独立头文件子目录，兼容 COLMAP 的 Findonnxruntime.cmake
$IncludeRoot = Join-Path $PackagePath 'include'
foreach ($file in Get-ChildItem -LiteralPath $IncludeRoot -Recurse -File) {
    $relative = $file.FullName.Substring($IncludeRoot.Length + 1)
    Install-PackageFile $file.FullName (Join-Path $InstallDir "include/onnxruntime/$relative")
}
foreach ($file in Get-ChildItem -LiteralPath (Join-Path $PackagePath 'lib') -File) {
    switch ($file.Extension.ToLowerInvariant()) {
        '.dll' { Install-PackageFile $file.FullName (Join-Path $InstallDir "bin/$($file.Name)") }
        '.lib' { Install-PackageFile $file.FullName (Join-Path $InstallDir "lib/$($file.Name)") }
        '.pdb' {
            if ($SymbolDir) { Install-PackageFile $file.FullName (Join-Path $SymbolDir $file.Name) }
        }
    }
}
foreach ($file in Get-ChildItem -LiteralPath $PackagePath -File) {
    Install-PackageFile $file.FullName (Join-Path $InstallDir "share/onnxruntime/$($file.Name)")
}

# 为预编译包补充可重定位的 CMake 导入目标，不调用编译工具链
$ConfigDir = Join-Path $InstallDir 'lib/cmake/onnxruntime'
New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
Copy-Item -LiteralPath "$PSScriptRoot/cmake/onnxruntime/onnxruntimeConfig.cmake" -Destination $ConfigDir -Force
$VersionTemplate = [IO.File]::ReadAllText("$PSScriptRoot/cmake/onnxruntime/onnxruntimeConfigVersion.cmake.in")
[IO.File]::WriteAllText((Join-Path $ConfigDir 'onnxruntimeConfigVersion.cmake'),
    $VersionTemplate.Replace('@VERSION@', $Version), [Text.UTF8Encoding]::new($false))
Write-Output "Using prebuilt x64 binaries: version=$Version; CUDA=$HasCuda; Generator does not select a compiler for this package."
if (-not $SymbolDir) { Write-Output 'SymbolDir is empty; PDB files were not archived.' }
if ($Cleanup) { Remove-Item -LiteralPath $WorkFullPath -Recurse -Force }
New-Item -ItemType Directory -Path (Split-Path $InstallMarker -Parent) -Force | Out-Null
Set-Content -LiteralPath $InstallMarker -Encoding UTF8 -Value "Installed on $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Package=$Name; Version=$Version; Method=prebuilt; CUDA=$HasCuda"
$global:LASTEXITCODE = 0
Write-Output "Installation completed for $Name. Marker: $InstallMarker"
