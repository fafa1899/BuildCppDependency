# 等价于自动导出 C 函数：仅采用本组件已定义的外部函数，排除未定义符号。
$ErrorActionPreference = 'Stop'
$symbols = foreach ($obj in Get-ChildItem src -Filter '*.obj' -File) {
    $output = & dumpbin.exe /symbols $obj.FullName
    if ($LASTEXITCODE -ne 0) { throw "dumpbin failed: $($obj.FullName)" }
    foreach ($line in $output) {
        if ($line -match 'SECT\w+\s+notype\s+\(\)\s+External\s+\|\s+([A-Za-z_]\w*)\s*$' -and -not $Matches[1].StartsWith('__')) { $Matches[1] }
    }
}
$symbols = @($symbols | Sort-Object -Unique)
if ($symbols.Count -lt 100) { throw "Unexpected RTTOPO exports: $($symbols.Count)" }
[IO.File]::WriteAllLines((Join-Path $PWD 'librttopo.def'), @('LIBRARY librttopo', 'EXPORTS') + $symbols, [Text.Encoding]::ASCII)
Write-Output "Exporting $($symbols.Count) RTTOPO functions"
