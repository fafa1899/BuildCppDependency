# 按字节切分/合并任意文件；分卷不是独立压缩包，通过清单校验完整性
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('Split', 'Join')]
    [string]$Mode,
    [Parameter(Mandatory=$true)]
    [string]$InputPath,
    [string]$OutputDir = '',
    [ValidateRange(1, 2048)]
    [int]$PartSizeMiB = 90,
    [bool]$Force = $false
)
$ErrorActionPreference = 'Stop'
$InputPath = (Resolve-Path -LiteralPath $InputPath -ErrorAction Stop).Path
if (-not $OutputDir) { $OutputDir = Split-Path $InputPath -Parent }
$OutputDir = [IO.Path]::GetFullPath($OutputDir)
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$buffer = New-Object byte[] (4MB)
if ($Mode -eq 'Split') {
    $name = [IO.Path]::GetFileName($InputPath)
    $manifestPath = Join-Path $OutputDir "$name.parts.json"
    $source = [IO.File]::Open($InputPath, 'Open', 'Read', 'Read')
    $parts = @()
    try {
        $length = $source.Length
        $partBytes = [long]$PartSizeMiB * 1MB
        $count = [Math]::Max(1, [int][Math]::Ceiling($length / [double]$partBytes))
        # 在写入任何文件前检查输出冲突
        foreach ($path in @($manifestPath) + @(1..$count | ForEach-Object { Join-Path $OutputDir ('{0}.{1:D3}' -f $name, $_) })) {
            if (-not $Force -and (Test-Path -LiteralPath $path)) { throw "Output already exists: $path" }
        }
        # 清单最后写入；中断的操作不能留下旧的有效清单
        if (Test-Path -LiteralPath $manifestPath) { Remove-Item -LiteralPath $manifestPath -Force }
        for ($index = 1; $index -le $count; $index++) {
            $partName = '{0}.{1:D3}' -f $name, $index
            $partPath = Join-Path $OutputDir $partName
            $output = [IO.File]::Open($partPath, 'Create', 'Write', 'None')
            try {
                $remaining = [Math]::Min($partBytes, $length - $source.Position)
                while ($remaining -gt 0) {
                    $read = $source.Read($buffer, 0, [int][Math]::Min($buffer.Length, $remaining))
                    if ($read -eq 0) { throw 'Unexpected end of source file.' }
                    $output.Write($buffer, 0, $read)
                    $remaining -= $read
                }
            }
            finally { $output.Dispose() }
            $parts += [ordered]@{ Name=$partName; Length=(Get-Item -LiteralPath $partPath).Length; SHA256=(Get-FileHash -LiteralPath $partPath -Algorithm SHA256).Hash }
            Write-Output "Created: $partPath"
        }
        $manifest = [ordered]@{ Format='raw-file-volumes-v1'; FileName=$name; Length=$length; SHA256=(Get-FileHash -LiteralPath $InputPath -Algorithm SHA256).Hash; Parts=$parts }
        [IO.File]::WriteAllText($manifestPath, ($manifest | ConvertTo-Json -Depth 5), [Text.UTF8Encoding]::new($false))
        Write-Output "Manifest: $manifestPath"
    }
    finally { $source.Dispose() }
}
else {
    # Join 的输入必须是清单，缺卷、错卷或内容损坏都会终止
    $manifest = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json
    if ($manifest.Format -ne 'raw-file-volumes-v1' -or -not $manifest.Parts -or
        [IO.Path]::GetFileName($manifest.FileName) -ne $manifest.FileName -or
        $manifest.FileName -match '[\\/:]' -or $manifest.FileName -in @('.', '..')) {
        throw 'Invalid volume manifest.'
    }
    $destination = Join-Path $OutputDir $manifest.FileName
    $partDir = Split-Path $InputPath -Parent
    $partPaths = @()
    $index = 0
    $total = [long]0
    foreach ($part in $manifest.Parts) {
        $index++
        if ($part.Name -ne ('{0}.{1:D3}' -f $manifest.FileName, $index)) { throw 'Volume numbers must be consecutive and ordered.' }
        $partPath = Join-Path $partDir $part.Name
        if (-not (Test-Path -LiteralPath $partPath -PathType Leaf)) { throw "Missing volume: $partPath" }
        if ((Get-Item -LiteralPath $partPath).Length -ne $part.Length -or
            (Get-FileHash -LiteralPath $partPath -Algorithm SHA256).Hash -ne $part.SHA256) { throw "Volume verification failed: $partPath" }
        $total += [long]$part.Length
        $partPaths += $partPath
    }
    if ($total -ne $manifest.Length) { throw 'Manifest total length mismatch.' }
    if (Test-Path -LiteralPath $destination) {
        if ((Get-Item -LiteralPath $destination).Length -eq $manifest.Length -and
            (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -eq $manifest.SHA256) {
            Write-Output "Verified existing file: $destination"
            $global:LASTEXITCODE = 0
            return
        }
        if (-not $Force) { throw "Output already exists with different contents: $destination" }
    }
    $temporary = "$destination.partial-$([Guid]::NewGuid().ToString('N'))"
    try {
        $output = [IO.File]::Open($temporary, 'CreateNew', 'Write', 'None')
        try {
            foreach ($partPath in $partPaths) {
                $source = [IO.File]::Open($partPath, 'Open', 'Read', 'Read')
                try { while (($read = $source.Read($buffer, 0, $buffer.Length)) -gt 0) { $output.Write($buffer, 0, $read) } }
                finally { $source.Dispose() }
            }
        }
        finally { $output.Dispose() }
        if ((Get-Item -LiteralPath $temporary).Length -ne $manifest.Length -or
            (Get-FileHash -LiteralPath $temporary -Algorithm SHA256).Hash -ne $manifest.SHA256) { throw 'Merged file verification failed.' }
        Move-Item -LiteralPath $temporary -Destination $destination -Force:$Force
        Write-Output "Merged and verified: $destination"
    }
    finally { if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force } }
}
$global:LASTEXITCODE = 0
