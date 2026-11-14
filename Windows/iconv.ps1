# 安装 Iconv 预编译包，不调用编译器。
param(
    [string]$Name = 'libiconv-1.18-prebuilt',
    [string]$SourceDir = $PSScriptRoot,
    [string]$Generator = 'Visual Studio 18 2026',
    [string]$InstallDir = 'C:\Work\3rdparty\x64-v145',
    [string]$SymbolDir,
    [bool]$Force = $false,        # 强制覆盖安装，即使安装标记已经存在
    [bool]$Cleanup = $true        # 成功后清理本次解压目录，保留原始压缩包
)

# 文件复制和解压失败立即终止，不写成功标记。
$ErrorActionPreference = 'Stop'
if ($Name -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$' -or $Name -eq '.' -or $Name -eq '..') {
    throw 'Name must be a single archive base name.'
}
$SourceDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SourceDir)
$InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
if (-not $SymbolDir) {
    $SymbolDir = Join-Path $InstallDir 'symbols'
}
$SymbolDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SymbolDir)

# 安装标记
$marker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $marker -PathType Leaf)) {
    Write-Output "Library already installed: $marker"
    $global:LASTEXITCODE = 0
    return
}
if (Test-Path -LiteralPath $marker) {
    Remove-Item -LiteralPath $marker -Force
}
$archive = Join-Path $SourceDir "$Name.zip"
if (-not (Test-Path -LiteralPath $archive -PathType Leaf)) {
    throw "Archive not found: $archive"
}
# 使用唯一暂存目录，Force 始终从压缩包重新安装，Cleanup=false 保留暂存文件。
$stage = Join-Path $PSScriptRoot ("$Name-install-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
Expand-Archive -LiteralPath $archive -DestinationPath $stage -Force
$payload = Join-Path $stage $Name
foreach ($relative in @('include/iconv.h', 'lib/iconv.lib', 'bin/iconv-2.dll', 'bin/charset-1.dll')) {
    if (-not (Test-Path -LiteralPath (Join-Path $payload $relative) -PathType Leaf)) {
        throw "Invalid prebuilt package: missing $relative"
    }
}
# 校验 DLL 的 PE 架构，拒绝 x86 包。
foreach ($dll in @('iconv-2.dll', 'charset-1.dll')) {
    $bytes = [IO.File]::ReadAllBytes((Join-Path $payload "bin/$dll"))
    if ($bytes.Length -lt 64 -or [BitConverter]::ToUInt16($bytes, 0) -ne 0x5A4D) {
        throw "Invalid PE: $dll"
    }
    $offset = [BitConverter]::ToInt32($bytes, 0x3c)
    if ($offset -lt 0 -or $offset + 6 -gt $bytes.Length -or [BitConverter]::ToUInt32($bytes, $offset) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes, $offset + 4) -ne 0x8664) {
        throw "Not an x64 DLL: $dll"
    }
}
# 安装库文件，符号文件单独归档到 SymbolDir。
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
foreach ($item in Get-ChildItem -LiteralPath $payload) {
    if ($item.Name -ne 'symbols') {
        Copy-Item -LiteralPath $item.FullName -Destination $InstallDir -Recurse -Force
    }
}
$pdbs = @(Get-ChildItem -LiteralPath (Join-Path $payload 'symbols') -Filter '*.pdb' -File -ErrorAction SilentlyContinue)
if ($pdbs.Count) {
    New-Item -ItemType Directory -Path $SymbolDir -Force | Out-Null
    foreach ($pdb in $pdbs) { Copy-Item -LiteralPath $pdb.FullName -Destination $SymbolDir -Force }
}
else { Write-Warning 'No PDB files supplied by the prebuilt archive.' }
# 复制全部成功后记录来源哈希；Generator 仅作记录，不参与预编译包安装。
New-Item -ItemType Directory -Path (Split-Path -Parent $marker) -Force | Out-Null
$hash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash
Set-Content -LiteralPath $marker -Encoding UTF8 -Value "Installed on $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Prebuilt=x64; RequestedGenerator=$Generator; SHA256=$hash; SymbolDir=$SymbolDir"
if ($Cleanup) {
    # 删除前检查最终绝对路径，仅允许清理本脚本创建的暂存目录。
    $resolvedStage = [IO.Path]::GetFullPath($stage)
    if ([IO.Path]::GetDirectoryName($resolvedStage) -ne [IO.Path]::GetFullPath($PSScriptRoot)) {
        throw "Invalid staging path: $resolvedStage"
    }
    Remove-Item -LiteralPath $resolvedStage -Recurse -Force
}
else { Write-Output "Retained staging directory: $stage" }
$global:LASTEXITCODE = 0
Write-Output "Prebuilt Iconv installed: $marker (Generator=$Generator is metadata only; no compilation)"
